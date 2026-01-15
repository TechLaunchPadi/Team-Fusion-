import 'package:fertility_tracker/main.dart';
import 'package:fertility_tracker/views/startup/onboarding.dart';
import 'package:go_router/go_router.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => WelcomeScreen(),
      routes: <RouteBase>[
        GoRoute(
          path: 'home',
          builder: (context, GoRouterState state) {
            return MyApp();
          },
        ),
      ],
    ),
  ],
);
