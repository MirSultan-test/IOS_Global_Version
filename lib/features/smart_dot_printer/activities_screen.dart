import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../attendance_machine/utils/blu_constant.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/constants/colors.dart';
import '../bottom_nav_bar/view/bottom_nav_screen.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  _ActivitiesScreenState createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> with WidgetsBindingObserver {
  int batteryPercentage = 0;
  bool loading = true;
  int Adc_Ref = 0;
  int BAT_ADC = 0;
  int ADC_Drop = 0;
  double voltage = 0;
  int retryCount = 0;
  static const int maxRetries = 3;
  String? password = '000000';
  bool isConnecting = false;
  Timer? reconnectionTimer;
  Timer? periodicUpdateTimer;
  String ReadPowerBank = "44";

  StreamSubscription<List<ScanResult>>? scanSubscription;
  StreamSubscription<BluetoothAdapterState>? bluetoothStateSubscription;

  @override
  void initState() {
    super.initState();
    checkConnectionAndStart();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkConnectionAndStart(); // refresh when coming back
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> checkConnectionAndStart() async {
    if (BluetoothConstants.connectedDevice != null) {
      try {
        await readAndCalculateBattery(); // already connected, just read
      } catch (e) {
        BluetoothConstants.connectedDevice = null;
        startDeviceSearch(); // if reading fails, try scanning
      }
    } else {
      startDeviceSearch(); // not connected, search
    }
  }

  Future<List<Map<String, dynamic>>> loadBatteryData(String modelName) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(modelName);

    if (data != null) {
      return List<Map<String, dynamic>>.from(json.decode(data));
    }
    return [];
  }

  Future<void> startDeviceSearch() async {
    try {
      setState(() => isConnecting = true);
      final savedDeviceId = await LocalData.getLocalData('sDotMacAddress');
      await _startScanningForDevice(savedDeviceId);
    } catch (e) {
      if (mounted) {
        setState(() => isConnecting = false);
        reconnect();
      }
    }
  }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();
    scanSubscription?.cancel();

    await FlutterBluePlus.startScan();

    scanSubscription = FlutterBluePlus.scanResults.listen(
      (results) async {
        for (ScanResult result in results) {
          if (result.device.remoteId.toString() == savedDeviceId) {
            await FlutterBluePlus.stopScan();
            scanSubscription?.cancel();
            await connectToDevice(result.device);
            return;
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => isConnecting = false);
          reconnect();
        }
      },
      onDone: () {
        if (mounted) {
          setState(() => isConnecting = false);
        }
      },
    );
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
      print("dddddsccccc");
      if (mounted) {
        print("eeeedddd");
        await readAndCalculateBattery();
      }
    } catch (e) {
      if (retryCount < maxRetries && mounted) {
        retryCount++;
        setState(() {});
        await Future.delayed(const Duration(seconds: 1));
        await connectToDevice(device);
      } else {
        retryCount = 0;
        BluetoothConstants.connectedDevice = null;
        if (mounted) {
          setState(() {
            isConnecting = false;
          });
          startDeviceSearch();
        }
      }
    }
  }

  Future<void> readAndCalculateBattery() async {
    try {
      BluetoothConstants.characteristicForRead =
          await getReadCharacteristicForSDot(BluetoothConstants.connectedDevice!);
      await Future.delayed(Duration(seconds: 1));
      final dateValue = await BluetoothConstants.characteristicForRead!.read();
      print('adc $dateValue');
      List<int> numberBytes = dateValue.sublist(30, 44);
      String numberStr = String.fromCharCodes(numberBytes);

      List<int> groupedInts = [];
      for (int i = 0; i < numberStr.length; i += 2) {
        String part = numberStr.substring(i, i + 2);
        groupedInts.add(int.parse(part));
      }

      int adcRef = convertBCDToDecimal(groupedInts[0], groupedInts[1]);
      int batAdc = convertBCDToDecimal(groupedInts[2], groupedInts[3]);
      int adcDrop = convertBCDToDecimal(groupedInts[4], groupedInts[5]);

      double volt = calculateSmartDotVoltage(batAdc);
      int battery = await calculateBatteryPercentage(volt);

      setState(() {
        Adc_Ref = adcRef;
        BAT_ADC = batAdc;
        ADC_Drop = adcDrop;
        voltage = volt;
        batteryPercentage = battery;
        loading = false;
        isConnecting = false;
        ReadPowerBank = groupedInts[6] == 44 ? "44" : groupedInts[6].toString();
      });
    } catch (e) {
      isConnecting = false;
      BluetoothConstants.connectedDevice = null;
      await startDeviceSearch();
    }
  }

  int convertBCDToDecimal(int high, int low) {
    return (high * 100) + low;
  }

  double calculateVoltage(int batAdc, int acdDrop, int acdRef) {
    return 2.5 * 2 * ((batAdc - acdDrop) / (acdRef - acdDrop));
  }

  double calculateSmartDotVoltage(int batAdc) {
    return batAdc / 151 - 1.058;
  }

  Future<int> calculateBatteryPercentage(double voltage) async {
    List<Map<String, dynamic>> data = await loadBatteryData(ReadPowerBank);

    if (data.isEmpty) return 0;

    // Ensure data is sorted in descending order
    data.sort((a, b) => (double.tryParse(b['voltage'].toString()) ?? 0.0)
        .compareTo(double.tryParse(a['voltage'].toString()) ?? 0.0));

    double firstVoltage = double.tryParse(data.first['voltage'].toString()) ?? 0.0;
    double lastVoltage = double.tryParse(data.last['voltage'].toString()) ?? 0.0;
    int firstPercentage = int.tryParse(data.first['battery_percentage'].toString()) ?? 100;
    int lastPercentage = int.tryParse(data.last['battery_percentage'].toString()) ?? 0;

    // Boundary checks
    if (voltage >= firstVoltage) return firstPercentage;
    if (voltage <= lastVoltage) return lastPercentage;

    // Interpolation logic
    for (int i = 0; i < data.length - 1; i++) {
      double v1 = double.tryParse(data[i]['voltage'].toString()) ?? 0.0;
      double v2 = double.tryParse(data[i + 1]['voltage'].toString()) ?? 0.0;
      int p1 = int.tryParse(data[i]['battery_percentage'].toString()) ?? 0;
      int p2 = int.tryParse(data[i + 1]['battery_percentage'].toString()) ?? 0;

      if (voltage <= v1 && voltage > v2) {
        double voltageRange = v1 - v2;
        double percentageRange = (p1 - p2).toDouble();
        double factor = (voltage - v2) / voltageRange;
        return (p2 + factor * percentageRange).round();
      }
    }

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (BluetoothConstants.connectedDevice != null) {
          await BluetoothConstants.connectedDevice!.disconnect();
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
          appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.activities, onPress: () {
            if (BluetoothConstants.connectedDevice != null) {
              BluetoothConstants.connectedDevice!.disconnect();
              BluetoothConstants.connectedDevice = null;
            }
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
            );
          }),
          body: Center(
            child: !loading
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularPercentIndicator(
                        radius: 150.0,
                        lineWidth: 13.0,
                        animation: true,
                        percent: batteryPercentage.clamp(0, 100) / 100,
                        center: Text(
                          "$batteryPercentage%",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 60.0.sp,
                          ),
                        ),
                        circularStrokeCap: CircularStrokeCap.round,
                        progressColor: Theme.of(context).primaryColor,
                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                      ),
                    ],
                  )
                : Container(
                    margin: const EdgeInsets.all(20),
                    height: 300,
                    child: Lottie.asset('assets/animation/find.json'),
                  ),
          )),
    );
  }
}
