import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/admin_as_employee_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/attendance_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/device_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/deptDesigProvider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/attendance_shimmer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../database/admin_notification_db_helper.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../database/currentemployeedatabase.dart';
import '../../../database/device_database.dart';
import '../../../database/employeeSyncDbHelper.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../database/notification_db_helper.dart';
import '../../../database/userdatabase.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/employee.dart';
import '../../../models/notification_model.dart';
import '../../../models/rules.dart';
import '../../../provider/admin_management_provider.dart';
import '../../../provider/admin_navigation_provider.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/device_management_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../provider/home_page_provider.dart';
import '../../../provider/leave_application_provider.dart';
import '../../../provider/sub_admin_provider.dart';
import '../../../provider/task_provider.dart';
import '../../../provider/time_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../services/face_embedder.dart';
import '../../../services/isolate_service.dart';
import '../add_employee_features/add_employee.dart';
import '../daily_attendance_features/daily_attendance.dart';
import '../device_settings_features/device_settings_screen.dart';
import '../employee_list_features/employee_list.dart';
import '../home_features/home_page.dart';
import '../punch_features/adminPunchScreen.dart';

bool hasInternet = false;

class AdminNavigationPage extends StatefulWidget {
  final bool? fromEmployee;
  final int? previous;

  AdminNavigationPage({this.fromEmployee, this.previous, Key? key}) : super(key: key);

  @override
  State<AdminNavigationPage> createState() => _AdminNavigationPageState();
}

class _AdminNavigationPageState extends State<AdminNavigationPage> with WidgetsBindingObserver {
  final faceEmbedder = FaceEmbedder();
  bool loading = true;
  DateTime? _lastPressedTime;
  String? adminEmail;
  Timer? _timer;
  bool _isProcessing = false;
  bool firstTimeWebsocket = true;
  bool _onlineSyncEmployeeList = false;

  bool doingApiPushAlready = false;
  final allAttendanceLocalStorage = AllAttendanceDatabase();
  final employeApiService = EmployeeApiService();
  GlobalKey _one = GlobalKey();
  GlobalKey _two = GlobalKey();
  GlobalKey _three = GlobalKey();
  GlobalKey _four = GlobalKey();
  GlobalKey _five = GlobalKey();

  @override
  void initState() {
    //  allTabs = [
    //   {
    //     "label": "Punch",
    //     "showLabel": "${AppLocalizations.of(context)!.punch}",
    //     "widget": ShowCaseWidget(builder: (context) => AdminPunchScreen(),),
    //     "icon": DIcons.face_id,
    //   },
    //   {
    //     "label": "Dashboard",
    //     "showLabel": "${AppLocalizations.of(context)!.dashboard}", // Localized
    //     "widget": ShowCaseWidget(builder: (context) => HomePage(),),
    //     "icon": DIcons.adminDashBoard,
    //   },
    //   {
    //     "label": "Attendance",
    //     "showLabel": "${AppLocalizations.of(context)!.attendance}", // Localized
    //     "widget": ShowCaseWidget(builder: (context) => DailyAttendance(),),
    //     "icon": DIcons.attendanceAdmin,
    //   },
    //   // The commented out entry has been kept as is.
    //   // {
    //   //   "label": "Add Employee",
    //   //   "widget": ShowCaseWidget(builder: (context)=>AddEmployee(),),
    //   //   "icon": DIcons.addEmployeeAdmin,
    //   // },
    //   {
    //     "label": "Employee List",
    //     "showLabel": "${AppLocalizations.of(context)!.employeeList}", // Localized
    //     "widget": ShowCaseWidget(builder: (context) => EmployeeList(),),
    //     "icon": DIcons.employeeAdmin,
    //   },
    //   {
    //     "label": "Management",
    //     "showLabel": "${AppLocalizations.of(context)!.management}", // Localized
    //     "widget": ShowCaseWidget(builder: (context) => DeviceSettingsScreen(),),
    //     "icon": DIcons.managementAdmin,
    //   },
    // ];
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startInternetListener();
    // startDataSync(widget.fromEmployee==null?LocalData.userEmail:FaceLocalData.employeeAdminEmail);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadPermissions();
      if (widget.fromEmployee == null) {
        _connectToWebSocket();
        _showToastForSwitchin();
        disconnectAllBluetoothDevices();
        // employeeLoad(macId: FaceLocalData.adminMacId);
      }
      _connectToEmployeeSyncWebSocket();
      _ConnectWebsocketandsyncandcheckForLogout();
      _checkAndStartShowcase();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused) {
      _timer?.cancel();

    } else if (state == AppLifecycleState.resumed) {
      _ConnectWebsocketandsyncandcheckForLogout();
    }
  }

  List<Map<String, dynamic>> _buildTabs(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return [
      {
        "label": "Punch",
        "showLabel": localizations.punch,
        "widget": AdminPunchScreen(),
        "icon": DIcons.face_id,
      },
      {
        "label": "Dashboard",
        "showLabel": localizations.dashboard,
        "widget": HomePage(),
        "icon": DIcons.adminDashBoard,
      },
      {
        "label": "Attendance",
        "showLabel": localizations.attendance,
        "widget": DailyAttendance(),
        "icon": DIcons.attendanceAdmin,
      },
      {
        "label": "Employee List",
        "showLabel": localizations.employeeList,
        "widget": EmployeeList(),
        "icon": DIcons.employeeAdmin,
      },
      {
        "label": "Management",
        "showLabel": localizations.management,
        "widget": DeviceSettingsScreen(),
        "icon": DIcons.managementAdmin,
      },
    ];
  }

  Future<void> _checkAndStartShowcase() async {
    final needtoShow = FaceLocalData.admin_navigation_showcase;

    if (needtoShow && widget.fromEmployee == null) {
      ShowCaseWidget.of(context).startShowCase([_one, _two, _three, _four, _five]);

      final showcase = ShowCaseWidget.of(context);
      if (showcase == null) {
        DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.contextNotGet}');
        return;
      }
      FaceLocalData.admin_navigation_showcase = false;
      await FaceLocalData.saveAllShowcase();
    }
  }

  void startInternetListener() {
    // Initial check
    InternetManager.instance.isConnected().then((connected) {
      hasInternet = connected;
    });

    // Listen to connectivity changes
    InternetManager.instance.connectivityStream.listen((_) async {
      final connected = await InternetManager.instance.isConnected();
      if (connected != hasInternet) {
        hasInternet = connected;
        print('Internet status changedA: $hasInternet');
        if (!mounted) return;
        final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
        await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin(context);
      }
    });
  }

  Future<void> _connectToWebSocket() async {
    if (!mounted) return;

    final provider = Provider.of<AdminNavigationProvider>(context, listen: false);

    // Register a handler to process received notifications
    provider.setNotificationHandler((message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);

      if (mounted) {
        showSuccessPopup(model.content ?? "${AppLocalizations.of(context)!.nA}",
            model.title ?? "${AppLocalizations.of(context)!.nA}");
      }
    });

    // if(provider.isConnected){
    if (firstTimeWebsocket) {
      print('Admin websocket first Time:test51');
      provider.disconnectNotificationSocket();
      firstTimeWebsocket = false;
      await Future.delayed(Duration(milliseconds: 10));
    }

    await Future.delayed(Duration(seconds: 2));

    await provider.connectNotificationSocket(email: LocalData.userEmail);
    // }
    // else
    //   {
    //     print('already connect websocket :test51');
    //   }

    // int trymore = 0;
    // while (!provider.isConnected && trymore <= 5) {
    //   print('[WebSocket] Attempt #$trymore to connect...');
    //
    //   trymore++;
    // }
    if (FaceLocalData.logOut) {
      provider.showLoadingAndLogout(context);
    }

    print("_Admin Websocket: ${provider.isConnected}");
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

  Future<void> _ConnectWebsocketandsyncandcheckForLogout() async {
    if (!mounted) return;
    final provider = Provider.of<AdminNavigationProvider>(context, listen: false);
    final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin(context);
    // print('debug1admin');

    _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      // print('debug2admin');

      if (_isProcessing) return; // Skip if still processing
      _isProcessing = true;
      // print('debug3admin');
      loCalDataNeedToChangeAccordingToServer(macId: FaceLocalData.adminMacId);
      await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin(context);
      startSyncIfNeeded();

      if (FaceLocalData.logOut) {
        // print('debug4');
        await provider.showLoadingAndLogout(context);
        await resetFullData();
      }

      try {
        // _connectToWebSocket();
      } catch (e) {
        print("Error in periodic check: $e");
      } finally {
        _isProcessing = false;
      }
    });
  }

  void startSyncIfNeeded() async {
    if (!mounted) {
      return;
    }
    final provider = Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(milliseconds: 10));

    final hasPendingSync = await provider.hasPendingSync();

    if (hasPendingSync) {
      bool hasInternet = await checkInternet();
      if (hasInternet) {
        await provider.syncing();
      }
    }
  }

  Future<bool> checkInternet() async {
    try {
      final result = await InternetAddress.lookup('www.google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> resetFullData() async {
    final employeeNotificaitonProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    final adminNotificaitonProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
    final allEmployeeAtDatabase = AllAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final deviceDatabase = DeviceDatabase();
    final databaseHelper = faceDatabaseHelper();
    final notiDbHelper = AdminNotificationDbHelper();
    final uDatabase = UserDatabase();
    final adminAsEmployeeDatabase = AdminAsEmployeeDatabase();

    await allEmployeeAtDatabase.clearAllAttendanceTables();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    await adminAsEmployeeDatabase.clearEmployeeAsAdmin();
    await FaceLocalData.resetAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
    employeeNotificaitonProvider.disconnectNotificationSocket();
    adminNotificaitonProvider.disconnectNotificationSocket();
  }

  void showSuccessPopup(String msg, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.sp),
        ),
        content: Text(
          '$msg\n',
          style: TextStyle(fontSize: 12.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('${AppLocalizations.of(context)!.oK}'),
          ),
        ],
      ),
    );
  }

  void _showToastForSwitchin() {
    if (widget.fromEmployee != null) DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.admin}');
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

  Future<void> loadPermissions() async {
    try {
      if (widget.fromEmployee == null) {
        final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
        await subAdminProvider.SetAllTruePermissions();
      } else {
        print('loadPermissionsELSE');
        FaceLocalData.adminMacId = FaceLocalData.employeeMacId;
        await FaceLocalData.saveAdminData();

        final employeeAttendanceProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
        final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
        final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);

        Map<String, dynamic> now = {};
        try {
          List<dynamic> decoded = jsonDecode(employeeAttendanceProvider.employee!.asAdmin!);

          adminEmail = decoded[0].toString();
          FaceLocalData.employeeAdminEmail = adminEmail ?? "user@gmail.com";
          await FaceLocalData.saveEmployeeData();

          Map<String, dynamic> mapDecoded = Map<String, dynamic>.from(decoded[1]);

          if (mapDecoded['Management'] is Map) {
            mapDecoded['Management'] = Map<String, bool>.from(mapDecoded['Management']);
          }

          now = mapDecoded;
        } catch (e) {
          print('Error decoding permissions: $e');
        }

        subAdminProvider.setPermissionsNewOne(now);

        // Dynamically build tabs here instead of modifying static list
        final allTabs = _buildTabs(context);

        if (widget.previous == 0) {
          allTabs[1]['widget'] = HomePage(fromEmployee: widget.fromEmployee, previous: widget.previous);
        } else {
          allTabs[1]['widget'] = HomePage(fromEmployee: widget.fromEmployee);
        }
        allTabs[4]['widget'] = DeviceSettingsScreen(
          permissons: now['Management'],
        );

        print('faceLocalData: ${FaceLocalData.adminMacId}');

        List<DeviceModel> allDevice = await DeviceDatabase().getDevices();

        if (allDevice.isEmpty) {
          for (int i = 0; i < allDevice.length; i++) {
            await faceDatabaseHelper().ensureMacIdInitialized(allDevice[i].macAddress ?? "");
            await AllAttendanceDatabase().ensureMacIdInitialized(allDevice[i].macAddress ?? "");
          }
          await pushToAdminNavigationPage(context, adminEmail!);
        }
      }
    } catch (e) {
      print("error : $e");
    } finally {
      loading = false;
      setState(() {});
    }
  }

  // Future<void> loadPermissions() async {
  //   // print('loadPermissions');
  //   if (widget.fromEmployee == null) {
  //     // print('loadPermissionIF');
  //     final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
  //     await subAdminProvider.SetAllTruePermissions();
  //     // print('from null:${subAdminProvider.permissions}');
  //   } else {
  //     print('loadPermissionsELSE');
  //       FaceLocalData.adminMacId = FaceLocalData.employeeMacId;
  //       await FaceLocalData.saveAdminData();
  //
  //
  //     final employeeAttendanceProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
  //     final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
  //     final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
  //
  //     Map<String, dynamic> now = {};
  //     try {
  //       List<dynamic> decoded = jsonDecode(employeeAttendanceProvider.employee!.asAdmin!);
  //
  //       adminEmail = decoded[0].toString();
  //       FaceLocalData.employeeAdminEmail = adminEmail ?? "user@gmail.com";
  //       await FaceLocalData.saveEmployeeData();
  //
  //       Map<String, dynamic> mapDecoded = Map<String, dynamic>.from(decoded[1]);
  //
  //       // Ensure nested Management map is properly typed
  //       if (mapDecoded['Management'] is Map) {
  //         mapDecoded['Management'] = Map<String, bool>.from(mapDecoded['Management']);
  //       }
  //
  //       now = mapDecoded;
  //     } catch (e) {
  //       print('Error decoding permissions: $e');
  //     }
  //
  //     subAdminProvider.setPermissionsNewOne(now);
  //
  //     // print('${subAdminProvider.permissions}');
  //     if (widget.previous == 0) {
  //       allTabs[1]['widget'] = HomePage(fromEmployee: widget.fromEmployee, previous: widget.previous);
  //     } else {
  //       allTabs[1]['widget'] = HomePage(fromEmployee: widget.fromEmployee);
  //     }
  //     allTabs[4]['widget'] = DeviceSettingsScreen(
  //       permissons: now['Management'],
  //     );
  //
  //     print('faceLocalData: ${FaceLocalData.adminMacId}');
  //
  //     // await saveFaceLocalData(employeeAttendanceProvider);
  //     List<DeviceModel> allDevice = await DeviceDatabase().getDevices();
  //
  //     if (allDevice.isEmpty) {
  //       for(int i =0;i<allDevice.length;i++)
  //       {
  //         await faceDatabaseHelper().ensureMacIdInitialized(allDevice[i].macAddress??"");
  //         await AllAttendanceDatabase().ensureMacIdInitialized(allDevice[i].macAddress??"");
  //       }
  //       await pushToAdminNavigationPage(context, adminEmail!);
  //     }
  //
  //     // print("isNo FaceLocalData.empty");
  //     // print('now: $now');
  //   }
  //   if (!mounted) return;
  //   setState(() {
  //     loading = false;
  //   });
  // }

  Future<void> saveFaceLocalData(EmployeeAttendanceProvider employeeAttendanceProvider) async {
    FaceLocalData.adminId = LocalData.userId;
    FaceLocalData.adminName = LocalData.userName;
    List<dynamic> beforeList = jsonDecode(employeeAttendanceProvider.employee!.listOfDevices!);
    List<List<String>> deviceList = List<List<String>>.from(beforeList);
    FaceLocalData.adminMacId = deviceList.first.first;
    // FaceLocalData.adminPassword = "000000";
    FaceLocalData.adminName = LocalData.userName;
    await FaceLocalData.saveAdminData();
  }

  Future<void> pushToAdminNavigationPage(BuildContext context, String adminEmail) async {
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
    final maternityKeywords = [
      'maternity',
      'maternity leave',
    ];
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
    final depProvider = Provider.of<DeptDesigProvider>(context, listen: false);

    dAProvider.updateSelectedDate(timeProvider.currentDateTime);

    depProvider.loadDepartmentFromApi(macId: FaceLocalData.adminMacId);

    // Optional: keep only if necessary to prevent race conditions
    await eProvider.loadProfiles(fromAdminNavigation: true, macId: FaceLocalData.adminMacId);
    // await Future.delayed(const Duration(milliseconds: 50));
    Map<String, dynamic>? employeeSubAdminMap = await userDataBase.getEmployeeByEmpIdAndMacId(
        empId: FaceLocalData.employeeId, macId: FaceLocalData.employeeMacId);

    if (employeeSubAdminMap != null) {
      Employee employeeSubAdmin = Employee.fromMap(employeeSubAdminMap);
      dAProvider.setAdMinAsEmployee(employeeSubAdmin);
    }

    await deviceProvider.getAllDevicesFromApi(FaceLocalData.adminMacId, adminEmail: adminEmail);

    await deviceProvider.setActiveDeviceByMac(FaceLocalData.adminMacId);

    print('pushToNavigation2');

    // await Future.delayed(const Duration(milliseconds: 100));

    await leaveProvider.getAllApplication(FaceLocalData.adminMacId);

    for (var leave in leaveProvider.allEmployeeApllication) {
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

    int totalValidEmployee = eProvider.profiles.where((e) => isValidEmployee(e)).toList().length;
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

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: AttendanceShimmerPage()),
      );
    }

    // Build tabs dynamically on each build
    final allTabs = _buildTabs(context);

    return Consumer2<SubAdminProvider, AdminNavigationProvider>(
      builder: (context, subAdminProvider, adminNavigationProvider, _) {
        final allowedTabs = widget.fromEmployee == null
            ? allTabs.where((tab) {
          final label = tab['label'];
          final permissionValue = subAdminProvider.permissions[label];

          if (permissionValue == null) {
            return false;
          } else if (permissionValue is bool) {
            return permissionValue == true;
          } else {
            Map<String, bool> newPermissionValue = Map<String, bool>.from(permissionValue);
            return newPermissionValue.values.any((v) => v);
          }
        }).toList()
            : allTabs.where((tab) {
          final label = tab['label'];
          final permissionValue = subAdminProvider.newPermissions[label];

          if (permissionValue == null) {
            return false;
          } else if (permissionValue is bool) {
            return permissionValue == true;
          } else {
            Map<String, bool> newPermissionValue = Map<String, bool>.from(permissionValue);
            return newPermissionValue.values.any((v) => v);
          }
        }).toList();

        if (adminNavigationProvider.currentIndex >= allowedTabs.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            adminNavigationProvider.setIndex(0);
          });
        }

        return WillPopScope(
          onWillPop: () async {
            if (adminNavigationProvider.currentIndex != 0) {
              adminNavigationProvider.setIndex(0);
              return false;
            } else {
              if (_lastPressedTime == null || DateTime.now().difference(_lastPressedTime!) > Duration(seconds: 2)) {
                _lastPressedTime = DateTime.now();
                DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.pressBackAgain}!", duration: 2);
                return false;
              }
              return true;
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xffF5F7F9),
            body: allowedTabs.isEmpty
                ? Center(child: Text("${AppLocalizations.of(context)!.noPagesAllowedForThisUser}"))
                : allowedTabs[adminNavigationProvider.currentIndex]['widget'],
            bottomNavigationBar: allowedTabs.isEmpty
                ? null
                : SafeArea(
              bottom: true,
              left: true,
              right: false,
              top: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h, left: 15.h, right: 15.h),
                child: Container(
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: DColors.primary,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(
                      allowedTabs.length,
                          (index) {
                        final tab = allowedTabs[index];
                        final isSelected = adminNavigationProvider.currentIndex == index;
                        final isSelectedKeys = [_one, _two, _three, _four, _five];

                        return InkWell(
                          onTap: () {
                            print("index: $index");
                            adminNavigationProvider.setIndex(index);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Showcase(
                                key: isSelectedKeys[index],
                                title: _getTitleForIndex(index),
                                description: _getDescriptionForIndex(index),
                                titleTextStyle: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: DColors.primary,
                                ),
                                descTextStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.primary.withOpacity(0.7),
                                ),
                                tooltipBackgroundColor: Colors.white,
                                floatingActionWidget: FloatingActionWidget(
                                  top: MediaQuery.of(context).size.height * 0.5,
                                  right: 20.w,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: DColors.white,
                                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h)),
                                      onPressed: () {
                                        FaceLocalData.admin_navigation_showcase = false;
                                        FaceLocalData.saveAllShowcase();
                                        ShowCaseWidget.of(context).dismiss();
                                      },
                                      child: Text(
                                        '${AppLocalizations.of(context)!.skip}',
                                        style: TextStyle(
                                          color: DColors.primary,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  child: SvgPicture.asset(
                                    tab['icon'],
                                    width: 20.h,
                                    height: 22.w,
                                    color: isSelected ? const Color(0xFFD6E6F0) : const Color(0xFF537B92),
                                  ),
                                ),
                              ),
                              Text(
                                tab['showLabel'],
                                style: TextStyle(
                                  color: isSelected ? const Color(0xFFD6E6F0) : const Color(0xFF537B92),
                                  fontSize: 9.sp,
                                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            floatingActionButton: FaceLocalData.countApiOpen
                ? Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DColors.white,
                border: Border.all(width: 1, color: DColors.primary),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${FaceLocalData.countApi}',
                style: TextStyle(color: DColors.warning),
              ),
            )
                : null,
          ),
        );
      },
    );
  }

  // void callFetchDevices200Times() async {
  //   // Create 200 futures and run them together
  //   await Future.wait(List.generate(700, (_) => AdminLoginService().fetchDevices()));
  //   print("All 700 calls completed");
  // }
  String _getTitleForIndex(int index) {
    final localization = AppLocalizations.of(context)!;

    switch (index) {
      case 0:
        return "${localization.punch}";
      case 1:
        return "${localization.dashboard}"; // Localized (Assuming dashBoard or dashboard)
      case 2:
        return "${localization.dailyAttendance}"; // Localized
      case 3:
        return "${localization.employeeList}"; // Localized
      case 4:
        return "${localization.deviceSetting}"; // Localized
      default:
      // You may want to localize the default string as well
        return "${localization.exploreThisFeature}";
    }
  }

  String _getDescriptionForIndex(int index) {
    switch (index) {
      case 0:
        return "${AppLocalizations.of(context)!.punchClockInOut}.";
      case 1:
        return "${AppLocalizations.of(context)!.dashboardViewStats}.";
      case 2:
        return "${AppLocalizations.of(context)!.attendanceTrackRecords}.";
      case 3:
        return "${AppLocalizations.of(context)!.employeesAccessList}.";
      case 4:
        return "${AppLocalizations.of(context)!.settingsCustomizePreferences}.";
      default:
        return "${AppLocalizations.of(context)!.exploreOtherFeatures}.";
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _timer?.cancel();
    _timer = null;
    loading = false;
    faceEmbedder.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

  Future<void> loCalDataNeedToChangeAccordingToServer({required String macId}) async {
    if (_onlineSyncEmployeeList) {
      return;
    }
    _onlineSyncEmployeeList = true;
    final _userDatabase = UserDatabase();
    final _databaseHelper = faceDatabaseHelper();

    List<NotificationModel> allNotificationsFromServers = await EmployeeSyncDbHelper().getAllNotifications();
    if (allNotificationsFromServers.isEmpty) {
      _onlineSyncEmployeeList = false;
      return;
    }

    try {
      for (NotificationModel model in allNotificationsFromServers) {
        //need to get current employee from server

        if ((model.content ?? '').toLowerCase().contains('deleted')) {
          // print('foundDelete');
          String editedId = extractEmployeeId(model.content ?? "").toString();
          if (editedId.isEmpty) {
            continue;
          }
          await _userDatabase.deleteUserWithOutSync(editedId, model.mac ?? "");
          await EmployeeSyncDbHelper().deleteNotificationById(model.id!);
        } else if ((model.content ?? '').toLowerCase().contains('updated')) {
          String editedId = extractEmployeeId(model.content ?? "").toString();
          if (editedId.isEmpty) {
            continue;
          }
          // print('updateNeedfound');
          Employee? changesEmployee;
          try {
            changesEmployee =
            await employeApiService.fetchEmployeeById(employeeId: editedId, deviceMac: model.mac ?? "");
          } catch (e) {
            print('problem:$e');
          }
          if (changesEmployee == null) {
            continue;
          }
          await _userDatabase.insertOrUpdateUserWithoutSync(changesEmployee.toMap());
          final String? userPayPeriod = changesEmployee.payPeriod;
          final String? userEmployeeConfigRules = changesEmployee.salaryRules;

          if (userPayPeriod != null && userPayPeriod != "999") {
            // print('Before decodedPayperiod: $userPayPeriod');

            final decodedPayPeriod = jsonDecode(userPayPeriod);
            // print('decodedPayperiod: $decodedPayPeriod');

            await _databaseHelper.insertOrUpdateEmployee(decodedPayPeriod, macId: model.mac ?? "");
          }
          if (userEmployeeConfigRules != null && userEmployeeConfigRules != "999") {
            await syncEmployeeConfigRulesToLocal(userEmployeeConfigRules,
                fromAdminNavigation: true, macId: model.mac ?? "");
          }

          await EmployeeSyncDbHelper().deleteNotificationById(model.id!);
        }
      }
    } finally {
      _onlineSyncEmployeeList = false;
      if (!mounted) {
        return;
      }
      final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
      empProvider.loadProfiles(fromAdminNavigation: true, macId: macId);
    }
  }

  int? extractEmployeeId(String input) {
    final regex = RegExp(r'\d+'); // matches one or more digits
    final match = regex.firstMatch(input);
    if (match != null) {
      return int.tryParse(match.group(0)!);
    }
    return null; // return null if no number found
  }

  Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
    final _databaseHelper = faceDatabaseHelper();
    final decoded = jsonDecode(jsonResponse);
    // print('decoded: $decoded');
    // print('function: ${decoded['rules']}');

    int empId = decoded['empId'];
    // print('currentIdinrules: $empId');
    final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
    // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');

    await _databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
    for (var ruleJson in rulesJson) {
      // print('rulejson type for loop ${ruleJson.runtimeType}');
      // print("ruleJson get from server: $ruleJson");
      // // Assuming ruleJson is a Map<String, dynamic>
      // ruleJson.forEach((key, value) {
      //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
      // });

      RulesModel rulesModel = RulesModel.fromMap(ruleJson);
      await _databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);

    }

    // print('before : ${decoded['holidays']}');
    final holidays = jsonDecode(decoded['holidays']??"[]");
    final generalDays = jsonDecode(decoded['generalDays']??"[]");
    final  replaceDays = jsonDecode(decoded['replaceDays']??"[]");
    final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
    final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
    final timeTables = jsonDecode(decoded['timeTables']??"[]");
    final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
    final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
    final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
    final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
    final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
    final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
    final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
    final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
    final others_leaves = jsonDecode(decoded['o_leaves']??"[]");


    // print('holidays : ${holidays.runtimeType}');

    // Insert holidays
    if (holidays != null) {
      await _databaseHelper.deleteHolidays(empId,macId: macId);
      for (var date in holidays) {
        // print("for loop ${date.runtimeType}");

        await _databaseHelper.insertHoliday(empId, date,macId:macId);


      }
    }

    // Insert general days
    if (generalDays != null) {

      await _databaseHelper.deleteGeneralDay(empId, macId: macId);
      for (var date in generalDays) {

        await _databaseHelper.insertGeneralDay(empId, date,macId: macId);

      }
    }

    // Insert replace days
    // print('replaceDays : $replaceDays');
    if (replaceDays != null) {
      // print('notNull');
      for (var temp in replaceDays) {
        // print('temp: $temp type :${temp.runtimeType}');
        Map<String,dynamic> now={};
        if (temp.length <=25) {
          try {
            now['date'] = DateTime.parse(temp).toIso8601String();
          } catch (e) {
            continue;
          }
        } else {
          now = jsonDecode(temp);
        }

        // print('now in: $now } ');
        // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
        // print('rdate type: ${now['rdate']}');
        // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
        // // Check if 'rdate' is a string or DateTime

        int tempId = int.tryParse(now['empId'].toString()) ?? empId;

        await _databaseHelper.insertReplaceDay(
          tempId,
          now['date'],
          rdate: now['rdate'] ?? "",
          macId: macId,

        );

      }
    }

    // print('punchDocuments prev : $punchDocuments');

    if(punchDocuments!=null)
    {
      for(var data in punchDocuments)
      {
        // print('rawData : $data');
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');
        await _databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
            nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);

      }
    }

    // print("latePunchDocuments : $latePunchDocuments");
    if(latePunchDocuments!=null)
    {
      for(var data in latePunchDocuments)
      {
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');
        await _databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);

      }
    }

    if(timeTables!=null)
    {
      await _databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
      for(var data in timeTables)
      {
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');

        await _databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);

      }
    }

    // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}

    if(maternity_leaves!=null)
    {
      for(var data in maternity_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(marriage_leaves!=null)
    {
      for(var data in marriage_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(paternity_leaves!=null)
    {
      for(var data in paternity_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(sick_leaves!=null)
    {

      for(var data in sick_leaves)
      {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing sick leave data for empId: $empId');

        try {
          // Step 1: Decode the data
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Step 1: Decoded data successfully');
          print('  Raw data: $now');
          print('  Type: ${now.runtimeType}');

          // Step 2: Extract date field
          dynamic dateMap = now['date'];
          print('\n✓ Step 2: Extracted date field');
          print('  Initial dateMap: $dateMap');
          print('  Initial type: ${dateMap.runtimeType}');
          print('  Is null? ${dateMap == null}');

          // Step 3: Handle if dateMap is a string (needs to be decoded)
          if (dateMap != null && dateMap is! Map && dateMap is String) {
            print('\n✓ Step 3: dateMap is a String,$dateMap attempting to decode...');
            try {
              dateMap = jsonDecode(dateMap);
              print('  Decoded successfully: $dateMap');
              print('  New type: ${dateMap.runtimeType}');
            } catch (decodeError) {
              print('  ✗ Failed to decode dateMap string: $decodeError');
              print('  Original string: "$dateMap"');
              print('####');

              // throw Exception('Failed to decode date string: $decodeError');
            }
          }

          // Step 4: Convert Map to string map and then to JSON string
          if (dateMap is Map) {
            print('\n✓ Step 4: dateMap is a Map, converting to string map...');

            final stringMap = dateMap.map((key, value) {
              String keyStr = key.toString();
              String valueStr = value.toString();
              print('    Mapping: "$key" (${key.runtimeType}) => "$keyStr" | "$value" (${value.runtimeType}) => "$valueStr"');
              return MapEntry(keyStr, valueStr);
            });

            print('  String map created: $stringMap');

            // Convert to JSON encoded string
            dateMap = jsonEncode(stringMap);
            print('  JSON encoded: $dateMap');
            print('  Final dateMap type: ${dateMap.runtimeType}');
          } else if (dateMap == null) {
            print('\n✗ Step 4: WARNING - dateMap is null!');
            dateMap = jsonEncode({});  // Set to empty JSON object
            print('  Set to empty JSON: $dateMap');
          } else {
            print('\n✗ Step 4: WARNING - dateMap is neither Map nor null!');
            print('  Unexpected type: ${dateMap.runtimeType}');
            print('  Value: $dateMap');
          }

          // Step 5: Extract and convert deductDay and deductMoney
          print('\n✓ Step 5: Extracting deductDay and deductMoney...');
          print('  Raw deductDay: ${now['deductDay']} (${now['deductDay'].runtimeType})');
          print('  Raw deductMoney: ${now['deductMoney']} (${now['deductMoney'].runtimeType})');

          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";

          print('  Converted deductDay: "$deductDay" (${deductDay.runtimeType})');
          print('  Converted deductMoney: "$deductMoney" (${deductMoney.runtimeType})');

          // Step 6: Call database function
          print('\n✓ Step 6: Calling createOrUpdateSickLeaveDay...');
          print('  Parameters:');
          print('    empId: $empId');
          print('    dateMap: $dateMap');
          print('    deductDay: $deductDay');
          print('    deductMoney: $deductMoney');
          print('    macId: $macId');

          await _databaseHelper.createOrUpdateSickLeaveDay(
              empId, dateMap, deductDay, deductMoney,
              macId: macId);

          print('✓✓✓ SUCCESS for empId: $empId');

        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in sickLeave processing for empId: $empId');
          print('Error: $e');
          print('Stack trace: $stackTrace');
          print('Raw data that caused error: $data');
          print('####');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
      // for(var data in sick_leaves)
      // {
      //   Map<String,dynamic> now = jsonDecode(data);
      //
      //   print('sick $empId now : $now ${now.runtimeType} ${now['date']} ${now['date'].runtimeType}');
      //   try {
      //     dynamic dateMap = now['date'];
      //
      //     if (dateMap is! Map && dateMap is String) {
      //       dateMap = jsonDecode(dateMap);
      //     }
      //     if (dateMap is Map) {
      //       final stringMap = dateMap.map((key, value) {
      //         return MapEntry(key.toString(), value.toString());
      //       });
      //
      //       // Debug print
      //       stringMap.forEach((key, value) {
      //         print('  Key   : $key | type = ${key.runtimeType}');
      //         print('  Value : $value | type = ${value.runtimeType}');
      //       });
      //       dateMap = stringMap;
      //     }
      //
      //
      //     await _databaseHelper.createOrUpdateSickLeaveDay(
      //         empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
      //         macId: macId);
      //     print("success sick: $empId now : $now ${now.runtimeType}");
      //   } catch (e) {
      //     print('sickLeave: $e');
      //   }
      // }
    }

    // ==================== CASUAL LEAVES ====================
    if(casual_leaves != null) {
      for(var data in casual_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing CASUAL leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateCasualLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Casual leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in casual leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== EARNED LEAVES ====================
    if(earn_leaves != null) {
      for(var data in earn_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing EARNED leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateEarnedLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Earned leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in earned leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== WITHOUT PAY LEAVES ====================
    if(without_leaves != null) {
      for(var data in without_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing WITHOUT PAY leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateWithoutPayLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Without pay leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in without pay leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== REST LEAVES ====================
    if(rest_leaves != null) {
      for(var data in rest_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing REST leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateRestLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Rest leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in rest leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== OTHER LEAVES ====================
    if(others_leaves != null) {
      for(var data in others_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing OTHER leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateOtherLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Other leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in other leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

    // if(casual_leaves!=null)
    // {
    //   for(var data in casual_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay']??"0", now['deductMoney']??"0",
    //           macId: macId);
    //
    //   }
    // }
    //
    // if(earn_leaves!=null)
    // {
    //   for(var data in earn_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    //
    // // print("withoutLeaves  : $without_leaves");
    // if(without_leaves!=null)
    // {
    //   for(var data in without_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //       await _databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    // // print("rest leaves  : $rest_leaves");
    //
    //
    // if(rest_leaves!=null)
    // {
    //   for(var data in rest_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    //
    // if(others_leaves!=null)
    // {
    //   for(var data in others_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    // print('complete punch works;00');
  }

// Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,
//     {required bool fromAdminNavigation, required String macId}) async {
//   final _databaseHelper = faceDatabaseHelper();
//   final decoded = jsonDecode(jsonResponse);
//   // print('decoded: $decoded');
//   // print('function: ${decoded['rules']}');
//
//   int empId = decoded['empId'];
//   // print('currentIdinrules: $empId');
//   final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
//   // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');
//
//   for (var ruleJson in rulesJson) {
//     // print('rulejson type for loop ${ruleJson.runtimeType}');
//     RulesModel rulesModel = RulesModel.fromMap(ruleJson);
//     await _databaseHelper.insertOrUpdateRule(rulesModel.toMap(), macId: macId);
//   }
//
//   // print('before : ${decoded['holidays']}');
//   final holidays = jsonDecode(decoded['holidays']);
//   final generalDays = jsonDecode(decoded['generalDays']);
//   final replaceDays = jsonDecode(decoded['replaceDays']);
//   final punchDocuments = jsonDecode(decoded['punchDocuments'] ?? "[]");
//   final timeTables = jsonDecode(decoded['timeTables'] ?? "[]");
//   final maternity_leaves = jsonDecode(decoded['m_leaves'] ?? "[]");
//   final marriage_leaves = jsonDecode(decoded['mar_leaves'] ?? "[]");
//   final paternity_leaves = jsonDecode(decoded['p_leaves'] ?? "[]");
//   final sick_leaves = jsonDecode(decoded['s_leaves'] ?? "[]");
//   final casual_leaves = jsonDecode(decoded['c_leaves'] ?? "[]");
//   final earn_leaves = jsonDecode(decoded['e_leaves'] ?? "[]");
//   final without_leaves = jsonDecode(decoded['w_leaves'] ?? "[]");
//   final rest_leaves = jsonDecode(decoded['r_leaves'] ?? "[]");
//   final others_leaves = jsonDecode(decoded['o_leaves'] ?? "[]");
//
//   // print('holidays : ${holidays.runtimeType}');
//
//   // Insert holidays
//   if (holidays != null) {
//     for (var date in holidays) {
//       print("for loop ${date.runtimeType}");
//
//       await _databaseHelper.insertHoliday(empId, date, macId: macId);
//     }
//   }
//
//   // Insert general days
//   if (generalDays != null) {
//     for (var date in generalDays) {
//       await _databaseHelper.insertGeneralDay(empId, date, macId: macId);
//     }
//   }
//
//   // Insert replace days
//   // print('replaceDays : $replaceDays');
//   if (replaceDays != null) {
//     print('notNull');
//     for (var temp in replaceDays) {
//       print('temp: $temp type :${temp.runtimeType}');
//       Map<String, dynamic> now = {};
//       if (temp.length <= 25) {
//         try {
//           now['date'] = DateTime.parse(temp).toIso8601String();
//         } catch (e) {
//           continue;
//         }
//       } else {
//         now = jsonDecode(temp);
//       }
//
//       // print('now in: $now } ');
//       // print('date type: ${now['date'].runtimeType}'); // Check if 'date' is a string or DateTime
//       // print('rdate type: ${now['rdate']}');
//       // print('empId type: ${now['empId']}'); // Check if 'empId' is a string, int, or something else
//       // // Check if 'rdate' is a string or DateTime
//
//       int tempId = int.tryParse(now['empId'].toString()) ?? empId;
//
//       await _databaseHelper.insertReplaceDay(
//         tempId,
//         now['date'],
//         rdate: now['rdate'] ?? "",
//         macId: macId,
//       );
//     }
//   }
//
//   // print('punchDocuments prev : $punchDocuments');
//
//   if (punchDocuments != null) {
//     for (var data in punchDocuments) {
//       // print('RawAdmin: $data');
//
//       Map<String, dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//       await _databaseHelper.insertOrUpdatePunchDocument(
//           nowData['empId'], nowData['date'], nowData['image_path'], nowData['CutSalary'],
//           macId: macId);
//     }
//   }
//
//   if (timeTables != null) {
//     for (var data in timeTables) {
//       Map<String, dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//
//       await _databaseHelper.insertOrUpdateSpecialOne(nowData, macId: macId);
//     }
//   }
//
//   // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}
//
//   if (maternity_leaves != null) {
//     for (var data in maternity_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.insertMaternalLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (marriage_leaves != null) {
//     for (var data in marriage_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.insertMarriageLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (paternity_leaves != null) {
//     for (var data in paternity_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.insertPaternalLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (sick_leaves != null) {
//     for (var data in sick_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateSickLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//
//   if (casual_leaves != null) {
//     for (var data in casual_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//
//   if (earn_leaves != null) {
//     for (var data in earn_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//       print('now: $now');
//
//       await _databaseHelper.createOrUpdateEarnedLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//
//   // print("withoutLeaves  : $without_leaves");
//   if (without_leaves != null) {
//     for (var data in without_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateWithoutPayLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//   // print("rest leaves  : $rest_leaves");
//
//   if (rest_leaves != null) {
//     for (var data in rest_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateRestLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//
//   if (others_leaves != null) {
//     for (var data in others_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateOtherLeaveDay(empId, now['date'], now['deductDay'], now['deductMoney'],
//           macId: macId);
//     }
//   }
//   // print('complete punch works;00');
// }

// Future<void> employeeLoad({required String macId}) async {
//   final empProvider = Provider.of<EmployeeProvider>(context,listen: false);
//   try{
//     final prefs = await SharedPreferences.getInstance();
//     prefs.setBool('firstTime', false);
//     empProvider.loadProfiles(fromAdminNavigation: true, macId: macId);
//   }catch(e)
//   {
//     print('load issue');
//   }
//
// }
}
