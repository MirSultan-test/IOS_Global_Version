/*
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utility/constants/global_variable.dart';
import '../../utility/global_context.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BluetoothHandler {
  /// **Bluetooth State Check**
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    try {
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
      debugPrint("state: $state");
      final context = GlobalContext.context;
      if (context == null) {
        debugPrint('No context available for SnackBar!');
        return;
      }
      if (state == BluetoothAdapterState.off) {
        DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.bluetoothIsOff);
        await Future.delayed(const Duration(seconds: 2));
        _openBluetoothSettings();
      } else {
        debugPrint("✅ Bluetooth is ON!");
        onBluetoothOn();
      }
    } on PlatformException catch (e) {
      debugPrint("❌ Error checking Bluetooth: ${e.message}");
    }
  }

  /// **Open Bluetooth Settings**
  static Future<void> _openBluetoothSettings() async {
    if (Platform.isIOS) {
      try {
        await nativePlatform.invokeMethod('openBluetoothSettings');
      } on PlatformException catch (e) {
        debugPrint("❌ Failed to open Bluetooth settings: ${e.message}");
      }
    } else {
      debugPrint("⚠️ Bluetooth settings opening is not supported on this platform.");
    }
  }
}
*/
