import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/device_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/home_page_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/device_management_features/country_Specific_Factory_Settings.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../common_function/style/button/cancel_button.dart';
import '../../../../common_function/style/button/primary_button.dart';
import '../../../../default/app_bar.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../database/all_attendance_database.dart';
import '../../localData/face_localdata.dart';
import '../../models/leave_application.dart';
import '../../models/notification_model.dart';
import '../../models/permissionDialogAction.dart';
import '../../provider/admin_management_provider.dart';
import '../../provider/admin_navigation_provider.dart';
import '../../provider/daily_attendance_provider.dart';
import '../../provider/device_management_provider.dart';
import '../../provider/employee_provider.dart';
import '../../provider/leave_application_provider.dart';
import '../../provider/task_provider.dart';
import '../../provider/time_provider.dart';
import '../../services/admin_login_service.dart';

class ConnectDeviceManualFaceAttendance extends StatefulWidget {
  final bool? fromAddAnotherDevice;
  const ConnectDeviceManualFaceAttendance({super.key, this.fromAddAnotherDevice});

  @override
  State<ConnectDeviceManualFaceAttendance> createState() => _ConnectDeviceManualFaceAttendanceState();
}

class _ConnectDeviceManualFaceAttendanceState extends State<ConnectDeviceManualFaceAttendance> {
  final adminloginservice = AdminLoginService();
  final passwordController = TextEditingController();
  bool loading = false;
  var tryConnectTimes = 0;
  int _seconds = 99;
  Timer? _timer;
  bool startCountDown = false;
  // String? powerBankName;
  List<ScanResult> searchResults = [];
  String searchByKey = "iF01";
  //  String searchByKey = "";
  bool isLoading = false;
  final List<ScanResult> _scanResults = [];
  bool isFirstCome = true;
  bool isSearching = false;
  List<int> ReadValue = [];
  late DeviceModel deviceModel;
  bool btnLoading = false;

  @override
  void initState() {
    RememberPasswordSet();
    super.initState();

    fetchAndStartScan();
  }

  Future<void> RememberPasswordSet() async {
    await Permission.bluetoothScan.request();
    await Permission.location.request();
    final prefs = await SharedPreferences.getInstance();
    String? rememberPassword = await prefs.getString('savedPasswordFace');
    if (rememberPassword != null) passwordController.text = rememberPassword;
  }

  @override
  void dispose() {
    _scanResults.clear();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> fetchAndStartScan() async {
    if (isSearching) return;
    final granted = await _ensureBluetoothPermissions();
    if (!granted) {
      return;
    }

    // proceed with scanning
    isSearching = true;
    _scanResults.clear();
    setState(() {});

    // show searching dialog
    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular("Searching...");
    });

    final subscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        if (!result.device.platformName
            .toUpperCase()
            .contains(searchByKey.toUpperCase())) continue;

        if (_scanResults.any((scanResult) =>
        scanResult.device.platformName == result.device.platformName)) continue;

        if (!mounted) return;

        setState(() {
          _scanResults.add(result);
        });
      }
    });

    try {
      await FlutterBluePlus.startScan(timeout: Duration(seconds: 5));
      await Future.delayed(Duration(seconds: 6));
    } catch (e) {
      // handle scan start error if needed
    } finally {
      await FlutterBluePlus.stopScan();
      await subscription.cancel();
      if (mounted) Navigator.pop(context);
      isSearching = false;
    }
  }


  Future<bool> _ensureBluetoothPermissions() async {

    final List<Permission> required = <Permission>[
      // ANDROID-only permissions (iOS ignores these safely)
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetooth,


      Permission.locationWhenInUse,
    ];


    if (Platform.isIOS) {
      required.clear();
      required.add(Permission.bluetooth);


    }

    while (true) {
      final Map<Permission, PermissionStatus> statuses = await required.request();

      final bool allGranted = statuses.values.every((s) =>
      s.isGranted ||
          s.isLimited // does not apply to Bluetooth but harmless
      );

      if (allGranted) return true;

      final bool hasPermanentlyDenied =
      statuses.values.any((s) => s.isPermanentlyDenied || s.isRestricted);

      final action = await showDialog<PermissionDialogAction>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Permissions required'),
          content: Text(
            hasPermanentlyDenied
                ? AppLocalizations.of(context)!.permanentlyDenied
                : AppLocalizations.of(context)!.temporaryDenied,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(PermissionDialogAction.cancel),
              child:  Text('${AppLocalizations.of(context)?.cancel}'),
            ),
            if (hasPermanentlyDenied)
              TextButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(PermissionDialogAction.settings),
                child:  Text('${AppLocalizations.of(context)?.openSettings}'),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(PermissionDialogAction.retry),
              child:  Text('${AppLocalizations.of(context)?.retry}'),
            ),
          ],
        ),
      );

      if (action == null || action == PermissionDialogAction.cancel) {
        return false;
      } else if (action == PermissionDialogAction.settings) {
        await openAppSettings();
        continue;
      } else if (action == PermissionDialogAction.retry) {
        continue;
      } else {
        return false;
      }
    }
  }






//   Future<void> fetchAndStartScan() async {
//     if (isSearching) {
//       debugPrint("Already scanning. Please wait for the current scan to finish.");
//       return;
//     }
//
//     isSearching = true;
//     _scanResults.clear();
//     setState(() {});
//
//     // Wait for the widget tree to settle before showing the dialog
//     Future.delayed(Duration.zero, () {
//       CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.searching);
//     });
// // print('starting bluetooth ${widget.fromAddAnotherDevice}');
//     try {
//       print('startScan');
//       FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
//       print('startScan2');
//
//       FlutterBluePlus.scanResults.listen((results) {
//         // print('startScan3');
//
//         for (ScanResult result in results) {
//           final device = result.device;
//           final adv = result.advertisementData;
//           // print('--- Device found ---');
//           // print('Device ID: ${device.id}');
//           print('Platform Name: ${device.advName}');
//           String nowMacfromManufacture = getMacAddressFromManufacturerData(adv.manufacturerData);
//           // print('nowMacIdFromManufacture  : $nowMacfromManufacture');
//
//           if (!result.device.platformName.toUpperCase().contains(searchByKey.toUpperCase())) {
//             continue;
//           }
//           bool deviceExists =
//               _scanResults.any((scanResult) => scanResult.device.platformName == result.device.platformName);
//
//           if (!deviceExists) {
//             if (!mounted) {
//               return;
//             }
//             setState(() {
//               _scanResults.add(result);
//               DSnackBar.successSnackBar(title: "${result.device.advName} found");
//             });
//             print('nowMacIdFromManufacture : $nowMacfromManufacture');
//           }
//         }
//       });
//
//       await Future.delayed(const Duration(seconds: 6), () {
//         FlutterBluePlus.stopScan();
//         debugPrint("Scan stopped.");
//       });
//
//       await Future.delayed(const Duration(seconds: 3));
//
//       debugPrint("Close all scan");
//       Navigator.pop(context);
//
//       print('_scanResult: $_scanResults');
//       isSearching = false;
//     } catch (e) {
//       debugPrint("Error: $e");
//     }
//   }

  String getMacAddressFromManufacturerData(Map<int, List<int>> manuData) {
    if (manuData.isEmpty) {
      return "null";
    }

    final key = manuData.keys.first;
    final bytes = manuData[key];

    // print('key: $key and bytes : $bytes');
    if (bytes == null || bytes.length < 4) {
      // Minimum 6 bytes for MAC
      return "null";
    }

    // Convert to continuous hex string (little-endian company ID)
    final companyId = key.toRadixString(16).padLeft(4, '0');
    final hexBytes = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    // Reconstruct full data (7d8f638468a4 format)
    final fullHex = '${companyId.substring(2)}${companyId.substring(0, 2)}$hexBytes';
    // print("fullHex :$fullHex");
    // Format as MAC address (take from index 2, then every 2 chars with _)
    if (fullHex.length < 12) {
      // Need at least 6 bytes (12 hex chars)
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
        IconButton(
            onPressed: () async {
              await searchDialog((filteredList) {
                setState(() {
                  searchResults = filteredList;
                  // debugPrint('filteredList: $filteredList');
                });
              });
            },
            icon: const Icon(
              CupertinoIcons.search,
              color: Colors.black,
            )),
        IconButton(
            icon: Image.asset('assets/icons/refresh.png', width: 20.0, height: 20.0),
            onPressed: () async {
              loading = true;
              setState(() {});

              // _scanResults.clear();
              await fetchAndStartScan();

              loading = false;
              setState(() {});
            }),
      ]),
      body: loading
          ? Center(
              child: Container(
              margin: const EdgeInsets.all(20),
              height: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Lottie.asset('assets/animation/find.json'),
                  if (startCountDown)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: startCountDown
                            ? Text(
                                '$_seconds',
                                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                              )
                            : SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ))
          : _scanResults.isNotEmpty
              ? ListView.builder(
                  itemCount: _scanResults.length,
                  itemBuilder: (context, index) {
                    final result = _scanResults[index];
                    final deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);
                    String deviceName = result.device.platformName;

                    return Container(
                      margin: const EdgeInsets.all(10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: ListTile(
                        leading: Image.asset(DIcons.face_at_machine_png, width: 30.h, height: 30.w),
                        title: Text(
                          deviceName.isNotEmpty ? deviceName : AppLocalizations.of(context)!.unknownDevice,
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12.sp),
                        ),
                        // subtitle: Text(
                        //   deviceId.toUpperCase(),
                        //   style: const TextStyle(
                        //       color: Colors.black87,
                        //       overflow: TextOverflow.ellipsis),
                        // ),
                        // subtitle: Text('Test'),
                        dense: true,
                        trailing: GestureDetector(
                          onTap: () => !loading ? _onConnectPressedFirst(result.device, macId: deviceId) : null,
                          child: Container(
                            height: MediaQuery.of(context).size.height / 20,
                            width: MediaQuery.of(context).size.width / 4.5,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xffF2F5F7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                AppLocalizations.of(context)!.connect,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Center(child: Text(AppLocalizations.of(context)!.noDevicesFound)),
    );
  }

  Future<bool> callApiForCreatingGroup(DeviceModel deviceModel) async {
    return await adminloginservice.callApiForCreatingGroupWithDeviceMacId(deviceModel);
  }

  void _onConnectPressedFirst(BluetoothDevice device, {required String macId}) async {
    setState(() => loading = true); // Start loading
    try {
      _startCountdown();
      await checkDevice(device, macId: macId);
    } catch (e) {
      await device.disconnect();
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => loading = false); // Stop loading
      }
    }
  }

  Future<void> checkDevice(BluetoothDevice device, {required String macId}) async {
    try {
      print("Try to Connect this macID : $macId");
      await device.connect(timeout: Duration(seconds: 5));
      print("Try to Connect this macID : $macId 2");

      BluetoothConstants.connectedDevice = device;
      add_data_to_map(device, macId: macId);
      _timer?.cancel();
      startCountDown = false;
      loading = false;
      setState(() {});
      await SendPasswordToLogin(device);
    } catch (e) {
      try {
        print("Try to Connect this macID : $macId");
        await device.connect(timeout: Duration(seconds: 5));
        print("Try to Connect this macID : $macId 2");

        BluetoothConstants.connectedDevice = device;
        add_data_to_map(device, macId: macId);
        _timer?.cancel();
        startCountDown = false;
        loading = false;
        setState(() {});
        await SendPasswordToLogin(device);
      } catch (e) {
        await device.disconnect();
        print('Device Connect Failed');
      }
    }
  }

  Future<void> SendPasswordToLogin(BluetoothDevice device) async {
    List<int>? nowPassword;
    try {
      CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)?.connecting}');
      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      String NewDeviceEmail = "";
      List<int> newEmailBytes = utf8.encode(NewDeviceEmail);
      List<int> newDeviceCommandBytes = [
        0x1B, 0x0A, 0x02, 0x05, 0x53,
        00, 00, 00, 00, 00, 00,
        ...newEmailBytes, // Add email bytes here
        0x0A
      ];
      await BluetoothConstants.characteristicForWrite!.write(newDeviceCommandBytes);
      // print('first hit: email: $NewDeviceEmail and bytes :$newDeviceCommandBytes');
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pop(context);
      ReadValue = await BluetoothConstants.characteristicForRead!.read();

      print('first Response : ${ReadValue}');
      int length = ReadValue.length;
      bool isNewDevice = length > 1
          ? ReadValue[length - 1] == 0 && ReadValue[length - 2] == 0
              ? true
              : false
          : false;

      if (isNewDevice) {
        nowPassword = await showPasswordDialog(context);
        if (nowPassword == null) {
          await BluetoothConstants.connectedDevice!.disconnect();
          return;
        }
        CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)?.loading}');
        String savePassword = nowPassword!.map((t) => t.toString()).join();

        FaceLocalData.addDeviceCredential(deviceModel.macAddress??"", savePassword);

        String email = LocalData.userEmail.toLowerCase();
        print('SetUp Device hit email: $email');

        List<int> emailBytes = utf8.encode(email);

        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x04, 0x53,
          ...nowPassword,
          ...emailBytes, // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');
      } else {
        nowPassword = await showSinglePasswordDialog(context);
        String email = LocalData.userEmail.toLowerCase();
        print('Device hit email: $email $nowPassword');
        if (nowPassword == null) {
          await BluetoothConstants.connectedDevice!.disconnect();
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)?.youDoNotGivePassword}');
          return;
        }
        CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)?.loading}');
        // Convert email to bytes
        List<int> emailBytes = utf8.encode(email);

        // Create command bytes
        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x05, 0x53,
          ...nowPassword,
          ...emailBytes, // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');
      }

      if ((ReadValue.length < 7 && ReadValue.last == 0) ||
          (ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 0)) {
        final dbHelper = faceDatabaseHelper();

        await disconnectAllBluetoothDevices();
        bool groupCreated = await callApiForCreatingGroup(deviceModel);

        if (groupCreated) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('savedPasswordFace', passwordController.text);
          await prefs.setString('connectedDeviceIdFace', BluetoothConstants.connectedDevice!.remoteId.toString());

          LocalData.facePassword = passwordController.text;
          BluetoothConstants.isConnected = true;

          //face local data
          FaceLocalData.adminRemember = true;
          FaceLocalData.adminId = LocalData.userId;
          FaceLocalData.adminName = LocalData.userName;
          FaceLocalData.adminMacId = deviceModel.macAddress!;
          // FaceLocalData.adminPassword = nowPassword.map((i) => i.toString()).join('');
          await dbHelper.ensureMacIdInitialized(FaceLocalData.adminMacId);
          await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);

          if (widget.fromAddAnotherDevice != null) {
            await prefs.setBool('firstTime', false);
          }

          await FaceLocalData.saveAdminData();
          // print('saveLocal1');

          if (widget.fromAddAnotherDevice == null) {
            try {
              await initializeAllProviders(context);
            } catch (e) {
              await FaceLocalData.resetAdmin();
              return;
              print('initialize problem');
            }

            print('saveLocal2');

            Navigator.pop(context);

            print('saveLocal3');

            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ShowCaseWidget(
                    builder: (context) => AdminNavigationPage(),
                  ),
                ));
          } else {
            // Navigator.pop(context);

            await pushToAdminNavigationPage(context);
            _connectToEmployeeSyncWebSocket();

            Navigator.pop(context);
            Navigator.pop(context);
          }
        } else {
          Navigator.pop(context);
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.pleaseCheckYourNetworkConnection}");
        }
      } else if (ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 1) {
        await BluetoothConstants.connectedDevice!.disconnect();
        btnLoading = false;
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.youDontHavePermission}");
      } else if (ReadValue.length >= 7 && ReadValue[5] == 1 && ReadValue[6] == 0) {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        btnLoading = false;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
      } else {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        btnLoading = false;
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.invalidCredentials}");
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        btnLoading = false;
      });
      Navigator.pop(context);
      DSnackBar.errorSnackBar(
        title: "${AppLocalizations.of(context)?.somethingWentWrong}",
      );
    } finally {
      await BluetoothConstants.connectedDevice!.disconnect();
      btnLoading = false;
      if (widget.fromAddAnotherDevice == null) {
        if (!mounted) return;
        setState(() {
          btnLoading = false;
        });
      }
    }

    await BluetoothConstants.connectedDevice!.disconnect();
    print('disConnect:tht');
  }

  Future<void> _connectToEmployeeSyncWebSocket() async {
    if (!mounted) return;

    final provider = Provider.of<AdminNavigationProvider>(context, listen: false);

    // Register a handler to process received notifications
    provider.setEmployeeListSyncHandler((message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);

      // if (mounted) {
      //   showSuccessPopup(model.content ?? "No body", model.title ?? "No Title");
      // }
    });

    provider.disconnectEmployeeListSyncSocket();

    await Future.delayed(Duration(seconds: 1));

    await provider.connectEmployeeListSyncSocket(macId: FaceLocalData.adminMacId);

    print("_employeeList Sync Websocket: ${provider.isConnectedListSyncService}");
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
                  "${AppLocalizations.of(context)?.setPassword}",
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
                              FilteringTextInputFormatter.digitsOnly, // only numbers
                              LengthLimitingTextInputFormatter(6), // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)?.password}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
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
                              FilteringTextInputFormatter.digitsOnly, // only numbers
                              LengthLimitingTextInputFormatter(6), // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)?.confirmPassword}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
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
                        child: Text(
                          "${AppLocalizations.of(context)?.cancel}",
                          style: TextStyle(color: DColors.primary),
                        ),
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
                          if (passwordController.text == confirmPasswordController.text) {
                            List<int> now = passwordController.text.split('').map((e) => int.parse(e)).toList();

                            Navigator.pop(context, now); // return List<int>
                          } else {
                            DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.mismatchedPassword}");
                          }
                        },
                        child: Text("${AppLocalizations.of(context)?.save}"),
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

  Future<List<int>?> showSinglePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    TextEditingController passwordController = TextEditingController();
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
                  "${AppLocalizations.of(context)?.enterPassword}",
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
                          FilteringTextInputFormatter.digitsOnly, // only numbers
                          LengthLimitingTextInputFormatter(6), // max 6 digits
                        ],
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(10),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelText: "${AppLocalizations.of(context)?.password}",
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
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
                          backgroundColor: Colors.white,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // Cancel
                        },
                        child: Text("${AppLocalizations.of(context)?.cancel}", style: TextStyle(color: DColors.primary)),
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
                          List<int> now = passwordController.text.split('').map((e) => int.parse(e)).toList();

                          Navigator.pop(context, now);
                        },
                        child: Text("${AppLocalizations.of(context)?.logIn}"),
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

  void _startCountdown() {
    startCountDown = true;
    setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        _seconds--;
        if (_seconds <= 1) {
          _seconds = 99;
        }
        if (mounted) setState(() {});
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> disconnectAllBluetoothDevices() async {
    try {
      // Get all currently connected devices
      List<BluetoothDevice> connectedDevices = await FlutterBluePlus.connectedDevices;

      if (connectedDevices.isEmpty) {
        print("No connected devices found.");
        return;
      }

      for (BluetoothDevice device in connectedDevices) {
        try {
          BluetoothConnectionState connectionState = await device.connectionState.first;

          if (connectionState == BluetoothConnectionState.connected) {
            print("Disconnecting from: ${device.platformName} (${device.remoteId})");
            await device.disconnect();
            print("Disconnected from: ${device.platformName}");
          } else {
            print("${device.platformName} is already disconnected.");
          }
        } catch (deviceError) {
          print("Error disconnecting from ${device.platformName}: $deviceError");
        }
      }
    } catch (e) {
      print("Error while disconnecting devices: $e");
    }
  }

  Future<void> pushToAdminNavigationPage(BuildContext context) async {
    await LocalData.initDataToVariable();
    print('pushToNavigation');
    int sickLeave = 0;
    int casualLeave = 0;
    int annualLeave = 0;
    int maternityLeave = 0;
    int paternityLeave = 0;
    int bereavementLeave = 0;
    int marriageLeave = 0;
    int compensatoryLeave = 0;
    int unpaidLeave = 0;
    int studyLeave = 0;
    int emergencyLeave = 0;
    int publicHoliday = 0;
    int adoptionLeave = 0;
    int parentalLeave = 0;
    int religiousLeave = 0;
    int earnedLeave = 0;
    int otherLeave = 0;

    final sickKeywords = ['sick', 'sick leave'];
    final casualKeywords = ['casual', 'casual leave'];
    final annualKeywords = ['annual', 'annual leave'];
    final maternityKeywords = ['maternity', 'maternity leave'];
    final paternityKeywords = ['paternity', 'paternity leave'];
    final bereavementKeywords = ['bereavement', 'bereavement leave'];
    final marriageKeywords = ['marriage', 'marriage leave'];
    final compensatoryKeywords = ['compensatory', 'compensatory leave'];
    final unpaidKeywords = ['unpaid', 'unpaid leave'];
    final studyKeywords = ['study', 'study leave'];
    final emergencyKeywords = ['emergency', 'emergency leave'];
    final publicHolidayKeywords = ['public holiday'];
    final adoptionKeywords = ['adoption', 'adoption leave'];
    final parentalKeywords = ['parental', 'parental leave'];
    final earnKeywords = ['earned', 'earned leave'];
    final religiousKeywords = ['religious', 'religious leave'];

    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    await timeProvider.initialize();
    final adminManagementProvider = await Provider.of<AdminManagementProvider>(context, listen: false);

    final dAProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    final homeProvider = Provider.of<HomePageProvider>(context, listen: false);
    final navProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
    print('pushToNavigation1');

    dAProvider.updateSelectedDate(timeProvider.currentDateTime);

    // Optional: keep only if necessary to prevent race conditions
    await eProvider.loadProfiles(fromAdminNavigation: true, macId: FaceLocalData.adminMacId);
    await Future.delayed(const Duration(milliseconds: 50));

    await deviceProvider.getAllDevicesFromApi(FaceLocalData.adminMacId);

    await deviceProvider.setActiveDeviceByMac(FaceLocalData.adminMacId);

    print('pushToNavigation2');

    await Future.delayed(const Duration(milliseconds: 100));

    await leaveProvider.getAllApplication(FaceLocalData.adminMacId);

    List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication, dAProvider);
    for (var leave in tempAll) {
      final category = leave.leaveCategory.toLowerCase().trim();

      if (sickKeywords.contains(category)) {
        sickLeave++;
      } else if (earnKeywords.contains(category))
        earnedLeave++;
      else if (casualKeywords.contains(category)) {
        casualLeave++;
      } else if (annualKeywords.contains(category)) {
        annualLeave++;
      } else if (maternityKeywords.contains(category)) {
        maternityLeave++;
      } else if (paternityKeywords.contains(category)) {
        paternityLeave++;
      } else if (bereavementKeywords.contains(category)) {
        bereavementLeave++;
      } else if (marriageKeywords.contains(category)) {
        marriageLeave++;
      } else if (compensatoryKeywords.contains(category)) {
        compensatoryLeave++;
      } else if (unpaidKeywords.contains(category)) {
        unpaidLeave++;
      } else if (studyKeywords.contains(category)) {
        studyLeave++;
      } else if (emergencyKeywords.contains(category)) {
        emergencyLeave++;
      } else if (publicHolidayKeywords.contains(category)) {
        publicHoliday++;
      } else if (adoptionKeywords.contains(category)) {
        adoptionLeave++;
      } else if (parentalKeywords.contains(category)) {
        parentalLeave++;
      } else if (religiousKeywords.contains(category)) {
        religiousLeave++;
      } else {
        otherLeave++;
      }
    }

    await dAProvider.fetchAttendanceByDateAndDevice(
      context,
      macId: FaceLocalData.adminMacId,
      date: formatDateToYMD(dAProvider.selectedDate!),
    );

    int lateCount = 0;

    if (dAProvider.presentList.isNotEmpty) {
      for (final employee in eProvider.profiles) {
        if (await dAProvider.checkLateOnNot(employee, context)) {
          lateCount++;
        }
      }
    }
    int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
    try {
      homeProvider.updateSelectedDate(timeProvider.currentDateTime);
      await homeProvider.setTotalEmployee(totalValidEmployee);
      await homeProvider.setPresentEmployee(dAProvider.presentList.length);
      await homeProvider.setAbsentEmployee(dAProvider.absentList.length);
      await homeProvider.setLatePunch(lateCount);

      await homeProvider.setSickLeave(sickLeave);
      await homeProvider.setCasualLeave(casualLeave);
      await homeProvider.setAnnualLeave(annualLeave);
      await homeProvider.setOtherLeave(otherLeave);
      await homeProvider.setEarnedLeave(earnedLeave);
      await homeProvider.setMaternityLeave(maternityLeave);
      await homeProvider.setPaternityLeave(paternityLeave);
      await homeProvider.setBereavementLeave(bereavementLeave);
      await homeProvider.setMarriageLeave(marriageLeave);
      await homeProvider.setCompensatoryLeave(compensatoryLeave);
      await homeProvider.setUnpaidLeave(unpaidLeave);
      await homeProvider.setStudyLeave(studyLeave);
      await homeProvider.setEmergencyLeave(emergencyLeave);
      await homeProvider.setPublicHoliday(publicHoliday);
      await homeProvider.setAdoptionLeave(adoptionLeave);
      await homeProvider.setParentalLeave(parentalLeave);
      await homeProvider.setReligiousLeave(religiousLeave);
    } catch (e) {
      print("HomeProvider Initialize Problem $e");
    }
    try {
      final taskProvider = await Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
    } catch (e) {
      print('e');
    }
    await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);

    print('pushToNavigation3');

    navProvider.setIndex(0);
    print('pushToNavigation4');
  }

  Future<void> initializeAllProviders(BuildContext context) async {
    int sickLeave = 0;
    int casualLeave = 0;
    int annualLeave = 0;
    int maternityLeave = 0;
    int paternityLeave = 0;
    int bereavementLeave = 0;
    int marriageLeave = 0;
    int compensatoryLeave = 0;
    int unpaidLeave = 0;
    int studyLeave = 0;
    int emergencyLeave = 0;
    int publicHoliday = 0;
    int adoptionLeave = 0;
    int parentalLeave = 0;
    int religiousLeave = 0;
    int earnedLeave = 0;
    int otherLeave = 0;

    final sickKeywords = ['sick', 'sick leave'];
    final casualKeywords = ['casual', 'casual leave'];
    final annualKeywords = ['annual', 'annual leave'];
    final maternityKeywords = ['maternity', 'maternity leave'];
    final paternityKeywords = ['paternity', 'paternity leave'];
    final bereavementKeywords = ['bereavement', 'bereavement leave'];
    final marriageKeywords = ['marriage', 'marriage leave'];
    final compensatoryKeywords = ['compensatory', 'compensatory leave'];
    final unpaidKeywords = ['unpaid', 'unpaid leave'];
    final studyKeywords = ['study', 'study leave'];
    final emergencyKeywords = ['emergency', 'emergency leave'];
    final publicHolidayKeywords = ['public holiday'];
    final adoptionKeywords = ['adoption', 'adoption leave'];
    final parentalKeywords = ['parental', 'parental leave'];
    final earnKeywords = ['earned', 'earned leave'];
    final religiousKeywords = ['religious', 'religious leave'];

    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final adminProvider = Provider.of<AdminManagementProvider>(context, listen: false);
    final navProvider = Provider.of<AdminNavigationProvider>(context, listen: false);

    try {
      await Future.wait([
        deviceProvider.getAllDevicesFromApi(FaceLocalData.adminMacId).catchError((e, stackTrace) {
          print('Error adding device: $e\n$stackTrace');
        }),
        employeeProvider
            .loadProfiles(fromAdminNavigation: true, macId: FaceLocalData.adminMacId)
            .catchError((e, stackTrace) {
          print('Error loading employee profiles: $e\n$stackTrace');
        }),
        timeProvider.initialize().catchError((e, stackTrace) {
          print('Error initializing time provider: $e\n$stackTrace');
        }),
        taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId).catchError((e) {
          print('Task fetch error: $e');
        }),
        adminProvider.LoadAdmins(FaceLocalData.adminMacId).catchError((e) {
          print('Admin load error: $e');
        }),
      ]);

      // Optional: Wait briefly for smoother UX
      // await Future.delayed(Duration(milliseconds: 300));
    } catch (e, stackTrace) {
      print('Unexpected error during parallel loading: $e\n$stackTrace');
    }

    final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    final homeProvider = Provider.of<HomePageProvider>(context, listen: false);

    int lateCount = 0;
// === Step 1: Parallel fetch attendance & leave ===
    await Future.wait([
      (() async {
        try {
          dailyAttendanceProvider.updateSelectedDate(timeProvider.currentDateTime);
          await dailyAttendanceProvider.fetchAttendanceByDateAndDevice(
            context,
            macId: FaceLocalData.adminMacId,
            date: formatDateToYMD(dailyAttendanceProvider.selectedDate!),
          );

          for (final employee in employeeProvider.profiles) {
            if (await dailyAttendanceProvider.checkLateOnNot(employee, context)) {
              lateCount++;
            }
          }
        } catch (e, stack) {
          print('Error fetching daily attendance: $e\n$stack');
        }
      })(),
      (() async {
        try {
          await leaveProvider.getAllApplication(FaceLocalData.adminMacId);
          List<LeaveApplication> tempAll =
              _getFilteredApplications(leaveProvider.allEmployeeApllication, dailyAttendanceProvider);
          for (var leave in tempAll) {
            final category = leave.leaveCategory.toLowerCase().trim();
            if (sickKeywords.contains(category))
              sickLeave++;
            else if (casualKeywords.contains(category))
              casualLeave++;
            else if (annualKeywords.contains(category))
              annualLeave++;
            else if (maternityKeywords.contains(category))
              maternityLeave++;
            else if (paternityKeywords.contains(category))
              paternityLeave++;
            else if (bereavementKeywords.contains(category))
              bereavementLeave++;
            else if (marriageKeywords.contains(category))
              marriageLeave++;
            else if (compensatoryKeywords.contains(category))
              compensatoryLeave++;
            else if (unpaidKeywords.contains(category))
              unpaidLeave++;
            else if (studyKeywords.contains(category))
              studyLeave++;
            else if (emergencyKeywords.contains(category))
              emergencyLeave++;
            else if (publicHolidayKeywords.contains(category))
              publicHoliday++;
            else if (adoptionKeywords.contains(category))
              adoptionLeave++;
            else if (parentalKeywords.contains(category))
              parentalLeave++;
            else if (religiousKeywords.contains(category))
              religiousLeave++;
            else if (earnKeywords.contains(category))
              earnedLeave++;
            else
              otherLeave++;
          }
        } catch (e) {
          print('Error fetching leave applications: $e');
        }
      })(),
    ]);

// === Step 2: Set values to home provider (sequential) ===
    int totalValidEmployee = employeeProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
    try {
      homeProvider.updateSelectedDate(timeProvider.currentDateTime);
      homeProvider.setTotalEmployee(totalValidEmployee);
      homeProvider.setPresentEmployee(dailyAttendanceProvider.presentList.length);
      homeProvider.setAbsentEmployee(dailyAttendanceProvider.absentList.length);
      homeProvider.setLatePunch(lateCount);

      homeProvider.setSickLeave(sickLeave);
      homeProvider.setCasualLeave(casualLeave);
      homeProvider.setAnnualLeave(annualLeave);
      homeProvider.setOtherLeave(otherLeave);
      homeProvider.setEarnedLeave(earnedLeave);
      homeProvider.setMaternityLeave(maternityLeave);
      homeProvider.setPaternityLeave(paternityLeave);
      homeProvider.setBereavementLeave(bereavementLeave);
      homeProvider.setMarriageLeave(marriageLeave);
      homeProvider.setCompensatoryLeave(compensatoryLeave);
      homeProvider.setUnpaidLeave(unpaidLeave);
      homeProvider.setStudyLeave(studyLeave);
      homeProvider.setEmergencyLeave(emergencyLeave);
      homeProvider.setPublicHoliday(publicHoliday);
      homeProvider.setAdoptionLeave(adoptionLeave);
      homeProvider.setParentalLeave(parentalLeave);
      homeProvider.setReligiousLeave(religiousLeave);
    } catch (e) {
      print('HomeProvider Initialize Problem: $e');
    }
    navProvider.setIndex(0);
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> add_data_to_map(final device, {required String macId}) async {
    deviceModel = DeviceModel(
      deviceName: device.platformName ?? 'Unknown',
      macAddress: macId,
      ipAddress: '192.168.1.105', // You can replace with actual logic
      firmwareVersion: 'v2.3.1',
      connectionStatus: 'Connected',
      // lastSynced: DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.now()),
      storageAvailable: '3.2 GB',
      registeredEmployees: '0',
      battery_percentage: 100,
    );
  }

  String convertMacIdToUnderscoreFormat(String macId) {
    return macId.toLowerCase().replaceAll(':', '_');
  }

  Future<void> searchDialog(Function(List<ScanResult>) updateResults) async {
    TextEditingController searchController = TextEditingController();
    List<ScanResult> filteredResults = List.from(_scanResults);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                child: Text(
                  AppLocalizations.of(context)!.searchByKeyword,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height / 15,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextFormField(
                      controller: searchController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.all(10),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        labelText: AppLocalizations.of(context)!.search,
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchByKey = value;
                          filteredResults = _scanResults
                              .where((result) => result.device.platformName.toLowerCase().contains(value.toLowerCase()))
                              .toList();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CancelButton(
                        height: DSizes.buttonHeight,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        tittle: AppLocalizations.of(context)!.cancel,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: PrimaryButton(
                        height: DSizes.buttonHeight,
                        onPressed: () async {
                          fetchAndStartScan();
                          updateResults(filteredResults);
                          Navigator.pop(context);
                        },
                        tittleText: Text(AppLocalizations.of(context)!.search),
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

  List<LeaveApplication> _getFilteredApplications(
      List<LeaveApplication> applications, DailyAttendanceProvider dailyAttendanceProvider) {
    return applications.where((app) {
      // Filter by date if selected
      bool matchesDate = dailyAttendanceProvider.selectedDate == null ||
          _isDateInRange(dailyAttendanceProvider.selectedDate!, app.startDate, app.endDate);
      // print('matchesDate : $matchesDate');

      return matchesDate;
    }).toList();
  }

  bool _isDateInRange(DateTime date, String startStr, String endStr) {
    try {
      if (startStr.isEmpty) return false;
      // print('Is Date in Range check: $date start: $startStr end: $endStr');

      DateTime start = DateTime.parse(startStr);
      DateTime end = endStr.isEmpty ? start : DateTime.parse(endStr);

      // Convert all to "date only" (no time part)
      DateTime checkDate = DateTime(date.year, date.month, date.day);
      DateTime startDate = DateTime(start.year, start.month, start.day);
      DateTime endDate = DateTime(end.year, end.month, end.day);

      // print('Is Date in Range check: $checkDate start: $startDate end: $endDate');

      // Return true if within inclusive range
      return (checkDate.isAtSameMomentAs(startDate) || checkDate.isAfter(startDate)) &&
          (checkDate.isAtSameMomentAs(endDate) || checkDate.isBefore(endDate));
    } catch (e) {
      print('Error in _isDateInRange: $e');
      return false;
    }
  }
}
