import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class DTextButtonTheme {
  DTextButtonTheme._();

  static final lightTextButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: DColors.textButtonPrimary,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    ),
  );
}
