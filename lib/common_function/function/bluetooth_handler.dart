import 'dart:async';

import 'package:location/location.dart' as location;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../utility/constants/global_variable.dart';
import '../../utility/device/device_utility.dart';
import '../../utility/global_context.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/*class BluetoothHandler {
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    if (DDeviceUtils.isAndroid() || DDeviceUtils.isIOS()) {
      if (await Permission.location.isPermanentlyDenied) {
        DSnackBar.informationSnackBar(
            title: "Location permission denied!", message: "please turn on your location permission");
        await Future.delayed(Duration(seconds: 3));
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
            title: "Location permission denied!", message: "please turn on your location permission");
        await Future.delayed(Duration(seconds: 3));
        await openAppSettings();
        return;
      }
    }

    // Bluetooth check
    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
    if (state == BluetoothAdapterState.off) {
      await nativePlatform.invokeMethod('openBluetoothSettings');
      DSnackBar.informationSnackBar(title: "Please turn on Bluetooth manually!");

    } else {
      onBluetoothOn();
    }
  }
}*/

/// Automatic update Bluetooth listener and perform function
/*class BluetoothHandler {
  static Future<void> checkBluetoothPermission({required Function onBluetoothOn}) async {
    if (DDeviceUtils.isAndroid() || DDeviceUtils.isIOS()) {
      if (await Permission.location.isPermanentlyDenied) {
        DSnackBar.informationSnackBar(
            title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationPermissionDenied,
            message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                .pleaseEnableLocationFromSettings);
        await Future.delayed(Duration(seconds: 3));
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
        await Future.delayed(Duration(seconds: 3));
        await openAppSettings();
        return;
      }
    }

    // Check location service is on
    location.Location loc = location.Location();
    bool serviceEnabled = await loc.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await loc.requestService();
      print(serviceEnabled);
      if (!serviceEnabled) {
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.locationIsOff,
          message: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseTurnOnYourLocationPermission,
        );
        return;
      }
    }

    // Bluetooth state check and listen
    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

    if (state == BluetoothAdapterState.off) {
      await nativePlatform.invokeMethod('openBluetoothSettings');
      DSnackBar.informationSnackBar(title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.pleaseTurnOnBluetoothManually,);

      // Listen for Bluetooth state change
      FlutterBluePlus.adapterState.listen((BluetoothAdapterState newState) {
        if (newState == BluetoothAdapterState.on) {
          onBluetoothOn();
        }
      });
    } else {
      onBluetoothOn();
    }
  }
}*/

/*class BluetoothHandler {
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
        await Future.delayed(Duration(seconds: 3));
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
        await Future.delayed(Duration(seconds: 3));
        await openAppSettings();
        return;
      }
    }

    location.Location loc = location.Location();
    bool serviceEnabled = await loc.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await loc.requestService();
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

/*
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
