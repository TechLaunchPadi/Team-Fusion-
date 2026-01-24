import 'dart:io';

import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/navigation_service.dart';
import 'package:fertility_tracker/service/user_services.dart';
import 'package:flutter/cupertino.dart';
import 'package:fertility_tracker/data/repository/auth_repo.dart';
import 'package:fertility_tracker/data/repository/firebase_auth_repository.dart';

enum ViewState { Idle, Loading, Success, Error }

class BaseViewModel extends ChangeNotifier {
  ViewState _viewState = ViewState.Idle;
  String? errorMessage;
  bool _hasNetworkError = false;

  bool get hasNetworkError => _hasNetworkError;
  NavigationService navigationService = getIt<NavigationService>();
  AuthRepository authRepo = getIt<AuthRepository>();
  FirebaseAuthRepository firebaseAuthRepo = getIt<FirebaseAuthRepository>();
  // ProductRepository productRepo = getIt<ProductRepository>();

  UserServices userService = getIt<UserServices>();
  AppData cache = getIt<AppData>();

  ViewState get viewState => _viewState;

  int cartItemsCount = 0;
  String? source;
  File? imageFile;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  set viewState(ViewState newState) {
    _viewState = newState;
    notifyListeners();
  }

  void setError(String? error) {
    errorMessage = error;
    _hasNetworkError = false;
    notifyListeners();
  }

  void setNetworkError(bool value) {
    _hasNetworkError = value;
    if (value) {
      errorMessage = "Please check your internet connection";
    }
    notifyListeners();
  }

  bool isLoading = false;

  bool startLoader() {
    if (!isLoading) {
      isLoading = true;
      _hasNetworkError = false;
      viewState = ViewState.Loading;
      return true;
    }
    return false;
  }

  void stopLoader() {
    if (isLoading) {
      isLoading = false;
      viewState = ViewState.Idle;
    }
  }
}
