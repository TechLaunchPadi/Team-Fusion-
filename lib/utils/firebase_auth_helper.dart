// ignore_for_file: use_build_context_synchronously

import 'package:fertility_tracker/data/repository/firebase_auth_repository.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/utils/snack_message.dart';
import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';
import 'package:flutter/material.dart';

/// Helper class for Firebase authentication actions
class FirebaseAuthHelper {
  static final FirebaseAuthRepository _authRepo =
      getIt<FirebaseAuthRepository>();

  /// Sign out the current user
  static Future<void> signOut(BuildContext context) async {
    // Show confirmation dialog
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      final result = await _authRepo.signOut();

      if (result['success']) {
        showCustomToast(
          result['message'],
          toastType: ToastType.success,
        );

        // Navigate to login screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const FirebaseLoginScreen()),
          (route) => false,
        );
      } else {
        showCustomToast(
          result['message'],
          toastType: ToastType.error,
        );
      }
    }
  }

  /// Get current user email
  static String? getCurrentUserEmail() {
    return _authRepo.getCurrentUser()?.email;
  }

  /// Get current user display name
  static String? getCurrentUserDisplayName() {
    return _authRepo.getCurrentUser()?.displayName;
  }

  /// Check if user is signed in
  static bool isUserSignedIn() {
    return _authRepo.isUserSignedIn();
  }

  /// Resend email verification
  static Future<void> resendEmailVerification(BuildContext context) async {
    final result = await _authRepo.sendEmailVerification();

    showCustomToast(
      result['message'],
      toastType: result['success'] ? ToastType.success : ToastType.error,
    );
  }

  /// Check email verification status
  static Future<bool> checkEmailVerification() async {
    final result = await _authRepo.checkEmailVerification();
    return result['emailVerified'] ?? false;
  }
}
