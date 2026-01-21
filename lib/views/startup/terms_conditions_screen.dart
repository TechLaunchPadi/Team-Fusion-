import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fertility_tracker/resources/colors.dart';

enum LegalContentType { terms, privacy, both }

class TermsConditionsScreen extends StatelessWidget {
  final LegalContentType type;

  const TermsConditionsScreen({super.key, this.type = LegalContentType.both});

  @override
  Widget build(BuildContext context) {
    String title = 'Terms & Conditions';
    if (type == LegalContentType.privacy) {
      title = 'Privacy Policy';
    } else if (type == LegalContentType.both) {
      title = 'Terms & Privacy Policy';
    }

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
          title,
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
            if (type == LegalContentType.terms || type == LegalContentType.both)
              _buildTermsContent(),
            if (type == LegalContentType.both) ...[
              SizedBox(height: 32.h),
              const Divider(color: AppColors.inputSideColor),
              SizedBox(height: 32.h),
            ],
            if (type == LegalContentType.privacy ||
                type == LegalContentType.both)
              _buildPrivacyContent(),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FERTILE-U TERMS & CONDITIONS',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.headertext,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Last Updated: January 2026',
          style: TextStyle(fontSize: 12.sp, color: AppColors.mutedText),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'INTRODUCTION',
          'Welcome to Fertile-U (“the Product”, “we”, “our”, or “us”). By accessing or using Fertile-U’s mobile application, website, or related services (collectively, the “Service”), you agree to the terms outlined in this document. Fertile-U is a project-based digital product developed by interns under the TechLaunchPadi training and internship program. If you do not agree to these terms, please discontinue use of the Service.',
        ),
        _buildSection(
          'PART A: TERMS AND CONDITIONS',
          'Nature of the Product\nFertile-U is a training, learning, and demonstration project developed by interns as part of TechLaunchPadi’s internship framework. The Service is provided on an “as-is” and “as-available” basis and may be incomplete, experimental, or subject to change.',
        ),
        _buildSection(
          'Medical Services – Present & Future Scope',
          'At this stage of development, Fertile-U does not provide medical advice, diagnosis, or treatment. All fertility insights, predictions, and educational content are informational only.\n\nIn the future, Fertile-U may introduce features such as:',
          bullets: [
            'Booking medical consultations',
            'Connecting users with licensed healthcare professionals',
            'Providing clinician-reviewed content or services',
          ],
        ),
        _buildSection(
          '',
          'Where such services are offered:',
          bullets: [
            'Medical advice will be provided only by licensed professionals',
            'Fertile-U will act as a technology and facilitation platform, not the medical provider',
            'Additional terms, consent forms, and policies may apply',
          ],
        ),
        Text(
          'Users will always be clearly informed when a feature involves a medical professional. Fertile U does not provide medical advice, diagnosis, or treatment.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 12.h),
        _buildSection(
          '',
          '',
          bullets: [
            'All insights, predictions, and information provided through the App are for informational and educational purposes only',
            'The App does not replace professional medical advice, diagnosis, or treatment',
            'Users should always consult a qualified healthcare professional regarding fertility, reproductive health, or any medical concerns',
          ],
        ),
        _buildSection(
          'Eligibility',
          'You must be at least 18 years old to use the Service. By using Fertile-U, you confirm that:',
          bullets: [
            'You meet the age requirement',
            'Information you provide is accurate to the best of your knowledge',
          ],
        ),
        Text(
          'The App is not intended for use by pregnant users or individuals with medical conditions that require professional medical supervision unless advised by a qualified healthcare professional.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Telehealth & Consultation Disclaimer (Future Use)',
          'If and when Fertile-U enables medical consultations:',
          bullets: [
            'Consultations will occur between the user and a licensed healthcare provider',
            'Fertile-U does not practice medicine or replace in-person medical care',
            'Emergency or urgent medical conditions should be directed to local emergency services',
          ],
        ),
        _buildSection(
          'User Responsibilities',
          'You agree to:',
          bullets: [
            'Use the Service lawfully and responsibly',
            'Understand the experimental nature of the Product',
            'Avoid misuse, disruption, or unauthorized access',
            'Accept that predictions and insights may be inaccurate',
          ],
        ),
        _buildSection(
          'Intellectual Property',
          'All content, features, workflows, designs, branding, and code associated with Fertile-U are the intellectual property of Fertile-U and its development team, created under TechLaunchPadi’s internship and training framework, unless otherwise stated. You may not copy, distribute, or reproduce any part of the Service without permission.',
        ),
        _buildSection(
          'TechLaunchPadi’s Role',
          'TechLaunchPadi:',
          bullets: [
            'Provides training, mentorship, and project structure',
            'Does not guarantee accuracy, performance, or outcomes',
            'Is not liable for user decisions, health outcomes, or data interpretation',
          ],
        ),
        Text(
          'Use of Fertile-U does not establish a direct legal relationship between users and TechLaunchPadi.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 12.h),
        _buildSection(
          'TechLaunchPadi’s Role (Clarified for Future Services)',
          'TechLaunchPadi’s involvement is limited to:',
          bullets: ['Training, mentorship, and project development'],
        ),
        Text(
          'TechLaunchPadi will not provide medical services, employ healthcare professionals for users, or assume medical liability.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Limitation of Liability',
          'To the fullest extent permitted by law:',
          bullets: [
            'Fertile-U, its intern developers, and TechLaunchPadi shall not be liable for any direct or indirect damages',
            'Including health decisions, missed predictions, data loss, or personal outcomes',
          ],
        ),
        _buildSection(
          'Modifications & Termination',
          'We may:',
          bullets: [
            'Modify or discontinue features at any time',
            'Update these Terms as the Product evolves',
            'Suspend or terminate access during development or testing phases',
          ],
        ),
        Text(
          'Continued use indicates acceptance of updated terms. These Terms shall be governed by the laws of The Federal Republic of Nigeria.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PRIVACY POLICY',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.headertext,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Overview',
          'This Privacy Policy explains how Fertile-U collects, uses, and protects information. Fertile-U is a training-based project, and data collection supports learning, evaluation, and product development purposes.',
        ),
        _buildSection(
          'Information We May Collect (Present & Future)',
          'Depending on features enabled, Fertile-U may collect:\na. Personal Information',
          bullets: ['Name, email address, contact details'],
        ),
        _buildSection(
          '',
          'b. Health & Medical Information',
          bullets: [
            'Cycle data and fertility-related inputs',
            'Consultation notes (where applicable)',
            'Health information shared with licensed professionals',
          ],
        ),
        Text(
          'Medical data will only be collected with user consent and for explicit service purposes.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'How Information Is Used',
          'Information may be used to:',
          bullets: [
            'Improve features and usability',
            'Test functionality',
            'Evaluate intern learning outcomes',
            'Identify bugs and system issues',
          ],
        ),
        Text(
          'We do not sell user data.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Medical Data & Professional Access (Future Features)',
          'When medical or consultation features are enabled:',
          bullets: [
            'Health data may be securely shared with licensed healthcare providers only for care delivery',
            'Access will be limited to authorized professionals',
            'Fertile-U will not use medical data for training or commercial resale',
          ],
        ),
        Text(
          'Additional privacy notices may be issued to comply with applicable health data laws.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Data Storage & Security',
          'Reasonable security measures are applied; however:',
          bullets: [
            'This is a development-stage project',
            'Absolute security cannot be guaranteed',
          ],
        ),
        Text(
          'Users accept this risk by using the Service. Users are responsible for:',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 12.h),
        _buildSection(
          '',
          '',
          bullets: [
            'Maintaining the confidentiality of their login credentials',
            'All activities conducted under their account',
          ],
        ),
        Text(
          'If you believe your account has been compromised, you must notify us immediately. TechLaunchPadi is not liable for losses arising from unauthorized account access due to user negligence.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.ontextcolor,
            height: 1.6,
          ),
        ),
        SizedBox(height: 24.h),
        _buildSection(
          'Children’s Privacy',
          'Fertile-U is not intended for users under 18 years old. We do not knowingly collect data from minors.',
        ),
        _buildSection(
          'Changes to This Policy',
          'This document may be updated as the Product evolves. Continued use indicates acceptance of changes.',
        ),
        _buildSection(
          'Contact Information',
          'For questions regarding these Terms or Privacy Policy:\nProduct: Fertile-U\nTechLaunchPadi\nSupport Channel: support@techlaunchpadi.com',
        ),
      ],
    );
  }

  Widget _buildSection(String title, String content, {List<String>? bullets}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.headertext,
              ),
            ),
          if (title.isNotEmpty && content.isNotEmpty) SizedBox(height: 8.h),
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
