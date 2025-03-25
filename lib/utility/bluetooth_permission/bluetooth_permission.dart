import 'dart:io';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';


class BluetoothHandler {

  /// **Bluetooth State Check**
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    try {
      //final bool isBluetoothOn = await platform.invokeMethod('checkBluetooth');
      //final bool isBluetoothOn = true;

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
        await platform.invokeMethod('openBluetoothSettings');
      } on PlatformException catch (e) {
        print("❌ Failed to open Bluetooth settings: ${e.message}");
      }
    } else {
      print("⚠️ Bluetooth settings opening is not supported on this platform.");
    }
  }

}
