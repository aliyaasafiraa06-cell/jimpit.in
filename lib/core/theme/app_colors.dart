import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Warm Modern Civic UI — jimpit.in
  static const background = Color(0xFFFAF7F2);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF7B4A2D);
  static const primaryDark = Color(0xFF4A2C1A);
  static const primarySoft = Color(0xFFC9A27E);
  static const primaryLight = Color(0xFFEFE3D5);
  static const gold = Color(0xFFD6A354);
  static const green = Color(0xFF2E7D32);
  static const greenSoft = Color(0xFFEAF5EC);
  static const red = Color(0xFFC0392B);
  static const redSoft = Color(0xFFFFF0EF);
  static const textPrimary = Color(0xFF24160F);
  static const textSecondary = Color(0xFF7A6A5F);
  static const border = Color(0xFFE8DDD3);
  static const onPrimary = Color(0xFFFFFFFF);

  // Backward-compatible aliases for the existing codebase.
  static const primaryActive = primaryDark;
  static const primaryMuted = primarySoft;
  static const ink = textPrimary;
  static const body = textSecondary;
  static const muted = Color(0xFFA08E80);
  static const canvas = surface;
  static const surfaceSoft = Color(0xFFFFFCF8);
  static const surfaceStrong = primaryLight;
  static const surfaceWarm = primaryLight;
  static const hairline = border;
  static const borderStrong = primarySoft;
  static const success = green;
  static const danger = red;
  static const warning = gold;

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, gold],
  );

  static const cashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, Color(0xFF9F6A3F)],
  );
}
