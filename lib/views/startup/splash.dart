library;

import 'package:fertility_tracker/service/navigation_service.dart';
import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fertility_tracker/resources/colors.dart';

Widget? _home;
Function? _customFunction;
String? _imagePath;
int? _duration;
SplashType? _runfor;
Color? _backGroundColor;
String? _animationEffect;
double? _logoSize;
String? _tagline;
TextStyle? _taglineStyle;

enum SplashType { StaticDuration, BackgroundProcess }

Map<int, Widget> _outputAndHome = {0: const FirebaseLoginScreen()};

class Splash extends StatefulWidget {
  Splash({
    super.key,
    @required String? imagePath,
    @required Widget? home,
    Function? customFunction,
    int? duration,
    SplashType? type,
    Color backGroundColor = AppColors.backgroundColor,
    String animationEffect = 'fade-in',
    double logoSize = 250.0,
    Map<int, Widget>? outputAndHome,
    String? tagline,
    TextStyle? taglineStyle,
  }) {
    assert(duration != null);
    assert(home != null);
    assert(imagePath != null);

    _home = home;
    _duration = duration;
    _customFunction = customFunction;
    _imagePath = imagePath;
    _runfor = type;
    _outputAndHome = outputAndHome!;
    _backGroundColor = AppColors.backgroundColor;
    _animationEffect = animationEffect;
    _logoSize = logoSize;
  }

  @override
  _CustomSplashState createState() => _CustomSplashState();
}

class _CustomSplashState extends State<Splash>
    with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  Animation<double>? _animation;

  @override
  void initState() {
    super.initState();
    if (_duration! < 1000) _duration = 2000;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _animation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController!, curve: Curves.easeInCirc),
    );

    // Delay animation significantly to ensure it runs after native splash is dismissed (Android 12+)
    // Delay animation significantly to ensure it runs after native splash is dismissed (Android 12+)
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        _animationController?.forward();
      }
    });

    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    // Check type and execute logic
    if (_runfor == SplashType.BackgroundProcess) {
      try {
        // Execute custom function (e.g. check auth/onboarding)
        var res = await _customFunction!();

        // Enforce minimum duration
        await Future.delayed(Duration(milliseconds: _duration!));

        if (mounted) {
          navigationService.pushAndReplace(_outputAndHome[res]);
        }
      } catch (e) {
        debugPrint("Splash background process error: $e");
        // Fallback to home/login
        if (mounted) {
          navigationService.pushAndReplace(_home);
        }
      }
    } else {
      // Static duration
      await Future.delayed(Duration(milliseconds: _duration!));
      if (mounted) {
        navigationService.pushAndReplace(_home);
      }
    }
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  Widget _buildAnimation() {
    Widget? x;
    switch (_animationEffect) {
      case 'fade-in':
        {
          x = FadeTransition(
            opacity: _animation!,
            child: Center(
              child: SizedBox(
                height: _logoSize,
                child: Image.asset(_imagePath!),
              ),
            ),
          );
        }
        break;
      case 'zoom-in':
        {
          x = ScaleTransition(
            scale: Tween(begin: 0.5, end: 1.1).animate(
              CurvedAnimation(
                parent: _animationController!,
                curve: Curves.easeInCirc,
              ),
            ),
            child: Center(
              child: SizedBox(
                height: _logoSize,
                child: Image.asset(_imagePath!),
              ),
            ),
          );
        }
        break;
      case 'zoom-out':
        {
          x = ScaleTransition(
            scale: Tween(begin: 1.5, end: 0.6).animate(
              CurvedAnimation(
                parent: _animationController!,
                curve: Curves.easeInCirc,
              ),
            ),
            child: Center(
              child: SizedBox(
                height: _logoSize,
                child: Image.asset(_imagePath!),
              ),
            ),
          );
        }
        break;
      case 'top-down':
        {
          x = SizeTransition(
            sizeFactor: _animation!,
            child: Center(
              child: SizedBox(
                height: _logoSize,
                child: Image.asset(_imagePath!),
              ),
            ),
          );
        }
        break;
      case 'fade-up':
        {
          x = FadeTransition(
            opacity: _animation!,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.5),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController!,
                      curve: Curves.easeOut,
                    ),
                  ),
              child: Center(
                child: SizedBox(
                  height: _logoSize,
                  child: Image.asset(_imagePath!),
                ),
              ),
            ),
          );
        }
        break;
      case 'slide-up':
      case 'static':
        {
          x = Center(
            child: SizedBox(height: _logoSize, child: Image.asset(_imagePath!)),
          );
        }
        break;
    }
    return x!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Container(),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 52,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // For Android (dark icons)
          statusBarBrightness: Brightness.light, // For iOS (dark icons)
        ),
      ),
      extendBodyBehindAppBar: true,
      backgroundColor: _backGroundColor,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: _backGroundColor ?? AppColors.backgroundColor,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAnimation(),
              if (_tagline != null) ...[
                const SizedBox(height: 20),
                Text(
                  _tagline!,
                  style:
                      _taglineStyle ??
                      const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: AppColors.darkText,
                      ),
                ),
              ],
            ],
          ),
          if (_animationEffect == 'slide-up')
            SlideTransition(
              position:
                  Tween<Offset>(
                    begin: Offset.zero,
                    end: const Offset(0, -1),
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController!,
                      curve: Curves.easeInOut,
                    ),
                  ),
              child: Container(
                color: _backGroundColor ?? AppColors.backgroundColor,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
        ],
      ),
    );
  }
}
