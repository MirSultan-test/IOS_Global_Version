import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/global_variable.dart';

class BluetoothHandler {
  /// **Bluetooth State Check**
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    try {
      var status = await Permission.location.status;
      if (status.isDenied) {
        status = await Permission.location.request();
      } else if (status.isPermanentlyDenied) {
        await openAppSettings(); // Opens app settings
      }
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
      print("state: $state");

      //await Future.delayed(const Duration(seconds: 1));
      if (state == BluetoothAdapterState.off) {
        print("⚠️ Bluetooth is OFF! Redirecting to settings...");
        await Future.delayed(const Duration(seconds: 2));
        _openBluetoothSettings();
      } else {
        print("✅ Bluetooth is ON!");
        onBluetoothOn();
      }
    } on PlatformException catch (e) {
      print("❌ Error checking Bluetooth: ${e.message}");
    }
  }

  /// **Open Bluetooth Settings**
  static Future<void> _openBluetoothSettings() async {
    if (Platform.isIOS) {
      try {
        await nativePlatform.invokeMethod('openBluetoothSettings');
      } on PlatformException catch (e) {
        print("❌ Failed to open Bluetooth settings: ${e.message}");
      }
    } else {
      print("⚠️ Bluetooth settings opening is not supported on this platform.");
    }
  }
}
