import 'dart:async';
import 'package:fertility_tracker/controller/base.vm.dart';
import 'package:fertility_tracker/data/repository/fertility_repository.dart';
import 'package:fertility_tracker/service/fertility_service.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/model/cycle_model.dart';
import 'package:fertility_tracker/service/model/mood_log.dart';
import 'package:fertility_tracker/service/model/period_log.dart';
import 'package:fertility_tracker/service/model/symptom_log.dart';
import 'package:fertility_tracker/service/model/voice_log.dart';
import 'package:fertility_tracker/service/notification_service.dart';
import 'package:fertility_tracker/service/model/notification_preferences.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FertilityViewModel extends BaseViewModel {
  final FertilityRepository _repository = getIt<FertilityRepository>();
  final FertilityService _service = getIt<FertilityService>();
  final NotificationService _notificationService = NotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CycleDetails? cycleDetails;
  List<PeriodLog> periodLogs = [];
  List<MoodLog> moodLogs = [];
  List<SymptomLog> symptomLogs = [];
  List<VoiceLog> voiceLogs = [];
  bool isFetchingData = false;

  // Stream subscriptions for Firestore listeners
  StreamSubscription? _periodLogsSubscription;
  StreamSubscription? _moodLogsSubscription;
  StreamSubscription? _symptomLogsSubscription;
  StreamSubscription? _voiceLogsSubscription;

  // Navigation and View Modes
  int currentTabIndex = 0;
  int calendarViewMode = 0; // 0 for Fertility, 1 for Gender

  void setTabIndex(int index) {
    currentTabIndex = index;
    notifyListeners();
  }

  void setCalendarMode(int mode) {
    calendarViewMode = mode;
    notifyListeners();
  }

  // Form Controllers for Mood Logging
  DateTime selectedMoodDate = DateTime.now();
  List<MoodType> selectedMoods = []; // Changed to list

  // Form Controllers for Symptom Logging
  DateTime selectedSymptomDate = DateTime.now();
  List<SymptomType> selectedSymptoms = [];

  // Form Controllers for Cycle Details (Onboarding)
  final TextEditingController lmpDateController = TextEditingController();
  final TextEditingController cycleLengthController = TextEditingController();
  final TextEditingController periodLengthController = TextEditingController();
  bool irregularCycle = false;

  // Form Controllers for Period Logging
  DateTime selectedPeriodStartDate = DateTime.now();
  DateTime? selectedPeriodEndDate;
  List<FlowIntensity> selectedIntensities = [FlowIntensity.medium];
  final TextEditingController periodNotes = TextEditingController();

  Future<void> init() async {
    try {
      isFetchingData = true;
      notifyListeners();
      cycleDetails = await _repository.getCycleDetails();
      print(
        '[FertilityVM] Init: cycleDetails loaded - LMP: ${cycleDetails?.lmpDate}',
      );

      // Cancel existing subscriptions before creating new ones
      await cancelSubscriptions();

      _periodLogsSubscription = _repository.getPeriodLogs().listen((logs) {
        print('[FertilityVM] Stream: Received ${logs.length} period logs');
        periodLogs = logs;
        // Sync cycle details whenever period logs change
        _syncCycleDetailsWithLogs(logs);
        print('[FertilityVM] Stream: About to notify listeners');
        notifyListeners();
      });
      _moodLogsSubscription = _repository.getMoodLogs().listen((logs) {
        moodLogs = logs;
        notifyListeners();
      });
      _symptomLogsSubscription = _repository.getSymptomLogs().listen((logs) {
        symptomLogs = logs;
        notifyListeners();
      });
      _voiceLogsSubscription = _repository.getVoiceLogs().listen((logs) {
        voiceLogs = logs;
        notifyListeners();
      });
    } catch (e) {
      print("Error initializing fertility data: $e");
    } finally {
      isFetchingData = false;
      notifyListeners();
    }
  }

  Future<void> cancelSubscriptions() async {
    await _periodLogsSubscription?.cancel();
    await _moodLogsSubscription?.cancel();
    await _symptomLogsSubscription?.cancel();
    await _voiceLogsSubscription?.cancel();
    _periodLogsSubscription = null;
    _moodLogsSubscription = null;
    _symptomLogsSubscription = null;
    _voiceLogsSubscription = null;
  }

  // Cycle Details Operations (Onboarding)
  Future<void> saveCycleDetails() async {
    if (!startLoader()) return;
    try {
      final lmp = DateFormat('MM/dd/yyyy').parse(lmpDateController.text);
      final cycleLen = int.parse(cycleLengthController.text);
      final periodLen = int.parse(periodLengthController.text);

      final details = CycleDetails(
        lmpDate: lmp,
        averageCycleLength: cycleLen,
        periodLength: periodLen,
        isIrregular: irregularCycle,
        updatedAt: DateTime.now(),
      );

      // Clear existing logs to prevent conflicts with new setup
      await _repository.clearPeriodLogs();
      periodLogs = []; // Clear local state

      await _repository.saveCycleDetails(details);
      cycleDetails = details;

      // Save local flag for navigation
      await cache.setBoolPreference('cycle_setup_completed', true);

      notifyListeners();
    } catch (e) {
      print("Error saving cycle details: $e");
      rethrow;
    } finally {
      stopLoader();
    }
  }

  // Period Log Operations
  Future<void> addPeriodLog() async {
    print(
      '[FertilityVM] addPeriodLog: Starting - Date: $selectedPeriodStartDate',
    );
    if (!startLoader()) return;
    try {
      final log = PeriodLog(
        startDate: selectedPeriodStartDate,
        endDate: selectedPeriodEndDate,
        intensities: selectedIntensities,
        notes: periodNotes.text,
        createdAt: DateTime.now(),
      );
      print('[FertilityVM] addPeriodLog: Saving to repository');
      await _repository.addPeriodLog(log);

      // Update local state immediately for UI responsiveness
      periodLogs = List<PeriodLog>.from(periodLogs)..add(log);
      print(
        '[FertilityVM] addPeriodLog: Local state updated, now ${periodLogs.length} logs',
      );
      await _syncCycleDetailsWithLogs(periodLogs);

      periodNotes.clear();
      selectedPeriodStartDate = DateTime.now();
      selectedPeriodEndDate = null;
      selectedIntensities = [FlowIntensity.medium];
      print('[FertilityVM] addPeriodLog: About to notify listeners');
      notifyListeners();
    } catch (e) {
      print("Error adding period log: $e");
    } finally {
      stopLoader();
    }
  }

  Future<void> deletePeriodLog(String id) async {
    if (!startLoader()) return;
    try {
      await _repository.deletePeriodLog(id);
      // Update local state immediately
      periodLogs = periodLogs.where((l) => l.id != id).toList();
      await _syncCycleDetailsWithLogs(periodLogs);
      notifyListeners();
    } catch (e) {
      print("Error deleting period log: $e");
    } finally {
      stopLoader();
    }
  }

  Future<void> _syncCycleDetailsWithLogs(List<PeriodLog> allLogs) async {
    print(
      '[FertilityVM] _syncCycleDetailsWithLogs: Called with ${allLogs.length} logs',
    );
    final currentDetails = cycleDetails;
    if (currentDetails == null) {
      print(
        '[FertilityVM] _syncCycleDetailsWithLogs: No cycle details, returning',
      );
      return;
    }

    allLogs.sort((a, b) => b.startDate.compareTo(a.startDate));

    DateTime newLmp = currentDetails.lmpDate;
    int newPeriodLength = currentDetails.periodLength;
    int newCycleLength = currentDetails.averageCycleLength;
    bool changed = false;

    if (allLogs.isNotEmpty) {
      final latest = allLogs.first;
      print(
        '[FertilityVM] _syncCycleDetailsWithLogs: Latest log date: ${latest.startDate}, Current LMP: ${currentDetails.lmpDate}',
      );

      // 1. Update LMP to the latest log's start date
      if (latest.startDate != currentDetails.lmpDate) {
        print('[FertilityVM] _syncCycleDetailsWithLogs: LMP will change');
        newLmp = latest.startDate;
        changed = true;
      }

      // 2. Update Period Length if latest log has an end date
      if (latest.endDate != null) {
        final duration =
            latest.endDate!.difference(latest.startDate).inDays + 1;
        if (duration > 0 && duration != currentDetails.periodLength) {
          newPeriodLength = duration;
          changed = true;
        }
      }

      // 3. Dynamic Cycle Length Calculation
      if (allLogs.length >= 2) {
        int totalDays = 0;
        int count = 0;
        for (int i = 0; i < allLogs.length - 1; i++) {
          final gap = allLogs[i].startDate
              .difference(allLogs[i + 1].startDate)
              .inDays;
          if (gap >= 20 && gap <= 45) {
            totalDays += gap;
            count++;
          }
        }
        if (count > 0) {
          final avg = (totalDays / count).round();
          if (avg != currentDetails.averageCycleLength) {
            newCycleLength = avg;
            changed = true;
          }
        }
      }
    }

    if (changed) {
      print(
        '[FertilityVM] _syncCycleDetailsWithLogs: Changes detected, updating cycle details',
      );
      print(
        '[FertilityVM] _syncCycleDetailsWithLogs: New LMP: $newLmp, New cycle length: $newCycleLength, New period length: $newPeriodLength',
      );
      final updatedDetails = CycleDetails(
        lmpDate: newLmp,
        averageCycleLength: newCycleLength,
        periodLength: newPeriodLength,
        isIrregular: currentDetails.isIrregular,
        updatedAt: DateTime.now(),
      );
      await _repository.saveCycleDetails(updatedDetails);
      cycleDetails = updatedDetails;
      print(
        '[FertilityVM] _syncCycleDetailsWithLogs: Cycle details updated, notifying listeners',
      );
      notifyListeners(); // Notify listeners after updating cycle details
      _rescheduleNotifications(); // Reschedule notifications with new cycle data
    } else {
      print('[FertilityVM] _syncCycleDetailsWithLogs: No changes detected');
    }
  }

  Future<void> _rescheduleNotifications() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists || doc.data()?['notification_settings'] == null) {
        return;
      }

      final prefs = NotificationPreferences.fromJson(
        doc.data()!['notification_settings'],
      );

      // Reschedule enabled notifications with updated cycle data
      if (prefs.periodReminder && nextPeriod != null) {
        await _notificationService.schedulePeriodReminder(nextPeriod!);
      }

      if (prefs.fertileWindowAlerts &&
          fertileWindow != null &&
          fertileWindow!.isNotEmpty) {
        await _notificationService.scheduleFertileWindowAlert(
          fertileWindow![0],
        );
      }

      if (prefs.ovulationDay && ovulationDate != null) {
        await _notificationService.scheduleOvulationDayAlert(ovulationDate!);
      }

      print('[FertilityVM] Notifications rescheduled successfully');
    } catch (e) {
      print('[FertilityVM] Error rescheduling notifications: $e');
    }
  }

  // Mood Log Operations
  Future<void> addMoodLog() async {
    if (selectedMoods.isEmpty) return;
    if (!startLoader()) return;
    try {
      final log = MoodLog(
        date: selectedMoodDate,
        moods: selectedMoods,
        createdAt: DateTime.now(),
      );
      await _repository.addMoodLog(log);
      selectedMoodDate = DateTime.now();
      selectedMoods = [];
      notifyListeners();
    } catch (e) {
      print("Error adding mood log: $e");
    } finally {
      stopLoader();
    }
  }

  void toggleMood(MoodType mood) {
    if (selectedMoods.contains(mood)) {
      selectedMoods.remove(mood);
    } else {
      selectedMoods.add(mood);
    }
    notifyListeners();
  }

  Future<void> deleteMoodLog(String id) async {
    await _repository.deleteMoodLog(id);
  }

  void resetMoodSelection(DateTime date) {
    selectedMoodDate = date;
    selectedMoods = [];
    notifyListeners();
  }

  void toggleIntensity(FlowIntensity intensity) {
    selectedIntensities = [intensity];
    notifyListeners();
  }

  // Symptom Log Operations
  Future<void> addSymptomLog() async {
    if (selectedSymptoms.isEmpty) return;
    if (!startLoader()) return;
    try {
      final log = SymptomLog(
        date: selectedSymptomDate,
        symptoms: selectedSymptoms,
        createdAt: DateTime.now(),
      );
      await _repository.addSymptomLog(log);
      selectedSymptomDate = DateTime.now();
      selectedSymptoms = [];
      notifyListeners();
    } catch (e) {
      print("Error adding symptom log: $e");
    } finally {
      stopLoader();
    }
  }

  void toggleSymptom(SymptomType symptom) {
    if (selectedSymptoms.contains(symptom)) {
      selectedSymptoms.remove(symptom);
    } else {
      selectedSymptoms.add(symptom);
    }
    notifyListeners();
  }

  Future<void> deleteSymptomLog(String id) async {
    await _repository.deleteSymptomLog(id);
  }

  void resetSymptomSelection(DateTime date) {
    selectedSymptomDate = date;
    selectedSymptoms = [];
    notifyListeners();
  }

  Future<void> saveCalendarLogs() async {
    if (!startLoader()) return;
    try {
      if (selectedMoods.isNotEmpty) {
        await addMoodLog();
      }
      if (selectedSymptoms.isNotEmpty) {
        await addSymptomLog();
      }
    } catch (e) {
      print("Error saving calendar logs: $e");
    } finally {
      stopLoader();
    }
  }

  // Voice Log Operations
  Future<void> addVoiceLog(VoiceLog log) async {
    if (!startLoader()) return;
    try {
      await _repository.addVoiceLog(log);
    } catch (e) {
      print("Error adding voice log: $e");
    } finally {
      stopLoader();
    }
  }

  Future<void> deleteVoiceLog(String id) async {
    if (!startLoader()) return;
    try {
      await _repository.deleteVoiceLog(id);
    } catch (e) {
      print("Error deleting voice log: $e");
    } finally {
      stopLoader();
    }
  }

  int get currentDay => cycleDetails != null
      ? _service.calculateCurrentCycleDay(cycleDetails!, logs: periodLogs)
      : 1;
  DateTime? get nextPeriod => cycleDetails != null
      ? _service.calculateNextPeriodDate(cycleDetails!, logs: periodLogs)
      : null;
  DateTime? get ovulationDate => cycleDetails != null
      ? _service.calculateOvulationDate(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get fertileWindow => cycleDetails != null
      ? _service.calculateFertileWindow(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get girlDays => cycleDetails != null
      ? _service.calculateGirlDays(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get boyDays => cycleDetails != null
      ? _service.calculateBoyDays(cycleDetails!, logs: periodLogs)
      : null;

  @override
  void dispose() {
    // Cancel all Firestore listeners
    cancelSubscriptions();

    // Dispose controllers
    lmpDateController.dispose();
    cycleLengthController.dispose();
    periodLengthController.dispose();
    periodNotes.dispose();

    super.dispose();
  }
}
