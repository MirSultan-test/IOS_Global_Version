import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../attendance_machine/utils/blu_constant.dart';
import '../bottom_nav_bar.dart';

import 'find_device_screen.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  _ActivitiesScreenState createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen>
    with WidgetsBindingObserver {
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
  String ReadPowerBank="44";

  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration operationTimeout = Duration(seconds: 5);
  static const Duration reconnectionDelay = Duration(seconds: 5);
  static const Duration periodicUpdateInterval = Duration(seconds: 30);

  StreamSubscription<List<ScanResult>>? scanSubscription;
  StreamSubscription<BluetoothAdapterState>? bluetoothStateSubscription;

  @override
  void initState() {
    super.initState();
    _initialize();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _initialize() async {
    startDeviceSearch();
    _startPeriodicUpdates();
    //await fetchAndSaveBatteryData();
  }

  // Future<void> fetchAndSaveBatteryData() async {
  //   try {
  //     final response = await http.get(Uri.parse('https://grozziieget.zjweiting.com:8033/tht/voltageDetails/44'));
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body)['data'];
  //
  //       final prefs = await SharedPreferences.getInstance();
  //       await prefs.setString('batteryData', json.encode(data));
  //
  //       print('Battery data saved');
  //     } else {
  //       throw Exception('Failed to load battery data');
  //     }
  //   } catch (e) {
  //     print('Error fetching battery data: $e');
  //   }
  // }

  Future<List<Map<String, dynamic >>> loadBatteryData(String modelName) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(modelName);

    if (data != null) {
      return List<Map<String, dynamic >>.from(json.decode(data));
    }
    return [];
  }

  void _startPeriodicUpdates() {
    periodicUpdateTimer?.cancel();
    periodicUpdateTimer = Timer.periodic(periodicUpdateInterval, (timer) {
      if (mounted && !loading && BluetoothConstants.connectedDevice != null) {
        readAndCalculateBattery();
      }
    });
  }

  @override
  void dispose() {
    _cleanupResources();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is minimized, disconnect Bluetooth
      running = false;
      BluetoothConstants.connectedDevice?.disconnect();
    }
  }

  void _cleanupResources() {
    scanSubscription?.cancel();
    bluetoothStateSubscription?.cancel();
    reconnectionTimer?.cancel();
    periodicUpdateTimer?.cancel();
    FlutterBluePlus.stopScan();
  }

  void reconnectWithDelay() {
    reconnectionTimer?.cancel();
    reconnectionTimer = Timer(reconnectionDelay, () {
      if (mounted && !isConnecting) {
        startDeviceSearch();
      }
    });
  }

  Future<void> startDeviceSearch() async {
    if (isConnecting || !mounted) return;

    try {
      setState(() => isConnecting = true);

      final prefs = await SharedPreferences.getInstance();
      final savedDeviceId = prefs.getString('connectedDeviceId');
      password = prefs.getString('savedPasswordPower');

      if (savedDeviceId == null) {
        throw Exception('No saved device ID found');
      }

      if (BluetoothConstants.connectedDevice != null) {
        await readAndCalculateBattery();
        return;
      }

      await _disconnectExistingDevice();
      await _startScanningForDevice(savedDeviceId);
    } catch (e) {
      if (mounted) {
        setState(() => isConnecting = false);
        reconnectWithDelay();
      }
    }
  }

  Future<void> _disconnectExistingDevice() async {
    try {
      await BluetoothConstants.connectedDevice
          ?.disconnect()
          .timeout(const Duration(seconds: 2));
    } catch (e) {}
  }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();
    scanSubscription?.cancel();

    await FlutterBluePlus.startScan(timeout: connectionTimeout);

    scanSubscription = FlutterBluePlus.scanResults.listen(
          (results) async {
        for (ScanResult result in results) {
          if (result.device.remoteId.toString() == savedDeviceId) {
            await FlutterBluePlus.stopScan();
            scanSubscription?.cancel();
            if (mounted) {
              await connectToDevice(result.device);
            }
            return;
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => isConnecting = false);
          reconnectWithDelay();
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
      await device
          .connect(timeout: connectionTimeout)
          .timeout(connectionTimeout);

      BluetoothConstants.connectedDevice = device;

      final characteristics = await Future.wait([
        getWriteCharacteristic(device).timeout(operationTimeout),
        getReadCharacteristic(device).timeout(operationTimeout),
      ]);

      BluetoothConstants.characteristicForWrite = characteristics[0];
      BluetoothConstants.characteristicForRead = characteristics[1];

      if (mounted) {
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
    if (!mounted) return;

    try {
      final passwordBytes = password!.split('').map(int.parse).toList();
      final askCommandBytes = [
        0x1B,
        0x0B,
        0x0F,
        0x50,
        0x42,
        0x0B,
        ...passwordBytes,
        0x0B,
        0x00,
        0x01,
        0x0A
      ];

      await BluetoothConstants.characteristicForWrite!
          .write(askCommandBytes)
          .timeout(operationTimeout);
      await Future.delayed(Duration(seconds: 1));
      final dateValue = await BluetoothConstants.characteristicForRead!
          .read()
          .timeout(operationTimeout);

      if (dateValue.length >= 29) {
        if (mounted) {
          print(dateValue);
          int ReadPowerBankIndex=8;
          //read powerbank version
          if(dateValue[dateValue.length - 8].toInt()==11)
          {
            print("1111111");
            print(ReadPowerBankIndex);
            ReadPowerBank="44";
            ReadPowerBankIndex=7;

          }
          else
          {
            print("222222");
            print(ReadPowerBankIndex);
            ReadPowerBank = convertIntToHex(dateValue[dateValue.length - 2]).toString();
            ReadPowerBankIndex=8;
          }




          setState(() async{
            Adc_Ref = convertBCDToDecimal(
              convertIntToHex(dateValue[dateValue.length - ReadPowerBankIndex]),
              convertIntToHex(dateValue[dateValue.length - (ReadPowerBankIndex-1)]),
            );

            BAT_ADC = convertBCDToDecimal(
              convertIntToHex(dateValue[dateValue.length - (ReadPowerBankIndex-2)]),
              convertIntToHex(dateValue[dateValue.length - (ReadPowerBankIndex-3)]),
            );

            ADC_Drop = convertBCDToDecimal(
              convertIntToHex(dateValue[dateValue.length - (ReadPowerBankIndex-4)]),
              convertIntToHex(dateValue[dateValue.length - (ReadPowerBankIndex-5)]),
            );

            voltage = calculateVoltage(BAT_ADC, ADC_Drop, Adc_Ref);

            print('voltage $voltage');
            //batteryPercentage = calculateBatteryPercentage(voltage);
            batteryPercentage = await calculateBatteryPercentage(voltage);

            loading = false;
            isConnecting = false;
          });
        }
      } else {
        throw Exception('Invalid data length');
      }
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

  // int calculateBatteryPercentage(double voltage) {
  //   List<double> voltages = [
  //     4.20,
  //     4.06,
  //     3.98,
  //     3.92,
  //     3.87,
  //     3.82,
  //     3.79,
  //     3.77,
  //     3.74,
  //     3.68,
  //     3.45,
  //     3.00
  //   ];
  //   List<int> percentages = [100, 90, 80, 70, 60, 50, 40, 30, 20, 10, 5, 0];
  //
  //   if (voltage >= voltages.first) return 100;
  //   if (voltage <= voltages.last) return 0;
  //
  //   for (int i = 0; i < voltages.length - 1; i++) {
  //     if (voltage <= voltages[i] && voltage > voltages[i + 1]) {
  //       double voltageRange = voltages[i] - voltages[i + 1];
  //       double percentageRange =
  //           (percentages[i] - percentages[i + 1]).toDouble();
  //       double factor = (voltage - voltages[i + 1]) / voltageRange;
  //       return (percentages[i + 1] + factor * percentageRange).round();
  //     }
  //   }
  //   return 0;
  // }

  Future<int> calculateBatteryPercentage(double voltage) async {
    List<Map<String, dynamic>> data = await loadBatteryData(ReadPowerBank);

    if (data.isEmpty) return 0;

    // Ensure data is sorted in descending order
    data.sort((a, b) => (double.tryParse(b['voltage'].toString()) ?? 0.0)
        .compareTo(double.tryParse(a['voltage'].toString()) ?? 0.0));

    double firstVoltage =
        double.tryParse(data.first['voltage'].toString()) ?? 0.0;
    double lastVoltage =
        double.tryParse(data.last['voltage'].toString()) ?? 0.0;
    int firstPercentage =
        int.tryParse(data.first['battery_percentage'].toString()) ?? 100;
    int lastPercentage =
        int.tryParse(data.last['battery_percentage'].toString()) ?? 0;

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
        BluetoothConstants.connectedDevice?.disconnect();
        running = false;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBar()),
        );
        return false;
      },
      child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () {
                BluetoothConstants.connectedDevice?.disconnect();
                running = false;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const BottomNavBar()),
                );
              },
            ),
            title: Text(
              AppLocalizations.of(context)!.activities,
              style: TextStyle(
                fontSize: 20.sp,
                color: Colors.black.withOpacity(0.6),
              ),
            ),
          ),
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
                  backgroundColor:
                  Theme.of(context).primaryColor.withOpacity(0.2),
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
