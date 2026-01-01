import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/features/base_section/view/base_screen.dart';
import 'package:com.grozziie.printer/features/bottom_nav_bar/view/bottom_nav_screen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/employee_details.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/attendance_shimmer_page.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/mac_and_empid.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/admin_navigation_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/home_page_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/leave_management_features/leave_list_management.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../common_function/function/bluetooth_handler.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../database/OvertimeEmployeeDatabase.dart';
import '../../../database/admin_notification_db_helper.dart';
import '../../../database/all_admin_database.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/currentemployeedatabase.dart';
import '../../../database/dept_designation_database.dart';
import '../../../database/device_database.dart';
import '../../../database/leave_application_database.dart';
import '../../../database/notification_db_helper.dart';
import '../../../database/task_database.dart';
import '../../../database/userdatabase.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/dept_designation_row.dart';
import '../../../models/device_model.dart';
import '../../../models/employee.dart';
import '../../../models/notification_model.dart';
import '../../../provider/addemployeeprovider.dart';
import '../../../provider/admin_management_provider.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/employee_navigation_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../provider/employee_side_leave_provider.dart';
import '../../../provider/leave_application_provider.dart';
import '../../../provider/sub_admin_provider.dart';
import '../../../provider/task_provider.dart';
import '../../../provider/time_provider.dart';
import '../../../services/isolate_service.dart';
import '../../../widgets/animated_switch_button.dart';
import '../../../widgets/employee_confirm_dialog.dart';
import '../../employee_features/navigation_features/employee_navigation_page.dart';
import '../add_employee_features/adminFaceDetection.dart';
import '../device_settings_features/device_management_features/device_management.dart';
import '../navigation_features/admin_navigation_page.dart';

class HomePage extends StatefulWidget {
  final bool? fromEmployee;
  final int? previous;

  const HomePage({this.fromEmployee, this.previous, super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  bool loading = false;
  bool alreadingReloading = false;
  bool SendingAttendanceToApi = false;
  final employeApiService = EmployeeApiService();
  bool internetChecking = false;
  bool isActive = false;
  final GlobalKey<RefreshIndicatorState> _refreshKey = GlobalKey<RefreshIndicatorState>();
  // Timer? homeTimer;
  final allAttendanceLocalStorage = AllAttendanceDatabase();
  String nameOfDevice = "...";
  DeviceModel? _selectedDevice;

  bool _alreadyTryConnect = false;
  //has internet
  //bool hasInternet = false;
  bool isSearching = false;
  StreamSubscription? _scanSubscription;
  final List<ScanResult> _scanResults = [];
  static const String DEVICE_SEARCH_KEY = "";
  static const int SCAN_TIMEOUT_SECONDS = 7;
  bool deviceFound = false;
  bool isDeviceConnected = false;
  bool foundTimeFromDevice = false;
  Timer? _deviceConnectchecktimer;
  bool _isAlreadyConnectChecking = false;

  final GlobalKey _homeOne = GlobalKey();
  final GlobalKey _homeTwo = GlobalKey();
  // final GlobalKey _three = GlobalKey();
  // final GlobalKey _four = GlobalKey();

  @override
  void initState() {
    super.initState();
    //startInternetListener();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshKey.currentState?.show();
      _TimeGetFromServer();
      // _checkAndStartShowcase();
    });
    //timer every 10 seconds
    // startTimer();
    // showPayPeriodAndRulesRemainder();
    getDeviceName(FaceLocalData.adminMacId);
    // initializeBluetooth();
    // _ifDeviceAlreadyConnected();
  }

  // Future<void> _checkAndStartShowcase() async {
  //   final alreadyShown = FaceLocalData.home_showcase;
  //
  //   if (alreadyShown) {
  //     ShowCaseWidget.of(context).startShowCase([_homeOne,_homeTwo]);
  //     FaceLocalData.home_showcase = false;
  //     await FaceLocalData.saveAllShowcase();
  //   }
  // }
  //
  // Future<void> _ifDeviceAlreadyConnected() async {
  //   // debugPrint("Initializing periodic device connection check...");
  //
  //   _deviceConnectchecktimer?.cancel();
  //
  //   _deviceConnectchecktimer = Timer.periodic(const Duration(seconds: 20), (_) async {
  //     if (!deviceFound) {
  //       return;
  //     }
  //     if (_isAlreadyConnectChecking) {
  //       // debugPrint("Already checking device connection. Skipping this cycle.");
  //       return; // Skip if scan already in progress
  //     }
  //
  //     _isAlreadyConnectChecking = true;
  //
  //     try {
  //       // Check Bluetooth state first
  //       BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
  //
  //       while (state != BluetoothAdapterState.on) {
  //         await FlutterBluePlus.turnOn();
  //         await Future.delayed(Duration(seconds: 2));
  //         state = await FlutterBluePlus.adapterState.first;
  //
  //         if (state != BluetoothAdapterState.on) {
  //           // debugPrint("Bluetooth must be enabled to scan.");
  //           return;
  //         }
  //       }
  //
  //       List<ScanResult> buffer = [];
  //       StreamSubscription<List<ScanResult>>? scanSubscription;
  //
  //       // Start scanning
  //       await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
  //
  //       scanSubscription = FlutterBluePlus.scanResults.listen((results) {
  //         for (ScanResult result in results) {
  //           final deviceName = result.device.platformName;
  //           String deviceId = result.device.remoteId?.str ?? 'Unknown';
  //
  //           if (Platform.isIOS) {
  //             deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);
  //           }
  //
  //           if (deviceId != 'Unknown') {
  //             deviceId = convertMacIdToUnderscoreFormat(deviceId);
  //           }
  //
  //           if (FaceLocalData.adminMacId == deviceId.toLowerCase().trim()) {
  //             bool alreadyExists = buffer.any((r) => r.device.remoteId == result.device.remoteId);
  //
  //             if (!alreadyExists) {
  //               buffer.add(result);
  //
  //               if (!deviceFound) {
  //                 // debugPrint("Target device became visible. Updating UI...");
  //                 setState(() {
  //                   deviceFound = true;
  //                   isDeviceConnected = true;
  //                 });
  //                 FlutterBluePlus.stopScan();
  //                 scanSubscription?.cancel();
  //                 return;
  //               }
  //             }
  //           }
  //         }
  //       });
  //
  //       await Future.delayed(const Duration(seconds: 5));
  //
  //       if (buffer.isEmpty && deviceFound) {
  //         // debugPrint("Target device not visible anymore. Updating UI...");
  //         if (mounted) {
  //           setState(() {
  //             deviceFound = false;
  //             isDeviceConnected = false;
  //           });
  //         }
  //       }
  //
  //       await FlutterBluePlus.stopScan();
  //       await scanSubscription?.cancel();
  //     } catch (e) {
  //       debugPrint("Scan error: $e");
  //     } finally {
  //       _isAlreadyConnectChecking = false;
  //     }
  //   });
  // }

  Future<void> initializeBluetooth() async {
    await checkAndRequestPermissions();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      setState(() {});
      await scanForAttendanceDevice();
    });
  }

  Future<void> checkAndRequestPermissions() async {
    if (await Permission.bluetoothScan.isDenied) {
      await Permission.bluetoothScan.request();
    }

    if (await Permission.bluetoothConnect.isDenied) {
      await Permission.bluetoothConnect.request();
    }

    if (await Permission.location.isDenied) {
      await Permission.location.request();
    }

    if (await Permission.location.isPermanentlyDenied ||
        await Permission.bluetoothScan.isPermanentlyDenied ||
        await Permission.bluetoothConnect.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  Future<void> scanForAttendanceDevice() async {
    // print('scanstarting....');
    if (isSearching) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.scanAlreadyInProgress}");
      return;
    }

    setState(() {
      isSearching = true;
      deviceFound = false;
      isDeviceConnected = false;
      _scanResults.clear();
    });

    try {
      // 🔌 Check Bluetooth state first
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

      while (state != BluetoothAdapterState.on) {
        // Request user to enable Bluetooth
        await FlutterBluePlus.turnOn();

        //  Wait a little and re-check if user turned it on
        await Future.delayed(Duration(seconds: 2));
        state = await FlutterBluePlus.adapterState.first;

        if (state != BluetoothAdapterState.on) {
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.bluetoothMustBeEnabled}.");
          return;
        }
      }

      // Cancel any previous scan subscription
      await _scanSubscription?.cancel();
      await Future.delayed(Duration(seconds: 1));

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: SCAN_TIMEOUT_SECONDS),
      );
      // print('bluetooth Start');

      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) async {
          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';
            if (Platform.isIOS) {
              deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);
            }

            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }
            // print('deviceId: $deviceId');

            if (deviceName.toUpperCase().contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults.any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                _scanResults.add(result);
                // final device = result.device;
                // final adv = result.advertisementData;

                // print('🔍 Found Device');
                // print('  📛 Name (device.id): ${deviceId}');
                // print('  📛 Adv Name (advertisementData.localName): ${adv.localName}');
                // print('  🆔 Device ID: ${device.id}');
                // print('  📡 RSSI: ${result.rssi}');
                // print('  🔗 Connectable: ${adv.connectable}');
                // print('  📦 Manufacturer Data: ${adv.manufacturerData}');
                // print('  📦 Service Data: ${adv.serviceData}');
                // print('  🧪 Service UUIDs: ${adv.serviceUuids}');
                // print('  📱 Platform Name: ${device.platformName}');
                // print('  🪪 Remote ID (MAC or UUID): ${device.remoteId}');

                if (!deviceFound && FaceLocalData.adminMacId == (deviceId.toLowerCase().trim())) {
                  deviceFound = true;
                  BluetoothConstants.connectedDevice = result.device;
                  // await result.device.connect();
                  // // Get write and read characteristics
                  // BluetoothConstants.characteristicForWrite =await getWriteCharacteristic(result.device);

                  await _cleanupScan();

                  if (!hasInternet) await _onConnectPressed(result.device);

                  if (mounted) {
                    setState(() {
                      isDeviceConnected = true;
                      isSearching = false;
                    });
                  }

                  return;
                }
              }
            }
          }

          if (mounted) setState(() {});
        },
        onError: (error) {
          debugPrint("[problem] Scan error: $error");
          _cleanupScan();
        },
        onDone: () {
          // debugPrint("Scan completed");
        },
      );

      await Future.delayed(Duration(seconds: SCAN_TIMEOUT_SECONDS));

      if (!deviceFound) {
        await _cleanupScan();
        // DSnackBar.errorSnackBar(title: 'Device not found. Please try again.');
      }
    } catch (e) {
      debugPrint("[problem] Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}');
    } finally {
      if (mounted) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  Future<void> _onConnectPressed(BluetoothDevice device, {int retryCount = 0}) async {
    if(_alreadyTryConnect)
    {
      return;
    }
    _alreadyTryConnect = true;

    // print('before connect');
    try {
      // print('before connect1');

      await device.connect();
      // print('after try  connect1');

      BluetoothConstants.connectedDevice = device;

      // setState(() {});
      // checkPasswordDialog(context, device);

      // Get write and read characteristics
      // print('after try store  connect1');

      try {
        BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
        BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);
        await TimeHitforDevice(device);
      } catch (e) {
        print('[problem] characteristics not working:');
      }
      // print('[problem] after characteristics  connect1');

      // List<int> commandBytes = [0x00];
      // await BluetoothConstants.characteristicForWrite!.write(commandBytes);
    } catch (e) {
      await disconnectAllBluetoothDevices();
    }
    _alreadyTryConnect = false;
  }

  Future<void> TimeHitforDevice(BluetoothDevice device) async {
    // print('try to get data from Device');
    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    try {
      // Replace with your Bluetooth read time command
      List<int> readTimeCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x46];
      await BluetoothConstants.characteristicForWrite!.write(readTimeCommand);
      List<int> timeValue = await BluetoothConstants.characteristicForRead!.read();

      // Parse machine time (assuming received values are [hour, minute, second])
      int machineHour = convertGetValueToint(timeValue[5]);
      int machineMinute = convertGetValueToint(timeValue[6]);
      int machineSecond = convertGetValueToint(timeValue[7]); // Assuming second value exists

      DateTime machineDateTime = DateTime.now().copyWith(
        hour: machineHour,
        minute: machineMinute,
        second: machineSecond,
      );
      timeProvider.setCustomTime(machineDateTime);

      // print('machineDateTime : $machineDateTime');
      foundTimeFromDevice = true;
      await disconnectAllBluetoothDevices();
    } catch (e) {
      foundTimeFromDevice = false;
      // print('something wrong with Read Time command');
    }
  }

  Future<void> _cleanupScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await _scanSubscription?.cancel();
      _scanSubscription = null;
    } catch (e) {
      debugPrint(" [problem] Error cleaning up scan: $e");
    }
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

  // Future<void> _haveInternet() async {
  //   hasInternet = await haveInternetConnect();
  // }

  Future<void> _TimeGetFromServer() async {
    // print('initializing');
    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    // timeProvider.setInitialized(false);
    await timeProvider.initialize();
    // print('initialized');
  }

  Future<void> showPayPeriodAndRulesRemainder() async {
    final databaseHelper = faceDatabaseHelper();

    Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(int.parse("999"),macId: FaceLocalData.adminMacId);
    // Fetch rules
    final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(999,macId: FaceLocalData.adminMacId);

    if (payData == null && ruleMaps == null) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseSelectPayPeriodAndSalaryRulesFirst}");
    } else if (payData == null) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseSelectPayPeriodFirst}");
    } else if (ruleMaps == null) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseSelectSalaryRulesFirst}");
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    // Remove the observer
    WidgetsBinding.instance.removeObserver(this);
    disconnectAllBluetoothDevices();
    _deviceConnectchecktimer?.cancel();
    _scanSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.paused:
        disconnectAllBluetoothDevices();
        // print('homePage:paused');
        break;
      case AppLifecycleState.inactive:
      // print('homePage:inactive');
        _handleAppGoingToBackground();
        break;
      case AppLifecycleState.resumed:
      // print('homePage:resumed');
        _handleAppReturningToForeground();
        break;
      case AppLifecycleState.detached:
      // print('homePage:detached');
        _handleAppDetached();
        break;
      case AppLifecycleState.hidden:
      // print('homePage:hidden');
        break;
    }
  }

  void _handleAppGoingToBackground() {
    isDeviceConnected = false;
    hasInternet = false;
    if(_scanSubscription!=null)_scanSubscription?.cancel();

  }

  void _handleAppReturningToForeground() async {
    scanForAttendanceDevice();
  }

  void _handleAppDetached() {

  }


  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    // print('height X width : $height $width');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.faceAttendance}',
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        actions: [
          // if (widget.fromEmployee != null)
          //   IconButton(
          //     onPressed: () {
          //       Navigator.pop(context);
          //     },
          //     icon: SvgPicture.asset(
          //       DIcons.switching,
          //       height: 25.h,
          //     ),
          //   ),

          // if(widget.fromEmployee==null)
          //   IconButton(
          //     onPressed: () async {
          //
          //       bool yesOrNo = await _showLogOutConfirmationDialog(context);
          //       if(yesOrNo)
          //       {
          //         CustomAlertDialog()
          //             .showAlertCircular('Logging out...');
          //         await resetFullData();
          //         Navigator.of(context).pushAndRemoveUntil(
          //           MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
          //               (Route<dynamic> route) => false,
          //         );
          //
          //       }
          //
          //
          //     },
          //     icon: Icon(
          //       Icons.logout,
          //       size: 25.h,
          //       color: DColors.primary,
          //     ),
          //   ),
          //
          // SizedBox(
          //   width: 10.w,
          // ),
        ],
      ),
      body: Consumer3<HomePageProvider,DailyAttendanceProvider,DeviceManagementProvider>(
        builder: (context, provider,dailyAttendanceProvider,deviceProvider, child) {
          // print('list : ${provider.attendanceData}');
          return loading
              ? AttendanceShimmerPage()
              : RefreshIndicator(
            key: _refreshKey,
            onRefresh: () async {
              if(!mounted) {
                return;
              }

              await ReloadAllFunctions(provider);
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row(
                    //   children: [
                    //     InkWell(
                    //       onTap: () async {
                    //         if(dailyAttendanceProvider.employee==null)
                    //           {
                    //             showDialog(
                    //               context: context,
                    //               barrierColor: Colors.black.withOpacity(0.9),
                    //               builder: (_) => GestureDetector(
                    //                 onTap: () => Navigator.pop(context),
                    //                 child: Center(
                    //                   child: Hero(
                    //                     tag: 'profileImage',
                    //                     child: Image(
                    //                       image: getProfileImage(provider.profileImage),
                    //                       fit: BoxFit.contain,
                    //                     ),
                    //                   ),
                    //                 ),
                    //               ),
                    //             );
                    //           }
                    //         else
                    //           {
                    //             await Navigator.push(context, MaterialPageRoute(builder: (context)=>EmployeeDetails(employee: dailyAttendanceProvider.employee!)));
                    //             await dailyAttendanceProvider.refreshAdminEmployee(context);
                    //           }
                    //       },
                    //       child: CircleAvatar(
                    //         radius: 40.w,
                    //         backgroundImage: getProfileImage(provider.profileImage),
                    //       ),
                    //     ),
                    //     SizedBox(width: 14.w),
                    //     Column(
                    //       crossAxisAlignment: CrossAxisAlignment.start,
                    //       children: [
                    //         // Text(
                    //         //   provider.userName,
                    //         //   style: TextStyle(
                    //         //       fontSize: 16.sp,
                    //         //       fontWeight: FontWeight.w500,
                    //         //       color: DColors.black),
                    //         // ),
                    //         Text(
                    //           wrapAtSpaces(provider.userName, maxPerLine: 12), // use 7 if you prefer
                    //           softWrap: true,
                    //           maxLines: null,
                    //           overflow: TextOverflow.ellipsis,
                    //           style:
                    //               TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: DColors.black),
                    //         ),
                    //         Text(
                    //           provider.useId,
                    //           style: TextStyle(
                    //             fontSize: 12.sp,
                    //             fontWeight: FontWeight.normal,
                    //             color: DColors.primary.withOpacity(0.6),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //     // if (isDeviceConnected && (hasInternet || foundTimeFromDevice)) ...[
                    //     //   Spacer(),
                    //     //   Showcase(
                    //     //     key: _homeOne,
                    //     //     title: "Attendance Button",
                    //     //     description: "You can give punch by the button",
                    //     //     child: OutlinedButton.icon(
                    //     //       onPressed: () async {
                    //     //         setState(() {
                    //     //           isActive = !isActive;
                    //     //         });
                    //     //         await GiveAttendanceAll();
                    //     //
                    //     //         setState(() {
                    //     //           isActive = !isActive;
                    //     //         });
                    //     //       },
                    //     //       icon: SvgPicture.asset(
                    //     //         DIcons.face_id,
                    //     //         height: 20,
                    //     //       ),
                    //     //       label: Text(
                    //     //         'Attendance',
                    //     //         style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                    //     //       ),
                    //     //       style: OutlinedButton.styleFrom(
                    //     //         side: const BorderSide(color: Color(0xffd6e6f0)),
                    //     //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    //     //         shape: RoundedRectangleBorder(
                    //     //           borderRadius: BorderRadius.circular(40),
                    //     //         ),
                    //     //       ),
                    //     //     ),
                    //     //   ),
                    //     //
                    //     //   Spacer(),
                    //     // ],
                    //     // if (!isDeviceConnected || (!hasInternet && !foundTimeFromDevice)) ...[
                    //     //   Spacer(),
                    //     //   OutlinedButton(
                    //     //     onPressed: isSearching
                    //     //         ? null
                    //     //         : () async {
                    //     //             await scanForAttendanceDevice();
                    //     //           },
                    //     //     style: OutlinedButton.styleFrom(
                    //     //       side: const BorderSide(color: Color(0xffd6e6f0)),
                    //     //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    //     //       shape: RoundedRectangleBorder(
                    //     //         borderRadius: BorderRadius.circular(20),
                    //     //       ),
                    //     //     ),
                    //     //     child: isSearching
                    //     //         ? SizedBox(
                    //     //             height: 20,
                    //     //             width: 20,
                    //     //             child: CircularProgressIndicator(
                    //     //               strokeWidth: 2,
                    //     //               color: DColors.primary,
                    //     //             ),
                    //     //           )
                    //     //         : Row(
                    //     //             mainAxisSize: MainAxisSize.min,
                    //     //             children: [
                    //     //               SvgPicture.asset(
                    //     //                 DIcons.refresh,
                    //     //                 height: 20.h,
                    //     //               ),
                    //     //               const SizedBox(width: 8),
                    //     //               Text(
                    //     //                 'Refresh',
                    //     //                 style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                    //     //               ),
                    //     //             ],
                    //     //           ),
                    //     //   ),
                    //     //   Spacer(),
                    //     // ]
                    //   ],
                    // ),
                    // SizedBox(height: 30.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${AppLocalizations.of(context)!.attendanceOverview}",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: DColors.primary,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            DateTime? newdate = await datePicker(provider.selectedDate);
                            if (newdate != null) {
                              provider.updateSelectedDate(newdate);
                              await ReloadAllFunctions(provider);
                            }
                          },
                          icon: SvgPicture.asset(
                            DIcons.calender,
                            height: 20.sp,
                          ),
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(provider.formatDate(context,provider.selectedDate),
                                  style: TextStyle(fontSize: 12.sp, color: DColors.black)),
                              Icon(
                                Icons.chevron_right,
                                color: DColors.primary.withOpacity(0.6),
                                size: 20.sp,
                              ),
                            ],
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0.5,
                            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 5.sp),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                width: 1,
                                color: DColors.fborder,
                              ),
                            ),
                          ).copyWith(
                            side: MaterialStateProperty.all(
                              BorderSide(width: 1, color: DColors.fborder),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Divider(
                      height: 2.h,
                      color: DColors.primary.withOpacity(0.2),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${AppLocalizations.of(context)!.selectDevice}",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: DColors.primary,
                          ),
                        ),
                        // Replace your DropdownButton2 with this
                        DropdownButtonHideUnderline(
                          child: DropdownButton2<DeviceModel>(
                            customButton: Container(
                              padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(width: 1, color: DColors.fborder),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 2,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedDevice?.deviceName ?? nameOfDevice,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: DColors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 8.sp),
                                  Icon(
                                    Icons.chevron_right,
                                    color: DColors.primary.withOpacity(0.6),
                                    size: 20.sp,
                                  ),
                                ],
                              ),
                            ),

                            items: deviceProvider.deviceList.map((device) {
                              final bool isSelected = _selectedDevice != null && device.macAddress == _selectedDevice!.macAddress;
                              return DropdownItem<DeviceModel>(
                                value: device,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          device.deviceName ?? "${AppLocalizations.of(context)!.unknownDevice}",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                            color: isSelected ? DColors.fBlack : DColors.fBlack.withOpacity(0.6),
                                          ),
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        SizedBox(width: 8.sp),
                                        Icon(Icons.check, size: 16.sp, color: DColors.primary),
                                      ]
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),

                            isDense: false,
                            isExpanded: true,
                            onChanged: (selectedDevice) async {
                              if (selectedDevice != null) {
                                // update local state first so the opened list shows selection (if you want immediate visual feedback)
                                setState(() {
                                  _selectedDevice = selectedDevice;
                                  nameOfDevice = selectedDevice.deviceName ?? "${AppLocalizations.of(context)!.unknownDevice}";
                                });

                                // let dialog render
                                await Future.delayed(const Duration(milliseconds: 50));
                                CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.switching}...');

                                try {
                                  await localSaving(selectedDevice);
                                  // print('new Mac ID : ${FaceLocalData.adminMacId}');
                                  await faceDatabaseHelper().ensureMacIdInitialized(FaceLocalData.adminMacId);
                                  await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);
                                  await deviceProvider.setActiveDeviceByMac(selectedDevice.macAddress!);

                                  bool tableEmpty = await faceDatabaseHelper()
                                      .isPayPeriodisEmpty(macId: selectedDevice.macAddress!);

                                  if (!tableEmpty) {
                                    await LocalPushToAdminNavigationPage(context);
                                    await DissconnectEmployeeSyncWebsocketAndConnectNewOne();
                                    // callIsolateForEmployeeList(macId: selectedDevice.macAddress!);
                                  } else {
                                    if(!hasInternet)
                                    {
                                      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.noInternet}");
                                      Navigator.pop(context);
                                      return;
                                    }
                                    final prefs = await SharedPreferences.getInstance();
                                    await prefs.setBool('firstTime', false);
                                    await pushToAdminNavigationPage(context);
                                    await DissconnectEmployeeSyncWebsocketAndConnectNewOne();
                                  }

                                  Navigator.pop(context); // close loading
                                  DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.deviceActivatedSuccessfully}", icon: 0);
                                } catch (e) {
                                  Navigator.pop(context);
                                  DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.failedToActivateDevice}");
                                }

                                // setState already done — if you want to force rebuild again:
                                setState(() {});
                              }
                            },

                            dropdownStyleData: DropdownStyleData(
                              maxHeight: 300,
                              width: 190.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                              ),
                            ),
                            // menuItemStyleData: MenuItemStyleData(
                            //   padding: EdgeInsets.symmetric(horizontal: 16.sp),
                            // ),
                          ),
                        ),


                      ],
                    ),
                    SizedBox(height: 20.h),
                    Showcase(
                      key: _homeTwo,
                      title: '${AppLocalizations.of(context)!.allData}',
                      description: "${AppLocalizations.of(context)!.findAllPresentAbsentLate}",
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: provider.attendanceData.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                          childAspectRatio: width < 430
                              ? 1.0
                              : (width < 801)
                              ? 1.1
                              : 1.3,
                        ),
                        itemBuilder: (context, index) {
                          final adminNavigationProvider =
                          Provider.of<AdminNavigationProvider>(context, listen: false);
                          final data = provider.attendanceData[index];
                          return InkWell(
                            onTap: () {
                              if (widget.fromEmployee != null) {
                                return;
                              }
                              if (index == 0) {
                                adminNavigationProvider.setIndex(3);
                              } else if (index == 1) {
                                adminNavigationProvider.setDailyAttendanceTabIndex(0);
                                adminNavigationProvider.setIndex(2);
                              } else if (index == 2) {
                                adminNavigationProvider.setDailyAttendanceTabIndex(1);
                                adminNavigationProvider.setIndex(2);
                              } else if (index == 3) {
                                adminNavigationProvider.setDailyAttendanceTabIndex(0);
                                adminNavigationProvider.setIndex(2, fromHome: true);
                              }
                            },
                            child: attendanceCard(
                              getHomePageTitle(context,index),
                              data['count'],
                              data['icon'],
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      '${AppLocalizations.of(context)!.leaveSummary}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.primary,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Divider(
                      height: 2.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),
                    SizedBox(height: 15.h),
                    ...provider.leaveSummaryData
                        .where((data) {
                      final countString = data['count'] ?? '0';
                      final count = int.tryParse(countString.split(' ').first) ?? 0;
                      return count != 0;
                    })
                        .map(
                          (data) => InkWell(
                        onTap: () {
                          if (widget.fromEmployee != null) {
                            return;
                          }
                          final adminNavigationProvider =
                          Provider.of<AdminNavigationProvider>(context, listen: false);
                          adminNavigationProvider.setIndex(4);

                          Navigator.push(
                              context, MaterialPageRoute(builder: (context) => LeaveListManagement()));
                        },
                        child: leaveSummary(data['title']!, data['count']!),
                      ),
                    )
                        .toList(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      // floatingActionButton:
      // FloatingActionButton(onPressed: () async {
      //   String? test = await AdminLoginService().getDeviceRules(FaceLocalData.adminMacId);
      //   print('test: type : ${test.runtimeType}');
      //
      // }, child: Icon(Icons.add)),
    );
  }

  String getHomePageTitle(BuildContext context, int index) {
    final loc = AppLocalizations.of(context)!;

    final List<String> titles = [
      loc.totalEmployees,
      loc.presentEmployee,
      loc.absentEmployee,
      loc.latePunch,
    ];

    return titles[index];
  }


  String wrapAtSpaces(String s, {int maxPerLine = 8}) {
    final buf = StringBuffer();
    int i = 0;
    while (i < s.length) {
      int lineEnd = (i + maxPerLine < s.length) ? i + maxPerLine : s.length;

      // Prefer to break at the last space before the limit
      int space = s.lastIndexOf(' ', lineEnd - 1);
      if (space >= i) {
        buf.write(s.substring(i, space));
        buf.write('\n');
        i = space + 1; // skip the space
      } else {
        // No space within limit -> hard break
        buf.write(s.substring(i, lineEnd));
        if (lineEnd < s.length) buf.write('\n');
        i = lineEnd;
      }
    }
    return buf.toString().trimRight();
  }

  int macFirst6ToInt(String mac) {
    // Remove separators like _, :, -
    String cleanMac = mac.replaceAll(RegExp(r'[_:-]'), '');

    // Take the first 6 hex digits
    String first6 = cleanMac.substring(0, 6);

    // Convert hex to decimal
    return int.parse(first6, radix: 16);
  }

  // Future<void> startTimer() async {
  //   final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
  //
  //   homeTimer = Timer.periodic(Duration(seconds: 10), (timer) async {
  //
  //
  //     if (SendingAttendanceToApi) {
  //       return;
  //     }
  //
  //     try {
  //
  //       SendingAttendanceToApi = true;
  //
  //       dailyAttendanceProvider.doingApiPushAlready = false;
  //       bool complete = await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin();
  //       hasInternet = await haveInternetConnect();
  //
  //       if (complete && mounted) {
  //         _refreshKey.currentState?.show();
  //       }
  //     } catch (e) {
  //       print("home page : $e");
  //     } finally {
  //       SendingAttendanceToApi = false;
  //
  //     }
  //   });
  // }

  Future<bool> haveInternetConnect() async {
    return  await InternetManager.instance.isConnected();
  }


  Future<DateTime?> datePicker(DateTime datetime) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: datetime,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    return newDate;
  }

  Color getIconColor(String title) {
    return Color(0x1A44AEF9);
  }

  Widget attendanceCard(String title, String count, String svgAssets) {
    Color color = getIconColor(title);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A44AEF9),
            offset: Offset(0, 4), // x: 0px, y: 4px
            blurRadius: 12, // blur: 12px
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            height: 40.h,
            width: 40.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Color(0x1A44AEF9),
            ),
            child: SvgPicture.asset(svgAssets, height: 20.sp, color: DColors.primary),
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal, color: DColors.fBlack),
          ),
          SizedBox(height: 4.h),
          Text(
            count,
            style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w700, color: DColors.fBlack),
          ),
        ],
      ),
    );
  }

  ImageProvider getProfileImage(String image) {
    if (image.isEmpty) {
      return AssetImage(DIcons.profile_image);
    }
    try {
      // print('getPRofile first $image');

      return MemoryImage(base64Decode(image));
    } catch (e) {
      print("[problem] Base64 decoding failed: $e");
    }
    // print('getPRofile');

    return AssetImage(DIcons.profile_image);
  }

  Widget leaveSummary(String title, String count) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8), // Optional: to match Card look
        boxShadow: [
          BoxShadow(
            color: Color(0x1A44AEF9), // Soft shadow
            offset: Offset(0, 2), // x: 0, y: 2
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getLeaveCategory(context,title),
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400, color: Colors.black),
            ),
            Text(
              count,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getLeaveCategory(BuildContext context, String ct) {
    ct = ct.toLowerCase();

    final leaveMap = {
      'maternity leave': AppLocalizations.of(context)!.maternityLeave,
      'marriage leave': AppLocalizations.of(context)!.marriageLeave,
      'paternity leave': AppLocalizations.of(context)!.paternityLeave,
      'sick leave': AppLocalizations.of(context)!.sickLeave,
      'casual leave': AppLocalizations.of(context)!.casualLeave,
      'earned leave': AppLocalizations.of(context)!.earnedLeave,
      'without pay leave': AppLocalizations.of(context)!.withoutPayLeave,
      'rest leave': AppLocalizations.of(context)!.restLeave,
      'others': AppLocalizations.of(context)!.others,
    };

    return leaveMap[ct] ?? ct;
  }

  Future<void> LoadAllFromLocal(HomePageProvider provider) async {}

  Future<void> ReloadAllFunctions(HomePageProvider provider) async {
    // callIsolateForEmployeeList(macId: FaceLocalData.adminMacId);
    // print('called reload Function');
    if (alreadingReloading) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.bePatient}...');
      return;
    }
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

    try {
      final prefs = await SharedPreferences.getInstance();
      FaceLocalData.currentPhoto = prefs.getString('photo') ?? '';
      provider.setProfileImage(FaceLocalData.currentPhoto);
    } catch (e) {
      print('[problem] Error setting profile image: $e');
    }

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

    alreadingReloading = true;

    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final leaveApplicationProvider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    // print('called reload Function1');
    try {
      // Load employee data
      await Future.wait([
        employeeProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId),
        deviceProvider.loadDevices(FaceLocalData.adminMacId),
      ]);

      // print('nowProfiles: ${employeeProvider.profiles}');

      // Attendance data
      dailyAttendanceProvider.updateSelectedDate(provider.selectedDate);
      // await dailyAttendanceProvider.fetchAttendanceByDateAndDevice(
      //   context,
      //   macId: FaceLocalData.adminMacId,
      //   date: formatDateToYMD(dailyAttendanceProvider.selectedDate!),
      // );

      try {
        await Future.wait([
          dailyAttendanceProvider.fetchAttendanceByDateAndDevice(
            context,
            macId: FaceLocalData.adminMacId,
            date: formatDateToYMD(dailyAttendanceProvider.selectedDate!),
          ),
          leaveApplicationProvider.getAllApplication(FaceLocalData.adminMacId),
        ]);

        // print('called reload Function3');

        final nowTime = provider.selectedDate.toIso8601String().split('T').first;
        // print("nowTime : $nowTime");

        List<Future> futures = [];

        for (var leave in leaveApplicationProvider.allEmployeeApllication) {
          futures.add(Future(() {
            // print("leave: ${leave.createdAt}");
            if (!isDateInRange(
                dateRange: [leave.startDate, leave.endDate.isEmpty ? leave.startDate : leave.endDate],
                nowDate: nowTime)) {
              return; // Skip this leave if the date is not in range
            }

            // print('comes: ${leave.employeeId}');
            final category = leave.leaveCategory.toLowerCase().trim();
            if (sickKeywords.contains(category)) {
              sickLeave++;
            }
            else if(earnKeywords.contains(category)) earnedLeave++;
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
          }));
        }

// Wait for all futures to complete
        await Future.wait(futures);

        // final nowTime =
        //     provider.selectedDate.toIso8601String().split('T').first;
        // print("nowTime : $nowTime");
        // for (var leave in leaveApplicationProvider.allEmployeeApllication) {
        //   print("leave: ${leave.createdAt}");
        //   if (!isDateInRange(
        //       dateRange: [leave.startDate, leave.endDate.isEmpty?leave.startDate:leave.endDate], nowDate: nowTime)) {
        //     continue;
        //   }
        //
        //   print('comes: ${leave.employeeId}');
        //   final category = leave.leaveCategory.toLowerCase().trim();
        //   if (sickKeywords.contains(category))
        //     sickLeave++;
        //   else if (casualKeywords.contains(category))
        //     casualLeave++;
        //   else if (annualKeywords.contains(category))
        //     annualLeave++;
        //   else if (maternityKeywords.contains(category))
        //     maternityLeave++;
        //   else if (paternityKeywords.contains(category))
        //     paternityLeave++;
        //   else if (bereavementKeywords.contains(category))
        //     bereavementLeave++;
        //   else if (marriageKeywords.contains(category))
        //     marriageLeave++;
        //   else if (compensatoryKeywords.contains(category))
        //     compensatoryLeave++;
        //   else if (unpaidKeywords.contains(category))
        //     unpaidLeave++;
        //   else if (studyKeywords.contains(category))
        //     studyLeave++;
        //   else if (emergencyKeywords.contains(category))
        //     emergencyLeave++;
        //   else if (publicHolidayKeywords.contains(category))
        //     publicHoliday++;
        //   else if (adoptionKeywords.contains(category))
        //     adoptionLeave++;
        //   else if (parentalKeywords.contains(category))
        //     parentalLeave++;
        //   else if (religiousKeywords.contains(category))
        //     religiousLeave++;
        //   else
        //     otherLeave++;
        // }
      } catch (e) {
        print('[problem] Error fetching leave applications: $e');
      }

      // Count late employees
      int lateCount = 0;
      if(!mounted||!context.mounted)
      {
        return;
      }
      if (dailyAttendanceProvider.presentList.isNotEmpty) {
        // Create a list of futures
        List<Future> futures = [];

        for (final employee in employeeProvider.profiles) {
          // Add the checkLateOnNot function call for each employee to the futures list
          futures.add(Future(() async {
            if (await dailyAttendanceProvider.checkLateOnNot(employee, context)) {
              lateCount++;
            }
          }));
        }

        // Wait for all futures to complete
        await Future.wait(futures);
      }
      int totalValidEmployee = employeeProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;

      // Update UI state
      provider.setTotalEmployee(totalValidEmployee);
      provider.setPresentEmployee(dailyAttendanceProvider.presentList.length);
      provider.setAbsentEmployee(dailyAttendanceProvider.absentList.length);
      provider.setLatePunch(lateCount);

      //print all these
      // print('sickLeave: $sickLeave');
      // print('casualLeave: $casualLeave');
      // print('annualLeave: $annualLeave');
      // print('maternityLeave: $maternityLeave');
      // print('paternityLeave: $paternityLeave');
      // print('bereavementLeave: $bereavementLeave');
      // print('marriageLeave: $marriageLeave');
      // print('compensatoryLeave: $compensatoryLeave');
      // print('unpaidLeave: $unpaidLeave');
      // print('studyLeave: $studyLeave');
      // print('emergencyLeave: $emergencyLeave');
      // print('publicHoliday: $publicHoliday');
      // print('adoptionLeave: $adoptionLeave');
      // print('parentalLeave: $parentalLeave');
      // print('religiousLeave: $religiousLeave');
      // print('otherLeave: $otherLeave');

      provider.setSickLeave(sickLeave);
      provider.setCasualLeave(casualLeave);
      provider.setAnnualLeave(annualLeave);
      provider.setEarnedLeave(earnedLeave);
      provider.setOtherLeave(otherLeave);
      provider.setMaternityLeave(maternityLeave);
      provider.setPaternityLeave(paternityLeave);
      provider.setBereavementLeave(bereavementLeave);
      provider.setMarriageLeave(marriageLeave);
      provider.setCompensatoryLeave(compensatoryLeave);
      provider.setUnpaidLeave(unpaidLeave);
      provider.setStudyLeave(studyLeave);
      provider.setEmergencyLeave(emergencyLeave);
      provider.setPublicHoliday(publicHoliday);
      provider.setAdoptionLeave(adoptionLeave);
      provider.setParentalLeave(parentalLeave);
      provider.setReligiousLeave(religiousLeave);
    } catch (e, stackTrace) {
      print("[problem] Error during reload: $e\n$stackTrace");
    } finally {
      alreadingReloading = false;
      if (!mounted) return;
      setState(() {});
    }
  }

  bool isDateInRange({
    required List<String> dateRange, // [left, right]
    required String nowDate, // yyyy-MM-dd format
  }) {
    if (dateRange.length != 2) return false;

    final startDate = DateTime.parse(dateRange[0]);
    final endDate = DateTime.parse(dateRange[1]);
    final current = DateTime.parse(nowDate);

    return current.isAtSameMomentAs(startDate) ||
        current.isAtSameMomentAs(endDate) ||
        (current.isAfter(startDate) && current.isBefore(endDate));
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> pushToEmployeeNavigationPage(BuildContext context) async {
    final timeProvider = await Provider.of<TimeProvider>(context, listen: false);
    // timeProvider.setInitialized(false);
    await timeProvider.initialize();

    Provider.of<DailyAttendanceProvider>(context, listen: false).updateSelectedDate(timeProvider.currentDateTime);

    final provider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    await provider.loadEmployee();
    await provider.loadAttendance(context,macId: FaceLocalData.employeeMacId);

    await Provider.of<EmployeeSideLeaveProvider>(context, listen: false)
        .fetchLeaveForEmployee(employeeId: FaceLocalData.employeeId, deviceMAC: FaceLocalData.employeeMacId);

    Provider.of<EmployeeNavigationProvider>(context, listen: false).setIndex(0);

    final epProvider = await Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(milliseconds: 100));

    final lAprovider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    await lAprovider.getAllApplication(FaceLocalData.employeeMacId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => EmployeeNavigationPage(
              asAdmin: true,
            )),
      );
    });
  }

  // Future<void> GiveAttendanceAll() async {
  //   final addEmployeeProvider = Provider.of<AddEmployeeProvider>(context, listen: false);
  //   final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
  //   final timeProvider = Provider.of<TimeProvider>(context, listen: false);
  //   await _TimeGetFromServer();
  //
  //   final List<File>? imgFile = await Navigator.push<List<File>?>(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => AdminFaceDetection(
  //         fontorback: 0,
  //       ),
  //     ),
  //   );
  //   addEmployeeProvider.pickImage(imgFile);
  //   if (imgFile != null) {
  //     final embedding = await addEmployeeProvider.getEmbedding();
  //     Employee? attEmployee;
  //     // attEmployee = (await addEmployeeProvider.checkFaceAlreadyRegisterOrNotReturnEmployee(embedding));
  //     if ((widget.previous != null && widget.previous == 0) || !FaceLocalData.previous) {
  //       final Map<String, int> counts = {};
  //       final Map<String, Employee> byId = {};
  //
  //       for (int i = 0; i < 3; i++) {
  //         final now = (await addEmployeeProvider.checkFaceAlreadyRegisterOrNotReturnEmployee(embedding));
  //         if (now != null && now.employeeId.isNotEmpty) {
  //           counts.update(now.employeeId, (v) => v + 1, ifAbsent: () => 1);
  //           byId[now.employeeId] = now;
  //         }
  //       }
  //       // print('counts : ${counts}');
  //       // print('byId : ${byId}');
  //
  //       if (counts.isNotEmpty) {
  //         final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
  //         if (best.value >= 2) {
  //           attEmployee = byId[best.key];
  //         } else {
  //           attEmployee = null;
  //         }
  //       } else {
  //         attEmployee = null;
  //       }
  //     } else {
  //       attEmployee = (await addEmployeeProvider.checkFaceAlreadyRegisterOrNotReturnEmployee(embedding));
  //     }
  //
  //     // print('attEmployee: $attEmployee ${attEmployee?.name} ${attEmployee?.employeeId} ${attEmployee?.macAddress}');
  //
  //     if (attEmployee != null) {
  //       bool? result;
  //       if(FaceLocalData.popUpConfirmationAdmin){
  //          result = await showDialog<bool>(
  //           context: context,
  //           barrierDismissible: false, // optional: user's must press a button
  //           builder: (_) => EmployeeConfirmDialog(
  //             imageData: attEmployee!.imageFile!,
  //             name: attEmployee.name!.split("<").first,
  //             empId: attEmployee.contactEmail.split("|").length > 1
  //                 ? attEmployee.contactEmail.split("|").last
  //                 : attEmployee.employeeId,
  //             department: attEmployee.department!,
  //             designation: attEmployee.designation!,
  //             time: timeProvider.currentDateTime,
  //           ),
  //         );
  //       }
  //
  //       // result == true -> user pressed Okay
  //         // result == false -> user pressed Cancel (or code returned false)
  //         // result == null -> dialog dismissed (if barrierDismissible: true)
  //       if ((result!=null&&result == true)||!FaceLocalData.popUpConfirmationAdmin) {
  //         attendanceDataUpdatetoDatabase(attEmployee.name??"",empId: attEmployee.employeeId, macId: FaceLocalData.adminMacId);
  //       } else {
  //         // canceled
  //       }
  //
  //
  //
  //
  //       // await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin();
  //       await _TimeGetFromServer();
  //     } else {
  //       addEmployeeProvider.setIsInitializedEmbeddingFalse();
  //       DSnackBar.errorSnackBar(title: "You are not registered yet");
  //     }
  //   } else {
  //     DSnackBar.errorSnackBar(title: 'No image selected');
  //   }
  //   addEmployeeProvider.pickImage(null);
  // }

  // Future<void> attendanceDataUpdatetoDatabase(String name,{required String empId, required String macId}) async {
  //   final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
  //   final now = await Provider.of<TimeProvider>(context, listen: false).currentDateTime;
  //   final currentTime = TimeOfDay.fromDateTime(now);
  //
  //   final attendance = await dailyAttendanceProvider.getTodayAttendanceDataIfGiven(empId, now);
  //   String encodedPunches = "";
  //
  //   if (attendance == null) {
  //     final List<TimeOfDay> punches = [currentTime];
  //     final List<String> punchesAsStrings = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
  //     encodedPunches = jsonEncode(punchesAsStrings);
  //
  //     await Future.wait([
  //       dailyAttendanceProvider.insertEmployeeAttendanceToAllEmployeeAttendance(
  //         AttendanceModel(empId: empId, date: now, checkIn: encodedPunches,checkOut: encodedPunches, macId: macId, status: "sync_need"),
  //       ).then((_){
  //         DSnackBar.successSnackBar(name: '${name.split("<").first}' ,title: 'you punched successfully!');
  //       }),
  //       employeApiService
  //           .punchAttendancetoAPI(
  //         empId: empId,
  //         date: now.toIso8601String().split('T').first,
  //         macId: macId,
  //         checkIn: encodedPunches,
  //         lunchTimeCheckIn: null,
  //         lunchTimeCheckOut: null,
  //         status: "synced",
  //       )
  //           .then((code) async {
  //         if (code == 200) {
  //           await allAttendanceLocalStorage.changethestatustoSynced(
  //             empId: empId,
  //             macId: macId,
  //             date: now.toIso8601String().split('T').first,
  //           );
  //           _refreshKey.currentState?.show();
  //         }
  //       })
  //     ]);
  //   } else {
  //     List<TimeOfDay> punches = [];
  //     List<TimeOfDay> checkOutpunches = [];
  //     if (attendance.checkIn != null) {
  //       final List<dynamic> decoded = jsonDecode(attendance.checkIn??"[]");
  //       final List<String> existingPunchesStr = decoded.cast<String>();
  //       punches = existingPunchesStr.map((s) => AttendanceModel.parseTime(s)).toList();
  //     }
  //     if (attendance.checkOut != null) {
  //       final List<dynamic> decoded = jsonDecode(attendance.checkOut??"[]");
  //       final List<String> existingPunchesStr = decoded.cast<String>();
  //       checkOutpunches = existingPunchesStr.map((s) => AttendanceModel.parseTime(s)).toList();
  //     }
  //
  //     punches.add(currentTime);
  //     checkOutpunches.add(currentTime);
  //     final updatedPunchesStr = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
  //     final updatedPunchesStr2 = checkOutpunches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
  //     final updatedCheckIn = jsonEncode(updatedPunchesStr);
  //     final updateCheckOut = jsonEncode(updatedPunchesStr2);
  //     encodedPunches = updatedCheckIn;
  //
  //     await Future.wait([
  //       dailyAttendanceProvider.updateCheckInByEmpDateMacIdFromAdmin(
  //         empId: attendance.empId,
  //         date: now.toIso8601String().split('T').first,
  //         macId: attendance.macId!,
  //         updatedCheckInJson: updatedCheckIn,
  //         updatedCheckOutJson: updateCheckOut
  //       ).then((_){
  //         DSnackBar.successSnackBar(name: '${name.split("<").first}' ,title: 'you punched successfully!');
  //       }),
  //       employeApiService
  //           .punchAttendancetoAPI(
  //         empId: empId,
  //         date: now.toIso8601String().split('T').first,
  //         macId: macId,
  //         checkIn: updatedCheckIn,
  //         lunchTimeCheckIn: null,
  //         lunchTimeCheckOut: null,
  //         status: "synced",
  //       )
  //           .then((code) async {
  //         if (code == 200) {
  //           await allAttendanceLocalStorage.changethestatustoSynced(
  //             empId: empId,
  //             macId: macId,
  //             date: now.toIso8601String().split('T').first,
  //           );
  //           _refreshKey.currentState?.show();
  //         }
  //       })
  //     ]);
  //   }
  //
  //   // int code = await employeApiService.punchAttendancetoAPI(
  //   //   empId: empId,
  //   //   date: now.toIso8601String().split('T').first,
  //   //   macId: macId,
  //   //   checkIn: encodedPunches,
  //   //   checkOut: null,
  //   //   lunchTimeCheckIn: null,
  //   //   lunchTimeCheckOut: null,
  //   //   status: "synced",
  //   // );
  //   // if (code == 200) {
  //   //   await allAttendanceLocalStorage.changethestatustoSynced(
  //   //       empId: empId, macId: macId, date: now.toIso8601String().split('T').first);
  //   // }
  //   // await Future.delayed(Duration(milliseconds: 100));
  // }


  Future<void> resetFullData() async {
    final employeeNotificaitonProvider =
    Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    final adminNotificaitonProvider =
    Provider.of<AdminNavigationProvider>(context, listen: false);
    final subAdminProvider = Provider.of<SubAdminProvider>(context,listen:false);
    // final currentEmployeeAtDatabase = CurrentEmployeeAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final dptDatabase = DeptDesignationDatabase();
    final deviceDatabase = DeviceDatabase();
    final databaseHelper = faceDatabaseHelper();
    final notiDbHelper = AdminNotificationDbHelper();
    final uDatabase = UserDatabase();
    // final taskHelper = TaskDatabase();
    final overtimeHelper = OvertimeEmployeeDatabase();
    final allAttendanceHelper = AllAttendanceDatabase();
    final adminHelper = AdminDatabase();

    // await currentEmployeeAtDatabase.clearAttendanceTable();
    await databaseHelper.deleteAllMacIdsData();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    // await taskHelper.clearAll();
    await overtimeHelper.clear();
    await allAttendanceHelper.clearAllAttendanceTables();
    await FaceLocalData.resetAll();
    await adminHelper.clearAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
    employeeNotificaitonProvider.disconnectNotificationSocket();
    adminNotificaitonProvider.disconnectNotificationSocket();
    subAdminProvider.SetAllTruePermissions();

  }

  Future<void> getDeviceName(String macId) async {

    String? additionalName = await DeviceDatabase().getAdditionalNameByMacId(macId);

    _selectedDevice = await DeviceDatabase().getDeviceByMac(macId);

    String? normalName = additionalName ?? await DeviceDatabase().getNameByMacId(macId);


    nameOfDevice = normalName ?? macId;

    if (mounted) {
      setState(() {});
    }
  }


  Future<void> localSaving(DeviceModel deviceModel) async {
    print('new MacID : ${deviceModel.macAddress}');
    FaceLocalData.adminMacId = deviceModel.macAddress!;
    // FaceLocalData.adminPassword = '';
    // print('FaceLocalData : ${FaceLocalData.adminMacId}');
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setBool('firstTime', false);
    await FaceLocalData.saveAdminData();
  }


  Future<void> pushToAdminNavigationPage(BuildContext context) async {
    print('sony:pushToNavigation');

    int sickLeave = 0, casualLeave = 0, annualLeave = 0,
        maternityLeave = 0, paternityLeave = 0, bereavementLeave = 0,
        marriageLeave = 0, compensatoryLeave = 0, unpaidLeave = 0,
        studyLeave = 0, emergencyLeave = 0, publicHoliday = 0,
        adoptionLeave = 0, parentalLeave = 0, religiousLeave = 0,
        otherLeave = 0;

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
    final religiousKeywords = ['religious', 'religious leave'];

    try {
      final timeProvider = Provider.of<TimeProvider>(context, listen: false);
      await timeProvider.initialize();

      final adminManagementProvider =
      Provider.of<AdminManagementProvider>(context, listen: false);
      final dAProvider =
      Provider.of<DailyAttendanceProvider>(context, listen: false);
      final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final deviceProvider =
      Provider.of<DeviceManagementProvider>(context, listen: false);
      final leaveProvider =
      Provider.of<LeaveApplicationProvider>(context, listen: false);
      final homeProvider = Provider.of<HomePageProvider>(context,listen: false);
      final navProvider =
      Provider.of<AdminNavigationProvider>(context, listen: false);
      print('sony:pushToNavigation1');
      final taskProvider =
      Provider.of<TaskProvider>(context, listen: false);

      try {
        dAProvider.updateSelectedDate(timeProvider.currentDateTime);
      } catch (e) {
        print('updateSelectedDate error: $e');
      }

      // try {
      //   await eProvider.loadProfiles();
      //   // await Future.delayed(const Duration(milliseconds: 10));
      // } catch (e) {
      //   print('loadProfiles error: $e');
      // }
      //
      // print('sony:pushToNavigation2');
      //
      // try {
      //   await deviceProvider.loadDevices(FaceLocalData.adminMacId);
      //   // await Future.delayed(const Duration(milliseconds: 10));
      // } catch (e) {
      //   print('loadDevices error: $e');
      // }
      //
      // try {
      //   await leaveProvider.getAllApplication(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('getAllApplication error: $e');
      // }
      print('sony:pushToNavigation: ${FaceLocalData.adminMacId}');

      await eProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);

      try {
        await Future.wait([
          deviceProvider.loadDevices(FaceLocalData.adminMacId).catchError((e) {
            print('loadDevices error: $e');
          }),
          leaveProvider
              .getAllApplication(FaceLocalData.adminMacId)
              .catchError((e) {
            print('getAllApplication error: $e');
          }),
          taskProvider
              .fetchAllTasksFromServer(FaceLocalData.adminMacId)
              .catchError((e) {
            print('get task error: $e');
          }),
          adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId)
              .catchError((e) {
            print('LoadAdmins error: $e');
          }),
          dAProvider.resetOvertimeLoaded().catchError((e) {
            print("afterResetOvertimeLoaded error: $e");
          }),
        ]);
        await Future.delayed(Duration(milliseconds: 20));
        await dAProvider
            .fetchAttendanceByDateAndDevice(
          context,
          macId: FaceLocalData.adminMacId,
          date: formatDateToYMD(dAProvider.selectedDate!),
        );
        // await Future.delayed(Duration(milliseconds: 20));
      } catch (e) {
        print('Unexpected error: $e');
      }
      print('sony:pushToNavigation2');

      try {
        List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication,dAProvider);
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
          else
          {
            otherLeave++;
            print('leave id : ${leave.employeeId} ${leave.leaveCategory}');
          }
        }
      } catch (e) {
        print('categorizing leaves error: $e');
      }
      print('sony:afterLeaveCount');

      // try {
      //   await dAProvider.fetchAttendanceByDateAndDevice(
      //     context,
      //     macId: FaceLocalData.adminMacId,
      //     date: formatDateToYMD(dAProvider.selectedDate!),
      //   );
      //   await dAProvider.resetOvertimeLoaded();
      //   print("afterResetOvertimeLoaded");
      // } catch (e) {
      //   print('fetchAttendance error: $e');
      // }

      int lateCount = 0;
      try {
        if (dAProvider.presentList.isNotEmpty) {
          for (final employee in eProvider.profiles) {
            if (await dAProvider.checkLateOnNot(employee,context)) {
              lateCount++;
            }
          }
        }
      } catch (e) {
        print('checkLateOnNot error: $e');
      }

      try {
        //debug list
        // print('total : ${eProvider.profiles.length} present : ${dAProvider.presentList.length} && absent: ${dAProvider.absentList.length}' );
        int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
        homeProvider.updateSelectedDate(timeProvider.currentDateTime);
        await homeProvider.setTotalEmployee(totalValidEmployee);
        await homeProvider.setPresentEmployee(dAProvider.presentList.length);
        await homeProvider.setAbsentEmployee(dAProvider.absentList.length);
        await homeProvider.setLatePunch(lateCount);

        await homeProvider.setSickLeave(sickLeave);
        await homeProvider.setCasualLeave(casualLeave);
        await homeProvider.setAnnualLeave(annualLeave);
        await homeProvider.setOtherLeave(otherLeave);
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
        print("HomeProvider update error: $e");
      }

      // try {
      //
      //   await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('TaskProvider fetch error: $e');
      // }

      // try {
      //   await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('LoadAdmins error: $e');
      // }

      print('sony:endpushToNavigation3');
    } catch (e) {
      print('Unexpected error in pushToAdminNavigationPage: $e');
    }
  }


  Future<void> LocalPushToAdminNavigationPage(BuildContext context) async {
    print('sony:pushToNavigation');

    int sickLeave = 0, casualLeave = 0, annualLeave = 0,
        maternityLeave = 0, paternityLeave = 0, bereavementLeave = 0,
        marriageLeave = 0, compensatoryLeave = 0, unpaidLeave = 0,
        studyLeave = 0, emergencyLeave = 0, publicHoliday = 0,
        adoptionLeave = 0, parentalLeave = 0, religiousLeave = 0,
        otherLeave = 0;
    int earnedLeave = 0;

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

    try {
      final timeProvider = Provider.of<TimeProvider>(context, listen: false);
      await timeProvider.initialize();

      final adminManagementProvider =
      Provider.of<AdminManagementProvider>(context,listen:false);
      final dAProvider =
      Provider.of<DailyAttendanceProvider>(context,listen:false);
      final eProvider = Provider.of<EmployeeProvider>(context,listen:false);
      final deviceProvider =
      Provider.of<DeviceManagementProvider>(context,listen:false);
      final leaveProvider =
      Provider.of<LeaveApplicationProvider>(context,listen:false);
      final homeProvider = Provider.of<HomePageProvider>(context,listen:false);
      final navProvider =
      Provider.of<AdminNavigationProvider>(context,listen:false);
      // print('sony:pushToNavigation1');
      final taskProvider =
      Provider.of<TaskProvider>(context,listen:false);

      try {
        dAProvider.updateSelectedDate(timeProvider.currentDateTime);
      } catch (e) {
        print('updateSelectedDate error: $e');
      }

      await eProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);

      try {
        await Future.wait([
          deviceProvider.loadDevices(FaceLocalData.adminMacId).catchError((e) {
            print('loadDevices error: $e');
          }),
          leaveProvider
              .getAllApplicationOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('getAllApplication error: $e');
          }),
          taskProvider
              .fetchAllTasksFromOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('get task error: $e');
          }),
          adminManagementProvider.LoadAdminsOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('LoadAdmins error: $e');
          }),
          dAProvider.loadOvertimeDataOffline(context,formatDateToYMD(dAProvider.selectedDate!),macID: FaceLocalData.adminMacId).catchError((e) {
            print("afterResetOvertimeLoaded error: $e");
          }),
        ]);
        await Future.delayed(Duration(milliseconds: 20));
        await dAProvider
            .fetchAttendanceByDateAndDeviceOffline(
          context,
          macId: FaceLocalData.adminMacId,
          date: formatDateToYMD(dAProvider.selectedDate!),
        );
        // await Future.delayed(Duration(milliseconds: 20));
      } catch (e) {
        print('Unexpected error: $e');
      }
      // print('sony:pushToNavigation2');

      try {
        List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication,dAProvider);
        for (var leave in tempAll) {
          // print('leave date : ${leave}');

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
          else {
            otherLeave++;
            print('leave id : ${leave.employeeId} ${leave.leaveCategory}');
          }
        }
      } catch (e) {
        print('categorizing leaves error: $e');
      }
      // print('sony:afterLeaveCount');

      // try {
      //   await dAProvider.fetchAttendanceByDateAndDevice(
      //     context,
      //     macId: FaceLocalData.adminMacId,
      //     date: formatDateToYMD(dAProvider.selectedDate!),
      //   );
      //   await dAProvider.resetOvertimeLoaded();
      //   print("afterResetOvertimeLoaded");
      // } catch (e) {
      //   print('fetchAttendance error: $e');
      // }

      int lateCount = 0;
      try {
        if (dAProvider.presentList.isNotEmpty) {
          for (final employee in eProvider.profiles) {
            if (await dAProvider.checkLateOnNot(employee,context)) {
              lateCount++;
            }
          }
        }
      } catch (e) {
        print('checkLateOnNot error: $e');
      }

      try {
        //debug list
        // print('total : ${eProvider.profiles.length} present : ${dAProvider.presentList.length} && absent: ${dAProvider.absentList.length}' );
        int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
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
        print("HomeProvider update error: $e");
      }

      // try {
      //
      //   await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('TaskProvider fetch error: $e');
      // }

      // try {
      //   await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('LoadAdmins error: $e');
      // }

      // print('sony:endpushToNavigation3');
    } catch (e) {
      print('Unexpected error in pushToAdminNavigationPage: $e');
    }
  }

  Future<void>DissconnectEmployeeSyncWebsocketAndConnectNewOne() async{
    await _connectToEmployeeSyncWebSocket();
  }

  Future<void> _connectToEmployeeSyncWebSocket() async {
    if (!mounted) return;

    final provider =
    Provider.of<AdminNavigationProvider>(context, listen: false);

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
// Future<void> startTimer() async {
//   // final employeeAttendanceProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
//   final dailyAttendanceProvider =
//       Provider.of<DailyAttendanceProvider>(context, listen: false);
//
//   homeTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
//     if (SendingAttendanceToApi) {
//       return; // Skip if already reloading
//     }
//     SendingAttendanceToApi = true;
//
//     dailyAttendanceProvider.doingApiPushAlready = false;
//     bool complete =
//         await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin();
//
//     if (complete) {
//       _refreshKey.currentState?.show();
//     }
//
//     SendingAttendanceToApi = false;
//   });
// }

// Future<void> startTimer() async {
//   final dailyAttendanceProvider =
//   Provider.of<DailyAttendanceProvider>(context, listen: false);
//
//   homeTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
//     if (SendingAttendanceToApi || internetChecking) {
//       return; // Avoid overlapping executions
//     }
//
//     internetChecking = true;
//     try {
//       bool hasInternet = await checkInternet();
//
//       if (!hasInternet) {
//         // Show the toast only if 10 seconds passed since last one
//         if (lastNoInternetToastTime == null ||
//             DateTime.now().difference(lastNoInternetToastTime!) > Duration(seconds: 15)) {
//           lastNoInternetToastTime = DateTime.now();
//           DSnackBar.informationSnackBar(title: "No internet connection now.",duration: 1);
//         }
//         return;
//       }
//
//       // Reset last toast time when internet is back
//       lastNoInternetToastTime = null;
//
//       SendingAttendanceToApi = true;
//
//       dailyAttendanceProvider.doingApiPushAlready = false;
//       bool complete =
//       await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin();
//
//       if (complete) {
//         _refreshKey.currentState?.show();
//       }
//     } catch (e) {
//       print("❌ Internet/API Error: $e");
//     } finally {
//       SendingAttendanceToApi = false;
//       internetChecking = false;
//     }
//   });
// }
//
// Future<bool> haveInternetConnect() async {
//   final List<InternetAddress> result;
//   try {
//     result = await InternetAddress.lookup('www.google.com');
//   } catch (e) {
//     return false;
//   }
//   return true;
// }
//
// Future<bool> checkInternet({Duration cacheDuration = const Duration(hours: 1)}) async {
//   bool hasConnection = await haveInternetConnect();
//   if (!hasConnection) {
//     print('No base internet connection.');
//     return false;
//   }
//
//   final prefs = await SharedPreferences.getInstance();
//   final lastCheckMillis = prefs.getInt('last_successful_api_check_hp');
//
//   final now = DateTime.now();
//   if (lastCheckMillis != null) {0
//     final lastCheckTime = DateTime.fromMillisecondsSinceEpoch(lastCheckMillis);
//     final elapsed = now.difference(lastCheckTime);
//
//     if (elapsed < cacheDuration) {
//       print('Using cached success. Last checked: $lastCheckTime');
//       return true;
//     }
//   }
//
//   // Make the real server call
//   final url = Uri.parse('${FaceLocalData.apiBase}/salaryRules/all');
//
//   try {
//     final response = await http.get(url);
//     if (response.statusCode == 200) {
//       print('API success. Data: ${response.body}');
//       await prefs.setInt('last_successful_api_check_hp', now.millisecondsSinceEpoch);
//       return true;
//     } else {
//       print('API failed: ${response.statusCode}');
//       return false;
//     }
//   } catch (e) {
//     print('API error: $e');
//     return false;
//   }
// }
}
