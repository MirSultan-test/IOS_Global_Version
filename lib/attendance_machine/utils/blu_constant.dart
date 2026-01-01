import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

// Constants for Bluetooth Device Connection
class BluetoothConstants {
  static const String serviceUUID = "49535343-fe7d-4ae5-8fa9-9fafd205e455";
  static const String characteristicUUIDWrite = "49535343-8841-43f4-a8d4-ecbe34729bb3";
  static const String serviceUUIDForRead = "fee7";
  static const String characteristicUUIDRead = "fec9";

  static const String serviceUUIDForReadSDot = "180a";
  static const String characteristicUUIDReadSDot = "2a26";
  static const String characteristicUUIDReadDot = "2a27";
  static const String characteristicUUIDReadSDotSSID = "2a24";

  static BluetoothDevice? connectedDevice;

  static BluetoothCharacteristic? characteristicForWrite;
  static BluetoothCharacteristic? characteristicForRead;
  static bool isConnected = false;
  static bool isConnectedAttendance = false;
}

int convertGetValueToint(int bbb) {
  String xxx = bbb.toRadixString(16);
  return int.parse(xxx);
}

int convertIntToHexStringInt(int abc) {
  String hexS = "";
  if (abc < 10) {
    hexS = "0$abc";
  } else {
    hexS = abc.toString();
  }

  int decimalNumber = int.parse(hexS, radix: 16);
  return decimalNumber;
}

int convertIntToHex(int abc) {
  String hexS = "";

  hexS = abc.toRadixString(16);
  int decimalNumber = int.parse(hexS);

  return decimalNumber;
}

Future<void> reconnect() async {
  if (BluetoothConstants.connectedDevice != null && !BluetoothConstants.connectedDevice!.isConnected) {
    await BluetoothConstants.connectedDevice!.connect();
  }
}

//Function to get the write characteristic
Future<BluetoothCharacteristic> getWriteCharacteristic(BluetoothDevice device) async {
  print('come to find characterstics');
  List<BluetoothService> services = await device.discoverServices();
  for (var service in services) {
    print(BluetoothConstants.serviceUUID);
    print(service.uuid.toString());
    if (service.uuid.toString() == BluetoothConstants.serviceUUID) {
      for (var characteristic in service.characteristics) {
        if (characteristic.uuid.toString() == BluetoothConstants.characteristicUUIDWrite) {
         if(Platform.isAndroid) device.requestMtu(500);
          return characteristic;
        }
      }
    }
  }
  throw Exception('Write characteristic not found');
}

// Function to get the read characteristic
Future<BluetoothCharacteristic> getReadCharacteristic(BluetoothDevice device) async {
  List<BluetoothService> services = await device.discoverServices();
  for (BluetoothService service in services) {
    if (service.uuid.toString().toUpperCase() == BluetoothConstants.serviceUUIDForRead.toUpperCase()) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        if (characteristic.uuid.toString().toUpperCase() == BluetoothConstants.characteristicUUIDRead.toUpperCase()) {
          return characteristic; // Return the read characteristic
        }
      }
    }
  }
  throw Exception('Read characteristic not found or no read permissions');
}

// Function to get the read characteristic
Future<BluetoothCharacteristic> getReadCharacteristicForSDot(BluetoothDevice device) async {
  List<BluetoothService> services = await device.discoverServices();
  for (BluetoothService service in services) {
    if (service.uuid.toString().toUpperCase() == BluetoothConstants.serviceUUIDForReadSDot.toUpperCase()) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        if (characteristic.uuid.toString().toUpperCase() == BluetoothConstants.characteristicUUIDReadSDot.toUpperCase()) {
          return characteristic; // Return the read characteristic
        }
      }
    }
  }
  throw Exception('Read characteristic not found or no read permissions');
}

// Function to get the read characteristic
Future<BluetoothCharacteristic> getReadCharacteristicForDot(BluetoothDevice device) async {
  List<BluetoothService> services = await device.discoverServices();
  for (BluetoothService service in services) {
    if (service.uuid.toString().toUpperCase() == BluetoothConstants.serviceUUIDForReadSDot.toUpperCase()) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        if (characteristic.uuid.toString().toUpperCase() == BluetoothConstants.characteristicUUIDReadDot.toUpperCase()) {
          return characteristic; // Return the read characteristic
        }
      }
    }
  }
  throw Exception('Read characteristic not found or no read permissions');
}

// Function to get the read characteristic
Future<BluetoothCharacteristic> getReadCharacteristicForSDotSSID(BluetoothDevice device) async {
  List<BluetoothService> services = await device.discoverServices();
  for (BluetoothService service in services) {
    if (service.uuid.toString().toUpperCase() == BluetoothConstants.serviceUUIDForReadSDot.toUpperCase()) {
      for (BluetoothCharacteristic characteristic in service.characteristics) {
        if (characteristic.uuid.toString().toUpperCase() == BluetoothConstants.characteristicUUIDReadSDotSSID.toUpperCase()) {
          return characteristic; // Return the read characteristic
        }
      }
    }
  }
  throw Exception('Read characteristic not found or no read permissions');
}

Future<void> disconnectAllBluetoothDevices() async {
  print("disconnecting all devices...");
  try {
    // Get all currently connected devices
    List<BluetoothDevice> connectedDevices = await FlutterBluePlus.connectedDevices;

    if (connectedDevices.isEmpty) {
      print("No connected devices found.");
      return;
    }

    for (BluetoothDevice device in connectedDevices) {
      try {
        BluetoothConnectionState connectionState = await device.connectionState.first;

        if (connectionState == BluetoothConnectionState.connected) {
          print("Disconnecting from: ${device.platformName} (${device.remoteId})");
          await device.disconnect();
          print("Disconnected from: ${device.platformName}");
        } else {
          print("${device.platformName} is already disconnected.");
        }
      } catch (deviceError) {
        print("Error disconnecting from ${device.platformName}: $deviceError");
      }
    }
  } catch (e) {
    print("Error while disconnecting devices: $e");
  }
}

Future<void> fetchAndStartScan(BuildContext context) async {
  CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.searching);
  await Future.delayed(Duration(milliseconds: 500));

  await FlutterBluePlus.stopScan();
  if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
    await BluetoothConstants.connectedDevice!.disconnect();
    await Future.delayed(Duration(milliseconds: 500));
  }

  try {
    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 7),
    );
    await Future.delayed(Duration(seconds: 7));
    await FlutterBluePlus.stopScan();
    await Future.delayed(Duration(milliseconds: 500));

    Navigator.pop(context);
  } catch (e) {
    DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
  }
}
