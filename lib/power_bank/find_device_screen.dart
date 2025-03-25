import 'dart:async';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../attendance_machine/utils/blu_constant.dart';
import '../../default/toaster.dart';

bool running = false;

class FindDeviceScreen extends StatefulWidget {
  const FindDeviceScreen({Key? key}) : super(key: key);

  @override
  State<FindDeviceScreen> createState() => _FindDeviceScreenState();
}

class _FindDeviceScreenState extends State<FindDeviceScreen> with WidgetsBindingObserver {
  bool searching = true;
  bool deviceFound = false;
  bool musicGet = false;
  bool isConnecting = false;
  static StreamSubscription<List<ScanResult>>? scanSubscription;
  StreamSubscription<BluetoothAdapterState>? bluetoothStateSubscription;
  Timer? reconnectionTimer;

  int retryCount = 0;
  static const int maxRetries = 3;
  String? password = '000000';

  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration operationTimeout = Duration(seconds: 5);
  static const Duration reconnectionDelay = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _initialize();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _initialize() async {
    await monitorBluetoothState();
    startDeviceSearch();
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
    if (musicGet) {
      stopMusic();
    }
    scanSubscription?.cancel();
    bluetoothStateSubscription?.cancel();
    reconnectionTimer?.cancel();
    FlutterBluePlus.stopScan();
  }

  Future<void> monitorBluetoothState() async {
    try {
      final state = await FlutterBluePlus.adapterState.first.timeout(
        const Duration(seconds: 3),
        onTimeout: () => BluetoothAdapterState.unknown,
      );

      if (state != BluetoothAdapterState.on) {
        if (mounted) {
          Toaster.error(AppLocalizations.of(context)!.bluetoothIsOff);
          await _handleBluetoothOff();
        }
      }

      bluetoothStateSubscription = FlutterBluePlus.adapterState.listen(
        (state) async {
          if (state == BluetoothAdapterState.off) {
            if (mounted) {
              setState(() {
                searching = true;
                deviceFound = false;
                musicGet = false;
              });
              await _handleBluetoothOff();
            }
          } else if (state == BluetoothAdapterState.on && mounted && searching) {
            reconnectWithDelay();
          }
        },
        onError: (error) {
          print('Bluetooth state monitoring error: $error');
          reconnectWithDelay();
        },
      );
    } catch (e) {
      print('Bluetooth state setup error: $e');
      reconnectWithDelay();
    }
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
        if (mounted) {
          setState(() {
            searching = false;
            deviceFound = true;
          });
          await connectToDevice(BluetoothConstants.connectedDevice!);
          return;
        }
      }

      await _startScanningForDevice(savedDeviceId);
    } catch (e) {
      if (mounted) {
        setState(() {
          isConnecting = false;
          searching = true;
          deviceFound = false;
        });
      }
    }
  }

  Future<void> _handleBluetoothOff() async {
    try {
      await FlutterBluePlus.turnOn().timeout(
        const Duration(seconds: 3),
        onTimeout: () => throw TimeoutException('Bluetooth turn on timeout'),
      );
    } catch (e) {
      if (mounted) {
        Toaster.error(AppLocalizations.of(context)!.unableOpenBlue);
      }
    }
  }

  void reconnectWithDelay() {
    reconnectionTimer?.cancel();
    reconnectionTimer = Timer(reconnectionDelay, () {
      if (mounted && !isConnecting) {
        startDeviceSearch();
      }
    });
  }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();
    scanSubscription?.cancel();

    await FlutterBluePlus.startScan(timeout: connectionTimeout);

    scanSubscription = FlutterBluePlus.scanResults.listen(
      (results) async {
        for (ScanResult result in results) {
          if (result.device.remoteId.toString() == savedDeviceId && mounted) {
            await FlutterBluePlus.stopScan();
            scanSubscription?.cancel();

            setState(() {
              searching = false;
              deviceFound = true;
            });

            try {
              await result.device.connect(timeout: connectionTimeout).timeout(connectionTimeout);

              BluetoothConstants.connectedDevice = result.device;

              final characteristics = await Future.wait([
                getWriteCharacteristic(result.device).timeout(operationTimeout),
                getReadCharacteristic(result.device).timeout(operationTimeout),
              ]);

              BluetoothConstants.characteristicForWrite = characteristics[0];
              BluetoothConstants.characteristicForRead = characteristics[1];

              if (mounted) {
                await connectToDevice(result.device);
              }
            } catch (e) {
              if (mounted) {
                setState(() {
                  searching = true;
                  deviceFound = false;
                  isConnecting = false;
                });
                reconnectWithDelay();
              }
            }
            return;
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            isConnecting = false;
            searching = true;
            deviceFound = false;
          });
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
      final prefs = await SharedPreferences.getInstance();
      String tone = prefs.getString('ringtone') ?? 'Ringtone 01';
      if (!running) {
        await sendMidiCommand(tone);

        await Future.delayed(Duration(seconds: 2));
        print(running);
        final passwordBytes = password!.split('').map(int.parse).toList();
        final askCommandBytes = [0x1B, 0x0B, 0x0F, 0x50, 0x42, 0x0B, ...passwordBytes, 0x0B, 0x02, 0x01, 0x0A];

        await BluetoothConstants.characteristicForWrite!.write(askCommandBytes);

        if (mounted) {
          setState(() {
            musicGet = true;
            isConnecting = false;
          });
        }
      } else {
        await Future.delayed(Duration(seconds: 1));
        final passwordBytes = password!.split('').map(int.parse).toList();
        final askCommandBytes = [0x1B, 0x0B, 0x0F, 0x50, 0x42, 0x0B, ...passwordBytes, 0x0B, 0x02, 0x01, 0x0A];

        await BluetoothConstants.characteristicForWrite!.write(askCommandBytes);

        if (mounted) {
          setState(() {
            musicGet = true;
            isConnecting = false;
          });
        }
      }
    } catch (e) {
      if (retryCount < maxRetries && mounted) {
        retryCount++;
        setState(() => musicGet = false);
        await Future.delayed(const Duration(seconds: 1));
        await connectToDevice(device);
      } else {
        retryCount = 0;
        BluetoothConstants.connectedDevice = null;
        if (mounted) {
          setState(() {
            musicGet = false;
            searching = true;
            deviceFound = false;
            isConnecting = false;
          });
          await monitorBluetoothState();
          startDeviceSearch();
        }
      }
    }
  }

  Future<void> stopMusic() async {
    try {
      if (BluetoothConstants.characteristicForWrite != null) {
        final passwordBytes = password!.split('').map(int.parse).toList();
        final stopMusicCommand = [0x1B, 0x0B, 0x0F, 0x50, 0x42, 0x0B, ...passwordBytes, 0x0B, 0x00, 0x01, 0x0A];

        await BluetoothConstants.characteristicForWrite!.write(stopMusicCommand).timeout(operationTimeout);

        if (mounted) {
          setState(() {
            searching = false;
            deviceFound = false;
            musicGet = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          searching = true;
          deviceFound = false;
          musicGet = false;
        });
      }
    }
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
                MaterialPageRoute(builder: (context) => const BottomNavBar()),
              );
            },
          ),
          title: Text(
            AppLocalizations.of(context)!.findDevice,
            style: TextStyle(
              fontSize: 20.sp,
              color: Colors.black.withOpacity(0.6),
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (searching)
                Container(
                  margin: const EdgeInsets.all(20),
                  height: 300,
                  child: Lottie.asset('assets/animation/find.json'),
                ),
              if (!searching) Image.asset('assets/images/power_device.png', height: 300),
              const SizedBox(height: 20),
              if (searching)
                Text(
                  AppLocalizations.of(context)!.searchingYourDevice,
                  textAlign: TextAlign.center,
                ),
              if (!searching && deviceFound)
                Text(
                  AppLocalizations.of(context)!.deviceFound,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 40),
              if (searching)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(300, 50),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: () {
                    FlutterBluePlus.stopScan();
                    setState(() => searching = false);
                  },
                  child: Text(AppLocalizations.of(context)!.stop),
                ),
              if (!searching && deviceFound)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(300, 50),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: stopMusic,
                  child: Text(
                    musicGet
                        ? AppLocalizations.of(context)!.stopMusic
                        : AppLocalizations.of(context)!.waitingForPlayingMusic,
                  ),
                ),
              if (!searching && !deviceFound)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(300, 50),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: () {
                    setState(() => searching = true);
                    monitorBluetoothState();
                    startDeviceSearch();
                  },
                  child: Text(AppLocalizations.of(context)!.searchAgain),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> sendMidiCommand(String ringtone) async {
    List<int> commandBytes;

    switch (ringtone) {
      case 'Ringtone 01':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x0a,
          0x8c,
          0x01,
          0xf4,
          0x00,
          0x00,
          0x01,
          0xf4,
          0x80,
          0x1e,
          0x64,
          0x80,
          0xf0
        ];
        break;
      case 'Ringtone 02':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x05,
          0x26,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0x20,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0xE0,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0x20,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x05,
          0x26,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        break;
      case 'Ringtone 03':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0x93,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0xDB,
          0x02,
          0x58,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x02,
          0x93,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x80,
          0xf0
        ];
        break;
      case 'Ringtone 04':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0x58,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x72,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        break;
      case 'Ringtone 05':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x03,
          0x72,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0x58,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        break;
      case 'Ringtone 06':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0xBC,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x5C,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        break;
      default:
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0xBC,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x5C,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
    }

    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      await characteristic.write(commandBytes);

      running = true;
    } catch (e) {
      print(e.toString());
    }
  }
}
