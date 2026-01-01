import 'dart:async';
import 'dart:math' as math;
import 'package:com.grozziie.printer/features/face_attendance_features/views/manual_connect_features/bluetooth_device_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class DeviceSearchScreen extends StatefulWidget {

  const DeviceSearchScreen({super.key});

  @override
  State<DeviceSearchScreen> createState() => _DeviceSearchScreenState();
}

class _DeviceSearchScreenState extends State<DeviceSearchScreen> {
  List<ScanResult> _scanResults = [];
  List<ScanResult> _filteredResults = [];
  bool _isScanning = false;
  Timer? _navigationTimer;


  @override
  void initState()  {
    // TODO: implement initState
    super.initState();
    _startScan();

    // Listen for scan status
    FlutterBluePlus.isScanning.listen((isScanning) {
      if(mounted) {
        setState(() {
          _isScanning = isScanning;
        });
      }
      print('isScanninglisten: $isScanning');
    });


    // Listen for scan results
    FlutterBluePlus.scanResults.listen((results) {
      if(mounted) {
        setState(() {
          _scanResults = results;
          // Filter results for devices with names starting with "Fengfeng"
          _filteredResults = results.where((result) {
            String deviceName = result.device.platformName;
            return deviceName.startsWith("Fengfeng");
          }).toList();
        });
      }
    }, onError: (e) {
      print("Scan error: $e");
    });




    if(mounted) {
      _navigationTimer =  Timer(Duration(seconds: 10), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => BluetoothDeviceList(scanResults: _filteredResults)),
        );
        return null;
      });
    }

  }
  @override
  void dispose() {

    _stopScan();
    _navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> _startScan() async {
    print('startScan');
    setState(() {
      _isScanning = true;
    });
    print('_isScanning : $_isScanning');

    try {
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
      );


    } catch (e) {
      print('Error starting scan: $e');
    }
  }

  Future<void> _stopScan() async {
    print('StopScan');
    _isScanning = false;

    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print('Error stopping scan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black54),
          onPressed: () {
            Navigator.pop(context);

          },
        ),
        title:  Text(
          '${AppLocalizations.of(context)?.findDevice}',
          style: TextStyle(

            color: Colors.black.withOpacity(0.6),
          ),
        ),
      ),
      body: Center(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              height: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Lottie.asset('assets/animation/find.json'),

                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.bluetooth_audio,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              _isScanning ? '${AppLocalizations.of(context)?.searchingForDevices}...' : '${AppLocalizations.of(context)?.searchComplete}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Text(
              '${_scanResults.length} ${AppLocalizations.of(context)?.devicesFound}',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}