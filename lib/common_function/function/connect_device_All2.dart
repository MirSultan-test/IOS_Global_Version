import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../default/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/local_storage/local_data.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDevice2All extends StatefulWidget {
  final String deviceName;
  final VoidCallback? onConnected;
  const ConnectDevice2All({
    super.key,
    required this.deviceName,
    this.onConnected,
  });

  @override
  State<ConnectDevice2All> createState() => _ConnectDevice2AllState();
}

class _ConnectDevice2AllState extends State<ConnectDevice2All> {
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
    controller.dispose();
    scanSubscription = null;
    super.dispose();
  }

  Future<void> _startDeviceScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await BluetoothConstants.connectedDevice?.disconnect();
      await Future.delayed(const Duration(milliseconds: 20));
      scanSubscription?.cancel();
      scanSubscription = null;

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 7));
      if (!mounted) return;
      bool deviceFound = false;
      List<String> parts = targetDeviceId!.split('\n');

      scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (var result in results) {
          if (targetDeviceId != null && parts.length > 1) {
            String bluetoothAddress = parts[1].trim();
            String bluetoothAttenName = parts[0].trim().split('(').first.trim();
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
      });

      await Future.delayed(const Duration(seconds: 7));

      if (!deviceFound) {
        safeSetState(() => loading = false);
        DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain,
        );
        await controller.stop();
        await Future.delayed(const Duration(milliseconds: 200));
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
        _startQrScan();
      }
    } catch (e) {
      safeSetState(() => loading = false);
    }
  }

  Future<void> _startQrScan() async {
    safeSetState(() => loading = true);
    scanSubscription?.cancel();
    scanSubscription = null;
    try {
      await controller.dispose();
    } catch (_) {}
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
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                  safeSetState(() => loading = false);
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
                  Navigator.of(context).pop();
                  safeSetState(() {
                    scannedResult = barcode.rawValue!;
                    targetDeviceId = scannedResult;
                  });
                  _startDeviceScan();
                }
              },
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    if (scannedResult == null) {
      safeSetState(() => loading = false);
    }
  }

  void _onConnectPressed(BluetoothDevice device) async {
    await checkDevice(device);
  }

  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          scanSubscription?.cancel();
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
        appBar: appBar5(
          AppLocalizations.of(context)!.connectDevice,
          context,
          actions: [
            IconButton(
              icon: Image.asset('assets/icons/refresh.png', width: 20, height: 20),
              onPressed: () {
                controller.stop();
                _startQrScan();
              },
            ),
          ],
        ),
        body: loading
            ? Center(
                child: CircularProgressIndicator(
                  color: Theme.of(context).primaryColor,
                ),
              )
            : const Center(child: SizedBox()),
      ),
    );
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    try {
      final deviceName = device.platformName.split('(BLE)').first.trim().toUpperCase();

      // 🔹 Load both model lists before connecting
      final thermalJson = await LocalData.getLocalData('thermalFullList');
      final dotJson = await LocalData.getLocalData('dotFullList');

      final List<dynamic> thermalModels = thermalJson != null ? json.decode(thermalJson) : [];
      final List<dynamic> dotModels = dotJson != null ? json.decode(dotJson) : [];

      // 🔹 Check match first (before connect)
      final isThermalModel = thermalModels.any(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
      );
      final isDotModel = dotModels.any(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
      );

      // 🔹 Reject mismatched device early (no connect)
      if ((widget.deviceName.contains('thermalDevice') && !isThermalModel) ||
          (widget.deviceName.contains('dotDevice') && !isDotModel)) {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
        _startQrScan();
        return;
      }

      // 🔹 Disconnect any previously connected device
      if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
        await BluetoothConstants.connectedDevice!.disconnect();
        await Future.delayed(const Duration(seconds: 2));
      }

      // ✅ Now safe to connect
      await device.connect(timeout: const Duration(seconds: 10));
      BluetoothConstants.connectedDevice = device;

      // 🔹 Save matched model info
      final matchedModel = (widget.deviceName.contains('thermalDevice') ? thermalModels : dotModels).firstWhere(
        (e) => deviceName.startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
        orElse: () => {'sliderImageMark': 'A9999'},
      );

      await LocalData.saveLocalData('nativeFlag', matchedModel['sliderImageMark']);
      context.productRepository.getSliderImage();

      if (widget.deviceName.contains('thermalDevice')) {
        await LocalData.saveLocalData('thermalMacAddress', device.remoteId.toString());
        await LocalData.saveLocalData('thermalDeviceName', deviceName);
        await LocalData.saveLocalData(widget.deviceName, deviceName);
        //await BluetoothConstants.connectedDevice!.disconnect();
        widget.onConnected?.call();
      }

      if (widget.deviceName.contains('dotDevice')) {
        await LocalData.saveLocalData('dotMacAddress', device.remoteId.toString());
        await LocalData.saveLocalData('dotDeviceName', deviceName);
        await LocalData.saveLocalData(widget.deviceName, deviceName);
        widget.onConnected?.call();
      }

      // 🔹 Update provider and close page
      context.thermalLabelPaperSizeProvider.initData();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      loading = false;
      controller.stop();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
      _startQrScan();
    }
  }
}
