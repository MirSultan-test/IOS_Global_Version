import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../power_bank/find_device_screen.dart';

class FaceBatteryStatus extends StatefulWidget {
  const FaceBatteryStatus({super.key});

  @override
  _FaceBatteryStatusState createState() => _FaceBatteryStatusState();
}

class _FaceBatteryStatusState extends State<FaceBatteryStatus>
    with WidgetsBindingObserver {
  List<int> ReadValue = [];
  int batteryPercentage = 0;
  bool loading = true;
  int Adc_Ref = 0;
  int BAT_ADC = 0;
  int ADC_Drop = 0;
  double voltage = 0;
  int retryCount = 0;
  static const int maxRetries = 3;
  String? password = "";
  bool isConnecting = false;
  Timer? reconnectionTimer;
  Timer? periodicUpdateTimer;
  String ReadPowerBank = "44";
  int tryConnectTimes = 0;
  bool _isPasswordVisible = false;
  bool btnLoading = false;

  //initialize form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  //password controller
  final TextEditingController passwordController = TextEditingController();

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
    // _startPeriodicUpdates();
    //await fetchAndSaveBatteryData();
  }

  Future<List<Map<String, dynamic>>> loadBatteryData(String modelName) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(modelName);

    if (data != null) {
      return List<Map<String, dynamic>>.from(json.decode(data));
    }
    return [];
  }

  // void _startPeriodicUpdates() {
  //   periodicUpdateTimer?.cancel();
  //   periodicUpdateTimer = Timer.periodic(periodicUpdateInterval, (timer) {
  //     if (mounted && !loading && BluetoothConstants.connectedDevice != null) {
  //       readAndCalculateBattery();
  //     }
  //   });
  // }

  @override
  void dispose() {
    _cleanupResources();
    disconnectAllBluetoothDevices();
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
    print('reconnectWithDelay called');
    reconnectionTimer?.cancel();
    reconnectionTimer = Timer(reconnectionDelay, () {
      if (mounted && !isConnecting) {
        startDeviceSearch();
      }
    });
  }

  Future<void> startDeviceSearch() async {
    if (isConnecting || !mounted) return;
    print("startDeviceSearch1");
    try {
      setState(() => isConnecting = true);

      final prefs = await SharedPreferences.getInstance();
      final savedDeviceId = FaceLocalData.adminMacId;
      // password = FaceLocalData.adminPassword;
      // print('previous Password: $password');
      // passwordController.text = password??"";

      if (savedDeviceId == null) {
        throw Exception('No saved device ID found');
      }
      print("startDeviceSearch2");

      // if (BluetoothConstants.connectedDevice != null) {
      //   await readAndCalculateBattery();
      //   return;
      // }

      await disconnectAllBluetoothDevices();
      await _startScanningForDevice(savedDeviceId);
    } catch (e) {
      if (mounted) {
        setState(() => isConnecting = false);
        reconnectWithDelay();
      }
    }
  }

  Future<void> disconnectAllBluetoothDevices() async {
    print('disconnectAllBluetoothDevices called');
    try {
      // Get all currently connected devices
      List<BluetoothDevice> connectedDevices =
          await FlutterBluePlus.connectedDevices;

      if (connectedDevices.isEmpty) {
        print("No connected devices found.");
        return;
      }

      for (BluetoothDevice device in connectedDevices) {
        try {
          BluetoothConnectionState connectionState =
              await device.connectionState.first;

          if (connectionState == BluetoothConnectionState.connected) {
            print(
                "Disconnecting from: ${device.platformName} (${device.remoteId})");
            await device.disconnect();
            print("Disconnected from: ${device.platformName}");
          } else {
            print("${device.platformName} is already disconnected.");
          }
        } catch (deviceError) {
          print(
              "Error disconnecting from ${device.platformName}: $deviceError");
        }
      }
    } catch (e) {
      print("Error while disconnecting devices: $e");
    }
  }

  //make function b7_18_a3_f8_53_b2 to b7:18:a3:f8:53:b2
  // String formatMacAddress(String macAddress) {
  //   return macAddress.replaceAll('_', ':').toUpperCase();
  // }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    print('startScanningforDevice called $savedDeviceId');
    // savedDeviceId = formatMacAddress(savedDeviceId);

    await FlutterBluePlus.stopScan();
    scanSubscription?.cancel();
    await Future.delayed(Duration(seconds: 1)); // More delay

    await FlutterBluePlus.startScan(timeout: connectionTimeout);
    print('Scanning started');

    bool isTryingToConnect = false;

    scanSubscription = FlutterBluePlus.scanResults.listen(
      (results) async {
        for (ScanResult result in results) {
          // print('searching: ${result.device.remoteId.toString()}');
          String deviceId = result.device.remoteId?.str ?? 'Unknown';

            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);
          print('battery : ${result.device.advName} mac : $deviceId');

          if (deviceId != 'Unknown') {
            deviceId = convertMacIdToUnderscoreFormat(deviceId);
          }
          // print('deviceId : $deviceId and savedId : ${savedDeviceId}');

          if (deviceId == savedDeviceId &&
              !isTryingToConnect) {
            isTryingToConnect = true;
            print('Matching device found: $savedDeviceId');

            await FlutterBluePlus.stopScan();
            scanSubscription?.cancel();
            await Future.delayed(Duration(seconds: 1));

            try {
              BluetoothConstants.connectedDevice = result.device;

              if (mounted) {
                await checkDevice(result.device,macId: FaceLocalData.adminMacId);
              }
            } catch (e) {
              print("Connection error: $e");
              if (mounted) {
                setState(() => isConnecting = false);
                reconnectWithDelay();
              }
            } finally {
              isTryingToConnect = false;
            }

            return;
          }
        }
      },
      onError: (error) {
        print("Scan error: $error");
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

  Future<void> checkDevice(BluetoothDevice device,{required String macId}) async {
    try {
      print("Try to Connect this macID : $macId");
      await device.connect(timeout: Duration(seconds: 5));
      print("Try to Connect this macID : $macId 2");

      BluetoothConstants.connectedDevice = device;

      await SendPasswordToLogin(device);
    } catch (e) {
      try{
        print("Try to Connect this macID : $macId");
        await device.connect(timeout: Duration(seconds: 5));
        print("Try to Connect this macID : $macId 2");

        BluetoothConstants.connectedDevice = device;

        await SendPasswordToLogin(device);
      }catch(e)
      {
        await device.disconnect();
        print('Device Connect Failed');
      }
    }
  }

  Future<void> SendPasswordToLogin(
      BluetoothDevice device) async {
    List<int>? nowPassword ;
    try {
      CustomAlertDialog()
          .showAlertCircular('${AppLocalizations.of(context)!.connecting}');
      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      BluetoothConstants.characteristicForWrite =
      await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead =
      await getReadCharacteristic(device);

      String NewDeviceEmail = "";
      List<int> newEmailBytes = utf8.encode(NewDeviceEmail);
      List<int> newDeviceCommandBytes = [
        0x1B, 0x0A, 0x02, 0x05, 0x53,
        00,00,00,00,00,00,
        ...newEmailBytes,  // Add email bytes here
        0x0A
      ];
      await BluetoothConstants.characteristicForWrite!.write(newDeviceCommandBytes);
      print('first hit: email: $NewDeviceEmail and bytes :$newDeviceCommandBytes');
      await Future.delayed(const Duration(milliseconds: 50));
      Navigator.pop(context);
      ReadValue = await BluetoothConstants.characteristicForRead!.read();

      int length = ReadValue.length;
      bool isNewDevice = length>1? ReadValue[length-1]==0&&ReadValue[length-2]==0?true:false:false;


      if(isNewDevice){
        nowPassword =await showPasswordDialog(context);
        if(nowPassword==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          return;
        }
        password = nowPassword?.map((t) => t.toString()).join();
        CustomAlertDialog()
            .showAlertCircular(AppLocalizations.of(context)!.loading);


        String email = LocalData.userEmail.toLowerCase();
        print('SetUp Device hit email: $email');

        List<int> emailBytes = utf8.encode(email);

        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x04, 0x53,
          ...nowPassword,
          ...emailBytes,  // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');
      }
      else
      {
        nowPassword =  await showSinglePasswordDialog(context);


        String email = LocalData.userEmail.toLowerCase();

        print('Device hit email: $email $nowPassword');
        if(nowPassword==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.youDoNotGivePassword}');
          return;
        }
        password = nowPassword?.map((t) => t.toString()).join();
        CustomAlertDialog()
            .showAlertCircular('${AppLocalizations.of(context)!.loading}');
        // Convert email to bytes
        List<int> emailBytes = utf8.encode(email);

        // Create command bytes
        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x05, 0x53,
          ...nowPassword,
          ...emailBytes,  // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(milliseconds: 100));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');


      }

      Navigator.pop(context);
      if ((ReadValue.length<7&&ReadValue.last==0)||(ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 0)) {
        
        // final  prefs = await SharedPreferences.getInstance();
        // prefs.setString('savedPasswordFace',password??FaceLocalData.adminPassword );
        // FaceLocalData.adminPassword = password??"";

        print('password right');
        await readAndCalculateBattery();
      } else if (ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 1) {
        await BluetoothConstants.connectedDevice!.disconnect();
        btnLoading = false;
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.youDontHavePermission}");
      } else if (ReadValue.length >= 7 && ReadValue[5] == 1 && ReadValue[6] == 0) {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        btnLoading = false;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
      } else {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        btnLoading = false;
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.invalidCredentials}");
      }

    } catch (e) {
      if(!mounted)
      {
        return;
      }
      setState(() {
        btnLoading = false;
      });
      Navigator.pop(context);
      DSnackBar.errorSnackBar(
        title: "${AppLocalizations.of(context)!.somethingWentWrong}",
      );
      await BluetoothConstants.connectedDevice!.disconnect();

    }


    await BluetoothConstants.connectedDevice!.disconnect();
    print('disConnect:tht');

  }

  Future<List<int>?> showPasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    TextEditingController confirmPasswordController = TextEditingController();
    bool _isPasswordVisible = false;
    bool _isConfirmPasswordVisible = false;

    return showDialog<List<int>>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                child: Text(
                  "${AppLocalizations.of(context)!.setPassword}",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          TextFormField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,       // only numbers
                              LengthLimitingTextInputFormatter(6),          // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)!.password}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Confirm Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !_isConfirmPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,       // only numbers
                              LengthLimitingTextInputFormatter(6),          // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)!.confirmPassword}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isConfirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.white,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // return null if cancelled
                        },
                        child: Text("${AppLocalizations.of(context)!.cancel}",style: TextStyle(color: DColors.primary),),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          if (passwordController.text ==
                              confirmPasswordController.text) {
                            List<int> now = passwordController.text
                                .split('')
                                .map((e) => int.parse(e))
                                .toList();

                            Navigator.pop(context, now); // return List<int>
                          } else {
                            DSnackBar.errorSnackBar(
                                title: AppLocalizations.of(context)!.mismatchedPassword);
                          }
                        },
                        child: Text("${AppLocalizations.of(context)!.save}"),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<List<int>?> showSinglePasswordDialog(BuildContext context) async{
    final formKey = GlobalKey<FormState>();
    // TextEditingController passwordController = TextEditingController();
    bool _isPasswordVisible = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                child: Text(
                  "Enter Password",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: Form(
                key: formKey,
                child: Container(
                  height: MediaQuery.of(context).size.height / 15,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_isPasswordVisible,
                        keyboardType: TextInputType.text,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,       // only numbers
                          LengthLimitingTextInputFormatter(6),          // max 6 digits
                        ],
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(10),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelText: "Password",
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.white,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // Cancel
                        },
                        child: Text("Cancel",style: TextStyle(color:DColors.primary),),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          List<int> now = passwordController.text
                              .split('')
                              .map((e) => int.parse(e))
                              .toList();

                          Navigator.pop(context, now);
                        },
                        child: Text("Login"),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }


  String convertMacIdToUnderscoreFormat(String macId) {
    return macId.toLowerCase().replaceAll(':', '_');
  }


  String getMacAddressFromManufacturerData(Map<int, List<int>> manuData) {
    if (manuData.isEmpty) {
      return "null";
    }

    final key = manuData.keys.first;
    final bytes = manuData[key];

    // print('key: $key and bytes : $bytes');
    if (bytes == null || bytes.length < 4) {  // Minimum 6 bytes for MAC
      return "null";
    }

    // Convert to continuous hex string (little-endian company ID)
    final companyId = key.toRadixString(16).padLeft(4, '0');
    final hexBytes = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    // Reconstruct full data (7d8f638468a4 format)
    final fullHex = '${companyId.substring(2)}${companyId.substring(0, 2)}$hexBytes';
    // print("fullHex :$fullHex");
    // Format as MAC address (take from index 2, then every 2 chars with _)
    if (fullHex.length < 12) {  // Need at least 6 bytes (12 hex chars)
      return "null";
    }

    final formattedData = <String>[];

    for (int i = 0; i < fullHex.length; i += 2) {
      if (i + 2 <= fullHex.length) {
        formattedData.add(fullHex.substring(i, i + 2));
      }
    }
    return formattedData.join('_');
  }



  Future<void> SendPasswordToConnect(
      BluetoothDevice device, List<int> passwordBytes) async {
    try {
      // Ensure the device is connected
      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      // Get write and read characteristics
      BluetoothConstants.characteristicForWrite =
          await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead =
          await getReadCharacteristic(device);
      // Construct the command and Store references globally
      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];
      // Write to the device
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      await Future.delayed(const Duration(seconds: 1));
      // Read response
      ReadValue = await BluetoothConstants.characteristicForRead!.read();
    } catch (e) {
      tryConnectTimes++;
      if (tryConnectTimes < 10) {
        // setState(() => loading = true);
        await Future.delayed(Duration(seconds: 1));
        await SendPasswordToConnect(device, passwordBytes);
        //_onConnectPressed(device);
      } else {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        //tryConnectTimes = 0;
        setState(() {});
      }
    }
  }

  Future<void> readAndCalculateBattery() async {
    if (!mounted) return;

    final deviceProvider =
        Provider.of<DeviceManagementProvider>(context, listen: false);
    try {
      final passwordBytes = password!.split('').map(int.parse).toList();
      final askCommandBytes = [
        0x1B,
        0x0B,
        0x0F,
        0x54,
        0x4D,
        0x0B,
        ...passwordBytes,
        0x0A
      ];

      await BluetoothConstants.characteristicForWrite!
          .write(askCommandBytes)
          .timeout(operationTimeout);
      await Future.delayed(Duration(seconds: 1));
      final dateValue = await BluetoothConstants.characteristicForRead!
          .read()
          .timeout(operationTimeout);

      // print('askCommardbyte: $askCommandBytes');
      print(askCommandBytes
          .map((b) => '0x${b.toRadixString(16).padLeft(2, '0').toUpperCase()}')
          .toList());

      print('password :${password}');
      // print('password :${passwordBytes}');
      // print("previous:$dateValue");
      print(dateValue
          .map((b) => '0x${b.toRadixString(16).padLeft(2, '0').toUpperCase()}')
          .toList());
      if (dateValue.length >= 29) {
        if (mounted) {
          int ReadPowerBankIndex = 8;

          if (dateValue[dateValue.length - 8].toInt() == 11) {
            print("1111111");
            print(ReadPowerBankIndex);
            ReadPowerBank = "44";
            ReadPowerBankIndex = 7;
          } else {
            print("222222");
            print(ReadPowerBankIndex);
            ReadPowerBank =
                convertIntToHex(dateValue[dateValue.length - 2]).toString();
            ReadPowerBankIndex = 8;
          }

          int center_ADC = combineHexParts(dateValue[31], dateValue[32]);

          print('center_ADC: $center_ADC');

          voltage = calculateNewBatteryVoltage(center_ADC);
          print('voltage $voltage');

          batteryPercentage = await calculateBatteryPercentage(voltage);
          int fromProv = deviceProvider.getPercentage(FaceLocalData.adminMacId);
          print('fromProv : ${fromProv}');
          batteryPercentage = min(batteryPercentage, fromProv);

          await deviceProvider.setPercentage(
              FaceLocalData.adminMacId, batteryPercentage);

          if (mounted) {
            setState(() {
              loading = false;
              isConnecting = false;
            });
          }

          print('batteryPercentage $batteryPercentage');
        }
      }
    } catch (e) {
      print('catch error startDeviceSearch: $e');
      isConnecting = false;
      BluetoothConstants.connectedDevice = null;
      await startDeviceSearch();
    }
  }

  int calculateBatteryPercentage(double voltage) {
    const double maxVoltage = 4.3;
    const double minVoltage = 3.3;
    if (voltage >= maxVoltage) return 100;
    if (voltage <= minVoltage) return 0;

    return ((voltage - minVoltage) / (maxVoltage - minVoltage) * 100).round();
  }

  // int convertBCDToDecimal(int high, int low) {
  //   return (high * 100) + low;
  // }
  //
  // double calculateVoltage(int batAdc, int acdDrop, int acdRef) {
  //   return 2.5 * 2 * ((batAdc - acdDrop) / (acdRef - acdDrop));
  // }

  int combineHexParts(int high, int low) {
    // Convert each part to 2-digit string with leading zeros
    String highStr = high.toRadixString(16).padLeft(2, '0');
    String lowStr = low.toRadixString(16).padLeft(2, '0');

    // Combine and parse back to int
    return int.parse(highStr + lowStr);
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

  // Future<int> calculateBatteryPercentage(double voltage) async {
  //   List<Map<String, dynamic >> data = await loadBatteryData(ReadPowerBank);
  //
  //
  //
  //
  //   if (data.isEmpty) return 0;
  //
  //   for (int i = 0; i < data.length - 1; i++) {
  //     var v1 = double.parse(data[i]['voltage'].toString());
  //     var v2 = double.parse(data[i + 1]['voltage'].toString());
  //     int p1 = int.parse(data[i]['battery_percentage'].toString());
  //     int p2 = int.parse(data[i + 1]['battery_percentage'].toString());
  //
  //     if (voltage <= v1 && voltage > v2) {
  //       double voltageRange = v1 - v2;
  //       double percentageRange = (p1 - p2).toDouble();
  //       double factor = (voltage - v2) / voltageRange;
  //       return (p2 + factor * percentageRange).round();
  //     }
  //   }
  //
  //   if (voltage >= double.parse(data.first['voltage'].toString())) return int.parse(data.first['battery_percentage'].toString());
  //   if (voltage <= double.parse(data.last['voltage'].toString())) return int.parse(data.last['battery_percentage'].toString());
  //
  //   return 0;
  // }

  double calculateNewBatteryVoltage(int adc) {
    const int maxADC = 679;
    const int minADC = 523;
    const double maxVoltage = 4.3;
    const double minVoltage = 3.3;

    if (adc <= minADC) return minVoltage;
    if (adc >= maxADC) return maxVoltage;

    return ((adc - minADC) / (maxADC - minADC)) * (maxVoltage - minVoltage) +
        minVoltage;
  }

  // Future<int> calculateBatteryPercentage(double voltage) async {
  //   List<Map<String, dynamic>> data = await loadBatteryData(ReadPowerBank);
  //
  //   if (data.isEmpty) return 0;
  //
  //   // Ensure data is sorted in descending order
  //   data.sort((a, b) => (double.tryParse(b['voltage'].toString()) ?? 0.0)
  //       .compareTo(double.tryParse(a['voltage'].toString()) ?? 0.0));
  //
  //   double firstVoltage =
  //       double.tryParse(data.first['voltage'].toString()) ?? 0.0;
  //   double lastVoltage =
  //       double.tryParse(data.last['voltage'].toString()) ?? 0.0;
  //   int firstPercentage =
  //       int.tryParse(data.first['battery_percentage'].toString()) ?? 100;
  //   int lastPercentage =
  //       int.tryParse(data.last['battery_percentage'].toString()) ?? 0;
  //
  //   // Boundary checks
  //   if (voltage >= firstVoltage) return firstPercentage;
  //   if (voltage <= lastVoltage) return lastPercentage;
  //
  //   // Interpolation logic
  //   for (int i = 0; i < data.length - 1; i++) {
  //     double v1 = double.tryParse(data[i]['voltage'].toString()) ?? 0.0;
  //     double v2 = double.tryParse(data[i + 1]['voltage'].toString()) ?? 0.0;
  //     int p1 = int.tryParse(data[i]['battery_percentage'].toString()) ?? 0;
  //     int p2 = int.tryParse(data[i + 1]['battery_percentage'].toString()) ?? 0;
  //
  //     if (voltage <= v1 && voltage > v2) {
  //       double voltageRange = v1 - v2;
  //       double percentageRange = (p1 - p2).toDouble();
  //       double factor = (voltage - v2) / voltageRange;
  //       return (p2 + factor * percentageRange).round();
  //     }
  //   }
  //
  //   return 0;
  // }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        print('willowCall');
        BluetoothConstants.connectedDevice?.disconnect();
        running = false;
        Navigator.pop(context);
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
                Navigator.pop(context);
              },
            ),
            title: Text(
              "Battery Percentage",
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
                            fontSize: 45.sp,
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
