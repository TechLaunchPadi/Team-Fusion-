import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/controller/base.vm.dart';
import 'package:fertility_tracker/data/repository/auth_repo.dart';
import 'package:fertility_tracker/data/repository/firebase_auth_repository.dart';
import 'package:fertility_tracker/provider/auth_state_provider.dart';
import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/firebase_auth_service.dart';
import 'package:fertility_tracker/data/repository/fertility_repository.dart';
import 'package:fertility_tracker/service/fertility_service.dart';
import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:get_it/get_it.dart';

import 'package:fertility_tracker/provider/app_localization.dart';
import 'navigation_service.dart';
import 'user_services.dart';

GetIt getIt = GetIt.I;

void setupLocator() {
  getIt.registerLazySingleton<NavigationService>(() => NavigationService());
  getIt.registerLazySingleton<AppData>(() => AppData());
  getIt.registerLazySingleton<AppLocalizations>(() => AppLocalizations());
  getIt.registerLazySingleton<UserServices>(() => UserServices());
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepository());

  // Fertility Services
  getIt.registerLazySingleton<FertilityRepository>(() => FertilityRepository());
  getIt.registerLazySingleton<FertilityService>(() => FertilityService());
  getIt.registerLazySingleton<FirebaseAuthService>(() => FirebaseAuthService());
  getIt.registerLazySingleton<FirebaseAuthRepository>(
    () => FirebaseAuthRepository(),
  );
  getIt.registerLazySingleton<AuthStateProvider>(() => AuthStateProvider());

  registerViewModel();
}

void registerViewModel() {
  getIt.registerFactory<BaseViewModel>(() => BaseViewModel());

  getIt.registerLazySingleton<AuthViewModel>(() => AuthViewModel());
  getIt.registerLazySingleton<FertilityViewModel>(() => FertilityViewModel());
}
