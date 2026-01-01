import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/attendance_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/face_embedder.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/department_leader_setting_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../models/notification_model.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/employee_navigation_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../admin_features/navigation_features/admin_navigation_page.dart';
import '../attendance_features/attendace_page.dart';
import '../leaves_features/leave_page.dart';
import '../my_activity_features/my_activity_page.dart';
import '../task_features/task_page.dart';


class EmployeeNavigationPage extends StatefulWidget {
  final bool? asAdmin;
  const EmployeeNavigationPage({this.asAdmin, super.key});

  @override
  State<EmployeeNavigationPage> createState() => _EmployeeNavigationPageState();
}

class _EmployeeNavigationPageState extends State<EmployeeNavigationPage> with WidgetsBindingObserver {
  final faceEmbedder = FaceEmbedder();
  DateTime? _lastPressedTime;
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  Timer? _timer;
  bool _isProcessing = false;
  bool firstTimeWebsocket = true;

  void onTabTapped(int index, EmployeeNavigationProvider provider) {
    provider.setIndex(index);
  }

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // _ifHaveUnsyncedDataThenSendToApi();
    startInternetListener();
    _startTime();
    _connectToWebSocket();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ShowToastForAdmin();
      _loadSalaryAndOverTimeRate();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed) {
      _startTime();
    }
  }

  Future<void> _connectToWebSocket() async {
    final provider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);

    // Register a handler to process received notifications
    provider.setNotificationHandler((message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);
    });


    if (firstTimeWebsocket) {
      // print('Employee websocket first Time :test50');
      provider.disconnectNotificationSocket();
      firstTimeWebsocket = false;
    }
    await Future.delayed(Duration(seconds: 2));
    await provider.connectNotificationSocket(FaceLocalData.employeeMacId, FaceLocalData.employeeId);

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
        final empAttenProvider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);
        empAttenProvider.pushDoneAttendancesToApi(context);
        // print('Internet status changedE: $hasInternet');

      }
    });
  }


  Future<void> _loadSalaryAndOverTimeRate() async {
    final  employeeAttendanceProvider =
    Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    String? payPeriodString = "";
    if(employeeAttendanceProvider.employee?.payPeriod=='999'|| employeeAttendanceProvider.employee?.payPeriod==999)
    {
      // print('if');
      payPeriodString=await AdminLoginService()
          .getDevicePayPeriod(FaceLocalData.employeeMacId) ??
          "";
    }
    else
    {
      // print('else');
      payPeriodString = employeeAttendanceProvider.employee?.payPeriod ;
    }
    // print('Pay Period String: $payPeriodString   type : ${payPeriodString.runtimeType}');


    final map  = jsonDecode(payPeriodString!);

    String empId = map['employeeId'].toString();

    PayPeriodModel payPeriodModel =
    PayPeriodModel(
      employeeId: int.parse(empId),
      name: map['name'],
      payPeriod: map['payPeriod'],
      salary: map['salary'],
      otherSalary: map['otherSalary'],
      leave: map['leave'],
      hourlyRate: map['hourlyRate'],
      overtimeSalary: map['overtimeSalary'],
      overtimeFixed: map['overtimeFixed'],
      selectedOvertimeOption: map['selectedOvertimeOption'],
      isSelectedFixedHourlyRate: map['isSelectedFixedHourlyRate'],
      status: map['status'],
      shift: map['shift'],
    );
    // print('map : ${map}');

    final provider =
    Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    provider.setPayPeriodModel(payPeriodModel);
  }

  void _ShowToastForAdmin() {
    if (widget.asAdmin != null) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.employee}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EmployeeNavigationProvider>(context);
    final empAttendanceProvider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);
    final bool isLeader =empAttendanceProvider.employee
        ?.isLeader ==
        1
        ? true
        : false;

    final List<Widget> _pages = [
      AttendancePage(),
      MyActivityPage(),
      TaskPage(),
      LeavePage(),
      if (isLeader) DepartmentLeaderSettingPage(),
    ];
    final List<String> _iconPaths = [
      DIcons.attendanceEmployee,
      DIcons.activityEmployee,
      DIcons.taskEmployee,
      DIcons.leave_application_employee,
      if (isLeader) DIcons.management_settings,
    ];

    return WillPopScope(
      onWillPop: () async {
        if (provider.currentIndex != 0) {

          provider.setIndex(0);
          return false;
        } else {

          if (_lastPressedTime == null ||
              DateTime.now().difference(_lastPressedTime!) >
                  Duration(seconds: 2)) {
            _lastPressedTime = DateTime.now();
            DSnackBar.errorSnackBar(
                title: "${AppLocalizations.of(context)?.pressBackAgain}!", duration: 2);

            return false;
          }
          return true;
        }
      },
      child: ShowCaseWidget(
        builder: (BuildContext context) {
          return Scaffold(
            body: _pages[provider.currentIndex],
            bottomNavigationBar: SafeArea(
              bottom: true,
              left: false,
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
                    children: [
                      _buildNavItem(0, '${AppLocalizations.of(context)?.attendance}', provider, _iconPaths),
                      _buildNavItem(1, '${AppLocalizations.of(context)?.myActivities}', provider, _iconPaths),
                      _buildNavItem(2, '${AppLocalizations.of(context)?.notice}', provider, _iconPaths),
                      _buildNavItem(3, '${AppLocalizations.of(context)?.leaves}', provider, _iconPaths),
                      if (isLeader)
                        _buildNavItem(4, '${AppLocalizations.of(context)?.management}', provider, _iconPaths),
                    ],
                  ),
                ),
              ),
            ),
            floatingActionButton: FaceLocalData.countApiOpen?Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DColors.white,
                border: Border.all(width: 1, color: DColors.primary),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${FaceLocalData.countApi}',style: TextStyle(color: DColors.warning),),
            ):null,
          );
        },
      ),
    );
  }

  Widget _buildNavItem(int index, String label,
      EmployeeNavigationProvider provider, List<String> _iconPaths) {
    final isSelected = provider.currentIndex == index;

    return InkWell(
      onTap: () => onTabTapped(index, provider),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(
              _iconPaths[index],
              width: 20.h,
              height: 20.w,
              color: isSelected ? Color(0xFFD6E6F0) : Color(0xFF537B92),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Color(0xFFD6E6F0) : Color(0xFF537B92),
              fontSize: 10.sp,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    if(_timer!=null)
    {
      _timer!.cancel();
      _timer = null;
    }
    faceEmbedder.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }




  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }

  Future<void> changethestatustoSynced(
      String empId, String macId, String date,BuildContext context) async {
    final empAtnProvider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);
    empAtnProvider.loadAttendance(context, macId: macId);
    await allEmployeeattendanceDatabase.changethestatustoSynced(
        empId: empId, date: date, macId: macId);
    // empAtnProvider.all_Attendance = await allEmployeeattendanceDatabase.getAllAttendance(
    //     macId: FaceLocalData.employeeMacId);

  }

  Future<void> _startTime()async {
    final empAttendanceProvider  = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    await empAttendanceProvider.pushDoneAttendancesToApi(context);
    _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      // print('debug2admin');

      if (_isProcessing) return; // Skip if still processing
      _isProcessing = true;
      // print('debug3admin');
      if(!mounted)
      {
        return;
      }
      await empAttendanceProvider.pushDoneAttendancesToApi(context);
      startSyncIfNeeded();

      if (FaceLocalData.logOut) {
        // print('debug4');

        Provider.of<EmployeeAttendanceProvider>(context, listen: false)
            .showLoadingAndLogout(context);
      }

      try {
        // _connectToWebSocket();
      } catch (e) {
        print("[Problem] Error in periodic check: $e");
      } finally {
        _isProcessing = false;
      }
    });
  }

  void startSyncIfNeeded() async {
    if(!mounted)
      return;

    final provider = Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(milliseconds: 10));

    final hasPendingSync = await provider.hasPendingSync();


    if (hasPendingSync) {

      bool hasInternet =await  checkInternet();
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
    }  catch (e) {
      return false;
    }
  }
}
