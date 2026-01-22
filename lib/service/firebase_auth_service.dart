// ignore_for_file: avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

/// Firebase Authentication Service
/// Handles all Firebase authentication operations including:
/// - Email/Password authentication
/// - Google Sign-In
/// - Password reset
/// - Email verification
/// - Sign out
class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  // Use the singleton instance and ensure the plugin is initialized before use
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  /// Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Register with email and password
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      // Create user account
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Update display name
      await userCredential.user?.updateDisplayName('$firstName $lastName');

      // Send email verification
      await userCredential.user?.sendEmailVerification();

      print('User registered successfully: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Registration error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected registration error: $e');
      rethrow;
    }
  }

  /// Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      print('User signed in successfully: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Sign in error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected sign in error: $e');
      rethrow;
    }
  }

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Ensure the plugin is initialized correctly for the platform
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _googleSignIn.initialize(
          serverClientId:
              '341319749744-bk1a80gan5cebprvc3sjkpm8r4pco7u7.apps.googleusercontent.com',
        );
      }

      // Trigger the Google Sign-In flow (authentication)
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Obtain the auth details from the result
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Create a new credential using the idToken
      // In v7.x, accessToken retrieval is handled separately if needed for other APIs,
      // but idToken is sufficient for Firebase Authentication.
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      UserCredential userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      print('Google Sign-In successful: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Google Sign-In error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected Google Sign-In error: $e');
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      print('Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      print('Password reset error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected password reset error: $e');
      rethrow;
    }
  }

  /// Send email verification to current user
  Future<void> sendEmailVerification() async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        print('Email verification sent to: ${user.email}');
      }
    } on FirebaseAuthException catch (e) {
      print('Email verification error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected email verification error: $e');
      rethrow;
    }
  }

  /// Reload current user to get updated email verification status
  Future<void> reloadUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
      print('User reloaded successfully');
    } catch (e) {
      print('Error reloading user: $e');
      rethrow;
    }
  }

  /// Check if email is verified
  bool get isEmailVerified => _firebaseAuth.currentUser?.emailVerified ?? false;

  /// Sign out
  Future<void> signOut() async {
    try {
      // Sign out from Google if signed in
      // Sign out from Google to clear any cached tokens
      await _googleSignIn.signOut();

      // Sign out from Firebase
      await _firebaseAuth.signOut();
      print('User signed out successfully');
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  /// Delete current user account
  Future<void> deleteAccount() async {
    try {
      await _firebaseAuth.currentUser?.delete();
      print('User account deleted successfully');
    } on FirebaseAuthException catch (e) {
      print('Delete account error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected delete account error: $e');
      rethrow;
    }
  }

  /// Update user display name
  Future<void> updateDisplayName(String displayName) async {
    try {
      await _firebaseAuth.currentUser?.updateDisplayName(displayName);
      await reloadUser();
      print('Display name updated to: $displayName');
    } catch (e) {
      print('Error updating display name: $e');
      rethrow;
    }
  }

  /// Update user profile photo
  Future<void> updateProfilePhoto(String photoUrl) async {
    try {
      await _firebaseAuth.currentUser?.updatePhotoURL(photoUrl);
      await reloadUser();
      print('Profile photo updated to: $photoUrl');
    } catch (e) {
      print('Error updating profile photo: $e');
      rethrow;
    }
  }

  /// Update user email
  Future<void> updateEmail(String newEmail) async {
    try {
      await _firebaseAuth.currentUser?.verifyBeforeUpdateEmail(newEmail);
      print('Verification email sent to: $newEmail');
    } on FirebaseAuthException catch (e) {
      print('Update email error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected update email error: $e');
      rethrow;
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    try {
      await _firebaseAuth.currentUser?.updatePassword(newPassword);
      print('Password updated successfully');
    } on FirebaseAuthException catch (e) {
      print('Update password error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected update password error: $e');
      rethrow;
    }
  }

  /// Re-authenticate user (required for sensitive operations)
  Future<void> reauthenticateWithPassword(String password) async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null && user.email != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
        print('User re-authenticated successfully');
      }
    } on FirebaseAuthException catch (e) {
      print('Re-authentication error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected re-authentication error: $e');
      rethrow;
    }
  }
}
