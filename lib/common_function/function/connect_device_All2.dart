import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../default/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/constants/global_variable.dart';
import '../../utility/local_storage/local_data.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDevice2All extends StatefulWidget {
  final String deviceName;
  const ConnectDevice2All({super.key, required this.deviceName});

  @override
  State<ConnectDevice2All> createState() => _ConnectDevice2AllState();
}

class _ConnectDevice2AllState extends State<ConnectDevice2All> {
  String? targetDeviceId;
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
    super.dispose();
  }

  Future<void> _startDeviceScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await BluetoothConstants.connectedDevice?.disconnect();
      await Future.delayed(Duration(seconds: 1));
      scanSubscription?.cancel();

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 7),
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

              if (result.device.remoteId.toString() == bluetoothAddress || scannedName == bluetoothAttenName) {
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
      await Future.delayed(const Duration(seconds: 7));

      if (!deviceFound) {
        setState(() => loading = false);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        await Future.delayed(const Duration(milliseconds: 200));
        _startQrScan();
      }
    } catch (e) {
      _startQrScan();
      setState(() => loading = false);
    }
  }

  Future<void> _startQrScan() async {
    loading = true;

    scannedResult = null;
    setState(() {});

    scannedResult = await FlutterBarcodeScanner.scanBarcode('#ff6666', 'Cancel', true, ScanMode.QR);
    targetDeviceId = scannedResult;

    _startDeviceScan();

    if (scannedResult == null) {
      setState(() => loading = false);
    }
  }

  void _onConnectPressed(BluetoothDevice device) async {
    await checkDevice(device);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
        IconButton(
          icon: Image.asset('assets/icons/refresh.png', width: 20.0, height: 20.0),
          onPressed: () {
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
    );
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    try {
      final deviceName = device.platformName.split('(BLE)').first.trim().toUpperCase();

      final thermalJson = await LocalData.getLocalData('thermalFullList');
      final dotJson = await LocalData.getLocalData('dotFullList');

      final List<dynamic> thermalModels = thermalJson != null ? json.decode(thermalJson) : [];
      final List<dynamic> dotModels = dotJson != null ? json.decode(dotJson) : [];

      final isThermalModel = thermalModels.any(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
      );
      final isDotModel = dotModels.any(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
      );

      if ((widget.deviceName.contains('thermalDevice') && !isThermalModel) ||
          (widget.deviceName.contains('dotDevice') && !isDotModel)) {
        //DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
        await _startQrScan();
        return;
      }

      if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
        await BluetoothConstants.connectedDevice!.disconnect();
        await Future.delayed(const Duration(seconds: 2));
      }

      await device.connect(timeout: const Duration(seconds: 10));
      BluetoothConstants.connectedDevice = device;

      await LocalData.saveLocalData(widget.deviceName, deviceName);

      final matchedModel = (widget.deviceName.contains('thermalDevice') ? thermalModels : dotModels).firstWhere(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
        orElse: () => {'sliderImageMark': 'A9999'},
      );

      await LocalData.saveLocalData('nativeFlag', matchedModel['sliderImageMark']);

      if (widget.deviceName.contains('thermalDeviceOnline')) {
        await LocalData.saveLocalData('thermalDeviceNameOnline', deviceName);
        await BluetoothConstants.connectedDevice!.disconnect();
      } else if (widget.deviceName.contains('thermalDevice')) {
        await LocalData.saveLocalData('thermalDeviceName', deviceName);
        await BluetoothConstants.connectedDevice!.disconnect();
      }

      if (widget.deviceName.contains('dotDevice')) {
        await LocalData.saveLocalData('dotMacAddress', device.remoteId.toString());
        await LocalData.saveLocalData('dotDeviceName', deviceName);
      }

      // 🔹 Update provider and close page
      context.thermalLabelPaperSizeProvider.initData();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      loading = false;
      // DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
      _startQrScan();
    }
  }
}
