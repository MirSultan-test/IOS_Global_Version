import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/leave_application_guide_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/home_page_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/leave_application_database.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../models/employeeConfigRules.dart';
import '../../../../models/leave_application.dart';
import '../../../../models/leave_status.dart';
import '../../../../models/rules.dart';
import '../../../../provider/admin_navigation_provider.dart';
import '../../../../provider/leave_application_provider.dart';

import '../../../../widgets/date_picker.dart';
import '../../../../widgets/leaveApplicationOrRejectionGuidePage.dart';
import 'leave_application_view_form.dart';

class LeaveListManagement extends StatefulWidget {
  LeaveListManagement({Key? key,}) : super(key: key);

  @override
  State<LeaveListManagement> createState() => _LeaveListManagementState();
}

class _LeaveListManagementState extends State<LeaveListManagement> {
  final GlobalKey<RefreshIndicatorState> refreshKey = GlobalKey<RefreshIndicatorState>();
  final databaseHelper = faceDatabaseHelper();

  // Filter state
  String? selectedLeaveType;
  List<String> leaveTypes = ['All'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLeaveTypes();
      refreshKey.currentState?.show();
    });
  }

  void _initializeLeaveTypes() {
    final provider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    if (provider.allEmployeeApllication.isNotEmpty) {
      Set<String> types = {'All'};
      for (var app in provider.allEmployeeApllication) {
        types.add(app.leaveCategory);
      }
      setState(() {
        leaveTypes = types.toList();
        selectedLeaveType = 'All';
      });
    }
  }

  List<LeaveApplication> _getFilteredApplications(List<LeaveApplication> applications,DailyAttendanceProvider dailyAttendanceProvider) {
    return applications.where((app) {
      // Filter by leave type
      bool matchesType = selectedLeaveType == null ||
          selectedLeaveType == 'All' ||
          app.leaveCategory == selectedLeaveType;

      // Filter by date if selected
      bool matchesDate = dailyAttendanceProvider.selectedDate == null ||
          _isDateInRange(dailyAttendanceProvider.selectedDate!, app.startDate, app.endDate);
      // print('matchesDate : $matchesDate');

      return matchesType && matchesDate;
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


  Future<Map<String, dynamic>?> sendToApi({
    required int empId,
    List<Map<String, dynamic>>? ruleMaps,
    List<Map<String, dynamic>>? holidayMaps,
    List<Map<String, dynamic>>? generalDayMaps,
    List<Map<String, dynamic>>? replaceDayMaps,
    List<Map<String, dynamic>>? timeTableMaps,
    List<Map<String, dynamic>>? maternalMaps,
    List<Map<String, dynamic>>? marriageMaps,
    List<Map<String, dynamic>>? paternityMaps,
    List<Map<String, dynamic>>? sickMaps,
    List<Map<String, dynamic>>? casualMaps,
    List<Map<String, dynamic>>? earnedMaps,
    List<Map<String, dynamic>>? withoutPayMaps,
    List<Map<String, dynamic>>? restMaps,
    List<Map<String, dynamic>>? othersMaps,
    List<Map<String, dynamic>>? punchMaps,
    List<Map<String, dynamic>>? latePunchMaps,
  }) async {
    ruleMaps ??= await databaseHelper.getRule(empId,macId: FaceLocalData.adminMacId);
    holidayMaps ??= await databaseHelper.getHolidays(empId,macId: FaceLocalData.adminMacId);
    generalDayMaps ??= await databaseHelper.getGeneralDay(empId,macId: FaceLocalData.adminMacId);
    replaceDayMaps ??= await databaseHelper.getReplaceDay(empId,macId: FaceLocalData.adminMacId);
    timeTableMaps ??= await databaseHelper.getAllSpecialForEmployee(empId.toString(),macId: FaceLocalData.adminMacId);
    maternalMaps ??= await databaseHelper.getMaternalLeaveDay(empId,macId: FaceLocalData.adminMacId);
    marriageMaps ??= await databaseHelper.getMarriageLeaveDay(empId,macId: FaceLocalData.adminMacId);
    paternityMaps ??= await databaseHelper.getPaternalLeaveDay(empId,macId: FaceLocalData.adminMacId);
    sickMaps ??= await databaseHelper.getSickLeaveDay(empId,macId: FaceLocalData.adminMacId);
    casualMaps ??= await databaseHelper.getCasualLeaveDay(empId,macId: FaceLocalData.adminMacId);
    earnedMaps ??= await databaseHelper.getEarnedLeaveDay(empId,macId: FaceLocalData.adminMacId);
    withoutPayMaps ??= await databaseHelper.getWithoutPayLeaveDay(empId,macId: FaceLocalData.adminMacId);
    restMaps ??= await databaseHelper.getRestLeaveDay(empId,macId: FaceLocalData.adminMacId);
    othersMaps ??= await databaseHelper.getOtherLeaveDay(empId,macId: FaceLocalData.adminMacId);
    punchMaps ??= await databaseHelper.getPunchDocumentsByEmpId(empId,macId: FaceLocalData.adminMacId);
    latePunchMaps ??= await databaseHelper.getLatePunchDocumentsByEmpId(empId,macId: FaceLocalData.adminMacId);


    // Convert to model fields
    final rules = ruleMaps
        ?.where((r) => r['ruleStatus'] == 1)
        .map((r) => RulesModel.fromMap(r))
        .toList();

    final holidays = holidayMaps?.map((h) => h['date'].toString()).toList();
    final generalDays =
    generalDayMaps?.map((g) => g['date'].toString()).toList();
    final replaceDays =
    replaceDayMaps?.map((r) => jsonEncode(r)).toList();
    final timeTableList = timeTableMaps.map((e)=>jsonEncode(e)).toList();
    // Additional leave types
    final maternalDays = maternalMaps?.map((m) => jsonEncode(m)).toList();
    final marriageDays = marriageMaps?.map((m) => jsonEncode(m)).toList();
    final paternityDays = paternityMaps?.map((p) => jsonEncode(p)).toList();
    final sickDays = sickMaps?.map((s) => jsonEncode(s)).toList();
    final casualDays = casualMaps?.map((c) => jsonEncode(c)).toList();
    final earnedDays = earnedMaps?.map((e) => jsonEncode(e)).toList();
    final withOutpayDays = withoutPayMaps?.map((e) => jsonEncode(e)).toList();
    final restDays = restMaps?.map((e) => jsonEncode(e)).toList();
    final otherDays = othersMaps?.map((o) => jsonEncode(o)).toList();
    final punchList = punchMaps?.map((p) => jsonEncode(p)).toList();
    final latePunchList = latePunchMaps?.map((p) => jsonEncode(p)).toList();


    // Construct config
    final config = EmployeeConfigRules(
        empId: empId,
        rules: rules,
        holidays: holidays,
        generalDays: generalDays,
        replaceDays: replaceDays,
        timeTables: timeTableList,
        m_leaves: maternalDays,
        mar_leaves: marriageDays,
        p_leaves: paternityDays,
        s_leaves: sickDays,
        c_leaves: casualDays,
        e_leaves: earnedDays,
        w_leaves: withOutpayDays,
        r_leaves: restDays,
        o_leaves: otherDays,
        punchDocuments: punchList,
        latePunchDocuments: latePunchList
    );

    return config.toMap();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LeaveApplicationProvider, EmployeeProvider, DailyAttendanceProvider>(
      builder: (context, provider, empProvider, dailyAttendanceProvider, child) {
        // Update leave types dynamically (post-frame to avoid setState during build)
        if (provider.allEmployeeApllication.isNotEmpty && leaveTypes.length == 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeLeaveTypes();
          });
        }

        final filteredApplications = _getFilteredApplications(
          provider.allEmployeeApllication,
          dailyAttendanceProvider,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)!.leaveManagement}',
              style: TextStyle(
                fontSize: 20.sp,
                color: Colors.black.withOpacity(0.6),
              ),
            ),
            actions: [
              IconButton(
                icon: SvgPicture.asset(
                  DIcons.xls_download,
                  color: Colors.black,
                  width: 20.h,
                ),
                onPressed: () async {
                  try {
                    await shareTheExcelFileOfLeaves(dailyAttendanceProvider,empProvider);
                  } catch (e) {
                    DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.errorDownloadingFile);
                  }
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.help_outline,
                  color: Colors.black,
                  size: 20.h,
                ),
                onPressed: () async {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>LeaveApproveOrRejectGuidePage()));
                },
              ),
              SizedBox(width: 10,),
            ],
            centerTitle: true,
          ),
          body: Column(
            children: [
              // Date Picker Section
              SizedBox(height: 12.h),
              DatePicker(),
              SizedBox(height: 12.h),

              // Filter Options
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: leaveTypes.map((type) {
                            final isSelected = selectedLeaveType == type;
                            return Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: FilterChip(
                                label: Text(
                                    getLeaveTypeLanguage(context,type)
                                  // style: TextStyle(
                                  //   fontSize: 11.sp,
                                  //   color: isSelected ? Colors.white : Colors.black87,
                                  // ),
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 11.sp,
                                  color: isSelected
                                      ? DColors.primary
                                      : Colors.grey[600],
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    selectedLeaveType = type;
                                  });
                                },
                                selectedColor:
                                DColors.primary.withOpacity(0.2),

                                checkmarkColor: DColors.primary,
                                side: BorderSide(
                                  color: isSelected
                                      ? DColors
                                      .primary // border for selected
                                      : DColors.primary.withOpacity(
                                      0.3), // border for unselected
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Divider(height: 1,color: DColors.primary.withOpacity(0.2),),

              // ListView with RefreshIndicator
              Expanded(
                child: RefreshIndicator(
                  key: refreshKey,
                  onRefresh: () async {
                    await provider.getAllApplication(FaceLocalData.adminMacId);
                    _initializeLeaveTypes();
                  },
                  child: filteredApplications.isEmpty
                      ? ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.15),
                      Center(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              DIcons.empty_leave,
                              height: 200.h,
                              width: 200.w,
                            ),
                            SizedBox(height: 40.h),
                            Text(
                              provider.allEmployeeApllication.isEmpty
                                  ? '${AppLocalizations.of(context)!.noLeavesAvailable}'
                                  : '${AppLocalizations.of(context)!.noLeaveMatchTheSelectedFilters}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    itemCount: filteredApplications.length,
                    itemBuilder: (context, index) {
                      LeaveApplication application = filteredApplications[index];

                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: FutureBuilder<Uint8List?>(
                            future: provider.getImagefromEmployeeId(context, application.employeeId),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return CircleAvatar(child: CircularProgressIndicator(strokeWidth: 2));
                              } else if (snapshot.hasError || !snapshot.hasData) {
                                return CircleAvatar(child: Icon(Icons.person));
                              } else {
                                return CircleAvatar(backgroundImage: MemoryImage(snapshot.data!));
                              }
                            },
                          ),
                          title: Text(
                            application.employeeName,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          subtitle: RichText(
                            text: TextSpan(
                              style: TextStyle(fontSize: 10.sp),
                              children: [
                                TextSpan(
                                  text: '${getLeaveTypeLanguage(context, application.leaveCategory)} ',
                                  style: TextStyle(color: DColors.fBlack),
                                ),
                                TextSpan(text: '• ', style: TextStyle(color: Colors.grey)),
                                TextSpan(
                                  text: niceTextShow(context,application.status),
                                  style: TextStyle(color: statusColor(application)),
                                ),
                              ],
                            ),
                          ),
                          trailing: Icon(Icons.chevron_right),
                          onTap: () async {
                            Employee nowemployee = empProvider.profiles
                                .firstWhere((e) => e.employeeId == application.employeeId);
                            print('application Id : ${application.id}');
                            final decision = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LeaveApplicationViewForm(
                                  id: application.id ?? 0,
                                  approverName: application.approverName,
                                  employeeId: application.employeeId,
                                  description: application.description,
                                  deviceMAC: application.deviceMAC,
                                  employeeName: application.employeeName,
                                  startDate: application.startDate,
                                  endDate: application.endDate,
                                  leaveCategory: application.leaveCategory,
                                  leaveType: application.leaveType,
                                  documentUrl: application.documentUrl,
                                  status: application.status,
                                  fromAdmin: true,
                                  leaveApplication: application,
                                  employee: nowemployee,
                                  onDecision: (isApproved) async {
                                    if (isApproved) {
                                      print('after click Id : ${application.id}');
                                      LeaveApplication? newApplication =
                                      await databaseHelper
                                          .getSingleLeaveApplicationOnlyId(
                                          id: application.id??0,
                                          employeeId: application.employeeId,
                                          deviceMAC: application.deviceMAC);
                                      print('after click full : ${newApplication.toString()}');

                                      if (newApplication == null) {
                                        DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}!');
                                        return;
                                      }

                                      application = newApplication;
                                      await provider.approveApplicationFromAdmin(application);

                                      // final List<Map<String, dynamic>>? ruleMaps = await databaseHelper
                                      //     .getRule(int.parse(application.employeeId),
                                      //     macId: FaceLocalData.adminMacId);
                                      //
                                      // try {
                                      //   if (ruleMaps != null) {
                                      //     Map<String, dynamic>? map = await sendToApi(
                                      //         empId: int.parse(application.employeeId), ruleMaps: ruleMaps);
                                      //     Employee nowemployee = empProvider.profiles
                                      //         .firstWhere((e) => e.employeeId == application.employeeId);
                                      //     nowemployee.salaryRules = jsonEncode(map);
                                      //     empProvider.updateEmployee(nowemployee);
                                      //   } else {
                                      //     await onlyDuplicate999ToThisEmployee(
                                      //         int.parse(application.employeeId), context);
                                      //     final List<Map<String, dynamic>>? ruleMaps =
                                      //     await databaseHelper.getRule(int.parse(application.employeeId),
                                      //         macId: FaceLocalData.adminMacId);
                                      //     Map<String, dynamic>? map = await sendToApi(
                                      //         empId: int.parse(application.employeeId), ruleMaps: ruleMaps);
                                      //     Employee nowemployee = empProvider.profiles
                                      //         .firstWhere((e) => e.employeeId == application.employeeId);
                                      //     nowemployee.salaryRules = jsonEncode(map);
                                      //     empProvider.updateEmployee(nowemployee);
                                      //   }
                                      // } catch (e) {
                                      //   print('problem with update rules');
                                      // }

                                      await provider.getAllApplication(FaceLocalData.adminMacId);
                                    } else {
                                      LeaveApplication? newApplication =
                                      await databaseHelper
                                          .getSingleLeaveApplicationOnlyId(
                                          id: application.id??0,
                                          employeeId: application.employeeId,
                                          deviceMAC: application.deviceMAC);
                                      if (newApplication == null) {
                                        DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}!');
                                        return;
                                      }
                                      application = newApplication;
                                      await provider.declineApplicationFromAdmin(application);
                                      await provider.getAllApplication(FaceLocalData.adminMacId);
                                    }
                                  },
                                ),
                              ),
                            );

                            if (decision != null) {
                              decision
                                  ? DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.approve}')
                                  : DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.reject}');

                              refreshKey.currentState?.show();
                            }
                            setState(() {});
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  Color statusColor(LeaveApplication leave) {
    final parsedStatus = LeaveStatusExtension.fromString(leave.status);
    switch (parsedStatus) {
      case LeaveStatus.pendingLeader:
      case LeaveStatus.pendingAdmin:
      case LeaveStatus.approvedLeader:
        return DColors.info;
      case LeaveStatus.approvedAdmin:
        return DColors.success;
      case LeaveStatus.rejectedLeader:
      case LeaveStatus.rejectedAdmin:
        return DColors.warning;
      default:
        return Colors.black;
    }
  }

  Future<void> onlyDuplicate999ToThisEmployee(int empId, BuildContext context) async {
    final Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': empId,
        'name': '',
        'payPeriod': payData['payPeriod'] ?? '',
        'salary': payData['salary'] ?? '',
        'otherSalary': payData['otherSalary'] ?? '',
        'leave': payData['leave'] ?? '',
        'hourlyRate': payData['hourlyRate'] ?? '',
        'overtimeSalary': payData['overtimeSalary'] ?? '',
        'overtimeFixed': payData['overtimeFixed'] ?? '',
        'selectedOvertimeOption': payData['selectedOvertimeOption'] ?? '',
        'isSelectedFixedHourlyRate': payData['isSelectedFixedHourlyRate'] ?? '',
      };

      await databaseHelper.insertOrUpdateEmployee(payPeriod, macId: FaceLocalData.adminMacId);
    }

    final List<Map<String, dynamic>>? rules = await databaseHelper.getRule(999, macId: FaceLocalData.adminMacId);
    if (rules == null) {
      DSnackBar.informationSnackBar(title: "Rules Not their");
      return;
    }
    for (var rule in rules) {
      if (rule['ruleStatus'] == 1) {
        final newRule = {
          'empId': empId,
          'ruleId': rule['ruleId'],
          'ruleStatus': rule['ruleStatus'],
          'param1': rule['param1'],
          'param2': rule['param2'],
          'param3': rule['param3'],
          'param4': rule['param4'],
          'param5': rule['param5'],
          'param6': rule['param6'],
        };

        await databaseHelper.insertOrUpdateRule(newRule, macId: FaceLocalData.adminMacId);
      }
    }

    final List<Map<String, dynamic>> holidays = await databaseHelper.getHolidays(999, macId: FaceLocalData.adminMacId);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await databaseHelper.insertHoliday(empId, holiday['date'], macId: FaceLocalData.adminMacId);
      }
    }
  }

  String niceTextShow(BuildContext context, String status) {
    // Map actions to localized strings
    final actionMap = {
      'pending': AppLocalizations.of(context)!.pending,
      'approved': AppLocalizations.of(context)!.approve,
      'rejected': AppLocalizations.of(context)!.reject,
    };

    // Map roles to localized strings
    final roleMap = {
      'leader': AppLocalizations.of(context)!.leader,
      'admin': AppLocalizations.of(context)!.admin,
    };

    final parts = status.split("_"); // e.g. ["approved", "leader"]
    if (parts.length == 2) {
      final action = actionMap[parts[0]] ?? parts[0];
      final role = roleMap[parts[1]] ?? parts[1];

      return "$action ${AppLocalizations.of(context)!.by} $role";
    }

    // fallback
    return status;
  }
  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String formatTimeToHM(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  Future<void> shareTheExcelFileOfLeaves(DailyAttendanceProvider dailyAttendanceProvider, EmployeeProvider empProvider) async {
    CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.generatingExcelFile}...');
    try {
      var excel = ex.Excel.createExcel();
      var sheet = excel[excel.sheets.keys.first];

      print('test1');
      sheet.appendRow([
        "${AppLocalizations.of(context)!.selectedDate}: ",
        (formatDateToYMD(dailyAttendanceProvider.selectedDate!))
      ]);
      sheet.appendRow([
        "${AppLocalizations.of(context)!.exportDateAndTime}:",
        (formatDateToYMD(DateTime.now())),
        (formatTimeToHM(DateTime.now()))
      ]);

      List<String> headers = [
        "${AppLocalizations.of(context)!.date}",
        "${AppLocalizations.of(context)!.name}",
        "${AppLocalizations.of(context)!.empId}",
        "${AppLocalizations.of(context)!.leaveType}",
        "${AppLocalizations.of(context)!.macAddress}",
        "${AppLocalizations.of(context)!.department}",
        "${AppLocalizations.of(context)!.designation}"
      ];
      print('test2');

      sheet.appendRow(headers);

      print('test3');

      final dataHelper = faceDatabaseHelper();

      String dateFirstPart = dailyAttendanceProvider.selectedDate!.toIso8601String().split("T").first;
      List<String> empIdsOfMaternalLeavesEmployees = [];
      List<String> empIdsOfMarriageLeavesEmployees = [];
      List<String> empIdsOfPaternalLeavesEmployees = [];
      List<String> empIdsOfSickLeavesEmployees = [];
      List<String> empIdsOfCasualLeavesEmployees = [];
      List<String> empIdsOfEarnedLeavesEmployees = [];
      List<String> empIdsOfWithoutPayLeavesEmployees = [];
      List<String> empIdsOfRestLeavesEmployees = [];
      List<String> empIdsOfOtherLeavesEmployees = [];

      empIdsOfMaternalLeavesEmployees = await dataHelper.getEmployeesWithMaternalLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfMarriageLeavesEmployees = await dataHelper.getEmployeesWithMarriageLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfPaternalLeavesEmployees = await dataHelper.getEmployeesWithPaternalLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfSickLeavesEmployees = await dataHelper.getEmployeesWithSickLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfCasualLeavesEmployees = await dataHelper.getEmployeesWithCasualLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfEarnedLeavesEmployees = await dataHelper.getEmployeesWithEarnedLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfWithoutPayLeavesEmployees = await dataHelper.getEmployeesWithWithoutPayLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfRestLeavesEmployees = await dataHelper.getEmployeesWithRestLeave(macId: FaceLocalData.adminMacId, date: dateFirstPart);
      empIdsOfOtherLeavesEmployees = await dataHelper.getEmployeesWithOtherLeaves(macId: FaceLocalData.adminMacId, date: dateFirstPart);

      List<Employee> listOfMateralLeavesEmployees = empProvider.profiles.where((element) => empIdsOfMaternalLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfMarriageLeavesEmployees = empProvider.profiles.where((element) => empIdsOfMarriageLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfPaternalLeavesEmployees = empProvider.profiles.where((element) => empIdsOfPaternalLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfSickLeavesEmployees = empProvider.profiles.where((element) => empIdsOfSickLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfCasualLeavesEmployees = empProvider.profiles.where((element) => empIdsOfCasualLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfEarnedLeavesEmployees = empProvider.profiles.where((element) => empIdsOfEarnedLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfWithoutPayLeavesEmployees = empProvider.profiles.where((element) => empIdsOfWithoutPayLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfRestLeavesEmployees = empProvider.profiles.where((element) => empIdsOfRestLeavesEmployees.contains(element.employeeId)).toList();
      List<Employee> listOfOtherLeavesEmployees = empProvider.profiles.where((element) => empIdsOfOtherLeavesEmployees.contains(element.employeeId)).toList();

      // Add Maternal Leave employees to sheet
      for (var employee in listOfMateralLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.maternityLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Marriage Leave employees to sheet
      for (var employee in listOfMarriageLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.marriageLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Paternal Leave employees to sheet
      for (var employee in listOfPaternalLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.paternityLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Sick Leave employees to sheet
      for (var employee in listOfSickLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.sickLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Casual Leave employees to sheet
      for (var employee in listOfCasualLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.casualLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Earned Leave employees to sheet
      for (var employee in listOfEarnedLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.earnedLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Without Pay Leave employees to sheet
      for (var employee in listOfWithoutPayLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.withoutPayLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Rest Leave employees to sheet
      for (var employee in listOfRestLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.restLeave}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // Add Other Leave employees to sheet
      for (var employee in listOfOtherLeavesEmployees) {
        sheet.appendRow([
          dateFirstPart,
          employee.name?.split('<').first ?? '',
          employee.employeeId ?? '',
          '${AppLocalizations.of(context)!.others}',
          FaceLocalData.adminMacId,
          employee.department ?? '',
          employee.designation ?? ''
        ]);
      }

      // print('all added $sheet');

      // final storageStatus = await Permission.storage.request();
      // print('storageStatus: $storageStatus');
      // final manageStorageStatus = await Permission.manageExternalStorage.request();
      // print('ManageStorageStatus: $manageStorageStatus');


      Directory? downloadsDir = Directory('/storage/emulated/0/Download');
      if (Platform.isIOS) {
        downloadsDir = await getApplicationDocumentsDirectory();
      }
      print('test4');

      // Generate dynamic file name
      String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      String outputPath = '${downloadsDir.path}/${FaceLocalData.adminMacId}_leavesList_${dateFirstPart}_${timestamp}.xlsx';

      print('test5');

      File(outputPath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);
      print('test6');

      final box = context.findRenderObject() as RenderBox?;
      await Future.delayed(Duration(milliseconds: 20));
      Navigator.pop(context);

      // Share the file using ShareParams and SharePlus.instance
      final params = ShareParams(
        text: '${AppLocalizations.of(context)!.leaveManagement}',
        subject: '${AppLocalizations.of(context)!.leaveManagement}',
        files: [XFile(outputPath)],
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        print('Employee Leaves Report successfully shared');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('Employee Leaves Report was dismissed');
      }

      DSnackBar.successSnackBar(
        title: "'${AppLocalizations.of(context)!.fileSavedInDownloadsFolder}'",
      );

    } catch (e) {
      Navigator.pop(context);
      print('Error: $e');
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
    }
  }

  String getLeaveTypeLanguage(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case 'All':
        return loc.all;
      case 'Maternity Leave':
        return loc.maternityLeave;
      case 'Marriage Leave':
        return loc.marriageLeave;
      case 'Paternity Leave':
        return loc.paternityLeave;
      case 'Sick Leave':
        return loc.sickLeave;
      case 'Casual Leave':
        return loc.casualLeave;
      case 'Earned leave':
        return loc.earnedLeave;
      case 'Without Pay Leave':
        return loc.withoutPayLeave;
      case 'Rest Leave':
        return loc.restLeave;
      case 'Others':
        return loc.others;
      default:
        return type; // fallback
    }
  }
}