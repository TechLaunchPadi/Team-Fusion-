import 'package:fertility_tracker/config/config.dart';
import 'package:fertility_tracker/firebase_options.dart';
import 'package:fertility_tracker/provider/auth_state_provider.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/screen/home_screen.dart';
import 'package:fertility_tracker/resources/theme.dart';
import 'package:fertility_tracker/service/app_cache.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/navigation_service.dart';
import 'package:fertility_tracker/views/startup/cycle_details_view.dart';
import 'package:fertility_tracker/views/startup/splash_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oktoast/oktoast.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await run();
}

Future run() async {
  Config.appFlavor = Flavor.DEVELOPMENT;
  setupLocator();
  await getIt<AppData>().init();
  runApp(const MyApp());
  //setup dependency injector
}

var keyako = GlobalKey<ScaffoldMessengerState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    getIt<NavigationService>().materialC = context;
    return OKToast(
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) {
          return GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(FocusNode());
            },
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthStateProvider>.value(
                  value: getIt<AuthStateProvider>(),
                ),
                ChangeNotifierProvider<AppLocalizations>.value(
                  value: getIt<AppLocalizations>(),
                ),
              ],
              child: Consumer<AppLocalizations>(
                builder: (context, localization, child) {
                  return MaterialApp(
                    navigatorKey: getIt<NavigationService>().navigatorKey,
                    scaffoldMessengerKey:
                        getIt<NavigationService>().snackBarKey,
                    debugShowCheckedModeBanner: false,
                    title: "Fertile - U",
                    theme: AppThemes.lightTheme,
                    darkTheme: AppThemes.darkTheme,
                    themeMode: ThemeMode.light,
                    locale: const Locale('en'),
                    supportedLocales: const [Locale('en')],
                    localizationsDelegates: const [
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    home: const AuthWrapper(),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Wrapper widget to handle authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthStateProvider>(
      builder: (context, authProvider, child) {
        // Show loading indicator while checking auth state
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        // 1. Authenticated: Check for cycle setup completion
        if (authProvider.isAuthenticated) {
          final bool cycleSetupCompleted =
              getIt<AppData>().getBoolPreference('cycle_setup_completed') ??
              false;

          if (cycleSetupCompleted) {
            return HomeScreen(localizations: getIt<AppLocalizations>());
          } else {
            return const CycleDetailsView();
          }
        }

        // 2. Unauthenticated: Show Splash Screen first
        return const SplashView();
      },
    );
  }
}
