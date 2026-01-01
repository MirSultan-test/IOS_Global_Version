import 'dart:async';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_status.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';
import 'dart:convert';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/leave_application.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/employee_side_leave_provider.dart';
import '../../../services/admin_login_service.dart';
import '../../../services/employee_api_service.dart';
import 'leave_application_form.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  Timer? _timer;
  final GlobalKey<RefreshIndicatorState> refreshKey =
  GlobalKey<RefreshIndicatorState>();
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  final employeApiService  = EmployeeApiService();
  final GlobalKey _lOne = GlobalKey();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // pushDoneAttendancesToApi();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshKey.currentState?.show();
      _checkAndStartShowcase();
    });
    // _checkForLogout();
  }

  Future<void> _checkAndStartShowcase() async {
    final alreadyShown = FaceLocalData.leave_showcase;

    if (alreadyShown) {
      ShowCaseWidget.of(context).startShowCase([_lOne]);
      FaceLocalData.leave_showcase = false;
      await FaceLocalData.saveAllShowcaseEmployeeSide();
    }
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

  @override
  void dispose() {
    _timer?.cancel(); // Dispose the timer when widget is disposed
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    // print('leavePage');
    return Consumer2<EmployeeAttendanceProvider,EmployeeSideLeaveProvider>(
      builder: (BuildContext context,eProvider, value, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)?.leaves}',
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
            actions: [
              Showcase(
                key: _lOne,
                title: '${AppLocalizations.of(context)?.leaveApplication}',
                description: "${AppLocalizations.of(context)?.clickToApplyForLeave}",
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
                child: IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LeaveApplicationForm(employee: eProvider.employee,)),
                    );
                  },
                  icon: SvgPicture.asset(DIcons.leave_application_employee,width: 20.h,),
                ),
              ),
              SizedBox(width: 10.w,),
            ],
          ),
          body: Column(
            children: [
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              //   child: Row(
              //     children: [
              //       Text(
              //         '${AppLocalizations.of(context)?.leaveDetails}',
              //         style: TextStyle(
              //           fontSize: 14.sp,
              //           fontWeight: FontWeight.w600,
              //           color: DColors.primary,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // Divider(
              //   height: 1.h,
              //   color: DColors.primary.withOpacity(0.1),
              // ),
              Expanded(
                child: RefreshIndicator(
                  key: refreshKey,
                  onRefresh: () async {
                    // Trigger refresh logic from your provider
                    await value.fetchLeaveForEmployee(
                        employeeId: eProvider.employee!.employeeId,
                        deviceMAC: FaceLocalData
                            .employeeMacId);
                    if(mounted)setState(() {});
                  },
                  child: value.currentEmployeeLeaves.isEmpty
                      ? ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.2, // optional spacing
                      ),
                      Center(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              DIcons.empty_leave,
                              height: 200.h,
                              width: 200.w,
                            ),
                            SizedBox(height: 40.h,),
                            Text(
                              '${AppLocalizations.of(context)?.noLeavesAvailable}',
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
                      : ListView.separated(
                    physics: AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.sp, vertical: 10.sp),
                    itemCount: value.currentEmployeeLeaves.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: DColors.primary.withOpacity(0.1),
                    ),
                    itemBuilder: (_, index) {
                      final leave = value.currentEmployeeLeaves[index];
                      return _LeaveListTile(leave: leave);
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
}

class _LeaveListTile extends StatelessWidget {
  final LeaveApplication leave;
  final adminApiService = AdminLoginService();

  _LeaveListTile({required this.leave});

  Color get statusColor {
    try {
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
          return DColors.error;
      }
    } catch (e) {
      // If `leave.status` is null or an unexpected string
      return Colors.black;
    }
  }


  String formatDate(BuildContext context, DateTime date) {
    final loc = AppLocalizations.of(context)!;

    final months = [
      loc.january,
      loc.february,
      loc.march,
      loc.april,
      loc.may,
      loc.june,
      loc.july,
      loc.august,
      loc.september,
      loc.october,
      loc.november,
      loc.december,
    ];

    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]}';
  }


  void _showLeaveDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        bool isOpening = false; // Local state flag

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                '${AppLocalizations.of(context)?.details}',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              content: Container(
                width: double.infinity,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (leave.approverName.isNotEmpty)
                        _buildDetailRow("${AppLocalizations.of(context)?.approverName}", jsonDecode(leave.approverName)['leader']),
                      _buildDetailRow("${AppLocalizations.of(context)?.leaveType}", getLeaveTypeLanguage(context, leave.leaveCategory)),
                      _buildDetailRow("${AppLocalizations.of(context)?.leaveCategory}", getLeaveCategoryLanguage(context, leave.leaveType)),
                      _buildDetailRow("${AppLocalizations.of(context)?.description}", jsonDecode(leave.description)['des']),

                      if (leave.documentUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: InkWell(
                            onTap: isOpening
                                ? null
                                : () async {
                              // print('leave documentUrl: ${leave.documentUrl}');
                              setState(() => isOpening = true);

                              final PlatformFile? file =
                              await adminApiService
                                  .downloadAndPrepareFile(
                                  leave.documentUrl!);

                              setState(() => isOpening = false);

                              if (file != null && file.path != null) {
                                await OpenFile.open(file.path!);
                              } else {
                                DSnackBar.informationSnackBar(
                                  title: "${AppLocalizations.of(context)?.somethingWentWrong}",
                                );
                              }
                            },
                            child: Row(
                              children: [
                                Icon(Icons.link, color: DColors.primary),
                                SizedBox(width: 8),
                                Text(
                                  isOpening
                                      ? '${AppLocalizations.of(context)?.openingDocument}...'
                                      : '${AppLocalizations.of(context)?.viewDocument}',
                                  style: TextStyle(
                                      fontSize: 10.sp, color: DColors.primary),
                                ),
                                if (isOpening) ...[
                                  SizedBox(width: 10),
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          DColors.primary),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    '${AppLocalizations.of(context)?.close}',
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String getLeaveCategoryLanguage(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case "Hourly Leave":
        return loc.hourlyLeave;
      case "Full Day Leave":
        return loc.fullDayLeave;
      case "Extended Leave":
        return loc.extendedLeave;
      default:
        return type; // fallback if unknown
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

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          text: '$title: ',
          style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showLeaveDetails(context),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getLeaveCategory(context,leave.leaveCategory),
                  style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: DColors.fBlack),
                ),
                SizedBox(height: 4),
                Text(
                  leave.endDate == null || leave.endDate.isEmpty
                      ? formatDate(context,DateTime.parse(leave.startDate))
                      : '${formatDate(context,DateTime.parse(leave.startDate))} - ${formatDate(context,DateTime.parse(leave.endDate))}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),

              ],
            ),
            // Right
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                niceTextShow(context,leave.status),
                style: TextStyle(
                    fontSize: 12.sp,
                    color: statusColor,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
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

  String getLeaveCategory(BuildContext context, String ct) {
    // Map the internal leave keys to localized names
    final leaveMap = {
      'Maternity Leave': AppLocalizations.of(context)!.maternityLeave,
      'Marriage Leave': AppLocalizations.of(context)!.marriageLeave,
      'Paternity Leave': AppLocalizations.of(context)!.paternityLeave,
      'Sick Leave': AppLocalizations.of(context)!.sickLeave,
      'Casual Leave': AppLocalizations.of(context)!.casualLeave,
      'Earned leave': AppLocalizations.of(context)!.earnedLeave,
      'Without Pay Leave': AppLocalizations.of(context)!.withoutPayLeave,
      'Rest Leave': AppLocalizations.of(context)!.restLeave,
      'Others': AppLocalizations.of(context)!.others,
    };

    // Return localized name if exists, else return original
    return leaveMap[ct] ?? ct;
  }
}
