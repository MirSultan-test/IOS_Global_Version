import 'package:flutter/material.dart';

import 'hex_color.dart';

class CustomTheme {
  static ThemeData get lightTheme {
    return ThemeData(
        brightness: Brightness.light,
        //primarySwatch: Colors.indigo,
        backgroundColor: Colors.white,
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
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            color: const Color(0xFF004368).withOpacity(0.6),
          ),
          labelColor: Colors.black,
          unselectedLabelColor: Colors.black,
          labelStyle: TextStyle(color: HexColor('F5F5F5')),
          unselectedLabelStyle: TextStyle(color: HexColor('F5F5F5')),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            primary: HexColor('004368'), // Background color of the button
            onPrimary: Colors.white,
            // Button padding
          ),
        ),
        iconTheme: IconThemeData(color: HexColor('004368')),
        bottomAppBarTheme: const BottomAppBarTheme(),
        buttonTheme: const ButtonThemeData(buttonColor: Colors.deepOrange));
  }
}
