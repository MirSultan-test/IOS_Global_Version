import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class DAlertDialogTheme {
  DAlertDialogTheme._();
  static DialogTheme alertDialogThemeTheme = DialogTheme(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    backgroundColor: DColors.white,
    contentTextStyle: const TextStyle(color: DColors.primary, fontFamily: 'Poppins'),
  );
}
