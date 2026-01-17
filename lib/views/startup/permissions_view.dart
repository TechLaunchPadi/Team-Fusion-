import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/screen/home_screen.dart';
import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PermissionsView extends StatefulWidget {
  const PermissionsView({super.key});

  @override
  State<PermissionsView> createState() => _PermissionsViewState();
}

class _PermissionsViewState extends State<PermissionsView> {
  bool _isNotificationSelected = false;
  bool _isMicrophoneSelected = false;

  @override
  Widget build(BuildContext context) {
    return BaseView<AuthViewModel>(
      autoDispose: false,
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Permissions',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              children: [
                Text(
                  'For personalized insights and a richer \nexperience enable these features.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.ontextcolor,
                    fontSize: 14.sp,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 32.h),
                _buildPermissionCard(
                  imagePath: 'assets/images/bell.png',
                  title: 'Enable Notifications',
                  description:
                      'Stay informed with important cycle updates, fertile window alerts, and daily reminders.',
                  isSelected: _isNotificationSelected,
                  onTap: () {
                    setState(() {
                      _isNotificationSelected = !_isNotificationSelected;
                    });
                  },
                ),
                SizedBox(height: 16.h),
                _buildPermissionCard(
                  imagePath: 'assets/images/record.png',
                  title: 'Allow Microphone Access',
                  description:
                      'Enable voice logging to record symptoms and moods for a more comprehensive health journal.',
                  isSelected: _isMicrophoneSelected,
                  onTap: () {
                    setState(() {
                      _isMicrophoneSelected = !_isMicrophoneSelected;
                    });
                  },
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: (_isNotificationSelected || _isMicrophoneSelected)
                      ? () => _completeOnboarding(context)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (_isNotificationSelected || _isMicrophoneSelected)
                        ? AppColors.primaryTeal
                        : AppColors.primaryTeal.withOpacity(0.5),
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                ElevatedButton(
                  onPressed: () => _completeOnboarding(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Skip for Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }

  void _completeOnboarding(BuildContext context) async {
    // Ideally we would actually request permissions here based on selection
    // if (_isNotificationSelected) { ... }
    // if (_isMicrophoneSelected) { ... }

    await getIt<AppData>().setBoolPreference('cycle_setup_completed', true);
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              HomeScreen(localizations: getIt<AppLocalizations>()),
        ),
        (route) => false,
      );
    }
  }

  Widget _buildPermissionCard({
    required String imagePath,
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.logoOrange : AppColors.inputSideColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              imagePath,
              width: 24.sp,
              height: 24.sp,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
