import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../default_sizes/sizes.dart';

class DOutlinedButtonTheme {
  DOutlinedButtonTheme._();

  static final lightOutlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      elevation: 0,
      foregroundColor: DColors.dark,
      side: const BorderSide(color: DColors.borderPrimary),
      textStyle: const TextStyle(fontSize: 16, color: DColors.black, fontWeight: FontWeight.w600),
      padding: EdgeInsets.symmetric(vertical: DSizes.buttonHeight, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DSizes.buttonRadius)),
    ),
  );
}
