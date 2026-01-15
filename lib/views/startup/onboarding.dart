// Onboarding Flow
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';
import 'package:fertility_tracker/views/startup/firebase_signup_screen.dart';

import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  final AppData _cache = getIt<AppData>();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      imagePath: 'assets/images/fertility.png',
      title: 'Support for Your\nFertility Goals',
      description:
          'Get medical, emotional, and culturally \naware fertility support without judgment.',
    ),
    OnboardingPage(
      imagePath: 'assets/images/cycle.png',
      title: 'Understand Your\nFertility Cycle',
      description:
          'Track fertile days, ovulation patterns, and conception windows using simple tools.',
    ),
    OnboardingPage(
      imagePath: 'assets/images/language.png',
      title: 'Fertility Guidance in\nYour Language',
      description:
          'Access fertility tips and cycle guidance in English, Pidgin, Yoruba, Hausa, Igbo, with audio support.',
    ),
    OnboardingPage(
      imagePath: 'assets/images/setup.png',
      title: "Let's Set Up Your Cycle",
      description:
          'We use your cycle info to improve predictions \nand reminders.',
      isSetupPage: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _pageController.jumpToPage(_pages.length - 1);
                  },
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) => _buildPage(_pages[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: index == _currentPage ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: index == _currentPage
                              ? AppColors.fertilebutton
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _cache.setBoolPreference('onboarding_completed', true);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FirebaseSignupScreen(),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.fertilebutton,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(
                      _currentPage < _pages.length - 1 ? 'Next' : 'Get Started',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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

  Widget _buildPage(OnboardingPage page) {
    if (page.isSetupPage) {
      return _buildSetupPage(page);
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 250,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.illustrationBackground,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 130,
                height: 130,
                decoration: const BoxDecoration(
                  color: AppColors.logoOrange,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(
                height: 180,
                child: Image.asset(
                  page.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image,
                      size: 80,
                      color: AppColors.fertilebutton,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.headertext,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.ontextcolor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupPage(OnboardingPage page) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 250,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.illustrationBackground,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: AppColors.logoOrange,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(
                height: 180,
                child: Image.asset(
                  page.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.calendar_month,
                      size: 70,
                      color: AppColors.fertilebutton,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.headertext,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.ontextcolor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          _buildFeatureCard(
            'assets/images/prediction.png',
            'Smart Predictions',
            'Get accurate forecasts based on your unique cycle',
          ),
          const SizedBox(height: 12),
          _buildFeatureCard(
            'assets/images/reminder.png',
            'Timely Reminders',
            'Never miss important dates with personalized alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(String imagePath, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.onboardingCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.image, color: Colors.white, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String imagePath;
  final String title;
  final String description;
  final bool isSetupPage;

  OnboardingPage({
    required this.imagePath,
    required this.title,
    required this.description,
    this.isSetupPage = false,
  });
}

// Welcome Screen
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Spacer(
                flex: 3,
              ), // Pushes the image group down to start around the middle
              SizedBox(
                height: 200.h,
                width: double.infinity,
                child: Center(
                  child: Image.asset(
                    'assets/images/div.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Iconsax.user,
                        size: 100.sp,
                        color: AppColors.fertilebutton,
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              const Text(
                'Welcome to Fertile-U',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  color: AppColors.headertext,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              const Text(
                'Track your cycle, understand your body, \nand take control of your fertility journey',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.ontextcolor,
                  height: 1.5,
                ),
              ),
              const Spacer(
                flex: 3,
              ), // Maintains space before the button at the bottom
              ElevatedButton(
                onPressed: () async {
                  final bool onboardingCompleted =
                      getIt<AppData>().getBoolPreference(
                        'onboarding_completed',
                      ) ??
                      false;
                  if (onboardingCompleted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FirebaseLoginScreen(),
                      ),
                    );
                  } else {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingFlow(),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.fertilebutton,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  minimumSize: const Size(double.infinity, 54),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
