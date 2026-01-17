// ignore_for_file: avoid_print

import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fertility_tracker/service/firebase_auth_service.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/user_services.dart';

/// Repository for Firebase Authentication
/// Provides a clean interface for authentication operations
/// and handles error mapping to user-friendly messages
class FirebaseAuthRepository {
  final FirebaseAuthService _authService = getIt<FirebaseAuthService>();
  final UserServices userServices = getIt<UserServices>();

  /// Register new user with email and password
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      UserCredential? userCredential = await _authService
          .registerWithEmailAndPassword(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
          );

      if (userCredential != null && userCredential.user != null) {
        // Save user data to shared preferences
        await _saveUserDataToCache(userCredential.user!);

        return {
          'success': true,
          'message': 'Registration successful. Please verify your email.',
          'user': userCredential.user,
          'emailVerified': userCredential.user!.emailVerified,
        };
      } else {
        return {
          'success': false,
          'message': 'Registration failed. Please try again.',
        };
      }
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Sign in with email and password
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential? userCredential = await _authService
          .signInWithEmailAndPassword(email: email, password: password);

      if (userCredential != null && userCredential.user != null) {
        // Save user data to shared preferences
        await _saveUserDataToCache(userCredential.user!);

        // Initialize user services
        await userServices.initializer();

        return {
          'success': true,
          'message': 'Sign in successful',
          'user': userCredential.user,
          'emailVerified': userCredential.user!.emailVerified,
        };
      } else {
        return {
          'success': false,
          'message': 'Sign in failed. Please try again.',
        };
      }
    } on FirebaseAuthMultiFactorException catch (e) {
      return {
        'success': false,
        'mfaRequired': true,
        'resolver': e.resolver,
        'message': 'Verification code required',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Sign in with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      UserCredential? userCredential = await _authService.signInWithGoogle();

      if (userCredential == null) {
        return {'success': false, 'message': 'Google Sign-In was canceled'};
      }

      if (userCredential.user != null) {
        // Save user data to shared preferences
        await _saveUserDataToCache(userCredential.user!);

        // Initialize user services
        await userServices.initializer();

        return {
          'success': true,
          'message': 'Google Sign-In successful',
          'user': userCredential.user,
          'emailVerified': userCredential.user!.emailVerified,
        };
      } else {
        return {
          'success': false,
          'message': 'Google Sign-In failed. Please try again.',
        };
      }
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Send password reset email
  Future<Map<String, dynamic>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _authService.sendPasswordResetEmail(email: email);

      return {
        'success': true,
        'message': 'Password reset email sent. Please check your inbox.',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Send email verification
  Future<Map<String, dynamic>> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();

      return {
        'success': true,
        'message': 'Verification email sent. Please check your inbox.',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Reload user and check email verification status
  Future<Map<String, dynamic>> checkEmailVerification() async {
    try {
      await _authService.reloadUser();
      bool isVerified = _authService.isEmailVerified;

      return {
        'success': true,
        'emailVerified': isVerified,
        'message': isVerified
            ? 'Email verified successfully'
            : 'Email not yet verified',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check verification status',
        'error': e.toString(),
      };
    }
  }

  /// Sign out
  Future<Map<String, dynamic>> signOut() async {
    try {
      await _authService.signOut();

      // Clear session-related shared preferences
      final keysToClear = [
        'id',
        'email',
        'first_name',
        'last_name',
        'photo_url',
        'is_email_verified',
        'auth_provider',
        'token',
        'phone_number',
      ];
      for (final key in keysToClear) {
        await userServices.cache.removePreference(key);
      }
      userServices.cache.user = null;
      userServices.isUserLoggedIn = false;

      return {'success': true, 'message': 'Signed out successfully'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Sign out failed. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Delete Account
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return {'success': false, 'message': 'No user logged in'};
      }

      await user.delete();

      // Clear session-related shared preferences
      final keysToClear = [
        'id',
        'email',
        'first_name',
        'last_name',
        'photo_url',
        'is_email_verified',
        'auth_provider',
        'token',
        'phone_number',
      ];
      for (final key in keysToClear) {
        await userServices.cache.removePreference(key);
      }
      userServices.cache.user = null;
      userServices.isUserLoggedIn = false;

      return {'success': true, 'message': 'Account deleted successfully'};
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getAuthErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete account. Please try again.',
        'error': e.toString(),
      };
    }
  }

  /// Get current user
  User? getCurrentUser() {
    return _authService.currentUser;
  }

  /// Pick and upload profile image
  Future<Map<String, dynamic>> pickAndUploadProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image == null) {
        return {'success': false, 'message': 'No image selected'};
      }

      final user = _authService.currentUser;
      if (user == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      final file = File(image.path);
      if (!await file.exists()) {
        return {'success': false, 'message': 'Selected file does not exist'};
      }

      // Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');

      print('Storage Path: ${storageRef.fullPath}');
      print('Bucket: ${FirebaseStorage.instance.bucket}');

      final uploadTask = storageRef.putFile(file);

      // Listen to progress for debugging
      uploadTask.snapshotEvents.listen(
        (event) {
          print('Upload Task State: ${event.state}');
          print('Progress: ${event.bytesTransferred}/${event.totalBytes}');
        },
        onError: (e) {
          print('Progress Stream Error: $e');
        },
      );

      // Wait for completion
      print('Awaiting upload task completion...');
      final TaskSnapshot snapshot = await uploadTask;
      print('Upload task completed. Final state: ${snapshot.state}');

      if (snapshot.state == TaskState.success) {
        print('Upload success, attempting to get download URL...');
        // Add a small delay and retry for getDownloadURL to handle eventual consistency
        String downloadUrl = '';
        int retryCount = 0;
        while (retryCount < 3) {
          try {
            print('Getting download URL (attempt ${retryCount + 1})...');
            downloadUrl = await storageRef.getDownloadURL();
            print('Download URL obtained: $downloadUrl');
            break;
          } catch (e) {
            print('GetDownloadURL attempt ${retryCount + 1} failed: $e');
            retryCount++;
            if (retryCount >= 3) {
              print('All GetDownloadURL attempts failed.');
              rethrow;
            }
            await Future.delayed(Duration(milliseconds: 1000 * retryCount));
          }
        }

        // Update Firebase Profile
        print('Updating Firebase profile photo...');
        await _authService.updateProfilePhoto(downloadUrl);

        // Update Local Cache
        print('Updating local cache...');
        await userServices.cache.setStringPreference('photo_url', downloadUrl);

        return {
          'success': true,
          'message': 'Profile image updated successfully',
          'url': downloadUrl,
        };
      } else {
        print('Upload failed with state: ${snapshot.state}');
        return {
          'success': false,
          'message': 'Upload failed with state: ${snapshot.state}',
        };
      }
    } on FirebaseException catch (e) {
      print('Firebase Storage Error Code: ${e.code}');
      print('Firebase Storage Error Message: ${e.message}');
      print('Firebase Storage Error Plugin: ${e.plugin}');
      return {
        'success': false,
        'message': _getStorageErrorMessage(e.code),
        'errorCode': e.code,
      };
    } catch (e, stackTrace) {
      print('Error uploading profile image: $e');
      print('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Failed to upload profile image: ${e.toString()}',
      };
    }
  }

  /// Check if user is signed in
  bool isUserSignedIn() {
    return _authService.currentUser != null;
  }

  /// Get auth state stream
  Stream<User?> getAuthStateChanges() {
    return _authService.authStateChanges;
  }

  /// Save user data to shared preferences
  Future<void> _saveUserDataToCache(User user) async {
    try {
      // Extract user information
      final uid = user.uid;
      final email = user.email ?? '';
      final displayName = user.displayName ?? '';
      final photoUrl = user.photoURL ?? '';
      final emailVerified = user.emailVerified;

      // Split display name into first and last name
      List<String> nameParts = displayName.split(' ');
      String firstName = nameParts.isNotEmpty ? nameParts[0] : '';
      String lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : '';

      // Save to shared preferences
      await userServices.cache.setStringPreference('id', uid);
      await userServices.cache.setStringPreference('email', email);
      await userServices.cache.setStringPreference('first_name', firstName);
      await userServices.cache.setStringPreference('last_name', lastName);
      await userServices.cache.setStringPreference('photo_url', photoUrl);
      await userServices.cache.setBoolPreference(
        'is_email_verified',
        emailVerified,
      );

      // Set a Firebase token flag
      await userServices.cache.setStringPreference('auth_provider', 'firebase');

      print('User data saved to cache:');
      print('UID: $uid');
      print('Email: $email');
      print('Name: $displayName');
      print('Email Verified: $emailVerified');
    } catch (e) {
      print('Error saving user data to cache: $e');
    }
  }

  /// Map Firebase Auth error codes to user-friendly messages
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Please contact support.';
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account found with this email. Please sign up.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'multi-factor-auth-required':
        return 'Multi-factor authentication is required for this account.';
      case 'second-factor-already-in-use':
        return 'This phone number is already linked to another account.';
      case 'invalid-verification-code':
        return 'The verification code is invalid. Please try again.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid. Please request a new code.';
      case 'billing-not-enabled':
        return 'Firebase SMS billing is not enabled for this project. Please upgrade to the Blaze plan.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Map Firebase Storage error codes to user-friendly messages
  String _getStorageErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'object-not-found':
        return 'The profile image could not be found on the server. The upload may have failed or was cancelled.';
      case 'unauthorized':
        return 'You do not have permission to upload this image. Please check your account.';
      case 'canceled':
        return 'The upload was cancelled.';
      case 'quota-exceeded':
        return 'Storage quota exceeded. Please contact support.';
      case 'retry-limit-exceeded':
        return 'The operation timed out. Please check your internet connection and try again.';
      default:
        return 'A storage error occurred ($errorCode). Please try again.';
    }
  }

  /// Update user display name
  Future<Map<String, dynamic>> updateDisplayName(String displayName) async {
    try {
      await _authService.updateDisplayName(displayName);
      await userServices.cache.setStringPreference(
        'first_name',
        displayName.split(' ')[0],
      );
      if (displayName.split(' ').length > 1) {
        await userServices.cache.setStringPreference(
          'last_name',
          displayName.split(' ').sublist(1).join(' '),
        );
      }
      return {'success': true, 'message': 'Name updated successfully'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update name: ${e.toString()}',
      };
    }
  }

  /// Update user email
  Future<Map<String, dynamic>> updateEmail(String email) async {
    try {
      await _authService.updateEmail(email);
      await userServices.cache.setStringPreference('email', email);
      return {'success': true, 'message': 'Verification email sent to $email'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update email: ${e.toString()}',
      };
    }
  }
}
