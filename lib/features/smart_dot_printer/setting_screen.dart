import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../utility/constants/colors.dart';
import '../bottom_nav_bar/view/bottom_nav_screen.dart';

class SettingsScreenSDot extends StatefulWidget {
  const SettingsScreenSDot({super.key});

  @override
  State<SettingsScreenSDot> createState() => _SettingsScreenSDotState();
}

class _SettingsScreenSDotState extends State<SettingsScreenSDot> with WidgetsBindingObserver {
  String? name;
  String? macAddress;
  String softwere = '';

  @override
  void initState() {
    getData().then((_) {
      setState(() {});
    });
    super.initState();
  }

  Future<void> getData() async {
    name = await LocalData.getLocalData<String>('sDotDevice');
    macAddress = await LocalData.getLocalData<String>('sDotMacAddress');
    checkConnectionAndStart();
  }

  Future<void> checkConnectionAndStart() async {
    if (BluetoothConstants.connectedDevice != null) {
      try {
        await readAndCalculateBattery();
      } catch (e) {
        BluetoothConstants.connectedDevice = null;
        startDeviceSearch();
      }
    } else {
      startDeviceSearch();
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    if (!mounted) return;

    try {
      await device.connect();

      BluetoothConstants.connectedDevice = device;

      final characteristics = await Future.wait([
        getReadCharacteristic(device),
      ]);
      BluetoothConstants.characteristicForRead = characteristics[0];
      if (mounted) {
        await readAndCalculateBattery();
      }
    } catch (e) {
      //await connectToDevice(device);
    }
  }

  Future<void> readAndCalculateBattery() async {
    try {
      BluetoothConstants.characteristicForRead =
          await getReadCharacteristicForSDot(BluetoothConstants.connectedDevice!);
      await Future.delayed(Duration(seconds: 1));
      final dateValue = await BluetoothConstants.characteristicForRead!.read();
      String dataStr = String.fromCharCodes(dateValue);
      final regex = RegExp(r'Alke_(\d{14})');
      final match = regex.firstMatch(dataStr);

      if (match != null) {
        String version = match.group(1)!;

        String year = version.substring(0, 4);
        String month = version.substring(4, 6);
        String day = version.substring(6, 8);
        String hour = version.substring(8, 10);
        String minute = version.substring(10, 12);

        setState(() {
          softwere = "$year-$month-$day $hour:$minute";
        });
      } else {
        setState(() {
          softwere = 'Version not found';
        });
      }
    } catch (e) {
      BluetoothConstants.connectedDevice = null;
      await startDeviceSearch();
    }
  }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();

    await FlutterBluePlus.startScan();

    FlutterBluePlus.scanResults.listen(
      (results) async {
        for (ScanResult result in results) {
          if (result.device.remoteId.toString() == savedDeviceId) {
            await FlutterBluePlus.stopScan();
            await connectToDevice(result.device);
            return;
          }
        }
      },
    );
  }

  Future<void> startDeviceSearch() async {
    try {
      final savedDeviceId = await LocalData.getLocalData('sDotMacAddress');
      await _startScanningForDevice(savedDeviceId);
    } catch (e) {}
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (BluetoothConstants.connectedDevice != null) {
          BluetoothConstants.connectedDevice!.disconnect();
          BluetoothConstants.connectedDevice = null;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.settings, onPress: () {
          if (BluetoothConstants.connectedDevice != null) {
            BluetoothConstants.connectedDevice!.disconnect();
            BluetoothConstants.connectedDevice = null;
          }
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
          );
        }),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: REdgeInsets.all(20),
                  height: 200.h,
                  child: Image.asset('assets/home/smart_dot_big.png'),
                ),
              ),
              Padding(
                padding: REdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.deviceDetails,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Divider(thickness: 2),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.deviceName),
                      subtitle: name != null ? Text(name!) : Text(AppLocalizations.of(context)!.searching),
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.bluetoothAddress),
                      subtitle: macAddress != null
                          ? Text(macAddress!)
                          : Text(AppLocalizations.of(context)!.searching),
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.softwareVersionDate),
                      subtitle:
                          softwere != '' ? Text(softwere) : Text(AppLocalizations.of(context)!.searching),
                    ),
                    // ListTile(
                    //   title: Text(
                    //       AppLocalizations.of(context)!.hardwareVersionDate),
                    //   subtitle: hardwere != ''
                    //       ? Text(hardwere)
                    //       : Text(AppLocalizations.of(context)!.searching),
                    // ),
                  ],
                ),
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Container(
            color: Colors.transparent,
            child: Row(
              children: [
                Flexible(
                  child: Padding(
                    padding: REdgeInsets.symmetric(horizontal: 12),
                    child: CancelButton(
                      height: 44.h,
                      tittle: AppLocalizations.of(context)!.removeDevice,
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        if (BluetoothConstants.connectedDevice != null) {
                          await BluetoothConstants.connectedDevice!.disconnect();
                          BluetoothConstants.isConnected = false;
                          BluetoothConstants.connectedDevice = null;
                        }
                        await prefs.remove('sDotDevice');
                        await prefs.remove('sDotMacAddress');
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
