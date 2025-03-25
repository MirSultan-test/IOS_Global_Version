import 'package:flutter_blue_plus/flutter_blue_plus.dart'; // Import the Flutter Blue package

// Constants for Bluetooth Device Connection
class BluetoothConstants {
  // Replace with your specific UUIDs
  static const String serviceUUID = "49535343-fe7d-4ae5-8fa9-9fafd205e455";
  static const String characteristicUUIDWrite = "49535343-8841-43f4-a8d4-ecbe34729bb3";
  static const String serviceUUIDForRead = "fee7";
  static const String characteristicUUIDRead = "fec9";

// Connected Bluetooth device
  static BluetoothDevice? connectedDevice;

  static BluetoothCharacteristic? characteristicForWrite;
  static BluetoothCharacteristic? characteristicForRead;
  static bool isConnected = false;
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

// Function to get the write characteristic
Future<BluetoothCharacteristic> getWriteCharacteristic(BluetoothDevice device) async {
  List<BluetoothService> services = await device.discoverServices();
  for (var service in services) {
    print(service.uuid.toString());
    if (service.uuid.toString() == BluetoothConstants.serviceUUID) {
      for (var characteristic in service.characteristics) {
        print(characteristic.uuid.toString());
        if (characteristic.uuid.toString() == BluetoothConstants.characteristicUUIDWrite) {
          device.requestMtu(500); // 请求 MTU

          return characteristic; // Return the write characteristic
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
