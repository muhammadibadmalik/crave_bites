import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  /// The design uses Poppins. To use it: put Poppins-Regular.ttf, -Medium.ttf,
  /// -SemiBold.ttf and -Bold.ttf in assets/fonts/, register them in
  /// pubspec.yaml under `fonts:`, then change this to 'Poppins'.
  /// null = the device's default font.
  static const String?
  fontFamily =
      null;

  static ThemeData
  get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.yellow,
        primary: AppColors.ink,
        secondary: AppColors.yellow,
        surface: AppColors.background,
        error: AppColors.error,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(
          color: Colors.white,
        ),
      ),
    );
  }
}
