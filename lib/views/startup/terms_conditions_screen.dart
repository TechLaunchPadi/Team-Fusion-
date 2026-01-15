import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fertility_tracker/resources/colors.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.headertext),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Terms & Conditions',
          style: TextStyle(
            color: AppColors.headertext,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please read these Terms & Conditions carefully before using our app. By continuing, you agree to all rules and responsibilities outlined below.',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.ontextcolor,
                height: 1.6,
              ),
            ),
            SizedBox(height: 32.h),
            _buildSection(
              'Use of the App',
              'This app provides fertility tracking, reminders, and wellness insights. It is not a substitute for medical advice or professional diagnosis.',
            ),
            _buildSection(
              'User Responsibilities',
              'You agree to provide accurate information during setup. You are responsible for maintaining the confidentiality of your account.',
            ),
            _buildSection(
              'Limitations',
              'Cycle predictions are estimates and may not always be accurate. The app shall not be held liable for medical decisions made using its data.',
            ),
            _buildSection(
              'Prohibited Activities',
              '',
              bullets: [
                'Sharing false or harmful information',
                'Attempting to misuse or reverse-engineer the app',
                'Using the app for commercial or illegal purposes',
              ],
            ),
            _buildSection(
              'Modifications to Service',
              'We may update features, improve functionality, or revise terms to enhance user experience. Significant changes will be communicated.',
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, {List<String>? bullets}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.headertext,
            ),
          ),
          SizedBox(height: 12.h),
          if (content.isNotEmpty)
            Text(
              content,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.ontextcolor,
                height: 1.6,
              ),
            ),
          if (bullets != null) ...[
            SizedBox(height: 8.h),
            ...bullets.map(
              (bullet) => Padding(
                padding: EdgeInsets.only(bottom: 8.h, left: 8.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: AppColors.ontextcolor,
                        fontSize: 14.sp,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        bullet,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.ontextcolor,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
