import 'dart:async';
import 'package:location/location.dart' as location;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/global_variable.dart';
import '../device/device_utility.dart';
import '../global_context.dart';
import '../snackbar_toast/snack_bar.dart';

/*class BluetoothHandler {
  /// **Bluetooth State Check**
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    try {
      var status = await Permission.location.status;
      if (status.isDenied) {
        status = await Permission.location.request();
      } else if (status.isPermanentlyDenied) {
        await openAppSettings();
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
}*/

class BluetoothHandler {
  static StreamSubscription<BluetoothAdapterState>? _bluetoothSubscription;

  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    await _bluetoothSubscription?.cancel();

    if (DDeviceUtils.isAndroid() || DDeviceUtils.isIOS()) {
      if (await Permission.location.isPermanentlyDenied) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationPermissionDenied,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseEnableLocationFromSettings,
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
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseTurnOnYourLocationPermission,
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
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseEnableLocationFromSettings,
        );
        return;
      }

      if (!serviceEnabled) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationIsOff,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseTurnOnYourLocationPermission,
        );
        return;
      }
    }

    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

    print('state $state');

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
}