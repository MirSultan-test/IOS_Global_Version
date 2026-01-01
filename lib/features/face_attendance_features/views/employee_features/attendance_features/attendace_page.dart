import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:com.grozziie.printer/common_function/function/bluetooth_handler.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/add_employee_features/adminFaceDetection.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/employee_punch_guide_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/addemployeeprovider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/sub_admin_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/employee_face_detection/employee_face_detection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee.dart';
import '../../../models/notification_model.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../services/admin_login_service.dart';
import '../../../services/employee_api_service.dart';
import '../../../services/isolate_service.dart';
import '../../../widgets/animated_switch_button.dart';
import '../../../widgets/background_jobs.dart';
import '../../../widgets/employee_confirm_dialog.dart';
import '../../../widgets/fullshimmerpage.dart';
import '../../../widgets/notificationpopup.dart';
import '../../admin_features/navigation_features/admin_navigation_page.dart';
import '../employee_details_emp/employee_data.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({Key? key}) : super(key: key);

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> with WidgetsBindingObserver {
  // State variables
  TimeOfDay? _selectedTime;
  bool isActive = false;
  final loginService = AdminLoginService();
  final EmployeeApiService employeeApiService = EmployeeApiService();
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  bool isDeviceConnected = false;
  bool isHomeSelected = false;
  bool isSearching = false;
  bool deviceFound = false;
  final int punchDifferentTime = 0;
  bool _buttonsEnabled = true;
  bool _isLoading = false;
  bool _isProcessing = false;
  bool internetChecking = false;
  bool _isAlreadyConnectChecking = false;
  bool _alreadyLoadingAttendance = false;
  bool hasOfflinePunchPermission = false;

  bool _alreadyTryConnect = false;

  String? FaceattendanceDeviceId;
  StreamSubscription? _scanSubscription;
  final List<ScanResult> _scanResults = [];

  static const String DEVICE_SEARCH_KEY = "";
  static const int SCAN_TIMEOUT_SECONDS = 7;

  bool startCountDown = false;
  bool alreadyClick = false;
  Timer? _deviceConnectchecktimer;

  // final targetDeviceName = FaceLocalData.employeeMacId;
  List<String> targetDeviceName = [];
  bool oneTime = false;

  // bool hasInternet = false;
  bool homepunch = false;
  bool foundTimeFromDevice = false;

  //for first time must disconnect then connect websocket
  bool firstTimeWebsocket = true;

  bool _bgScheduled = false;
  DateTime? _lastBgAt;
  final GlobalKey _attOne = GlobalKey();
  final GlobalKey _attTwo = GlobalKey();
  final GlobalKey _attThree = GlobalKey();
  final GlobalKey _attFour = GlobalKey();
  final GlobalKey _attFive = GlobalKey();

  @override
  void initState() {
    print("come to Attendance page");
    super.initState();
    // Add the observer for app lifecycle
    WidgetsBinding.instance.addObserver(this);

    _connectToWebSocket();
    initializeBluetooth();
    _ifDeviceAlreadyConnected();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _TimeGetFromServer();
      _loadDevices();
      _loadAttendance();
      _checkAndStartShowcase();
    });
  }

  Future<void> _checkAndStartShowcase() async {
    final alreadyShown = FaceLocalData.employee_attendance_showcase;

    if (alreadyShown) {
      ShowCaseWidget.of(context).startShowCase([_attOne,_attTwo,_attThree,_attFour,_attFive]);
      FaceLocalData.employee_attendance_showcase = false;
      await FaceLocalData.saveAllShowcaseEmployeeSide();
    }
  }

  Future<void> _loadAttendance() async {
    await Provider.of<EmployeeAttendanceProvider>(context, listen: false)
        .loadAttendance(context, macId: FaceLocalData.employeeMacId);
  }

  Future<void> _TimeGetFromServer() async {
    // print('initializing');
    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    // timeProvider.setInitialized(false);
    await timeProvider.initialize();
    // print('initialized');
  }

  Future<void> _loadDevices() async {
    final empAttProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);

// Decode the JSON string
    List<dynamic> beforeList = jsonDecode(empAttProvider.employee!.listOfDevices!);

// Convert it to List<List<String>>
    List<List<String>> currentEmployeeDeviceList = List<List<String>>.from(beforeList.map((d) => List<String>.from(d)));
    targetDeviceName = currentEmployeeDeviceList.map((d) => d.first.toLowerCase()).toList();

    // print('targetDeviceName : $targetDeviceName');
  }

  Future<void> _ifDeviceAlreadyConnected() async {
    // debugPrint("Initializing periodic device connection check...");

    _deviceConnectchecktimer?.cancel();

    _deviceConnectchecktimer = Timer.periodic(const Duration(seconds: 20), (_) async {
      if (!deviceFound) {
        return;
      }
      if (_isAlreadyConnectChecking) {
        // debugPrint("Already checking device connection. Skipping this cycle.");
        return; // Skip if scan already in progress
      }

      _isAlreadyConnectChecking = true;

      try {
        // Check Bluetooth state first
        BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

        while (state != BluetoothAdapterState.on) {
          await FlutterBluePlus.turnOn();
          await Future.delayed(Duration(seconds: 2));
          state = await FlutterBluePlus.adapterState.first;

          if (state != BluetoothAdapterState.on) {
            // debugPrint("Bluetooth must be enabled to scan.");
            return;
          }
        }

        List<ScanResult> buffer = [];
        StreamSubscription<List<ScanResult>>? scanSubscription;

        // Start scanning
        await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

        scanSubscription = FlutterBluePlus.scanResults.listen((results) {
          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';


            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);


            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (targetDeviceName.contains(deviceId.toLowerCase().trim())) {
              bool alreadyExists = buffer.any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                buffer.add(result);

                if (!deviceFound) {
                  // debugPrint("Target device became visible. Updating UI...");
                  setState(() {
                    deviceFound = true;
                    isDeviceConnected = true;
                  });
                  FlutterBluePlus.stopScan();
                  scanSubscription?.cancel();
                  return;
                }
              }
            }
          }
        });

        await Future.delayed(const Duration(seconds: 5));

        if (buffer.isEmpty && deviceFound) {
          // debugPrint("Target device not visible anymore. Updating UI...");
          if (mounted) {
            setState(() {
              deviceFound = false;
              isDeviceConnected = false;
            });
          }
        }

        await FlutterBluePlus.stopScan();
        await scanSubscription?.cancel();
      } catch (e) {
        debugPrint("[problem] Scan error: $e");
      } finally {
        _isAlreadyConnectChecking = false;
      }
    });
  }

  Future<void> _connectToWebSocket() async {
    final provider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);

    // Register a handler to process received notifications
    provider.setNotificationHandler((message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);
    });

    if (!provider.isConnected) {
      if (firstTimeWebsocket) {
        // print('Employee websocket first Time :test50');
        provider.disconnectNotificationSocket();
        firstTimeWebsocket = false;
        await Future.delayed(Duration(milliseconds: 10));
      }
      await Future.delayed(Duration(seconds: 2));
      await provider.connectNotificationSocket(FaceLocalData.employeeMacId, FaceLocalData.employeeId);
    } else {
      // print('already Connect Websocket :test50');
    }
    int trymore = 0;
    // while (!provider.isConnected && trymore <= 5) {
    //   print('[WebSocket] Attempt #$trymore to connect...');
    //   await Future.delayed(Duration(seconds: 2));
    //
    //   trymore++;
    // }
    if (FaceLocalData.logOut) {
      provider.showLoadingAndLogout(context);
    }
    if (provider.employee == null) {
      return;
    }
    // if (!oneTime) {
    //   print('countOfUnread: ${provider.unreadCount}');
    //   if (provider.unreadCount > 0) {
    //     oneTime = true;
    //     _checkUnreadCountAndShowNotifications();
    //     print('oneTime: $oneTime');
    //   }
    //   print('oneTime: $oneTime');
    //
    // }

    // print('myEmployeeId: ${provider.employee!.employeeId}');
    // print("_websocket: ${provider.isConnected}");
  }

  Future<void> initializeBluetooth() async {
    await Permission.bluetoothScan.request();
    await Permission.bluetoothConnect.request();
    await Permission.location.request();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      setState(() {});
      await scanForAttendanceDevice();
    });
  }

  Future<void> scanForAttendanceDevice() async {
    // print('scanstarting....');
    if (isSearching) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.scanAlreadyInProgress}");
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
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.bluetoothMustBeEnabled}.");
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

      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) async {
          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';

            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);


            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (deviceName.toUpperCase().contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults.any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                _scanResults.add(result);
                // final device = result.device;
                // final adv = result.advertisementData;

                // print('🔍 Found Device');
                // print('  📛 Name (device.name): ${device.name}');
                // print('  📛 Adv Name (advertisementData.localName): ${adv.localName}');
                // print('  🆔 Device ID: ${device.id}');
                // print('  📡 RSSI: ${result.rssi}');
                // print('  🔗 Connectable: ${adv.connectable}');
                // print('  📦 Manufacturer Data: ${adv.manufacturerData}');
                // print('  📦 Service Data: ${adv.serviceData}');
                // print('  🧪 Service UUIDs: ${adv.serviceUuids}');
                // print('  📱 Platform Name: ${device.platformName}');
                // print('  🪪 Remote ID (MAC or UUID): ${device.remoteId}');

                if (!deviceFound && targetDeviceName.contains(deviceId.toLowerCase().trim())) {
                  deviceFound = true;
                  BluetoothConstants.connectedDevice = result.device;
                  // await result.device.connect();
                  // // Get write and read characteristics
                  // BluetoothConstants.characteristicForWrite =await getWriteCharacteristic(result.device);

                  await _cleanupScan();

                  if (!hasInternet&&hasOfflinePunchPermission) await _onConnectPressed(result.device);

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
        // if(!isHomeSelected) DSnackBar.errorSnackBar(title: 'Device not found. Please try again.');
      }
    } catch (e) {
      debugPrint("[problem] Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)?.bluetoothError}');
    } finally {
      if (mounted) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  Future<void> _onConnectPressed(BluetoothDevice device, {int retryCount = 0}) async {
    if (_alreadyTryConnect) {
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
        await disconnectAllBluetoothDevices();
        // print('characteristics not working:');
      }
      // print('after characteristics  connect1');

      // List<int> commandBytes = [0x00];
      // await BluetoothConstants.characteristicForWrite!.write(commandBytes);
    } catch (e) {
      await disconnectAllBluetoothDevices();
      // print('catch :error: connecting');
      // await Future.delayed(Duration(seconds: 2), () {
      //   _onConnectPressed(device, retryCount: retryCount + 1);
      // });
    }
    _alreadyTryConnect = false;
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

  String convertMacIdToUnderscoreFormat(String macId) {
    return macId.toLowerCase().replaceAll(':', '_');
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

  // Future<void> faceAttendace(EmployeeAttendanceProvider employeeAttendaceProvider) async {
  //   if (alreadyClick) {
  //     DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.alreadyClickedWait}...');
  //     return;
  //   }
  //
  //   alreadyClick = true;
  //
  //   final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
  //   final eAProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
  //
  //   final List<File>? imgFile = await Navigator.push<List<File>?>(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => AdminFaceDetection(
  //         fontorback: 1,
  //       ),
  //     ),
  //   );
  //
  //   provider.pickImage(imgFile);
  //   if (imgFile != null) {
  //     final embedding = await provider.getEmbedding();
  //     double similarity = provider.calculateSimilarity(embedding, eAProvider.employee!.embedding);
  //     // print('similarity: $similarity');
  //     if (similarity >= FaceLocalData.similarity) {
  //        attendanceDataUpdatetoDatabase(employeeAttendaceProvider);
  //     } else {
  //       provider.setIsInitializedEmbeddingFalse();
  //       DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.faceNotMatched}");
  //     }
  //   }
  //   provider.pickImage(null);
  //
  //   alreadyClick = false;
  // }

  Future<void> faceAttendace(EmployeeAttendanceProvider employeeAttendaceProvider) async {
    if (alreadyClick) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.alreadyClickedWait}...');
      return;
    }

    alreadyClick = true;

    try {
      final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
      final eAProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);

      final List<File>? imgFile = await Navigator.push<List<File>?>(
        context,
        MaterialPageRoute(
          builder: (context) => AdminFaceDetection(
            fontorback: 1,
          ),
        ),
      );

      provider.pickImage(imgFile);
      if (imgFile != null) {
        final embedding = await provider.getEmbedding();
        double similarity = provider.calculateSimilarity(embedding, eAProvider.employee!.embedding);

        if (similarity >= FaceLocalData.similarity) {
          attendanceDataUpdatetoDatabase(employeeAttendaceProvider);
        } else {
          provider.setIsInitializedEmbeddingFalse();
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.faceNotMatched}");
        }
      }
      provider.pickImage(null);
    } catch (e) {
      // Handle any errors that might occur
      debugPrint('Error in faceAttendace: $e');
      // Optionally show error to user
    } finally {
      // This ALWAYS runs, even if there's an early return or exception
      alreadyClick = false;
    }
  }

  // Future<void> faceAttendaceForDepartment(EmployeeAttendanceProvider employeeAttendaceProvider) async {
  //   if (alreadyClick) {
  //     DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.alreadyClickedWait}...');
  //     return;
  //   }
  //
  //   alreadyClick = true;
  //
  //   final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
  //   final eAProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
  //   final tProvider = Provider.of<TimeProvider>(context, listen: false);
  //   final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
  //   await employeeProvider.loadProfiles(fromAdminNavigation: false, macId: FaceLocalData.employeeMacId);
  //   final List<Employee> departmentEmployee = employeeProvider.profiles
  //       .where((e) => e.department?.toLowerCase() == FaceLocalData.employeeDepartment.toLowerCase())
  //       .toList();
  //
  //   if (departmentEmployee.isEmpty) {
  //     alreadyClick = false;
  //     DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.youDoNotHaveEmployee}');
  //     return;
  //   }
  //
  //   final List<File>? imgFile = await Navigator.push<List<File>?>(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => AdminFaceDetection(
  //         fontorback: 0,
  //       ),
  //     ),
  //   );
  //
  //   if (imgFile != null) {
  //     final embedding = await provider.getEmbeddingFromFile(
  //       imgFile[1],
  //     );
  //
  //     Employee? matched;
  //
  //     final parts = employeeAttendaceProvider.employee?.name?.split('<');
  //     final needsConfirm = parts != null && parts.length == 2 && parts[1] == '0';
  //
  //     if (needsConfirm) {
  //       final Map<String, int> counts = {};
  //       final Map<String, Employee> byId = {};
  //
  //       for (int i = 0; i < 3; i++) {
  //         final now = await getMatchedOneEmployee(embedding, departmentEmployee);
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
  //           matched = byId[best.key];
  //         } else {
  //           matched = null;
  //         }
  //       } else {
  //         matched = null;
  //       }
  //     } else {
  //       matched = await getMatchedOneEmployee(embedding, departmentEmployee);
  //     }
  //
  //     if (matched != null&&isValidEmployee(matched)) {
  //       bool? result;
  //       if(FaceLocalData.popUpConfirmationLeader){
  //         result = await showDialog<bool>(
  //           context: context,
  //           barrierDismissible: false,
  //           builder: (_) => EmployeeConfirmDialog(
  //             imageData: matched!.imageFile!,
  //             name: matched.name!.split("<").first,
  //             empId: matched.contactEmail.split("|").length > 1
  //                 ? matched.contactEmail.split("|").last
  //                 : matched.employeeId,
  //             department: matched.department!,
  //             designation: matched.designation!,
  //             time: tProvider.currentDateTime,
  //           ),
  //         );
  //       }
  //
  //       if ((result!=null&&result == true)||!FaceLocalData.popUpConfirmationLeader) {
  //         attendanceDataUpdatetoDatabaseForDepartment(
  //           employeeAttendaceProvider,
  //           matchedEmployee: matched,
  //         );
  //       } else {
  //         // canceled
  //       }
  //
  //     } else {
  //       provider.setIsInitializedEmbeddingFalse();
  //       DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.faceNotMatched}");
  //     }
  //   }
  //
  //   alreadyClick = false;
  // }

  Future<void> faceAttendaceForDepartment(EmployeeAttendanceProvider employeeAttendaceProvider) async {
    if (alreadyClick) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.alreadyClickedWait}...');
      return;
    }

    alreadyClick = true;

    try {
      final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
      final tProvider = Provider.of<TimeProvider>(context, listen: false);



      final List<File>? imgFile = await Navigator.push<List<File>?>(
        context,
        MaterialPageRoute(
          builder: (context) => AdminFaceDetection(
            fontorback: 0,
          ),
        ),
      );


      if (imgFile != null) {
        final embedding = await provider.getEmbeddingFromFile(
          imgFile[1],
        );
        final users = await userDataBase.getMacIdUsers(FaceLocalData.employeeMacId);
        List<Employee> allEmployees = users.map(Employee.fromMap).toList();
        final List<Employee> departmentEmployee = allEmployees
            .where((e) => e.department?.toLowerCase() == FaceLocalData.employeeDepartment.toLowerCase())
            .toList();

        Employee? matched;

        final parts = employeeAttendaceProvider.employee?.name?.split('<');
        final needsConfirm = parts != null && parts.length == 2 && parts[1] == '0';

        if (needsConfirm) {
          final Map<String, int> counts = {};
          final Map<String, Employee> byId = {};

          for (int i = 0; i < 3; i++) {
            final now = await getMatchedOneEmployee(embedding, departmentEmployee);
            if (now != null && now.employeeId.isNotEmpty) {
              counts.update(now.employeeId, (v) => v + 1, ifAbsent: () => 1);
              byId[now.employeeId] = now;
            }
          }
          // print('counts : ${counts}');
          // print('byId : ${byId}');

          if (counts.isNotEmpty) {
            final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
            if (best.value >= 2) {
              matched = byId[best.key];
            } else {
              matched = null;
            }
          } else {
            matched = null;
          }
        } else {
          matched = await getMatchedOneEmployee(embedding, departmentEmployee);
        }

        if (matched != null && isValidEmployee(matched)) {
          bool? result;
          if (FaceLocalData.popUpConfirmationLeader) {
            result = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => EmployeeConfirmDialog(
                imageData: matched!.imageFile!,
                name: matched.name!.split("<").first,
                empId: matched.contactEmail.split("|").length > 1
                    ? matched.contactEmail.split("|").last
                    : matched.employeeId,
                department: matched.department!,
                designation: matched.designation!,
                time: tProvider.currentDateTime,
              ),
            );
          }

          if ((result != null && result == true) || !FaceLocalData.popUpConfirmationLeader) {
            attendanceDataUpdatetoDatabaseForDepartment(
              employeeAttendaceProvider,
              matchedEmployee: matched,
            );
          } else {
            // canceled
          }

        } else {
          provider.setIsInitializedEmbeddingFalse();
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.faceNotMatched}");
        }
      }
    } catch (e) {
      // Handle any errors that might occur
      debugPrint('Error in faceAttendaceForDepartment: $e');
      // Optionally show error to user
    } finally {
      // This ALWAYS runs, ensuring the flag is reset
      alreadyClick = false;
    }
  }


  Future<void> btnAttendance(EmployeeAttendanceProvider employeeAttendaceProvider) async {
    if (alreadyClick) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.alreadyClickedWait}...');
      return;
    }

    alreadyClick = true;

    await attendanceDataUpdatetoDatabase(employeeAttendaceProvider);

    alreadyClick = false;
  }

  Future<void> attendanceDataUpdatetoDatabaseForDepartment(EmployeeAttendanceProvider employeeAttendaceProvider,
      {required Employee matchedEmployee}) async {
    // print('department : ${FaceLocalData.employeeDepartment}');
    final empId = matchedEmployee.employeeId;
    final macId = matchedEmployee.macAddress;
    final now = await Provider.of<TimeProvider>(context, listen: false).currentDateTime;
    final currentTime = TimeOfDay.fromDateTime(now);

    final attendance = await employeeAttendaceProvider.getTodayAttendanceDataIfGiven(empId, now,macId: macId!);

    if (attendance == null) {
      final List<TimeOfDay> punches = [currentTime];

      // Convert TimeOfDay list to List<String>
      final List<String> punchesAsStrings = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();

      // Encode list to JSON string
      final String encodedPunches = jsonEncode(punchesAsStrings);

      // DSnackBar.successSnackBar(title: "hey ${matchedEmployee.name?.split("<").first} Punched successfully", icon: 0);

      // Insert attendance with encoded punches in `checkIn` or better rename to allPunches string field
      final dateStr = now.toIso8601String().split('T').first;

      Future.wait([
        // Insert attendance first
        employeeAttendaceProvider
            .insertEmployeeAttendance(
            AttendanceModel(
              empId: empId,
              date: now,
              checkIn: encodedPunches,
              checkOut: encodedPunches,
              macId: macId,
              status: "sync_need",
            ),
            macId: macId!)
            .then((_) {
          DSnackBar.successSnackBar(name: '${matchedEmployee.name?.split("<").first}' ,title: '${AppLocalizations.of(context)?.youPunchedSuccessfully}!');
        }).catchError((e){
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.punchFailedTryAgain}');
        }),

        // API call with .then()
        employeeApiService
            .punchAttendancetoAPI(
          empId: empId,
          date: dateStr,
          macId: macId ?? FaceLocalData.employeeMacId,
          checkIn: encodedPunches,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        )
            .then((code) async {
          if (code == 200) {
            await changethestatustoSynced(empId, macId ?? FaceLocalData.employeeMacId, dateStr);
          }
        }),
      ]);
    } else {
      // print('elsestart');

      List<TimeOfDay> punches = [];
      List<TimeOfDay> checkoutPunches = [];

      if (attendance.checkIn != null) {
        // Decode JSON string to List<String>
        final List<dynamic> decoded = jsonDecode(attendance.checkIn ?? "[]");
        final List<String> existingPunchesStr = decoded.cast<String>();

        // Convert strings to TimeOfDay
        punches = existingPunchesStr.map((s) => AttendanceModel.parseTime(s)).toList();
      }
      if (attendance.checkOut != null) {
        final List<dynamic> decoded2 = jsonDecode(attendance.checkOut ?? "[]");
        final List<String> existingPunchesStr2 = decoded2.cast<String>();
        // Convert strings to TimeOfDay
        checkoutPunches = existingPunchesStr2.map((s) => AttendanceModel.parseTime(s)).toList();
      }

// Add new punch time
      punches.add(currentTime);
      checkoutPunches.add(currentTime);

// Convert updated punches to List<String>
      final updatedPunchesStr = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
      final updatedPunchesStr2 = checkoutPunches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
// Encode as JSON string
      final updatedCheckIn = jsonEncode(updatedPunchesStr);
      final updatedCheckOut = jsonEncode(updatedPunchesStr2);

// Update attendance with new punches
//       print('now:${TimeOfDay.fromDateTime(now).toString()}');
      Future.wait([
        employeeAttendaceProvider
            .updateCheckInByEmpDateMacId(
            empId: attendance.empId,
            date: now.toIso8601String().split('T').first,
            macId: attendance.macId!,
            updatedCheckInJson: updatedCheckIn,
            updatedCheckOut: updatedCheckOut
          // currentEmployeeDeviceList:currentEmployeeDeviceList
        )
            .then((_) {
          DSnackBar.successSnackBar(name: '${matchedEmployee.name?.split("<").first}' ,title: '${AppLocalizations.of(context)?.youPunchedSuccessfully}!');
        })
            .catchError((e){
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.punchFailedTryAgain}');
        }),
        employeeApiService
            .punchAttendancetoAPI(
          empId: empId,
          date: now.toIso8601String().split('T').first,
          macId: attendance.macId!,
          checkIn: updatedCheckIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        )
            .then((code) async {
          if (code == 200) {
            await changethestatustoSynced(empId, macId ?? FaceLocalData.employeeMacId, updatedCheckIn);
          }
        })
      ]);
    }

    if (hasInternet) await _TimeGetFromServer();
  }

  Future<void> changethestatustoSynced(String empId, String macId, String date) async {
    await allEmployeeattendanceDatabase.changethestatustoSynced(empId: empId, date: date, macId: macId);
    final empAttnProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    await empAttnProvider.loadAttendance(context, macId: macId);
  }

  Future<void> attendanceDataUpdatetoDatabase(EmployeeAttendanceProvider employeeAttendaceProvider) async {
    final empId = employeeAttendaceProvider.employee!.employeeId;
    final macId = employeeAttendaceProvider.employee!.macAddress;
    final now = await Provider.of<TimeProvider>(context, listen: false).currentDateTime;
    final currentTime = TimeOfDay.fromDateTime(now);

    final attendance = await employeeAttendaceProvider.getTodayAttendanceDataIfGiven(empId, now,macId: macId!);

    if (attendance == null) {
      final List<TimeOfDay> punches = [currentTime];

      // Convert TimeOfDay list to List<String>
      final List<String> punchesAsStrings = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();

      // Encode list to JSON string
      final String encodedPunches = jsonEncode(punchesAsStrings);

      // Insert attendance with encoded punches in `checkIn` or better rename to allPunches string field
      final dateStr = now.toIso8601String().split('T').first;

      Future.wait([
        // Insert attendance first
        employeeAttendaceProvider
            .insertEmployeeAttendance(
            AttendanceModel(
              empId: empId,
              date: now,
              checkIn: encodedPunches,
              checkOut: encodedPunches,
              macId: macId,
              status: "sync_need",
            ),
            macId: macId!)
            .then((_) {
          DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.youPunchedSuccessfully}", icon: 0);
        }).catchError((e){
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.punchFailedTryAgain}');
        }),

        // API call with .then()
        employeeApiService
            .punchAttendancetoAPI(
          empId: empId,
          date: dateStr,
          macId: macId ?? FaceLocalData.employeeMacId,
          checkIn: encodedPunches,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        )
            .then((code) async {
          if (code == 200) {
            await changethestatustoSynced(empId, macId ?? FaceLocalData.employeeMacId, dateStr);
          }
        }),
      ]);
    } else {
      // print('elsestart');

      List<TimeOfDay> punches = [];
      List<TimeOfDay> checkOutPunches = [];

      if (attendance.checkIn != null) {
        // Decode JSON string to List<String>
        final List<dynamic> decoded = jsonDecode(attendance.checkIn ?? "[]");
        final List<String> existingPunchesStr = decoded.cast<String>();

        // Convert strings to TimeOfDay
        punches = existingPunchesStr.map((s) => AttendanceModel.parseTime(s)).toList();
      }
      if (attendance.checkOut != null) {
        // Decode JSON string to List<String>
        final List<dynamic> decoded = jsonDecode(attendance.checkOut ?? "[]");
        final List<String> existingPunchesStr = decoded.cast<String>();

        // Convert strings to TimeOfDay
        checkOutPunches = existingPunchesStr.map((s) => AttendanceModel.parseTime(s)).toList();
      }

// Add new punch time
      punches.add(currentTime);
      checkOutPunches.add(currentTime);

// Convert updated punches to List<String>
      final updatedPunchesStr = punches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
      final updatedPunchesStr2 = checkOutPunches.map((t) => AttendanceModel.formatTimeOfDay(t)).toList();
// Encode as JSON string
      final updatedCheckIn = jsonEncode(updatedPunchesStr);
      final updatedCheckOut = jsonEncode(updatedPunchesStr2);
// Update attendance with new punches
      Future.wait([
        employeeAttendaceProvider
            .updateCheckInByEmpDateMacId(
            empId: attendance.empId,
            date: now.toIso8601String().split('T').first,
            macId: attendance.macId!,
            updatedCheckInJson: updatedCheckIn,
            updatedCheckOut: updatedCheckOut
          // currentEmployeeDeviceList:currentEmployeeDeviceList
        )
            .then((_) {
          DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.youPunchedSuccessfully}", icon: 0);
        }).catchError((e){
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.punchFailedTryAgain}');
        }),
        employeeApiService
            .punchAttendancetoAPI(
          empId: empId,
          date: now.toIso8601String().split('T').first,
          macId: attendance.macId!,
          checkIn: updatedCheckIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        )
            .then((code) async {
          if (code == 200) {
            await changethestatustoSynced(empId, macId ?? FaceLocalData.employeeMacId, updatedCheckIn);
          }
        })
      ]);
    }

    if (!mounted) return;
    if (hasInternet) await _TimeGetFromServer();
  }

  List<String> decryptStrings(String s) {
    // Handle empty string case
    if (s.isEmpty) {
      return [];
    }

    // Split by comma, trim whitespace, convert to lowercase
    List<String> firstList =
    s.split(',').map((e) => e.trim().toLowerCase()).where((element) => element.isNotEmpty).toList();

    return firstList;
  }

  void disConnectwebsocket() {
    Provider.of<EmployeeAttendanceProvider>(context, listen: false).disconnectNotificationSocket();
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    disconnectAllBluetoothDevices();
    _cleanupScan();
    _deviceConnectchecktimer?.cancel();
    foundTimeFromDevice = false;
    super.dispose();
  }

  void _resetBgGuard() {
    _bgScheduled = false;
    _lastBgAt = null;
  }

  // Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // final service = FlutterBackgroundService();
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      // service.invoke('setAsBackground');
      // print('paused:AttendancePage');
        disconnectAllBluetoothDevices();
        break;
      case AppLifecycleState.inactive:
      // print('inactive:setAsBackground');
      // service.invoke('setAsBackground');
      // _scheduleBackgroundOnce('inactive');
        _handleAppGoingToBackground();
        break;
      case AppLifecycleState.resumed:
      // print('resumed:AttendancePage');
        _handleAppReturningToForeground();
        _resetBgGuard();
        // service.invoke('setAsForeground');
        break;
      case AppLifecycleState.detached:
      // print('detached:AttendancePage');
        _handleAppDetached();
        // _scheduleBackgroundOnce('detached');
        break;
      case AppLifecycleState.hidden:
      // print('hidden:AttendancePage');
      // _scheduleBackgroundOnce('hidden');
      // Handle hidden state if needed
        break;
    }
  }

  void _handleAppGoingToBackground() {
    deviceFound = false;
    isDeviceConnected = false;

    _deviceConnectchecktimer?.cancel();
  }

  void _handleAppReturningToForeground() async {
    await scanForAttendanceDevice();
    // Restart timers
    _restartPeriodicTasks();
  }

  void _handleAppDetached() {
    _deviceConnectchecktimer?.cancel();
  }

  void _restartPeriodicTasks() {
    _deviceConnectchecktimer?.cancel();
    if (!isHomeSelected) {
      _ifDeviceAlreadyConnected();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<EmployeeAttendanceProvider, SubAdminProvider>(
      builder: (ctx, provider, sProvider, child) {
        if(provider.employee==null)
        {
          return FullShimmerPage();
        }
        final allowAtModes = provider.employee?.allowedAttendanceModes.toString().toLowerCase();
        final allowAtActions = provider.employee?.allowedAttendanceActions.toString().toLowerCase();

        final ListofModes = decryptStrings(allowAtModes??"");

        if (ListofModes.length >= 1) {
          // isHomeSelected = (ListofModes.contains("home")) ? true : false;
          if (isHomeSelected) {
            isDeviceConnected = true;
            _isLoading = false;
            _scanSubscription?.cancel();
            _deviceConnectchecktimer?.cancel();
            // _timer!.cancel();
            _deviceConnectchecktimer!.cancel();
          }
        }

        final ListofActions = decryptStrings(allowAtActions??"");

        //Offline permissions
        try{
          Map<String,dynamic> firstDecode = jsonDecode(provider.employee!.address??"{}");
          hasOfflinePunchPermission =  firstDecode['offline'].toString().toLowerCase()=='yes';
        }catch(e){
          print("offlinePermission:error");
        }


        final AttendanceModel? todayAttendance = provider.todayAttendance(context);

        final List<String> punchesAsStrings = todayAttendance != null && todayAttendance?.checkIn != null
            ? List<String>.from(jsonDecode(todayAttendance!.checkIn!))
            : [];
        final List<String> punchesAsStrings2 = todayAttendance != null && todayAttendance?.checkOut != null
            ? List<String>.from(jsonDecode(todayAttendance!.checkOut!))
            : [];
        final String status =
        todayAttendance != null && todayAttendance.status != null ? todayAttendance.status ?? "synced" : "synced";
        // print('checkOutpunch: $punchesAsStrings2 & $status');

        bool asAdminOption = false;
        if (provider.employee?.asAdmin != null) {
          List<dynamic> decoded = jsonDecode(provider.employee!.asAdmin!);
          String adminEmail = decoded[0].toString();
          FaceLocalData.employeeAdminEmail = adminEmail;
          FaceLocalData.saveEmployeeData();

          Map<dynamic, dynamic> mapDecoded = decoded[1];
          // print('mapDecoded: $mapDecoded');

// Convert to full Map<String, dynamic> (including nested maps)
          Map<String, dynamic> nowMap = Map<String, dynamic>.from(mapDecoded);
          // print('nowMap: $nowMap');

// Extract and safely cast the nested Management map
          final managementMap = Map<String, bool>.from(nowMap['Management'] ?? {});
          // print('managementMap: $managementMap');

// Set the permissions in the provider
          if (context.mounted) {
            sProvider.setPermissions(nowMap);
          }

// Determine if any permission is enabled (including inside Management)
          asAdminOption = (nowMap['Home'] as bool? ?? false) ||
              (nowMap['Attendance'] as bool? ?? false) ||
              (nowMap['Add Employee'] as bool? ?? false) ||
              (nowMap['Employee List'] as bool? ?? false) ||
              managementMap.values.any((v) => v as bool? ?? false);
          // Debug nowMap
          // print("---- nowMap ----");
          // nowMap.forEach((key, value) {
          //   print("key: $key | value: $value | type: ${value.runtimeType}");
          // });

// Debug managementMap
//           print("---- managementMap ----");
//           managementMap.forEach((key, value) {
//             print("key: $key | value: $value | type: ${value.runtimeType}");
//           });
        } else {
          sProvider.SetAllFalsePermissions();
        }

        return Scaffold(
          body: SafeArea(
            child: _isLoading
                ? FullShimmerPage()
                : Padding(
              padding: const EdgeInsets.all(16.0),
              child: RefreshIndicator(
                onRefresh: ()async{
                  if(_alreadyLoadingAttendance)
                  {
                    return;
                  }
                  _alreadyLoadingAttendance = true;
                  await _refreshData(provider);
                  _alreadyLoadingAttendance = false;
                },
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: provider.employee == null
                      ? FullShimmerPage()
                      : Column(
                    children: [

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(Icons.arrow_back_ios, color: Color(0xFF004d71))),
                          Spacer(),
                          // Icon(Icons.notifications_outlined, color: Color(0xFF004d71)),
                          if (asAdminOption)
                            IconButton(
                                onPressed: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              ShowCaseWidget(builder:(context)=> AdminNavigationPage(fromEmployee: true, previous: 0))));
                                },
                                icon: SvgPicture.asset(
                                  DIcons.switching,
                                  height: 25.h,
                                )),
                          SizedBox(
                            width: 15.w,
                          ),
                          InkWell(
                            onTap: () async {
                              showDialog(
                                context: context,
                                builder: (_) => NotificationPopup(),
                              );
                            },
                            child: Showcase(
                              key: _attFive,
                              title: "${AppLocalizations.of(context)?.notifications}",
                              description: "${AppLocalizations.of(context)?.youCanSeeAllNotificationHere}.",
                              targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                              targetBorderRadius: BorderRadius.circular(9),
                              titleTextStyle: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: DColors.primary,
                              ),
                              descTextStyle: TextStyle(
                                fontSize: 14.sp,
                                color: DColors.primary.withOpacity(0.7),
                              ),
                              floatingActionWidget: FloatingActionWidget(
                                top: MediaQuery.of(context).size.height*0.5,
                                right: 20.w,

                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: DColors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h)
                                    ),
                                    onPressed: ()
                                    {
                                      FaceLocalData.employee_attendance_showcase = false;
                                      FaceLocalData.saveAllShowcaseEmployeeSide();
                                      ShowCaseWidget.of(context).dismiss();
                                    },
                                    child:  Text(
                                      '${AppLocalizations.of(context)?.skip}',
                                      style: TextStyle(
                                        color: DColors.primary,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              tooltipBackgroundColor: Colors.white,
                              child: Stack(
                                children: [
                                  SvgPicture.asset(
                                    DIcons.notification_employee,
                                    color: DColors.primary,
                                    width: 20.sp,
                                    height: 20.sp,
                                  ),
                                  // Show red badge if count > 0
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: (provider.unreadCount == 0)
                                        ? SizedBox()
                                        : Container(
                                      padding: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: DColors.warning,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${provider.unreadCount}',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 10.w,
                          ),
                          IconButton(
                            // icon: Icon(Icons.download),
                            icon: Icon(
                              Icons.help_outline,
                              color: Colors.black,
                              size: 20.h,
                            ),
                            onPressed: () async {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EmployeePunchGuidePage(),));
                            },
                          ),
                          // InkWell(
                          //   onTap: () {
                          //
                          //   },
                          //   child: CircleAvatar(
                          //     radius: 15,
                          //     backgroundColor: DColors.primary,
                          //     child: CircleAvatar(
                          //       radius: 15,
                          //       // backgroundImage: MemoryImage(provider.employee!.imageFile),
                          //       backgroundImage: MemoryImage(provider.employee!.imageFile!),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // User profile section
                      Row(
                        children: [
                          InkWell(
                            onTap: (){
                              Navigator.push(
                                  context, MaterialPageRoute(builder: (context) => EmployeeData()));
                            },
                            child: CircleAvatar(
                              radius: 32.h,
                              // backgroundImage:
                              //     MemoryImage(provider.employee!.imageFile),
                              backgroundImage: MemoryImage(provider.employee!.imageFile!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wrapAtSpaces(provider.employee?.name?.split("<").first ?? "${AppLocalizations.of(context)?.nA}",
                                    maxPerLine: 12),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: DColors.fBlack,
                                ),
                              ),
                              Text(
                                '${AppLocalizations.of(context)?.id}: ${provider.employee!.contactEmail.split("|").length > 1 ? provider.employee?.contactEmail.split("|").last : provider.employee?.employeeId!}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: DColors.primary.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                          if (provider.employee!.isLeader != null &&
                              provider.employee!.isLeader == 1 &&
                              (isDeviceConnected && (hasInternet || foundTimeFromDevice || homepunch))) ...[
                            Spacer(),
                            // ModernSwitchButton(
                            //   centerLogo: SvgPicture.asset(
                            //     DIcons.attendanceEmployee,
                            //     height: 20.h,
                            //     color: isActive ? DColors.success : DColors.primary,
                            //   ),
                            //   size: 25.h,
                            //   activeColor: DColors.success,
                            //   // Green
                            //   inactiveColor: DColors.primary.withOpacity(0.2),
                            //   backgroundColor: Colors.white,
                            //   text: "Attendance",
                            //   isActive: isActive,
                            //   onTap: _buttonsEnabled && !isSearching
                            //       ? () async {
                            //           !alreadyClick ? await faceAttendaceForDepartment(provider) : null;
                            //         }
                            //       : () {
                            //           DSnackBar.informationSnackBar(title: "You can punch again later");
                            //         },
                            // ),
                            OutlinedButton.icon(
                              onPressed: _buttonsEnabled
                                  ? ()  {
                                faceAttendaceForDepartment(provider);
                              }
                                  : () {
                                DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.youCanPunchAgainLater}");
                              },
                              icon: SvgPicture.asset(
                                DIcons.face_id,
                                height: 20,
                              ),
                              label: Text(
                                '${AppLocalizations.of(context)?.attendance}',
                                style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xffd6e6f0)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                ),
                              ),
                            ),
                            Spacer(),
                          ]
                        ],
                      ),

                      SizedBox(height: 32.h),

                      // Work type selection
                      Container(
                        decoration: BoxDecoration(
                          color: DColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(left: 10.w, top: 8.h),
                          child: SizedBox(
                            height: 110.h,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Showcase(
                                      key: _attOne,
                                      title: '${AppLocalizations.of(context)?.workType}',
                                      description: "${AppLocalizations.of(context)?.yourOptionsFromWhereYouCanPunch}",
                                      titleTextStyle: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: DColors.primary,
                                      ),
                                      targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                                      targetBorderRadius: BorderRadius.circular(9),

                                      floatingActionWidget: FloatingActionWidget(
                                        top: MediaQuery.of(context).size.height*0.5,
                                        right: 20.w,

                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: DColors.white,
                                                padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h)
                                            ),
                                            onPressed: ()
                                            {
                                              FaceLocalData.employee_attendance_showcase = false;
                                              FaceLocalData.saveAllShowcaseEmployeeSide();
                                              ShowCaseWidget.of(context).dismiss();
                                            },
                                            child:  Text(
                                              '${AppLocalizations.of(context)?.skip}',
                                              style: TextStyle(
                                                color: DColors.primary,
                                                fontSize: 16.sp,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      descTextStyle: TextStyle(
                                        fontSize: 12.sp,
                                        color: DColors.primary.withOpacity(0.7),
                                      ),
                                      tooltipBackgroundColor: Colors.white,
                                      child: Text(
                                        '${AppLocalizations.of(context)?.selectWorkType}',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: DColors.primary,
                                        ),
                                      ),
                                    ),
                                    Spacer(),
                                    Text(getUserType(asAdminOption,employee:provider.employee),style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: DColors.primary,
                                    ),),
                                    SizedBox(width: 10.h),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Divider(
                                  height: 1.sp,
                                  color: DColors.primary.withOpacity(0.2),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    // Home option
                                    if (ListofModes.contains('home'))
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        child: Row(
                                          children: [
                                            Radio<bool>(
                                              value: true,
                                              groupValue: isHomeSelected,
                                              onChanged: (value) {
                                                setState(() {
                                                  isHomeSelected = value!;
                                                  isDeviceConnected = true;
                                                  _isLoading = false;
                                                  _scanSubscription?.cancel();
                                                  _deviceConnectchecktimer?.cancel();
                                                  homepunch = true;
                                                });
                                              },
                                              activeColor: const Color(0xFF004d71),
                                            ),
                                            const SizedBox(width: 4),
                                            SvgPicture.asset(
                                              DIcons.home_radio_icon,
                                              height: 20,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${AppLocalizations.of(context)?.home}',
                                              style: TextStyle(fontSize: 14.sp, color: DColors.fBlack),
                                            ),
                                          ],
                                        ),
                                      ),

                                    SizedBox(width: 2.w),

                                    // Onsite option
                                    if (ListofModes.contains('onsite'))
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          children: [
                                            Radio<bool>(
                                              value: false,
                                              groupValue: isHomeSelected,
                                              onChanged: (value) async {
                                                setState(() {
                                                  isHomeSelected = value!;
                                                  // print('isHomeSelected: $isHomeSelected');
                                                  isDeviceConnected = false;

                                                  isSearching = false;
                                                  homepunch = false;
                                                });
                                                await scanForAttendanceDevice();
                                                await _ifDeviceAlreadyConnected();
                                              },
                                              activeColor: DColors.primary,
                                            ),
                                            const SizedBox(width: 4),
                                            SvgPicture.asset(
                                              DIcons.office,
                                              height: 20,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${AppLocalizations.of(context)?.onsite}',
                                              style: TextStyle(fontSize: 14.sp, color: DColors.fBlack),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Spacer(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 50.h),

                      // ElevatedButton(onPressed: () async {
                      //   await _compareTimeAndShowDialog(context);
                      //
                      // }, child: Text("set Manually")),
                      //
                      // SizedBox(height: 10.h,),
                      // Time display
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Showcase(
                                key: _attTwo,
                                title: '${AppLocalizations.of(context)?.clock}',
                                description: "${AppLocalizations.of(context)?.currentTime}",
                                titleTextStyle: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: DColors.primary,
                                ),
                                targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                                targetBorderRadius: BorderRadius.circular(9),

                                floatingActionWidget: FloatingActionWidget(
                                  top: MediaQuery.of(context).size.height*0.5,
                                  right: 20.w,

                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: DColors.white,
                                          padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h)
                                      ),
                                      onPressed: ()
                                      {
                                        FaceLocalData.employee_attendance_showcase = false;
                                        FaceLocalData.saveAllShowcaseEmployeeSide();
                                        ShowCaseWidget.of(context).dismiss();
                                      },
                                      child:  Text(
                                        '${AppLocalizations.of(context)?.skip}',
                                        style: TextStyle(
                                          color: DColors.primary,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                descTextStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.primary.withOpacity(0.7),
                                ),
                                tooltipBackgroundColor: Colors.white,
                                child: Text(
                                  Provider.of<TimeProvider>(context, listen: false).currentTime,
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w600,
                                    color: DColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.sp),
                          Text(
                            Provider.of<TimeProvider>(context, listen: false).currentDate,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 50.h),

                      // Action buttons
                      (isDeviceConnected && (hasInternet || foundTimeFromDevice || homepunch))
                          ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Check In button
                          // if (ListofActions.contains(
                          //         'check out button') ||
                          //     ListofActions.contains('both')) ...[
                          //   ElevatedButton.icon(
                          //     onPressed: _buttonsEnabled
                          //         ? () async {
                          //             !alreadyClick
                          //                 ? await btnAttendance(
                          //                     provider)
                          //                 : null;
                          //           }
                          //         : () {
                          //             DSnackBar.informationSnackBar(
                          //                 title:
                          //                     "You can punch again  later");
                          //           },
                          //     icon: SvgPicture.asset(
                          //       DIcons.touch_pad,
                          //       height: 20,
                          //     ),
                          //     label: Text(
                          //       'Check In',
                          //       style: TextStyle(
                          //           fontSize: 12.sp,
                          //           color: Colors.white),
                          //     ),
                          //     style: ElevatedButton.styleFrom(
                          //       backgroundColor: DColors.primary,
                          //       padding: const EdgeInsets.symmetric(
                          //           horizontal: 20, vertical: 10),
                          //       shape: RoundedRectangleBorder(
                          //         borderRadius:
                          //             BorderRadius.circular(40),
                          //       ),
                          //     ),
                          //   ),
                          //   SizedBox(
                          //     width: 10.w,
                          //   ),
                          // ],
                          // if (ListofActions.contains('both'))
                          //   Text(
                          //     'or',
                          //     style: TextStyle(
                          //         fontSize: 12.sp,
                          //         color: Color(0xFFD6E6F0)),
                          //   ),
                          // Face attendance button
                          if (ListofActions.contains('face attendance') ||
                              ListofActions.contains('both')) ...[
                            SizedBox(
                              width: 10.w,
                            ),
                            Showcase(
                              key: _attThree,
                              title: '${AppLocalizations.of(context)?.punchButton}',
                              description: "${AppLocalizations.of(context)?.youCanGiveAttendanceByThis}",
                              titleTextStyle: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: DColors.primary,
                              ),
                              targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                              targetBorderRadius: BorderRadius.circular(24),

                              floatingActionWidget: FloatingActionWidget(
                                top: MediaQuery.of(context).size.height*0.5,
                                right: 20.w,

                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: DColors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h)
                                    ),
                                    onPressed: () {

                                      FaceLocalData.employee_attendance_showcase = false;
                                      FaceLocalData.saveAllShowcaseEmployeeSide();
                                      ShowCaseWidget.of(context).dismiss();

                                    },

                                    child:  Text(
                                      '${AppLocalizations.of(context)?.skip}',
                                      style: TextStyle(
                                        color: DColors.primary,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              descTextStyle: TextStyle(
                                fontSize: 14.sp,
                                color: DColors.primary.withOpacity(0.7),
                              ),
                              tooltipBackgroundColor: Colors.white,
                              child: OutlinedButton.icon(
                                onPressed: _buttonsEnabled
                                    ? ()  {
                                  faceAttendace(provider) ;
                                }
                                    : () {
                                  DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.youCanPunchAgainLater}");
                                },
                                icon: SvgPicture.asset(
                                  DIcons.face_id,
                                  height: 20,
                                ),
                                label: Text(
                                  '${AppLocalizations.of(context)?.faceAttendance}',
                                  style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xffd6e6f0)),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                ),
                              ),
                            ),
                          ]
                        ],
                      )
                          : buildShimmerCheckInRow(),

                      if (!isDeviceConnected) ...[
                        SizedBox(height: 20.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 35.w),
                          child: Text(
                            "${AppLocalizations.of(context)?.whenYourDeviceNear}",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Color(0xFF9E9B9B),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],

                      SizedBox(
                        height: 15.h,
                      ),

                      if (!isHomeSelected)
                        OutlinedButton(
                          onPressed: isSearching
                              ? null
                              : () async {
                            await scanForAttendanceDevice();
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xffd6e6f0)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: isSearching
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: DColors.primary,
                            ),
                          )
                              : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                DIcons.refresh,
                                height: 20.h,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${AppLocalizations.of(context)?.refresh}',
                                style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(
                        height: !isDeviceConnected ? 5.h : 30.h,
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                "${AppLocalizations.of(context)?.todaysAttendance}",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: DColors.primary,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Container(
                              height: 52.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A4E7C).withOpacity(0.1),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8.0),
                                ),
                              ),
                              child: Showcase(
                                key: _attFour,
                                title: '${AppLocalizations.of(context)?.punchData}',
                                description: "${AppLocalizations.of(context)?.youPunchDataShowingInReverse}.",
                                targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                                targetBorderRadius: BorderRadius.circular(13.5),
                                titleTextStyle: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: DColors.primary,
                                ),
                                floatingActionWidget: FloatingActionWidget(
                                  top: MediaQuery.of(context).size.height*0.5,
                                  right: 20.w,

                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: DColors.white,
                                          padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 10.h)
                                      ),
                                      onPressed: ()
                                      {
                                        FaceLocalData.employee_attendance_showcase = false;
                                        FaceLocalData.saveAllShowcaseEmployeeSide();
                                        ShowCaseWidget.of(context).dismiss();

                                      },
                                      child:  Text(
                                        '${AppLocalizations.of(context)?.skip}',
                                        style: TextStyle(
                                          color: DColors.primary,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                descTextStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.primary.withOpacity(0.7),
                                ),
                                tooltipBackgroundColor: Colors.white,
                                child: Row(
                                  children: [
                                    _buildTimeTitleColumn(
                                        getWeekdayFromDate(
                                            Provider.of<TimeProvider>(context, listen: false).currentDate)
                                            .toString(),
                                        extractDayFromCustomDate(
                                            Provider.of<TimeProvider>(context, listen: false).currentDate)
                                            .toString()),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: List.generate(punchesAsStrings.length, (index) {
                                            // Reversed the list manually and used the correct index
                                            String time = punchesAsStrings[
                                            punchesAsStrings.length - 1 - index]; // Reversing the list
                                            return _buildTimeColumn(
                                                time,
                                                '${AppLocalizations.of(context)?.punch} ${punchesAsStrings.length - index}',
                                                // Label the punches correctly (1, 2, 3, ...)
                                                DColors.primary.withOpacity(0.1),
                                                punchesAsStrings2,
                                                status);
                                          }),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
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

  int extractDayFromCustomDate(String dateStr) {
    return int.parse(dateStr.split(' ').first); // "26"
  }

  String getWeekdayFromDate(String dateStr) {

    final parts = dateStr.split(",");
    if (parts.length < 2) return "";

    final weekday = parts.last.trim();


    return weekday.substring(0, weekday.length.clamp(0, 2));
  }

  Widget _buildTimeColumn(String time, String label, Color bgColor, List<String> punchesAsStrings2, String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
                color: !punchesAsStrings2.contains(time) || status == 'synced' ? DColors.primary : DColors.grey,
                fontWeight: FontWeight.w400,
                fontSize: 8.sp),
          ),
          SizedBox(
            height: 5.h,
          ),
          Text(
            time,
            style: TextStyle(
                color: !punchesAsStrings2.contains(time) || status == 'synced' ? DColors.primary : DColors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTitleColumn(String label, String time) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: DColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          bottomLeft: Radius.circular(8.r),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w400,
              fontSize: 8.sp,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            time,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildShimmerCheckInRow() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // // Fake button 1
          // Container(
          //   width: 120.w,
          //   height: 40.h,
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(40.r),
          //   ),
          // ),
          // SizedBox(width: 10.w),
          //
          // // "or" placeholder
          // Text(
          //   'or',
          //   style: TextStyle(fontSize: 12.sp, color: Color(0xFFD6E6F0)),
          // ),
          //
          // SizedBox(width: 10.w),

          // Fake button 2
          Container(
            width: 140.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40.r),
            ),
          ),
        ],
      ),
    );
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
      await disconnectAllBluetoothDevices();
      foundTimeFromDevice = false;
      print('[problem] something wrong with Read Time command');
    }
  }

  Future<void> disconnectAllBluetoothDevices() async {
    try {
      // Get all currently connected devices
      List<BluetoothDevice> connectedDevices = await FlutterBluePlus.connectedDevices;

      if (connectedDevices.isEmpty) {
        // print("No connected devices found.");
        return;
      }

      for (BluetoothDevice device in connectedDevices) {
        try {
          BluetoothConnectionState connectionState = await device.connectionState.first;

          if (connectionState == BluetoothConnectionState.connected) {
            // print("Disconnecting from: ${device.platformName} (${device.remoteId})");
            await device.disconnect();
            // print("Disconnected from: ${device.platformName}");
          } else {
            // print("${device.platformName} is already disconnected.");
          }
        } catch (deviceError) {
          print(" [problem] Error disconnecting from ${device.platformName}: $deviceError");
        }
      }
    } catch (e) {
      print("[problem] Error while disconnecting devices: $e");
    }
  }

  bool forIosCheck(String deviceName, List<String> targetDeviceName) {
    if (deviceName.isEmpty) {
      return false;
    }
    if (deviceName.isNotEmpty && deviceName.length < 12) {
      return false;
    }
    String first6mac = deviceName.substring(5, 11);
    for (var nowMac in targetDeviceName) {
      String nowMMac = nowMac.substring(0, 8).replaceAll('_', '').toUpperCase();
      // print("now Mac ${nowMMac} and device Name: $first6mac");
      if (nowMMac == first6mac) {
        // print('Same device True');
        return true;
      }
    }
    return false;
  }

  Future<Employee?> getMatchedOneEmployee(List<double> currentImageEmbedding, List<Employee> allEmployees) async {
    List<Employee> matchedFaces = List<Employee>.from(allEmployees);
    double nowSimilarity = FaceLocalData.similarity;
    while (true) {
      List<Employee> newOnes = [];
      for (var emp in matchedFaces) {
        double currentSimilary = calculateSimilarity(currentImageEmbedding, emp.embedding);
        if (currentSimilary >= nowSimilarity) {
          newOnes.add(emp);
        }
        // print('check: ${emp.name} and ${currentSimilary}');
      }

      if (newOnes.length <= 1) {
        matchedFaces = newOnes;
        break;
      }

      matchedFaces = List<Employee>.from(newOnes);
      nowSimilarity += 0.05;
    }

    if (matchedFaces.length == 0) {
      return null;
    } else if (matchedFaces.length == 1) {
      return matchedFaces[0];
    }
  }

  double calculateSimilarity(List<double> emb1, List<double> emb2) {
    double dotProduct = 0.0, normA = 0.0, normB = 0.0;
    for (int i = 0; i < emb1.length; i++) {
      dotProduct += emb1[i] * emb2[i];
      normA += emb1[i] * emb1[i];
      normB += emb2[i] * emb2[i];
    }
    return dotProduct / (sqrt(normA) * sqrt(normB));
  }

  Future<void> _refreshData(EmployeeAttendanceProvider empAttnProvider) async{
    await empAttnProvider.loadAttendance(context, macId: FaceLocalData.employeeMacId);
  }

  String getUserType(bool AsSubAdmin,{Employee? employee}) {
    // subAdmin
    if(AsSubAdmin)
    {
      return 'S.A';
    }


    //leader

    if(employee!=null&&employee.isLeader!=null&&employee.isLeader == 1)
    {
      return 'L';
    }

    //employee

    return 'E';

  }
}
