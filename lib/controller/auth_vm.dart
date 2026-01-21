// ignore_for_file: avoid_print, prefer_const_constructors

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:fertility_tracker/controller/base.vm.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:intl/intl.dart';
import 'package:fertility_tracker/resources/events.dart';
import 'package:fertility_tracker/screen/home_screen.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/utils/snack_message.dart';
import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';
import 'package:fertility_tracker/views/startup/verification.dart';
import 'package:fertility_tracker/views/startup/firebase_otp_verification_screen.dart';
import 'package:fertility_tracker/views/startup/firebase_new_password_screen.dart';
import 'package:fertility_tracker/views/startup/splash_view.dart';
import 'package:fertility_tracker/views/startup/cycle_details_view.dart';

class AuthViewModel extends BaseViewModel {
  // Production backend URL (deployed on Render.com)
  final String otpBackendUrl = "https://fertility-backend-1.onrender.com";

  String? mfaVerificationId;
  final TextEditingController phonenumber = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController fname = TextEditingController();
  final TextEditingController lname = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  final TextEditingController otp = TextEditingController();
  final TextEditingController emailLogin = TextEditingController();
  final TextEditingController passwordLogin = TextEditingController();

  final TextEditingController vendorName = TextEditingController();
  final TextEditingController vendorAddress = TextEditingController();
  final TextEditingController vendorRegNo = TextEditingController();
  final TextEditingController vendorPhone = TextEditingController();
  final TextEditingController vendorCity = TextEditingController();
  final TextEditingController vendorState = TextEditingController();
  final TextEditingController vendorCountry = TextEditingController();
  final TextEditingController vendorEmail = TextEditingController();
  String selectedCategoryId = "";

  List<Map<String, dynamic>> businessCategories = [
    {
      "id": "9c99dffc-27f5-4ce3-a565-689fc7e161ad",
      "name": "Electrical Appliances",
    },
    {"id": "9c99dffc-2cd0-4c33-8dbc-9df4a2a0f69b", "name": "Food"},
    {"id": "9c99dffc-2fc2-4b60-bade-3e8c83c707b0", "name": "Confectioneries"},
    {"id": "9c99dffc-325b-4b8c-8df9-c581e213fee0", "name": "Building Material"},
    {"id": "9c99dffc-3516-4b40-b14e-48fe6781e91b", "name": "Household Items"},
  ];

  final emailReg =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
  bool isHidden = false;
  bool isChecked = true;
  bool rememberMe = false;
  final TextEditingController lmpDate = TextEditingController();
  final TextEditingController cycleLength = TextEditingController();
  final TextEditingController periodLength = TextEditingController();
  bool irregularCycle = false;
  final formKey = GlobalKey<FormState>();
  bool termsAccepted = false;
  bool isVendor = false;

  bool isHidden2 = false;
  bool isChecked2 = true;

  final TextEditingController emailReset = TextEditingController();
  final TextEditingController resetPhonenumber = TextEditingController();
  final TextEditingController otpReset = TextEditingController();
  final TextEditingController pwdReset = TextEditingController();
  final TextEditingController conFirmpwdReset = TextEditingController();

  Future processSignUp() async {
    try {
      startLoader();
      var data = {
        "email": email.text.trim(),
        "first_name": fname.text.trim(),
        "last_name": lname.text.trim(),
        "phone_number": phonenumber.text.trim(),
        "password": password.text.trim(),
        "is_retailer": isVendor,
        "vendor_name": vendorName.text.trim(),
        "vendor_address": vendorAddress.text.trim(),
        "vendor_reg_no": vendorRegNo.text.trim(),
        "vendor_phone": vendorPhone.text.trim(),
        "vendor_certificate_url": "",
      };
      print('object::$data');
      var response = await authRepo.register(data);
      if (response != null) {
        showCustomToast(
          "Registration Successful",
          toastType: ToastType.success,
        );
        stopLoader();
        String emailValue = email.text;
        navigationService.pushToAndRemoveUntil(
          VerificationView(email: emailValue),
        );
      } else {
        stopLoader();
      }
    } catch (e, l) {
      stopLoader();
      print(e);
      print(l);
    }
  }

  Future processResendVerifyEmail({required String emailVal}) async {
    try {
      startLoader();
      var data = {"email": emailVal};
      var response = await authRepo.resendVerifyEmail(data);

      if (response != null) {
        userService.cache.eventBus!.fire(
          ApplicationEvent("", "start_otp_timer", data: const {}),
        );
        showCustomToast(
          "Verification Email Sent Successfully",
          toastType: ToastType.success,
        );
        stopLoader();
      } else {
        stopLoader();
      }
    } catch (e, l) {
      stopLoader();
      print(e);
      print(l);
    }
  }

  Future signInWithGoogle(BuildContext context) async {
    try {
      startLoader();
      final result = await firebaseAuthRepo.signInWithGoogle();
      stopLoader();
      if (result['success']) {
        showCustomToast(result['message'], toastType: ToastType.success);
        final bool cycleSetupCompleted =
            cache.getBoolPreference('cycle_setup_completed') ?? false;

        if (cycleSetupCompleted) {
          navigationService.pushToAndRemoveUntil(
            HomeScreen(localizations: getIt<AppLocalizations>()),
          );
        } else {
          navigationService.pushToAndRemoveUntil(const CycleDetailsView());
        }
      } else {
        if (result['message'] != 'Google Sign-In was canceled') {
          showCustomToast(result['message'], toastType: ToastType.error);
        }
      }
    } catch (e) {
      stopLoader();
      showCustomToast(
        "Google Sign-In Error: ${e.toString()}",
        toastType: ToastType.error,
      );
    }
  }

  String _formatPhoneNumber(String phone) {
    String formatted = phone.trim().replaceAll(' ', '').replaceAll('-', '');
    if (formatted.isEmpty) return phone;
    if (formatted.startsWith('0')) {
      formatted = '+234${formatted.substring(1)}';
    } else if (!formatted.startsWith('+')) {
      formatted = '+$formatted';
    }
    return formatted;
  }

  Future processSignup() async {
    try {
      startLoader();

      final result = await firebaseAuthRepo.register(
        email: email.text.trim(),
        password: password.text.trim(),
        firstName: fname.text.trim(),
        lastName: lname.text.trim(),
      );

      if (result['success']) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final formattedPhone = _formatPhoneNumber(phonenumber.text);
          await userService.cache.setStringPreference(
            'phone_number',
            formattedPhone,
          );

          // Clear cycle setup flag for new user - they must complete cycle details
          await userService.cache.setBoolPreference(
            'cycle_setup_completed',
            false,
          );

          // Sign out the user immediately - they must verify OTP first
          await FirebaseAuth.instance.signOut();

          stopLoader();
          showCustomToast(
            "Registration Successful",
            toastType: ToastType.success,
          );

          // Send OTP for account verification
          await processSendSignupOtp(email: email.text.trim());
        }
      } else {
        stopLoader();
        showCustomToast(
          result['message'] ?? "Signup failed",
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      showCustomToast(
        "Registration Error: ${e.toString()}",
        toastType: ToastType.error,
      );
    }
  }

  Future processEmailVerify({required String emailVal}) async {
    try {
      startLoader();
      errorMessage = null;
      var data = {"email": emailVal, "otp_code": otp.text.trim()};
      print('object::$data');
      var response = await authRepo.emailVerify(data);
      userService.cache.eventBus!.fire(
        ApplicationEvent("", "stop_otp_timer", data: const {}),
      );
      if (response != null) {
        showCustomToast(
          "Email Verified Successfully",
          toastType: ToastType.success,
        );
        stopLoader();
        navigationService.pushAndReplace(const FirebaseLoginScreen());
      } else {
        stopLoader();
        errorMessage = "Incorrect OTP code. Please try again.";
        showCustomToast(errorMessage!, toastType: ToastType.error);
        notifyListeners();
      }
    } catch (e, l) {
      stopLoader();
      print(e);
      print(l);
      errorMessage = "Verification failed: ${e.toString()}";
      showCustomToast(errorMessage!, toastType: ToastType.error);
      notifyListeners();
    }
  }

  Future processSendResetSms({String? phone}) async {
    try {
      startLoader();
      final formattedPhone = _formatPhoneNumber(phone ?? resetPhonenumber.text);

      final response = await http.post(
        Uri.parse('$otpBackendUrl/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': formattedPhone, 'purpose': 'reset'}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        showCustomToast(
          "A verification code has been sent to your phone",
          toastType: ToastType.success,
        );

        print("DEBUG OTP: ${data['debug_code']}");

        navigationService.push(
          FirebaseOtpVerificationScreen(
            email: formattedPhone,
            isPasswordReset: true,
          ),
        );
      } else {
        showCustomToast(
          data['message'] ?? "Failed to send OTP",
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      showCustomToast("Error: ${e.toString()}", toastType: ToastType.error);
    }
  }

  Future processSendResetEmailOtp({String? email}) async {
    try {
      startLoader();
      final userEmail = (email ?? emailReset.text).trim();

      final response = await http.post(
        Uri.parse('$otpBackendUrl/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': userEmail}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        showCustomToast(
          "A verification code has been sent to your email",
          toastType: ToastType.success,
        );

        print("DEBUG OTP: ${data['debug_code']}");

        navigationService.push(
          FirebaseOtpVerificationScreen(
            email: userEmail,
            isPasswordReset: true,
          ),
        );
      } else {
        showCustomToast(
          data['message'] ?? "Failed to send OTP",
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      showCustomToast("Error: ${e.toString()}", toastType: ToastType.error);
    }
  }

  Future processSendSignupOtp({required String email}) async {
    try {
      startLoader();
      final userEmail = email.trim();

      final response = await http.post(
        Uri.parse('$otpBackendUrl/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': userEmail, 'purpose': 'signup'}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        showCustomToast(
          "A verification code has been sent to your email",
          toastType: ToastType.success,
        );

        print("DEBUG OTP: ${data['debug_code']}");

        navigationService.pushToAndRemoveUntil(
          FirebaseOtpVerificationScreen(
            email: userEmail,
            isAccountVerification: true,
          ),
        );
      } else {
        showCustomToast(
          data['message'] ?? "Failed to send OTP",
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      showCustomToast("Error: ${e.toString()}", toastType: ToastType.error);
    }
  }

  Future processVerifySignupOtp({
    required String email,
    required String smsCode,
  }) async {
    try {
      startLoader();
      final userEmail = email.trim();

      final response = await http.post(
        Uri.parse('$otpBackendUrl/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'identifier': userEmail, 'otp': smsCode}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        showCustomToast(
          "Account verified successfully!",
          toastType: ToastType.success,
        );
        navigationService.pushToAndRemoveUntil(const CycleDetailsView());
      } else {
        errorMessage =
            data['message'] ?? "Incorrect OTP code. Please try again.";
        showCustomToast(errorMessage!, toastType: ToastType.error);
        notifyListeners();
      }
    } catch (e) {
      stopLoader();
      errorMessage = "Verification failed: ${e.toString()}";
      showCustomToast(errorMessage!, toastType: ToastType.error);
      notifyListeners();
    }
  }

  Future processVerifyResetEmailOtp({
    required String email,
    required String smsCode,
  }) async {
    try {
      startLoader();
      final userEmail = email.trim();

      final response = await http.post(
        Uri.parse('$otpBackendUrl/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'identifier': userEmail, 'otp': smsCode}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        navigationService.pushAndReplace(
          FirebaseNewPasswordScreen(email: userEmail, otp: smsCode),
        );
      } else {
        errorMessage =
            data['message'] ?? "Incorrect OTP code. Please try again.";
        showCustomToast(errorMessage!, toastType: ToastType.error);
        notifyListeners();
      }
    } catch (e) {
      stopLoader();
      errorMessage = "Verification failed: ${e.toString()}";
      showCustomToast(errorMessage!, toastType: ToastType.error);
      notifyListeners();
    }
  }

  Future processVerifyResetSms({
    required String phone,
    required String smsCode,
  }) async {
    try {
      startLoader();
      final formattedPhone = _formatPhoneNumber(phone);

      final response = await http.post(
        Uri.parse('$otpBackendUrl/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'identifier': formattedPhone, 'otp': smsCode}),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        navigationService.pushAndReplace(
          FirebaseNewPasswordScreen(email: formattedPhone, otp: smsCode),
        );
      } else {
        errorMessage =
            data['message'] ?? "Incorrect OTP code. Please try again.";
        showCustomToast(errorMessage!, toastType: ToastType.error);
        notifyListeners();
      }
    } catch (e) {
      stopLoader();
      errorMessage = "Verification failed: ${e.toString()}";
      showCustomToast(errorMessage!, toastType: ToastType.error);
      notifyListeners();
    }
  }

  Future processNewPasswordUpdate({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      startLoader();
      final userEmail = email.trim();

      final response = await http.post(
        Uri.parse('$otpBackendUrl/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identifier': userEmail,
          'otp': otp,
          'newPassword': newPassword,
        }),
      );

      stopLoader();
      final data = jsonDecode(response.body);

      if (data['success']) {
        showCustomToast(
          "Password updated successfully. Please login.",
          toastType: ToastType.success,
        );
        navigationService.pushToAndRemoveUntil(const FirebaseLoginScreen());
      } else {
        showCustomToast(
          data['message'] ?? "Failed to update password",
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      showCustomToast(
        "Failed to update password: ${e.toString()}",
        toastType: ToastType.error,
      );
    }
  }

  Future processForgotPwd() async {
    try {
      startLoader();
      final result = await firebaseAuthRepo.sendPasswordResetEmail(
        email: emailReset.text.trim(),
      );
      stopLoader();
      if (result['success']) {
        showCustomToast(
          "A password reset link has been sent to your email",
          toastType: ToastType.success,
        );
        navigationService.pushAndReplace(const FirebaseLoginScreen());
      } else {
        showCustomToast(
          result['message'] ?? "An error occurred",
          toastType: ToastType.error,
        );
      }
    } catch (e, l) {
      stopLoader();
      print(e);
      print(l);
      showCustomToast("Reset failed: $e", toastType: ToastType.error);
    }
  }

  Future<void> processLogin() async {
    try {
      startLoader();

      final result = await firebaseAuthRepo.signIn(
        email: emailLogin.text.trim(),
        password: passwordLogin.text.trim(),
      );

      if (result['success']) {
        if (rememberMe) {
          await cache.setStringPreference(
            'remembered_email',
            emailLogin.text.trim(),
          );
        } else {
          await cache.removePreference('remembered_email');
        }
        showCustomToast(result['message'], toastType: ToastType.success);
        stopLoader();
        final bool cycleSetupCompleted =
            cache.getBoolPreference('cycle_setup_completed') ?? false;

        if (cycleSetupCompleted) {
          navigationService.pushToAndRemoveUntil(
            HomeScreen(localizations: getIt<AppLocalizations>()),
          );
        } else {
          navigationService.pushToAndRemoveUntil(const CycleDetailsView());
        }
      } else if (result['mfaRequired'] == true) {
        stopLoader();
        final resolver = result['resolver'] as MultiFactorResolver;
        final info = resolver.hints.first as PhoneMultiFactorInfo;

        navigationService.push(
          FirebaseOtpVerificationScreen(
            email: info.phoneNumber,
            isMfa: true,
            mfaResolver: resolver,
            mfaHint: info,
          ),
        );
      } else {
        stopLoader();
        showCustomToast(
          result['message'] ?? 'An unknown error occurred',
          toastType: ToastType.error,
        );
      }
    } catch (e) {
      stopLoader();
      print("Login Error: $e");
      showCustomToast(
        'Login failed: ${e.toString()}',
        toastType: ToastType.error,
      );
    }
  }

  Future processLogout() async {
    try {
      startLoader();

      // Clear cycle setup flag on logout
      await cache.setBoolPreference('cycle_setup_completed', false);

      await firebaseAuthRepo.signOut();
      if (!isDisposed) {
        stopLoader();
      }
      showCustomToast("Logout Successful", toastType: ToastType.success);
      navigationService.pushToAndRemoveUntil(const FirebaseLoginScreen());
    } catch (e) {
      if (!isDisposed) {
        stopLoader();
      }
      showCustomToast(
        "Logout failed: ${e.toString()}",
        toastType: ToastType.error,
      );
    }
  }

  Future processDeleteAccount() async {
    try {
      startLoader();
      final result = await firebaseAuthRepo.deleteAccount();
      if (!isDisposed) stopLoader();

      if (result['success']) {
        showCustomToast(result['message'], toastType: ToastType.success);
        navigationService.pushToAndRemoveUntil(const FirebaseLoginScreen());
      } else {
        if (result['errorCode'] == 'requires-recent-login') {
          showCustomToast(
            "Please log in again to delete your account.",
            toastType: ToastType.error,
          );
          // Optional: Force logout or navigate to login?
          // For now, simpler to just tell them.
        } else {
          showCustomToast(result['message'], toastType: ToastType.error);
        }
      }
    } catch (e) {
      if (!isDisposed) stopLoader();
      showCustomToast(
        "Delete failed: ${e.toString()}",
        toastType: ToastType.error,
      );
    }
  }

  Future sendMfaSms({
    required MultiFactorResolver resolver,
    required PhoneMultiFactorInfo hint,
  }) async {
    try {
      startLoader();
      final session = resolver.session;
      await FirebaseAuth.instance.verifyPhoneNumber(
        multiFactorSession: session,
        multiFactorInfo: hint,
        verificationCompleted: (_) {},
        verificationFailed: (e) {
          errorMessage = e.message;
          stopLoader();
          notifyListeners();
        },
        codeSent: (String verificationId, int? resendToken) {
          mfaVerificationId = verificationId;
          stopLoader();
          notifyListeners();
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (e) {
      stopLoader();
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future resolveMfa({
    required MultiFactorResolver resolver,
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      startLoader();
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final mfaAssertion = PhoneMultiFactorGenerator.getAssertion(credential);
      await resolver.resolveSignIn(mfaAssertion);
      stopLoader();
    } catch (e) {
      stopLoader();
      errorMessage = "Incorrect OTP code. Please try again.";
      showCustomToast(errorMessage!, toastType: ToastType.error);
      notifyListeners();
    }
  }

  Future<void> saveCycleDetails() async {
    try {
      await cache.setStringPreference('lmp_date', lmpDate.text);
      await cache.setStringPreference('cycle_length', cycleLength.text);
      await cache.setStringPreference('period_length', periodLength.text);
      await cache.setBoolPreference('irregular_cycle', irregularCycle);
    } catch (e) {
      print("Error saving cycle details: $e");
    }
  }

  // Calculation Getters
  DateTime? get _parsedLMP {
    if (lmpDate.text.isEmpty) {
      final savedLmp = cache.getStringPreference('lmp_date');
      if (savedLmp != null) {
        lmpDate.text = savedLmp;
      } else {
        return null;
      }
    }
    try {
      return DateFormat('MM/dd/yyyy').parse(lmpDate.text);
    } catch (e) {
      return null;
    }
  }

  int get cycleLengthInt {
    if (cycleLength.text.isEmpty) {
      final savedLen = cache.getStringPreference('cycle_length');
      if (savedLen != null) cycleLength.text = savedLen;
    }
    return int.tryParse(cycleLength.text) ?? 28;
  }

  int get currentCycleDay {
    final lmp = _parsedLMP;
    if (lmp == null) return 1;
    final diff = DateTime.now().difference(lmp).inDays;
    return diff + 1;
  }

  DateTime get nextPeriodDate {
    final lmp = _parsedLMP;
    if (lmp == null) return DateTime.now().add(const Duration(days: 28));
    return lmp.add(Duration(days: cycleLengthInt));
  }

  DateTime get ovulationDate {
    // Ovulation typically occurs 14 days before the NEXT period
    return nextPeriodDate.subtract(const Duration(days: 14));
  }

  DateTime get fertileWindowStart {
    return ovulationDate.subtract(const Duration(days: 4)); // 4 days before
  }

  DateTime get fertileWindowEnd {
    return ovulationDate.add(const Duration(days: 1)); // 1 day after
  }

  // Shettles Method (Approximation)
  DateTime get girlDaysStart => ovulationDate.subtract(const Duration(days: 4));
  DateTime get girlDaysEnd => ovulationDate.subtract(const Duration(days: 2));

  DateTime get boyDaysStart => ovulationDate.subtract(const Duration(days: 1));
  DateTime get boyDaysEnd => ovulationDate;

  Future<void> updateProfileImage() async {
    startLoader();
    final result = await firebaseAuthRepo.pickAndUploadProfileImage();
    stopLoader();

    if (result['success']) {
      showCustomToast(result['message'], toastType: ToastType.success);
      notifyListeners();
    } else {
      if (result['message'] != 'No image selected') {
        showCustomToast(result['message'], toastType: ToastType.error);
      }
    }
  }

  Future<void> updateName(String fullName) async {
    startLoader();
    final result = await firebaseAuthRepo.updateDisplayName(fullName);
    stopLoader();
    if (result['success']) {
      // Update local cache
      final names = fullName.trim().split(' ');
      if (names.isNotEmpty) {
        await cache.setStringPreference('first_name', names[0]);
        if (names.length > 1) {
          await cache.setStringPreference(
            'last_name',
            names.sublist(1).join(' '),
          );
        } else {
          await cache.setStringPreference('last_name', '');
        }
      }
      showCustomToast(result['message'], toastType: ToastType.success);
      notifyListeners();
    } else {
      showCustomToast(result['message'], toastType: ToastType.error);
    }
  }

  Future<void> updateEmailInfo(String newEmail) async {
    startLoader();
    final result = await firebaseAuthRepo.updateEmail(newEmail);
    stopLoader();
    if (result['success']) {
      await cache.setStringPreference('email', newEmail);
      showCustomToast(result['message'], toastType: ToastType.success);
      notifyListeners();
    } else {
      showCustomToast(result['message'], toastType: ToastType.error);
    }
  }

  Future<void> updateDOB(String dob) async {
    await cache.setStringPreference('dob', dob);
    showCustomToast(
      "Date of Birth updated successfully",
      toastType: ToastType.success,
    );
    notifyListeners();
  }

  Future<void> updatePhoneInfo(String phone) async {
    await cache.setStringPreference('phone_number', phone);
    showCustomToast(
      "Phone number updated successfully",
      toastType: ToastType.success,
    );
    notifyListeners();
  }
}
