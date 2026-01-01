import 'dart:core';
import 'package:com.grozziie.printer/features/smart_dot_printer/s_dot_main.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../default/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/popup_dialog/alert_dialog.dart';

class ConnectDeviceSDot extends StatefulWidget {
  const ConnectDeviceSDot({super.key});

  @override
  State<ConnectDeviceSDot> createState() => _ConnectDeviceSDotState();
}

class _ConnectDeviceSDotState extends State<ConnectDeviceSDot> {
  bool loading = false;
  bool isFirst = false;
  @override
  void initState() {
    super.initState();
    fetchAndStartScan(context);
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _onConnectPressed(BluetoothDevice device) async {
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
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
          Navigator.pushNamed(context, RouteNames.mainScreen);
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
            } else if (snapshot.data!.isEmpty) {
              return Center(child: Text(AppLocalizations.of(context)!.noDevicesFound));
            } else {
              final filteredResults =
                  snapshot.data!.where((result) => result.device.platformName.contains('AtCar')).toList();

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
                      leading: Image.asset(
                        'assets/icons/att_icon.png',
                        width: 24.0,
                        height: 24.0,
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
                          decoration: BoxDecoration(
                              color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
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
            }
          },
        ),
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

      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristicForSDot(device);

      setState(() {
        loading = false;
      });
      BluetoothConstants.isConnected = true;

      var deviceName =
          BluetoothConstants.connectedDevice!.platformName.split('(BLE)').first.trim().substring(0);

      var mac = BluetoothConstants.connectedDevice!.remoteId;
      await LocalData.saveLocalData('sDotDevice', deviceName);
      await LocalData.saveLocalData('sDotMacAddress', mac.toString());
      await BluetoothConstants.connectedDevice!.disconnect();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SDotMain(),
        ),
      );
    } catch (e) {
      //reconnect();
      setState(() => loading = false);
      Navigator.pop(context);
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
      print("Error during Bluetooth connection: $e");
    }
  }
}
