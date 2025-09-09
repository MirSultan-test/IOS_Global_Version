import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../default_sizes/sizes.dart';

class DElevatedButtonTheme {
  DElevatedButtonTheme._();

  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      foregroundColor: DColors.light,
      backgroundColor: DColors.buttonPrimary,
      disabledForegroundColor: DColors.white,
      disabledBackgroundColor: DColors.buttonDisabled,
      side: const BorderSide(color: DColors.buttonPrimary),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DColors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DSizes.buttonRadius)),
    ),
  );
}
