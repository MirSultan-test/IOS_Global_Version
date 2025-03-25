import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../color_code.dart';

class Toaster {
  static bool readyToDebug = false;
  static bool debug = false;
  static void success(String message,
      {fontSize = 16.0,
      fontColor = Colors.white,
      gravity = ToastGravity.CENTER}) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: gravity,
        backgroundColor: Colors.green,
        textColor: fontColor,
        fontSize: fontSize);
  }

  static void error(String message,
      {fontSize = 16.0,
      fontColor = Colors.white,
      gravity = ToastGravity.CENTER,
      error = 'Error!!'}) {
    Fluttertoast.showToast(
        msg: debug ? error : message,
        toastLength: Toast.LENGTH_LONG,
        gravity: gravity,
        backgroundColor: Colors.red,
        textColor: fontColor,
        fontSize: fontSize);
  }


  static void basic(String message,
      {fontSize = 16.0,
        fontColor = Colors.white,
        gravity = ToastGravity.CENTER,
        error = 'Error!!'}) {
    Fluttertoast.showToast(
        msg: debug ? error : message,
        toastLength: Toast.LENGTH_LONG,
        gravity: gravity,
        backgroundColor: HexColor('004368'),
        textColor: fontColor,
        fontSize: fontSize);
  }



}
