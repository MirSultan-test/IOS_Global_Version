import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/smart_dot_printer/s_dot_main.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../default/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDevice2SDot extends StatefulWidget {
  const ConnectDevice2SDot({super.key});

  @override
  State<ConnectDevice2SDot> createState() => _ConnectDevice2SDotState();
}

class _ConnectDevice2SDotState extends State<ConnectDevice2SDot> {
  String? targetDeviceId;
  MobileScannerController controller = MobileScannerController();
  String? scannedResult;
  bool loading = false;
  StreamSubscription? scanSubscription;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQrScan();
    });
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    scanSubscription?.cancel();
    controller.dispose(); // Proper disposal of the controller
    super.dispose();
  }

  Future<void> _startDeviceScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await BluetoothConstants.connectedDevice?.disconnect();
      await Future.delayed(Duration(seconds: 1));
      scanSubscription?.cancel();

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 4),
        androidUsesFineLocation: true,
      );

      bool deviceFound = false;
      List<String> parts = targetDeviceId!.split('\n');

      scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (var result in results) {
          if (targetDeviceId != null) {
            if (parts.length > 1) {
              String bluetoothAddress = parts[1].trim();
              String bluetoothAttenName = parts[0].trim();
              bluetoothAttenName = bluetoothAttenName.split('(').first.trim();
              String scannedName = result.device.platformName.toString().split('(').first.trim();

              if (result.device.remoteId.toString() == bluetoothAddress ||
                  scannedName == bluetoothAttenName) {
                deviceFound = true;
                FlutterBluePlus.stopScan();
                scanSubscription?.cancel();
                _onConnectPressed(result.device);
                break;
              }
            }
          }
        }
      });

      // Wait for scan timeout
      await Future.delayed(const Duration(seconds: 5));

      if (!deviceFound) {
        setState(() => loading = false);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        controller.stop();
        await Future.delayed(const Duration(milliseconds: 200));
        _startQrScan();
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _startQrScan() async {
    setState(() => loading = true);
    scannedResult = null;

    // Reset the controller to ensure a fresh scan
    controller = MobileScannerController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.scan),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() => loading = false); // Stop loading on close
                },
              ),
            ],
          ),
          content: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) async {
                final barcode = capture.barcodes.isNotEmpty ? capture.barcodes.first : null;
                if (barcode != null && barcode.rawValue != null) {
                  Navigator.of(context).pop(); // Close the dialog on success

                  setState(() {
                    scannedResult = barcode.rawValue!;
                    targetDeviceId = scannedResult;
                  });
                  _startDeviceScan(); // Start Bluetooth scan after QR
                }
              },
            ),
          ),
        );
      },
    );

    // Handle case where no result is scanned
    if (scannedResult == null) {
      setState(() => loading = false);
    }
  }

  void _onConnectPressed(BluetoothDevice device) async {
    await checkDevice(device);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
        appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
          IconButton(
            icon: Image.asset(
              'assets/icons/refresh.png',
              width: 20.0,
              height: 20.0,
            ),
            onPressed: () {
              controller.stop();
              _startQrScan();
            },
          ),
        ]),
        body: loading
            ? Center(
                child: CircularProgressIndicator(
                  color: Theme.of(context).primaryColor,
                ),
              )
            : Center(
                child: Container(),
              ),
      ),
    );
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    await Future.delayed(Duration(seconds: 1));
    device.connect().then((_) async {
      BluetoothConstants.connectedDevice = device;

      try {
        BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
        BluetoothConstants.characteristicForRead = await getReadCharacteristicForSDot(device);
        BluetoothConstants.isConnected = true;
        var deviceName =
            BluetoothConstants.connectedDevice!.platformName.split('(BLE)').first.trim().substring(0);
        var mac = BluetoothConstants.connectedDevice!.remoteId;
        await LocalData.saveLocalData('sDotDevice', deviceName);
        await LocalData.saveLocalData('sDotMacAddress', mac.toString());
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SDotMain(),
          ),
        );
      } catch (e) {
        //reconnect();
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
      }
    });
  }
}
