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

/*import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../utility/device/device_utility.dart';
import '../../utility/global_context.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class BluetoothHandler {
  static StreamSubscription<BluetoothAdapterState>? _bluetoothSubscription;

  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    await _bluetoothSubscription?.cancel();

    if (DDeviceUtils.isAndroid() || DDeviceUtils.isIOS()) {
      if (await Permission.location.isPermanentlyDenied) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationPermissionDenied,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
              .pleaseEnableLocationFromSettings,
        );
        await Future.delayed(const Duration(seconds: 3));
        await openAppSettings();
        return;
      }

      Map<Permission, PermissionStatus> statuses = await [
        Permission.bluetooth,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.location,
      ].request();

      if (statuses[Permission.location] != PermissionStatus.granted) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationPermissionDenied,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
              .pleaseTurnOnYourLocationPermission,
        );
        await Future.delayed(const Duration(seconds: 3));
        await openAppSettings();
        return;
      }
    }

    location.Location loc = location.Location();
    bool serviceEnabled = await loc.serviceEnabled();
    if (!serviceEnabled) {
      try {
        serviceEnabled = await loc.requestService();
      } catch (e) {
        // Catch the Android 10/11 Google API SERVICE_INVALID error
        await nativePlatform.invokeMethod('openLocationSettings');
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
              .pleaseEnableLocationFromSettings,
        );
        return;
      }

      if (!serviceEnabled) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationIsOff,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
              .pleaseTurnOnYourLocationPermission,
        );
        return;
      }
    }

    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

    if (state == BluetoothAdapterState.off) {
      await nativePlatform.invokeMethod('openBluetoothSettings');
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseTurnOnBluetoothManually,
      );

      _bluetoothSubscription = FlutterBluePlus.adapterState.listen((BluetoothAdapterState newState) {
        if (newState == BluetoothAdapterState.on) {
          _bluetoothSubscription?.cancel(); // Prevent further calls
          onBluetoothOn();
        }
      });
    } else {
      onBluetoothOn();
    }
  }
}*/

