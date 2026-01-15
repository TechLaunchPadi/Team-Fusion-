// ignore_for_file: avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fertility_tracker/data/repository/firebase_auth_repository.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:flutter/material.dart';

/// Provider for managing authentication state
/// Listens to Firebase auth state changes and provides user information
class AuthStateProvider extends ChangeNotifier {
  final FirebaseAuthRepository _authRepository =
      getIt<FirebaseAuthRepository>();

  User? _currentUser;
  bool _isLoading = true;
  bool _isAuthenticated = false;

  AuthStateProvider() {
    _initAuthListener();
  }

  /// Current user
  User? get currentUser => _currentUser;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Authentication state
  bool get isAuthenticated => _isAuthenticated;

  /// User email
  String get userEmail => _currentUser?.email ?? '';

  /// User display name
  String get userDisplayName => _currentUser?.displayName ?? '';

  /// User photo URL
  String get userPhotoUrl => _currentUser?.photoURL ?? '';

  /// Email verified status
  bool get isEmailVerified => _currentUser?.emailVerified ?? false;

  /// User ID
  String get userId => _currentUser?.uid ?? '';

  /// Initialize auth state listener
  void _initAuthListener() {
    _authRepository.getAuthStateChanges().listen((User? user) {
      _currentUser = user;
      _isAuthenticated = user != null;
      _isLoading = false;
      notifyListeners();

      if (user != null) {
        print('Auth state changed: User signed in - ${user.email}');
      } else {
        print('Auth state changed: User signed out');
      }
    });
  }

  /// Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Reload current user
  Future<void> reloadUser() async {
    await _currentUser?.reload();
    _currentUser = _authRepository.getCurrentUser();
    notifyListeners();
  }
}
