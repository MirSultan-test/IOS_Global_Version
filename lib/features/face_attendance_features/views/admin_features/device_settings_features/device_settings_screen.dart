import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/admin_management_features/admin_list_management.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/employee_resign_features/resign_employee_list.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/leave_management_features/leave_list_management.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_pay_period.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/task_management_features/task_list_management.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/Department_confirmation_features/department_confirmation_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../models/attendance_model.dart';
import '../../../provider/task_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/custom_row.dart';
import 'device_management_features/device_management.dart';
import 'employee_management_features/employee_list_management.dart';
import 'face_management/face_management.dart';

class DeviceSettingsScreen extends StatefulWidget {
  final Map<String,bool>? permissons;
  const DeviceSettingsScreen({super.key,this.permissons});

  @override
  State<DeviceSettingsScreen> createState() => _DeviceSettingsScreenState();
}

class _DeviceSettingsScreenState extends State<DeviceSettingsScreen> {
  final allAttendanceLocalStorage = AllAttendanceDatabase();
  final employeApiService  = EmployeeApiService();
  //  List<Map<String, dynamic>> map = [
  //   {'icon': DIcons.deviceManagement, 'title': "Device management"},
  //   {'icon': DIcons.employeeManagement, "title": "Employee management"},
  //   {'icon': DIcons.adminManagement, "title": "Admin management"},
  //   {'icon': DIcons.taskManagement, "title": "Notice management"},
  //   {'icon': DIcons.leaveApproval, "title": "Leave approval"},
  //   {'icon': DIcons.rules, "title": "Rules"},
  //   {'icon': DIcons.rules, "title": "Sub-Admins"},
  //   {'icon': DIcons.face_settings, "title": "Smart face match"},
  //   {'icon': DIcons.resign_employee, "title": "Resigned Employee List"},
  // ];
  String payPeriod = 'select';
  String scanTime = '1';
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();

  @override
  void initState() {
    super.initState();
    //  map = [
    //   {'icon': DIcons.deviceManagement, 'title': AppLocalizations.of(context)?.deviceManagement},
    //   {'icon': DIcons.employeeManagement, 'title': AppLocalizations.of(context)?.employeeManagement},
    //   {'icon': DIcons.adminManagement, 'title': AppLocalizations.of(context)?.adminManagement},
    //   {'icon': DIcons.taskManagement, 'title': AppLocalizations.of(context)?.noticeManagement},
    //   {'icon': DIcons.leaveApproval, 'title': AppLocalizations.of(context)?.leaveApproval},
    //   {'icon': DIcons.rules, 'title': AppLocalizations.of(context)?.rules},
    //   {'icon': DIcons.rules, 'title': AppLocalizations.of(context)?.subAdmins},
    //   {'icon': DIcons.face_settings, 'title': AppLocalizations.of(context)?.smartFaceMatch},
    //   {'icon': DIcons.resign_employee, 'title': AppLocalizations.of(context)?.resignedEmployeeList},
    // ];
    pushDoneAttendancesToApifromAdmin();
    _loadEmployeeData();
  }

  List<Map<String, dynamic>> _buildMap(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return [
      {'icon': DIcons.deviceManagement, 'title': localizations.deviceManagement},
      {'icon': DIcons.employeeManagement, 'title': localizations.employeeManagement},
      {'icon': DIcons.adminManagement, 'title': localizations.adminManagement},
      {'icon': DIcons.taskManagement, 'title': localizations.noticeManagement},
      {'icon': DIcons.leaveApproval, 'title': localizations.leaveApproval},
      {'icon': DIcons.rules, 'title': localizations.rules},
      {'icon': DIcons.rules, 'title': localizations.subAdmins},
      {'icon': DIcons.face_settings, 'title': localizations.smartFaceMatch},
      {'icon': DIcons.resign_employee, 'title': localizations.resignedEmployeeList},
    ];
  }

  Future<bool> pushDoneAttendancesToApifromAdmin() async {

    List<AttendanceModel> allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);
    final doneList = allEmployeeAttendances.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      // debugPrint('ClickFaceAdmin:No update punch');
      return false;
    }

    // debugPrint('Total complete records to sync: ${doneList.length}');

    for (var attendance in doneList) {
      try {
        final empId = attendance.empId;
        final date = dateToString(attendance.date);
        final macId = attendance.macId!;

        int code =await employeApiService.punchAttendancetoAPI(
          empId: empId,
          date: date,
          macId: macId,
          checkIn: attendance.checkIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        );
        if(code!=200)
        {
          return false;
        }
        // await Future.delayed(Duration(milliseconds: 100));

        await allAttendanceLocalStorage.changethestatustoSynced(empId: empId, macId: macId,date:  date);


      } catch (e) {
        return false;
        print('ClickFaceAdmin:No update punch');
      }

    }



    debugPrint('ClickFaceAdmin:Pushed');
    return true;
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }

  Future<void> _loadEmployeeData() async {
    Map<String, dynamic>? employeeData =
    await databaseHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);

    if (employeeData != null) {
      setState(() {
        payPeriod = employeeData['payPeriod'] ?? '';
      });
    }
    final provider = Provider.of<TaskProvider>(context, listen: false);
    if(!mounted)
      return;
    await provider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
  }

  @override
  Widget build(BuildContext context) {
    final dText = Theme.of(context).textTheme;
    String localizedPayPeriod;

    final map = _buildMap(context);
    switch (payPeriod) {
      case 'normalMonthly':
        localizedPayPeriod = AppLocalizations.of(context)!.normalMonth;
        break;
      case 'monthly':
        localizedPayPeriod = AppLocalizations.of(context)!.monthly;
        break;
      case 'semiMonthly':
        localizedPayPeriod = AppLocalizations.of(context)!.semiMonthly;
        break;
      case 'biWeekly':
        localizedPayPeriod = AppLocalizations.of(context)!.biWeekly;
        break;
      case 'weekly':
        localizedPayPeriod = AppLocalizations.of(context)!.weekly;
        break;
      case 'hourly':
        localizedPayPeriod = AppLocalizations.of(context)!.hourly;
        break;
      default:
        localizedPayPeriod = '';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.management}',
          style:
          TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            if(widget.permissons==null||widget.permissons!['device']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DeviceManagement()),
                );
              },
              child: customRow(map[0]['icon'], map[0]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            if(widget.permissons==null||widget.permissons!['device']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FaceManagement()),
                );
              },
              child: customRow(map[7]['icon'], map[7]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],

            if(widget.permissons==null||widget.permissons!['device']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ResignEmployeeList()),
                );
              },
              child: customRow(map[8]['icon'], map[8]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],

            if(widget.permissons==null||widget.permissons!['employee']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmployeeListManagement(),
                  ),
                );
              },
              child: customRow(map[1]['icon'], map[1]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            if(widget.permissons==null||widget.permissons!['admin']!)...[ InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminListManagement(),
                  ),
                );
              },
              child: customRow(map[2]['icon'], map[2]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            // InkWell(
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => SubAdminSetting()),
            //     );
            //   },
            //   child: customRow(map[6]['icon'], map[6]['title']),
            // ),
            // Divider(
            //   height: 1.h,
            //   color: DColors.primary.withOpacity(0.1),
            // ),
            if(widget.permissons==null||widget.permissons!['task']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TaskListManagement()),
                );
              },
              child: customRow(map[3]['icon'], map[3]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            if(widget.permissons==null||widget.permissons!['leave']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => LeaveListManagement()),
                );
              },
              child: customRow(map[4]['icon'], map[4]['title']),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            if(widget.permissons==null||widget.permissons!['pay']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => facePayPeriod(
                      empID: 999,
                      macId: FaceLocalData.adminMacId,
                      onChanged:(int? selectedValue) {
                        setState(() {
                          getPayPeriodName(selectedValue);
                        });
                      },
                    ),
                  ),
                );
              },
              child: customRow(
                  DIcons.payPeriod, AppLocalizations.of(context)!.payPeriod,
                  endingText: localizedPayPeriod),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],
            if(widget.permissons==null||widget.permissons!['salary']!)...[InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FaceRules(
                      empID: 999,
                    ),
                  ),
                );
              },
              child: customRow(DIcons.salary_rules,
                  AppLocalizations.of(context)!.salaryRules,
                  endingText: AppLocalizations.of(context)!.list),
            ),
              Divider(
                height: 1.h,
                color: DColors.primary.withOpacity(0.1),
              ),],

          ],
        ),
      ),
    );
  }

  void getPayPeriodName(int? selectedValue) {
    switch (selectedValue) {
      case 0:
        payPeriod = 'normalMonthly';
        break;
      case 1:
        payPeriod = 'monthly';
        break;
      case 2:
        payPeriod = 'semiMonthly';
        break;
      case 3:
        payPeriod = 'biWeekly';
        break;
      case 4:
        payPeriod = 'weekly';
        break;
      case 5:
        payPeriod = 'hourly';
        break;
      default:
        payPeriod = "select";
    }
  }
}
