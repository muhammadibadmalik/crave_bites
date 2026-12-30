import 'package:flutter/material.dart';

/// Crave Bites Design System

class AppColors {
  static const yellow = Color(0xFFFFD000);
  static const ink = Color(0xFF111111);
  static const background = Color(0xFFFAF8F4);
  static const field = Color(0xFFF2EFE9);
  static const line = Color(0xFFEBE6DC);
  static const muted = Color(0xFF77726A);
  static const navInactive = Color(0xFF8A857B);
  static const error = Color(0xFFD92D20);
  static const heart = Color(0xFFFF4D4F);
  static const qtyMinus = Color(0xFFECE7DC);
  static const softYellow = Color(0xFFFFF3BF);

  // Home tiles and category tints

  static const tilePink = Color(0xFFFFE3DC);
  static const tileMint = Color(0xFFDFF3E3);

  static const categoryTints = [
    Color(0xFFFFE3DC),
    Color(0xFFFFF1BD),
    Color(0xFFE8E2F6),
    Color(0xFFDFF3E3),
    Color(0xFFE0EAFA),
  ];
}

/// Text Styles

class AppText {
  static TextStyle heading(double size, {Color color = AppColors.ink}) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      color: color,
    );
  }

  static TextStyle body(
    double size, {
    Color color = AppColors.ink,
    FontWeight weight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle sub = body(13, color: AppColors.muted);

  static TextStyle price = body(13, weight: FontWeight.w700);
}

/// App Theme

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.yellow,
        primary: AppColors.ink,
        onPrimary: Colors.white,
        secondary: AppColors.yellow,
        onSecondary: AppColors.ink,
        surface: AppColors.background,
        error: AppColors.error,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Poppins',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        hintStyle: AppText.body(14, color: AppColors.muted),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
        ),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,

        contentTextStyle: AppText.body(12, color: Colors.white),

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// Rounded white text-field style used by the search screen.
  static InputDecoration inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: c, width: 1.5),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.body(14, color: AppColors.muted),
      prefixIcon: icon == null ? null : Icon(icon, color: AppColors.muted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.ink),
    );
  }
}
