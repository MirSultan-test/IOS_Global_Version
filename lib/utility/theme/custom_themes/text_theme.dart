import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class DTextTheme {
  DTextTheme._();

  /// Customizable Light Text Theme
  static TextTheme lightTextTheme = TextTheme(
    // Emphasis on Headers
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: DColors.dark),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: DColors.dark),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: DColors.textPrimary),

    // Secondary Headers or Section Headers
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: DColors.black),
    titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: DColors.black),
    titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DColors.black),

    // Main Content
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: DColors.textPrimary),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: DColors.textPrimary),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: DColors.textPrimary),













    // Buttons, Tags, or input field Items
    labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DColors.white), // Primary button
    labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: DColors.textSecondary), // Text button
    labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: DColors.black), //input field hint text
  );
}
