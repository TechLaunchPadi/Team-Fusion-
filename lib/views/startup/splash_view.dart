import 'package:fertility_tracker/screen/dashboard_view.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/user_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fertility_tracker/resources/colors.dart';

import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';

import 'splash.dart';

import 'package:fertility_tracker/views/startup/onboarding.dart';

import 'package:fertility_tracker/screen/home_screen.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/views/startup/cycle_details_view.dart';
import 'package:firebase_auth/firebase_auth.dart';

Map<int, Widget> op = {
  1: const WelcomeScreen(),
  2: const FirebaseLoginScreen(),
  3: HomeScreen(localizations: getIt<AppLocalizations>()),
  4: const CycleDetailsView(),
};

Function duringSplash = () async {
  try {
    var userService = getIt<UserServices>();
    await userService.initializer();

    final bool onboardingCompleted =
        getIt<AppData>().getBoolPreference('onboarding_completed') ?? false;

    if (!onboardingCompleted) {
      return 1;
    }

    // Check if user is logged in
    if (FirebaseAuth.instance.currentUser != null) {
      final bool cycleSetupCompleted =
          getIt<AppData>().getBoolPreference('cycle_setup_completed') ?? false;

      return cycleSetupCompleted ? 3 : 4;
    }

    return 2;
  } catch (e) {
    debugPrint("Error during splash initialization: $e");
    // Default to login screen on error
    return 2;
  }
};

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Splash(
      imagePath: "assets/images/tfusionlogo.png",
      backGroundColor: AppColors.backgroundColor,
      animationEffect: 'slide-up',
      logoSize: 380,
      home: const FirebaseLoginScreen(),
      customFunction: duringSplash,
      duration: 4000,
      type: SplashType.BackgroundProcess,
      outputAndHome: op,
      tagline: "FERTILE-U",
      taglineStyle: TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.darkText,
        letterSpacing: 1.5,
      ),
    );
  }
}
