import 'dart:async';
import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/leave_application_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/Department_Leave_features/department_leave_management.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/Department_confirmation_features/department_confirmation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/department_present_list_features/department_present_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/task_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/custom_row.dart';
import '../../admin_features/device_settings_features/device_management_features/device_management.dart';
import 'Department_absent_list_features/department_absent_list.dart';
import 'Department_employee_list_features/departmentEmployeeListManagement.dart';
import 'Department_task_features/departmentTaskListManagement.dart';

class DepartmentLeaderSettingPage extends StatefulWidget {
  const DepartmentLeaderSettingPage({super.key});

  @override
  State<DepartmentLeaderSettingPage> createState() =>
      _DepartmentLeaderSettingPageState();
}

class _DepartmentLeaderSettingPageState
    extends State<DepartmentLeaderSettingPage> {

  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  final employeApiService  = EmployeeApiService();

  Timer? _timer;
  // final List<Map<String, dynamic>> map = [
  //   {'icon': DIcons.deviceManagement, 'title': "Device management"},
  //   {'icon': DIcons.employeeManagement, "title": "Employee management"},
  //   {'icon': DIcons.adminManagement, "title": "Admin management"},
  //   {'icon': DIcons.taskManagement, "title": "Notice management"},
  //   {'icon': DIcons.leaveApproval, "title": "Leave approval"},
  //   {'icon': DIcons.rules, "title": "Rules"},
  //   {'icon': DIcons.present_employee, "title": "Present Employee"},
  //   {'icon': DIcons.absent_employee, "title": "Absent Employee"},
  //   {'icon': DIcons.face_settings, "title": "Smart face match"},
  // ];

  Map<String,dynamic> leaderMap ={};

  List<Map<String, dynamic>> buildMenuMap(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return [
      {'icon': DIcons.deviceManagement, 'title': loc.deviceManagement},
      {'icon': DIcons.employeeManagement, 'title': loc.employeeManagement},
      {'icon': DIcons.adminManagement, 'title': loc.adminManagement},
      {'icon': DIcons.taskManagement, 'title': loc.noticeManagement},
      {'icon': DIcons.leaveApproval, 'title': loc.leaveApproval},
      {'icon': DIcons.rules, 'title': loc.rules},
      {'icon': DIcons.present_employee, 'title': loc.presentEmployee},
      {'icon': DIcons.absent_employee, 'title': loc.absentEmployee},
      {'icon': DIcons.face_settings, 'title': loc.smartFaceMatch},
    ];
  }


  @override
  void initState() {
    super.initState();


    // pushDoneAttendancesToApi();
    WidgetsBinding.instance.addPostFrameCallback((_){
      loadDepartment();
      loadPermissions();
    });
    // _checkForLogout();
    // callIsolateForEmployeeList(macId: FaceLocalData.employeeMacId);
  }

  Future<void> pushDoneAttendancesToApi() async {

    List<AttendanceModel> all_Attendance  = await allEmployeeattendanceDatabase.getAllAttendance(macId: FaceLocalData.employeeMacId);
    final doneList = all_Attendance.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      debugPrint('ClickFaceEmployee:No punch Data');
      return;
    }

    debugPrint('Total complete records to sync: ${doneList.length}');

    for (var attendance in doneList) {
      try {
        final empId = attendance.empId;
        final date = dateToString(attendance.date);
        final macId = attendance.macId!;

        int code = await employeApiService.punchAttendancetoAPI(
          empId: empId,
          date: date,
          macId: macId,
          checkIn: attendance.checkIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        );
        if (code != 200) {
          return;
        }
        // await Future.delayed(Duration(milliseconds: 100));

        await changethestatustoSynced(empId, macId, date);
      } catch (e) {
        print('ClickFaceEmployee:Error');
        return;
      }
    }

    debugPrint('ClickFaceEmployee:Pushed');
  }

  Future<void> changethestatustoSynced(
      String empId, String macId, String date) async {
    await allEmployeeattendanceDatabase.changethestatustoSynced(
        empId: empId, date: date, macId: macId);

  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }


  // Future<void> _checkForLogout() async {
  //   _timer = Timer.periodic(Duration(seconds: 1), (timer) {
  //     if (FaceLocalData.logOut) {
  //       setState(() {
  //         Provider.of<EmployeeAttendanceProvider>(context, listen: false)
  //             .showLoadingAndLogout(context);
  //       });
  //     }
  //   });
  // }

  Future<void> loadDepartment() async {
    try{
      final employeeAttendanceProvider =
      Provider.of<EmployeeAttendanceProvider>(context, listen: false);
      final employeeProvider =  Provider.of<EmployeeProvider>(context, listen: false);
      await employeeProvider.loadProfiles(fromAdminNavigation: false,macId: FaceLocalData.employeeMacId);
      employeeProvider.getOnlyOneDepartment(FaceLocalData.employeeDepartment!);

      await Provider.of<LeaveApplicationProvider>(context, listen: false)
          .getOnlyDepartmentsLeaves(employeeProvider.filterDepartment, );

      final taskProvider =
      await Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchAllTasksFromServer(FaceLocalData.employeeMacId);
      await taskProvider.getDepartmentWiseTask(
          FaceLocalData.employeeDepartment, context);
      await employeeAttendanceProvider.loadAttendance(context,macId: FaceLocalData.employeeMacId);
    }
    catch(e)
    {
      print('Not mounted');
    }
  }
  Future<void> loadPermissions() async{
    final empAttendanceProvider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);

    try{
      leaderMap = jsonDecode(empAttendanceProvider.employee?.address??"{}");
    }
    catch(e)
    {
      leaderMap = {
        "des":empAttendanceProvider.employee?.address,
        "apply": "0",
        "shift_time":"0",
        "set_holiday":"0"
      };
    }
    if(mounted)
    {
      setState(() {

      });
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final map = buildMenuMap(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.management}',
          style:
          TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Departmentemployeelistmanagement(permissions: leaderMap,),
                  ),
                );
              },
              child: customRow(map[1]['icon'], map[1]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DepartmentConfirmationPage()),
                );
              },
              child: customRow(map[8]['icon'], map[8]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DepartmentPresentList()),
                );
              },
              child: customRow(map[6]['icon'], map[6]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DepartmentAbsentList()),
                );
              },
              child: customRow(map[7]['icon'], map[7]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DepartmentTaskListManagement()),
                );
              },
              child: customRow(map[3]['icon'], map[3]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DepartmentLeaveManagement()),
                );
              },
              child: customRow(map[4]['icon'], map[4]['title']),
            ),
            Divider(
              height: 1.h,
              color: DColors.primary.withOpacity(0.1),
            ),

          ],
        ),
      ),
    );
  }
}
