import 'package:flutter/material.dart';

import 'color_code.dart';

class CustomTheme {
  static ThemeData get lightTheme {
    return ThemeData(
        brightness: Brightness.light,
        primaryColor: HexColor('004368'),
        applyElevationOverlayColor: true,
        fontFamily: 'Poppins',
        appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            color: HexColor('004368'),
            titleTextStyle: const TextStyle(
              fontSize: 24,
            )),
        tabBarTheme: TabBarTheme(
          indicator: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            color: HexColor('004368'),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black,
          labelStyle: TextStyle(color: HexColor('F5F5F5')),
          unselectedLabelStyle: TextStyle(color: HexColor('F5F5F5')),
        ),
        bottomAppBarTheme: const BottomAppBarTheme(),
        buttonTheme: const ButtonThemeData(buttonColor: Colors.deepOrange));
  }
}
