import 'package:flutter/material.dart';

class AppColors {
  // Primary palette — matches wireframe dark navy
  static const bgDark     = Color(0xFF0F2137);
  static const navy       = Color(0xFF1A3A5C);
  static const navyCard   = Color(0xFF1E3A52);
  static const cardBg     = Color(0xFF243B55);

  // Accent
  static const gold       = Color(0xFFFFC107);
  static const goldDark   = Color(0xFFE5AC00);
  static const green      = Color(0xFF4CAF50);
  static const greenLight = Color(0xFFE8F5E9);
  static const red        = Color(0xFFF44336);
  static const redLight   = Color(0xFFFFEBEE);
  static const purple     = Color(0xFF7C4DFF);
  static const orange     = Color(0xFFFF9800);
  static const blue       = Color(0xFF2196F3);

  // Tab level colours
  static const tab1 = Color(0xFFFFC107); // yellow/gold – active
  static const tab2 = Color(0xFF7C4DFF); // purple
  static const tab3 = Color(0xFF4CAF50); // green
  static const tab4 = Color(0xFF2196F3); // blue

  // Surface
  static const white      = Color(0xFFFFFFFF);
  static const offWhite   = Color(0xFFF5F7FA);
  static const textDark   = Color(0xFF1A1A2E);
  static const textLight  = Color(0xFFFFFFFF);
  static const muted      = Color(0xFF8899AA);
  static const border     = Color(0xFFE5E7EB);
  static const divider    = Color(0xFF2A4060);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bgDark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      brightness: Brightness.dark,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        elevation: 3,
      ),
    ),
  );
}
