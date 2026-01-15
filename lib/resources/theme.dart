import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppThemes {
  static final lightTheme = ThemeData(
    primaryColor: AppColors.primaryTeal,
    fontFamily: GoogleFonts.inter().fontFamily,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.backgroundColor,
    canvasColor: AppColors.white,
    primaryTextTheme: lightTextTheme,
    textTheme: lightTextTheme,
    appBarTheme: const AppBarTheme(
      shadowColor: Colors.transparent,
      elevation: 0.0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      iconTheme: IconThemeData(color: AppColors.darkText),
      titleTextStyle: TextStyle(
        color: AppColors.darkText,
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
  );

  static final darkTheme = ThemeData(
    primaryColor: AppColors.darkBlue,
    brightness: Brightness.dark,
    fontFamily: GoogleFonts.inter().fontFamily,
    scaffoldBackgroundColor: AppColors.black,
    canvasColor: AppColors.darkGrey,
    primaryTextTheme: darkTextTheme,
    textTheme: darkTextTheme,
    appBarTheme: const AppBarTheme(
      shadowColor: Colors.transparent,
      elevation: 0.0,
      centerTitle: true,
      backgroundColor: AppColors.darkGrey,
      titleTextStyle: TextStyle(
        color: AppColors.white,
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
  );
}

const darkTextTheme = TextTheme(
  displayLarge: TextStyle(
    color: AppColors.white,
    fontSize: 96,
    fontWeight: FontWeight.w700,
  ),
  displayMedium: TextStyle(
    color: AppColors.white,
    fontSize: 60,
    fontWeight: FontWeight.w700,
  ),
  displaySmall: TextStyle(
    color: AppColors.white,
    fontSize: 48,
    fontWeight: FontWeight.w700,
  ),
  headlineLarge: TextStyle(
    color: AppColors.white,
    fontSize: 32,
    fontWeight: FontWeight.w700,
  ),
  headlineMedium: TextStyle(
    color: AppColors.white,
    fontSize: 24,
    fontWeight: FontWeight.w600,
  ),
  headlineSmall: TextStyle(
    color: AppColors.white,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  ),
  titleLarge: TextStyle(
    color: AppColors.white,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  ),
  titleMedium: TextStyle(
    color: AppColors.white,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  ),
  titleSmall: TextStyle(
    color: AppColors.white,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  ),
  bodyLarge: TextStyle(
    color: AppColors.white,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  ),
  bodyMedium: TextStyle(
    color: AppColors.white,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  ),
  bodySmall: TextStyle(
    color: AppColors.white,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  ),
  labelLarge: TextStyle(
    color: AppColors.white,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  ),
  labelSmall: TextStyle(
    color: AppColors.white,
    fontSize: 10,
    fontWeight: FontWeight.w400,
  ),
);

const lightTextTheme = TextTheme(
  displayLarge: TextStyle(
    color: AppColors.darkText,
    fontSize: 96,
    fontWeight: FontWeight.w700,
  ),
  displayMedium: TextStyle(
    color: AppColors.darkText,
    fontSize: 60,
    fontWeight: FontWeight.w700,
  ),
  displaySmall: TextStyle(
    color: AppColors.darkText,
    fontSize: 48,
    fontWeight: FontWeight.w700,
  ),
  headlineLarge: TextStyle(
    color: AppColors.darkText,
    fontSize: 32,
    fontWeight: FontWeight.w700,
  ),
  headlineMedium: TextStyle(
    color: AppColors.darkText,
    fontSize: 24,
    fontWeight: FontWeight.w600,
  ),
  headlineSmall: TextStyle(
    color: AppColors.darkText,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  ),
  titleLarge: TextStyle(
    color: AppColors.darkText,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  ),
  titleMedium: TextStyle(
    color: AppColors.darkText,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  ),
  titleSmall: TextStyle(
    color: AppColors.darkText,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  ),
  bodyLarge: TextStyle(
    color: AppColors.darkText,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  ),
  bodyMedium: TextStyle(
    color: AppColors.darkText,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  ),
  bodySmall: TextStyle(
    color: AppColors.darkText,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  ),
  labelLarge: TextStyle(
    color: AppColors.darkText,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  ),
  labelSmall: TextStyle(
    color: AppColors.darkText,
    fontSize: 10,
    fontWeight: FontWeight.w400,
  ),
);
