import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../default/app_bar.dart';
import '../../utility/local_storage/local_data.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDeviceAll extends StatefulWidget {
  final String deviceName;
  final VoidCallback? onConnected;

  const ConnectDeviceAll({
    super.key,
    required this.deviceName,
    this.onConnected,
  });

  @override
  State<ConnectDeviceAll> createState() => _ConnectDeviceAllState();
}

class _ConnectDeviceAllState extends State<ConnectDeviceAll> {
  bool loading = false;
  List<String> allowedModels = [];

  Future<void> loadAllowedModels() async {
    String? jsonStr;
    if (widget.deviceName == 'thermalDevice') {
      jsonStr = await LocalData.getLocalData('thermalList');
    } else if (widget.deviceName == 'dotDevice') {
      jsonStr = await LocalData.getLocalData('dotList');
    }

    if (jsonStr != null) {
      final decoded = json.decode(jsonStr);
      allowedModels = List<String>.from(decoded);
    }
  }

  @override
  void initState() {
    super.initState();
    loadAllowedModels().then((_) => fetchAndStartScan(context));
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _onConnectPressed(BluetoothDevice device) async {
    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.waitingToConnect);
    });
    setState(() {
      loading = true;
    });
    await checkDevice(device);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
          StreamBuilder<bool>(
            stream: FlutterBluePlus.isScanning,
            builder: (context, snapshot) {
              bool isScanning = snapshot.data ?? false;
              return IconButton(
                icon: Image.asset('assets/icons/refresh.png', width: 20.0, height: 20.0),
                onPressed: () async {
                  if (isScanning) {
                    await FlutterBluePlus.stopScan();
                    await fetchAndStartScan(context);
                  } else {
                    await fetchAndStartScan(context);
                  }
                },
              );
            },
          ),
        ]),
        body: StreamBuilder<List<ScanResult>>(
            stream: FlutterBluePlus.scanResults,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting || snapshot.data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final filteredResults = snapshot.data!.where((result) {
                final name = result.device.platformName.toUpperCase().trim();
                return allowedModels.any((model) => name.startsWith(model.toUpperCase().trim()));
              }).toList();

              if (filteredResults.isEmpty) {
                return Center(child: Text(AppLocalizations.of(context)!.noDevicesFound));
              }

              return ListView.builder(
                itemCount: filteredResults.length,
                itemBuilder: (context, index) {
                  final result = filteredResults[index];
                  return Container(
                    margin: REdgeInsets.all(5),
                    padding: REdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    child: ListTile(
                      leading: widget.deviceName == 'thermalDevice'
                          ? Image.asset(
                              'assets/icons/printerIcon.png',
                              height: 24,
                              width: 24,
                              fit: BoxFit.contain,
                            )
                          : Image.asset(
                              'assets/home/dot.png',
                              height: 24,
                              width: 24,
                              fit: BoxFit.contain,
                            ),
                      title: Text(
                        result.device.platformName.isNotEmpty
                            ? result.device.platformName
                            : AppLocalizations.of(context)!.unknownDevice,
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        result.device.remoteId.toString(),
                        style: const TextStyle(
                          color: Colors.black87,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      dense: true,
                      trailing: GestureDetector(
                        onTap: () => !loading ? _onConnectPressed(result.device) : null,
                        child: Container(
                          height: MediaQuery.of(context).size.height / 20,
                          width: MediaQuery.of(context).size.width / 4.5,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)!.connect,
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
      ),
    );
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    try {
      if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
        await BluetoothConstants.connectedDevice!.disconnect();
        await Future.delayed(Duration(seconds: 2));
      }
      await device.connect(timeout: Duration(seconds: 10));

      BluetoothConstants.connectedDevice = device;
      var deviceName = BluetoothConstants.connectedDevice!.platformName.split('(BLE)').first.trim().substring(0);

      print(deviceName);

      final fullJson = await LocalData.getLocalData(
        widget.deviceName == 'thermalDevice' ? 'thermalFullList' : 'dotFullList',
      );

      if (fullJson != null) {
        final List<dynamic> models = json.decode(fullJson);

        final matchedModel = models.firstWhere(
          (e) => deviceName.toUpperCase().trim().startsWith((e['modelNo']?.toString().toUpperCase().trim() ?? '')),
          orElse: () => {'sliderImageMark': 'A9999'},
        );
        await LocalData.saveLocalData('nativeFlag', matchedModel['sliderImageMark']);
        context.productRepository.getSliderImage();
      }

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

      context.thermalLabelPaperSizeProvider.initData();
      if (mounted) {
        Navigator.pop(context);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => loading = false);
      Navigator.of(context).pop();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgainAfter);
    }
  }
}
