import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/notification_service.dart';
import 'package:fertility_tracker/service/model/notification_preferences.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = true;
  NotificationPreferences _preferences = NotificationPreferences();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data()?['notification_settings'] != null) {
        setState(() {
          _preferences = NotificationPreferences.fromJson(
            doc.data()!['notification_settings'],
          );
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error loading notification preferences: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      await _firestore.collection('users').doc(userId).set({
        'notification_settings': _preferences.toJson(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error saving notification preferences: $e');
    }
  }

  Future<void> _scheduleNotifications() async {
    final fertilityVM = getIt<FertilityViewModel>();

    if (_preferences.periodReminder && fertilityVM.nextPeriod != null) {
      await _notificationService.schedulePeriodReminder(
        fertilityVM.nextPeriod!,
      );
    } else {
      await _notificationService.cancelPeriodReminder();
    }

    if (_preferences.fertileWindowAlerts &&
        fertilityVM.fertileWindow != null &&
        fertilityVM.fertileWindow!.isNotEmpty) {
      await _notificationService.scheduleFertileWindowAlert(
        fertilityVM.fertileWindow![0],
      );
    } else {
      await _notificationService.cancelFertileWindowAlert();
    }

    if (_preferences.ovulationDay && fertilityVM.ovulationDate != null) {
      await _notificationService.scheduleOvulationDayAlert(
        fertilityVM.ovulationDate!,
      );
    } else {
      await _notificationService.cancelOvulationDayAlert();
    }

    if (_preferences.logMoodSymptoms) {
      await _notificationService.scheduleDailyMoodReminder();
    } else {
      await _notificationService.cancelDailyMoodReminder();
    }
  }

  Future<void> _toggleSetting(String setting, bool value) async {
    // Request permissions first
    if (value && !await _notificationService.requestPermissions()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied')),
        );
      }
      return;
    }

    setState(() {
      switch (setting) {
        case 'period_reminder':
          _preferences = _preferences.copyWith(periodReminder: value);
          break;
        case 'fertile_window':
          _preferences = _preferences.copyWith(fertileWindowAlerts: value);
          break;
        case 'ovulation_day':
          _preferences = _preferences.copyWith(ovulationDay: value);
          break;
        case 'log_mood_symptoms':
          _preferences = _preferences.copyWith(logMoodSymptoms: value);
          break;
      }
    });

    await _savePreferences();
    await _scheduleNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      autoDispose: false,
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.adaptive.arrow_back,
                color: AppColors.darkText,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.inputSideColor.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildToggleRow(
                          'Period reminder',
                          _preferences.periodReminder,
                          (v) => _toggleSetting('period_reminder', v),
                        ),
                        _buildDivider(),
                        _buildToggleRow(
                          'Fertile window alerts',
                          _preferences.fertileWindowAlerts,
                          (v) => _toggleSetting('fertile_window', v),
                        ),
                        _buildDivider(),
                        _buildToggleRow(
                          'Ovulation Day',
                          _preferences.ovulationDay,
                          (v) => _toggleSetting('ovulation_day', v),
                        ),
                        _buildDivider(),
                        _buildToggleRow(
                          'Log Mood and Symptoms',
                          _preferences.logMoodSymptoms,
                          (v) => _toggleSetting('log_mood_symptoms', v),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildToggleRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF6D597A),
            activeTrackColor: const Color(0xFF6D597A).withOpacity(0.5),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey[300],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 16.w,
      endIndent: 16.w,
      color: AppColors.inputSideColor.withOpacity(0.5),
    );
  }
}
