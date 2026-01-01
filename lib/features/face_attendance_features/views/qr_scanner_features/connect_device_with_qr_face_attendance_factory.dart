import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../common_function/style/button/cancel_button.dart';
import '../../../../common_function/style/button/primary_button.dart';
import '../../../../default/app_bar.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import '../../database/all_attendance_database.dart';
import '../../localData/face_localdata.dart';
import '../../models/device_model.dart';
import '../../models/leave_application.dart';
import '../../models/permissionDialogAction.dart';
import '../../provider/admin_management_provider.dart';
import '../../provider/admin_navigation_provider.dart';
import '../../provider/daily_attendance_provider.dart';
import '../../provider/home_page_provider.dart';
import '../../provider/leave_application_provider.dart';
import '../../provider/task_provider.dart';
import '../../services/admin_login_service.dart';
import '../admin_features/device_settings_features/device_management_features/country_Specific_Factory_Settings.dart';

class ConnectDeviceWithQrFaceAttendanceFactory extends StatefulWidget {
  const ConnectDeviceWithQrFaceAttendanceFactory({super.key});

  @override
  State<ConnectDeviceWithQrFaceAttendanceFactory> createState() =>
      _ConnectDeviceWithQrFaceAttendanceFactoryState();
}

class _ConnectDeviceWithQrFaceAttendanceFactoryState
    extends State<ConnectDeviceWithQrFaceAttendanceFactory> {
  final adminloginservice = AdminLoginService();
  final passwordController = TextEditingController();
  String? targetDeviceId;
  MobileScannerController controller = MobileScannerController();
  String? scannedResult;
  late  DeviceModel deviceModel;
  bool loading = false;
  StreamSubscription? scanSubscription;
  int _seconds = 99;
  Timer? _timer;
  bool startCountDown = false;
  List<int> ReadValue = [];
  var tryConnectTimes = 0;
  bool btnLoading = false;
  String filterText = "iF01";

  @override
  void initState() {
    rememberPasswordSet();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQrScan();
    });
  }

  Future<void> rememberPasswordSet() async {
    final prefs = await SharedPreferences.getInstance();
    String? rememberPassword = await prefs.getString('savedPasswordFace');
    if (rememberPassword != null) passwordController.text = rememberPassword;
  }

  Future<void> _startQrScan() async {
    controller = MobileScannerController();
    loading = true;
    _seconds = 99;
    _timer?.cancel();
    setState(() {});

    scannedResult = null;
    controller.stop();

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
                  setState(() => loading = false);
                },
              ),
            ],
          ),
          content: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) async {
                final barcode =
                capture.barcodes.isNotEmpty ? capture.barcodes.first : null;
                if (barcode != null && barcode.rawValue != null) {
                  Navigator.of(context).pop();
                  setState(() {
                    scannedResult = barcode.rawValue!;
                    // print("ScannedResult : $scannedResult");
                    if(scannedResult!=null&&scannedResult!.contains(filterText)) {
                      targetDeviceId = scannedResult;
                    }
                  });

                  _startDeviceScan();
                }
              },
            ),
          ),
        );
      },
    );

    if (scannedResult == null) {
      setState(() => loading = false);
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
          title:  Text('${AppLocalizations.of(context)?.permissionRequired}'),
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

  Future<void> _startDeviceScan({int maxRetries = 10}) async {
    final granted = await _ensureBluetoothPermissions();
    if (!granted) {
      return;
    }

    int retryCount = 0;
    bool deviceFound = false;

    while (!deviceFound && retryCount < maxRetries) {
      try {
        await FlutterBluePlus.startScan(
          timeout: const Duration(seconds: 4),
          androidUsesFineLocation: true,
        );

        scanSubscription?.cancel(); // Cancel previous subscription
        scanSubscription = FlutterBluePlus.scanResults.listen((results) {
          for (var result in results) {
            if (targetDeviceId != null) {
              print("target device Id not Null");
              List<String> parts = targetDeviceId!.split('\n');
              if (parts.length > 1) {
                String getQrCodeName = parts[0].trim();
                String getLastName = "NameisNull";
                if (getQrCodeName.length > 11) {
                  getLastName =
                      getQrCodeName.substring(getQrCodeName.length - 11);
                }

                if (result.device.platformName
                    .toString()
                    .contains(getLastName)) {
                  final deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);
                  deviceFound = true;

                  add_data_to_map(result,macId: deviceId);
                  FlutterBluePlus.stopScan();
                  scanSubscription?.cancel();
                  _startCountdown();
                  _onConnectPressed(result.device,macId:deviceId);
                  return;
                }
              }
            }
          }
        });

        await Future.delayed(const Duration(seconds: 1));
        FlutterBluePlus.stopScan();

        if (!deviceFound) {
          retryCount++;
          await Future.delayed(
              const Duration(seconds: 5)); // Small delay before retrying
        }
      } catch (e) {
        setState(() => loading = false);
        return;
      }
    }

    if (!deviceFound) {
      if(mounted) {
        setState(() => loading = false);
      }
      //Toaster.error('Device not found after $maxRetries attempts.');
    }
  }

  void _startCountdown() {
    startCountDown = true;
    setState(() {});
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        _seconds--;
        if (_seconds <= 1) {
          _seconds = 99;
        }
        setState(() {});
      } else {
        _timer?.cancel();
      }
    });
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


  Future<void> add_data_to_map(final device,{required String macId}) async {
    deviceModel = DeviceModel(
      deviceName: device.platformName ?? 'Unknown',
      macAddress: macId,
      ipAddress: '192.168.1.105',
      firmwareVersion: 'v2.3.1',
      connectionStatus: 'Connected',
      storageAvailable: '3.2 GB',
      registeredEmployees: '0',
      battery_percentage: 100,
    );
  }

  String convertMacIdToUnderscoreFormat(String macId) {
    return macId.toLowerCase().replaceAll(':', '_');
  }

  void _onConnectPressed(BluetoothDevice device, {int retryCount = 0,required String macId}) async {

    if (FaceLocalData.factoryFeature) {
      BluetoothConstants.connectedDevice = device;

      try {
        device.connect();
      } catch (e) {
        print('first Time connect failed :$e');
      }
      await Navigator.push(context, MaterialPageRoute(builder: (context) => CountrySpecificFactorySettings()));

      scannedResult = null;
      targetDeviceId = null;
      _timer?.cancel();
      if(mounted)Navigator.pop(context);
      disconnectAllBluetoothDevices();
      return;
    }

    try {
      BluetoothConstants.connectedDevice = device;
      startCountDown = false;
      setState(() {});
      await checkDevice(device,macId: macId);
    } catch (e) {
      await device.disconnect();
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.somethingWentWrong}");
    }
  }

  Future<void> checkDevice(BluetoothDevice device,{required String macId}) async {
    try {
      await device.connect();
      BluetoothConstants.connectedDevice = device;
      add_data_to_map(device,macId:macId);
      _timer?.cancel();
      startCountDown = false;
      loading = false;
      setState(() {});
      await SendPasswordToLogin(device);
    } catch (e) {
      print('checkNotWorks');
    }
  }

  Future<void> SendPasswordToLogin(
      BluetoothDevice device) async {
    try {
      CustomAlertDialog()
          .showAlertCircular('${AppLocalizations.of(context)?.connecting}');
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
      // print('first hit: email: $NewDeviceEmail and bytes :$newDeviceCommandBytes');
      await Future.delayed(const Duration(seconds: 1));
      ReadValue = await BluetoothConstants.characteristicForRead!.read();

      Navigator.pop(context);
      int length = ReadValue.length;
      bool isNewDevice = length>1? ReadValue[length-1]==0&&ReadValue[length-2]==0?true:false:false;


      if(isNewDevice){
        List<int>? createdPasswordbytes =await showPasswordDialog(context);
        if(createdPasswordbytes==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          return;
        }
        CustomAlertDialog()
            .showAlertCircular('${AppLocalizations.of(context)?.loading}');

        String email = LocalData.userEmail;
        // print('SetUp Device hit email: $email');
        String savePassword = createdPasswordbytes!.map((t) => t.toString()).join();

        FaceLocalData.addDeviceCredential(deviceModel.macAddress??"", savePassword);

        List<int> emailBytes = utf8.encode(email);

        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x04, 0x53,
          ...createdPasswordbytes,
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
        List<int>? nowPassword =  await showSinglePasswordDialog(context);
        String email = LocalData.userEmail;
        // print('Device hit email: $email $nowPassword');
        if(nowPassword==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)?.youDoNotGivePassword}');
          return;
        }
        CustomAlertDialog()
            .showAlertCircular('${AppLocalizations.of(context)?.loading}');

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
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');

        if ((ReadValue.length<7&&ReadValue.last==0)||(ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 0)) {
          final dbHelper = faceDatabaseHelper();

          await disconnectAllBluetoothDevices();
          bool groupCreated = await callApiForCreatingGroup(deviceModel);

          if (groupCreated) {
            final prefs =
            await SharedPreferences.getInstance();
            await prefs.setString('savedPasswordFace',
                passwordController.text);
            await prefs.setString(
                'connectedDeviceIdFace',
                BluetoothConstants
                    .connectedDevice!.remoteId
                    .toString());

            LocalData.facePassword =
                passwordController.text;
            BluetoothConstants.isConnected = true;

            //face local data
            FaceLocalData.adminRemember = true;
            FaceLocalData.adminId = LocalData.userId;
            FaceLocalData.adminName =
                LocalData.userName;
            FaceLocalData.adminMacId =
            deviceModel.macAddress!;
            // FaceLocalData.adminPassword = nowPassword.map((i) => i.toString()).join('');
            await dbHelper.ensureMacIdInitialized(FaceLocalData.adminMacId);
            await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);



            await FaceLocalData.saveAdminData();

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
                    builder: (context) =>
                        ShowCaseWidget(builder: (context)=>AdminNavigationPage(),)
                ));

          } else {
            Navigator.pop(context);
            DSnackBar.errorSnackBar(
                title:
                "${AppLocalizations.of(context)?.pleaseCheckYourNetworkConnection}");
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
        title: "${AppLocalizations.of(context)?.somethingWentWrong}",
      );

    }
    finally {
      if (!mounted) return;
      setState(() {
        btnLoading = false;
      });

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
                              FilteringTextInputFormatter.digitsOnly,       // only numbers
                              LengthLimitingTextInputFormatter(6),          // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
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
                              labelText: "${AppLocalizations.of(context)?.confirmPassword}",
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
                        child: Text("${AppLocalizations.of(context)?.cancel}",style: TextStyle(color: DColors.primary),),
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
                                title: "${AppLocalizations.of(context)?.mismatchedPassword}");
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

  Future<List<int>?> showSinglePasswordDialog(BuildContext context) async{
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
                        child: Text("${AppLocalizations.of(context)?.cancel}",style: TextStyle(color: DColors.primary),),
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

  void checkPasswordDialog(BuildContext context, BluetoothDevice device) {
    final formKey = GlobalKey<FormState>();

    bool _isPasswordVisible = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                  child: Text(
                    AppLocalizations.of(context)!.enterPassword,
                    style: Theme.of(context).textTheme.titleSmall,
                  )),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: DColors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: <Widget>[
                          TextFormField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(6),
                              // Limit input to 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
                              labelText: AppLocalizations.of(context)!.password,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!
                                    .enterPassword;
                              }
                              if (value.length != 6) {
                                return AppLocalizations.of(context)!
                                    .lengthMustBe6;
                              }
                              return null;
                            },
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
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel Button
                    Flexible(
                      child: CancelButton(
                        height: 44.h,
                        onPressed: () {
                          BluetoothConstants.connectedDevice!.disconnect();

                          FlutterBluePlus.stopScan();
                          scanSubscription?.cancel();
                          loading = false;
                          setState(() {});
                          _timer?.cancel();
                          controller.stop();
                          Navigator.pop(context);
                          _startQrScan();
                        },
                      ),
                    ),
                    SizedBox(width: 16.w),

                    Flexible(
                      child: PrimaryButton(
                          isLoading: btnLoading,
                          height: 44.h,
                          onPressed: () async {
                            tryConnectTimes = 0;
                            if (formKey.currentState!.validate()) {
                              if (mounted) {
                                setState(() {
                                  btnLoading = true;
                                });
                                print('btnloadingStarted');
                              }

                              try {
                                String password = passwordController.text;
                                List<int> passwordBytes =
                                password.split('').map(int.parse).toList();
                                ReadValue = [];

                                await SendPasswordToConnect(
                                    device, passwordBytes);

                                if (ReadValue.last == 0) {
                                  await disconnectAllBluetoothDevices();
                                  bool groupCreated =
                                  await callApiForCreatingGroup(
                                      deviceModel);

                                  if (groupCreated) {
                                    final prefs =
                                    await SharedPreferences.getInstance();
                                    await prefs.setString('savedPasswordFace',
                                        passwordController.text);
                                    await prefs.setString(
                                        'connectedDeviceIdFace',
                                        BluetoothConstants
                                            .connectedDevice!.remoteId
                                            .toString());

                                    LocalData.facePassword =
                                        passwordController.text;

                                    BluetoothConstants.isConnected = true;

                                    //face local data
                                    FaceLocalData.adminRemember = true;
                                    FaceLocalData.adminId = LocalData.userId;
                                    FaceLocalData.adminName =
                                        LocalData.userName;
                                    FaceLocalData.adminMacId =
                                    deviceModel.macAddress!;
                                    // FaceLocalData.adminPassword = password;

                                    await FaceLocalData.saveAdminData();
                                    await faceDatabaseHelper().ensureMacIdInitialized(FaceLocalData.adminMacId);
                                    await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);

                                    await initializeAllProviders(context);

                                    Navigator.pop(context);
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                ShowCaseWidget(builder: (context)=>AdminNavigationPage(),)
                                        ));
                                  } else {
                                    Navigator.pop(context);
                                    btnLoading = false;
                                    DSnackBar.errorSnackBar(
                                        title:
                                        "${AppLocalizations.of(context)?.pleaseCheckYourNetworkConnection}");
                                  }
                                } else {
                                  Navigator.pop(context);
                                  DSnackBar.errorSnackBar(
                                      title: AppLocalizations.of(context)!
                                          .passwordNotMatch);
                                }
                              } catch (e) {
                                DSnackBar.errorSnackBar(
                                  title: "${AppLocalizations.of(context)?.somethingWentWrong}",
                                );
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    btnLoading = false;
                                  });

                                  print('btnloadingEnd');
                                }
                              }
                            }
                          },
                          tittleText:
                          Text(AppLocalizations.of(context)!.connect)),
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
        employeeProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId).catchError((e, stackTrace) {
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
            if (await dailyAttendanceProvider.checkLateOnNot(employee,context)) {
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
          List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication,dailyAttendanceProvider);
          for (var leave in tempAll) {
            final category = leave.leaveCategory.toLowerCase().trim();
            if (sickKeywords.contains(category)) sickLeave++;
            else if (casualKeywords.contains(category)) casualLeave++;
            else if (annualKeywords.contains(category)) annualLeave++;
            else if (maternityKeywords.contains(category)) maternityLeave++;
            else if (paternityKeywords.contains(category)) paternityLeave++;
            else if (bereavementKeywords.contains(category)) bereavementLeave++;
            else if (marriageKeywords.contains(category)) marriageLeave++;
            else if (compensatoryKeywords.contains(category)) compensatoryLeave++;
            else if (unpaidKeywords.contains(category)) unpaidLeave++;
            else if (studyKeywords.contains(category)) studyLeave++;
            else if (emergencyKeywords.contains(category)) emergencyLeave++;
            else if (publicHolidayKeywords.contains(category)) publicHoliday++;
            else if (adoptionKeywords.contains(category)) adoptionLeave++;
            else if (parentalKeywords.contains(category)) parentalLeave++;
            else if (religiousKeywords.contains(category)) religiousLeave++;
            else if(earnKeywords.contains(category)) earnedLeave++;
            else otherLeave++;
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

  Future<bool> callApiForCreatingGroup(DeviceModel deviceModel) async {
    return await adminloginservice
        .callApiForCreatingGroupWithDeviceMacId(deviceModel);
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> disconnectAllBluetoothDevices() async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context,
          actions: [
            IconButton(
              icon: Image.asset(
                'assets/icons/refresh.png',
                width: 20.0,
                height: 20.0,
              ),
              onPressed: () {
                _timer?.cancel();

                _startQrScan();
              },
            ),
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
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                        : SizedBox.shrink(),
                  ),
                ),
            ],
          ),
        ),
      )
          : Center(
        child: Container(),
      ),
    );
  }

  List<LeaveApplication> _getFilteredApplications(List<LeaveApplication> applications,DailyAttendanceProvider dailyAttendanceProvider) {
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

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    scanSubscription?.cancel();
    _timer?.cancel();
    controller.dispose();
    super.dispose();
  }
}
