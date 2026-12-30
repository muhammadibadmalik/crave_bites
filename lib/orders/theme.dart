import 'package:flutter/material.dart';

/// Colours copied from the Crave Bites HTML design.
class C {
  static const yellow = Color(0xFFFFD000);
  static const ink = Color(0xFF111111);
  static const bg = Color(0xFFFAF8F4);
  static const field = Color(0xFFF2EFE9);
  static const line = Color(0xFFEBE6DC);
  static const muted = Color(0xFF77726A);
  static const err = Color(0xFFD92D20);
  static const errBg = Color(0xFFFFF5F4);
  static const soft = Color(0xFFFFF3BF);
  static const navOff = Color(0xFF8A857B);
  static const dash = Color(0xFFCFD9D5);
}

/// Text style helper (design font is Poppins; falls back to the system font).
TextStyle ts(
  double size, {
  FontWeight w = FontWeight.w400,
  Color color = C.ink,
  double? height,
  double? spacing,
}) => TextStyle(
  fontFamily: 'Poppins',
  fontFamilyFallback: const ['Inter', 'Roboto', 'Arial'],
  fontSize: size,
  fontWeight: w,
  color: color,
  height: height,
  letterSpacing: spacing,
);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: C.bg,
  colorScheme: ColorScheme.fromSeed(seedColor: C.yellow, primary: C.ink),
);
