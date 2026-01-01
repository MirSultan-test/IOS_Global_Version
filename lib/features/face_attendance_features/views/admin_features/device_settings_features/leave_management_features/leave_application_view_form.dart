import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/isolate_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/leave_application_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_status.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../models/employeeConfigRules.dart';
import '../../../../models/rules.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../widgets/file_preview.dart';
import '../../../employee_features/leaves_features/leave_application_update_form.dart';

class LeaveApplicationViewForm extends StatefulWidget {
  final bool fromAdmin;
  final int id;
  final String approverName;
  final String employeeId;
  final String employeeName;
  final String deviceMAC;
  String startDate;
  String endDate;
  String description;
  String leaveCategory;
  String leaveType;
  String documentUrl;
  String status;
  LeaveApplication? leaveApplication;
  Employee? employee;

  final Function(bool isApproved)? onDecision;

  LeaveApplicationViewForm({
    Key? key,
    required this.id,
    required this.fromAdmin,
    required this.approverName,
    required this.employeeId,
    required this.description,
    required this.leaveCategory,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.employeeName,
    required this.deviceMAC,
    required this.documentUrl,
    this.onDecision,
    required this.status,
    this.leaveApplication,
    this.employee
  }) : super(key: key);

  @override
  _LeaveApplicationViewFormState createState() =>
      _LeaveApplicationViewFormState();
}

class _LeaveApplicationViewFormState extends State<LeaveApplicationViewForm> {
  String customId = "";
  Map<String, dynamic> descriptionData = {};
  List<DateTime> extendedLeaveDates = [];
  final databaseHelper  = faceDatabaseHelper();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setCustomId();
      parseDescriptionData();
      if (widget.leaveType == 'Extended Leave') {
        generateExtendedLeaveDates();
      }
    });
  }

  void setCustomId() {
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
    String contactEmail = empProvider.profiles
        .where((e) => e.employeeId == widget.employeeId)
        .first
        .contactEmail;
    if (contactEmail.isNotEmpty) {
      customId = contactEmail.split("|").length > 1
          ? contactEmail.split("|")[1]
          : "";
    }
    if (mounted) {
      setState(() {});
    }
  }

  void parseDescriptionData() {
    try {
      descriptionData = jsonDecode(widget.description);
    } catch (e) {
      descriptionData = {'des': widget.description};
    }
  }

  void generateExtendedLeaveDates() {
    extendedLeaveDates.clear();
    if (widget.startDate.isNotEmpty && widget.endDate.isNotEmpty) {
      DateTime startDate = DateTime.parse(widget.startDate);
      DateTime endDate = DateTime.parse(widget.endDate);

      extendedLeaveDates.add(startDate);
      extendedLeaveDates.add(endDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${AppLocalizations.of(context)!.leaveApplication}',
            style:
            TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
          ),
          actions: [
            ((!widget.fromAdmin&&(widget.status == LeaveStatus.pendingLeader.value))||(widget.fromAdmin&&(widget.status == LeaveStatus.pendingAdmin.value||widget.status == LeaveStatus.pendingLeader.value)))?IconButton(
              onPressed: () async {
                LeaveApplication? uLeaveApplication  = await Navigator.push(context, MaterialPageRoute(builder: (context)=>LeaveApplicationUpdateForm(leaveApplication:widget.leaveApplication!,employee: widget.employee,)));
                if(uLeaveApplication!=null){
                  setState(() {
                    widget.leaveApplication = uLeaveApplication;
                    widget.leaveCategory = uLeaveApplication.leaveCategory;
                    widget.description = uLeaveApplication.description;
                    widget.status = uLeaveApplication.status;
                    widget.startDate = uLeaveApplication.startDate;
                    widget.endDate = uLeaveApplication.endDate;
                    widget.leaveType = uLeaveApplication.leaveType;
                    widget.documentUrl = uLeaveApplication.documentUrl;
                    descriptionData = jsonDecode(uLeaveApplication.description);

                  });
                }
              },
              icon: Icon(Icons.mode_edit_outline_outlined,size: 20.h,),
            ):Container(),
            SizedBox(width: 10.w,),
          ],
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.employee != null && widget.employee!.imageFile != null) ...[
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: MemoryImage(widget.employee!.imageFile!),
                  ),
                ),
                SizedBox(height: 8.sp),
                Text(
                  '${AppLocalizations.of(context)!.employeeID}',
                  style: TextStyle(
                    color: DColors.primary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  enabled: false,
                  decoration: InputDecoration(
                    hintText: widget.employee!
                        .contactEmail
                        .split("|")
                        .length > 1
                        ? widget.employee?.contactEmail
                        .split("|")
                        .last
                        : widget.employee?.employeeId,
                    hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFD6E6F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: DColors.primary,
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 8.sp),
              _buildReadOnlyField(
                label: '${AppLocalizations.of(context)!.approverName}',
                value: "${AppLocalizations.of(context)!.leader} : ${jsonDecode(widget.approverName)['leader'].isEmpty ? "${AppLocalizations.of(context)!.nA}" : jsonDecode(widget.approverName)['leader']} & ${AppLocalizations.of(context)!.admin}: ${jsonDecode(widget.approverName)['admin'].isEmpty ? "${AppLocalizations.of(context)!.nA}" : jsonDecode(widget.approverName)['admin']}",
              ),
              _buildReadOnlyField(
                label: '${AppLocalizations.of(context)!.applicantNameAndId}',
                value: "${widget.employeeName} ${customId}",
              ),
              const SizedBox(height: 16),
              _buildReadOnlyTextField(
                label: '${AppLocalizations.of(context)!.description}',
                value: descriptionData['des'] ?? '',
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              _buildReadOnlyDropdownField1(
                label: "${AppLocalizations.of(context)!.leaveCategories}",
                value: widget.leaveCategory,
              ),
              const SizedBox(height: 16),
              _buildReadOnlyDropdownField2(
                label: "${AppLocalizations.of(context)!.leaveType}",
                value: widget.leaveType,
              ),
              const SizedBox(height: 16),

              // Date and Time Section based on Leave Type
              _buildDateTimeSection(),

              if (widget.documentUrl.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  '${AppLocalizations.of(context)!.attachDocument}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: DColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                _buildAttachmentPreview(),
                Text(
                  '${AppLocalizations.of(context)!.documentPreview}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: DColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                FilePreview(url: widget.documentUrl),
                SizedBox(
                  height: 20.h,
                ),
              ],
              SizedBox(height: 32),
              if ((!widget.fromAdmin&&(widget.status == LeaveStatus.pendingLeader.value))||(widget.fromAdmin&&(widget.status == LeaveStatus.pendingAdmin.value||widget.status == LeaveStatus.pendingLeader.value)))
                Row(
                  children: [
                    // Reject Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {

                          Navigator.pop(context, false);
                          await sendNotificationToEmployee("${AppLocalizations.of(context)!.reject}", acceptedBy: (widget.fromAdmin) ? "${AppLocalizations.of(context)!.admin}" : "${AppLocalizations.of(context)!.leader}",macId: widget.deviceMAC);
                          if (widget.onDecision != null) {
                            widget.onDecision!(false);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(color: DColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          '${AppLocalizations.of(context)!.reject}',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: DColors.primary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 18.w),
                    // Approve Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          // if (widget.onDecision != null) {
                          //   widget.onDecision!(true);
                          // }

                          CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.approvingLeave}...');

                          try {
                            await sendNotificationToEmployee(
                                "approve",
                                acceptedBy: widget.fromAdmin ? "${AppLocalizations.of(context)!.admin}" : "${AppLocalizations.of(context)!.leader}",
                                macId: widget.deviceMAC
                            );
                          } catch (e) {
                            DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.networkProblem}');
                            return;
                          }

                          if (widget.fromAdmin) {
                            await getRulesForThisEmployeeAndSetLeavesDayFromHere(
                              widget.id,
                              widget.employeeId,
                              widget.deviceMAC,
                              widget.leaveType,
                              widget.leaveCategory,
                            );
                          }

                          if (widget.onDecision != null) {
                            widget.onDecision!(true);
                          }

                          // Close dialog first
                          if (Navigator.canPop(context)) Navigator.pop(context);

                          // Then close parent screen with result
                          if (Navigator.canPop(context)) Navigator.pop(context, true);
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          side: BorderSide(color: DColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.approve,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: DColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeSection() {
    switch (widget.leaveType) {
      case 'Hourly Leave':
        return _buildHourlyLeaveSection();
      case 'Full Day Leave':
        return _buildFullDayLeaveSection();
      case 'Extended Leave':
        return _buildExtendedLeaveSection(context);
      default:
        return Container();
    }
  }

  Widget _buildHourlyLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.startDate.isNotEmpty)
          _buildReadOnlyDateField(context,
            label: '${AppLocalizations.of(context)!.leaveDate}',
            date: DateTime.parse(widget.startDate),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildReadOnlyTimeField(
                label: '${AppLocalizations.of(context)!.startTime}',
                time: descriptionData['fromTime'] ?? '',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildReadOnlyTimeField(
                label: '${AppLocalizations.of(context)!.endTime}',
                time: descriptionData['toTime'] ?? '',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFullDayLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.startDate.isNotEmpty)
          _buildReadOnlyDateField(context,
            label: '${AppLocalizations.of(context)!.leaveDate}',
            date: DateTime.parse(widget.startDate),
          ),
      ],
    );
  }

  Widget _buildExtendedLeaveSection(BuildContext context) {
    final tProvider = Provider.of<TimeProvider>(context,listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (widget.startDate.isNotEmpty)
              Expanded(
                child: _buildReadOnlyDateField(context,
                  label: '${AppLocalizations.of(context)!.fromDate}',
                  date: DateTime.parse(widget.startDate),
                ),
              ),
            const SizedBox(width: 16),
            if (widget.endDate.isNotEmpty)
              Expanded(
                child: _buildReadOnlyDateField(context,
                  label: '${AppLocalizations.of(context)!.toDate}',
                  date: DateTime.parse(widget.endDate),
                ),
              ),
          ],
        ),
        if (extendedLeaveDates.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${AppLocalizations.of(context)!.leaveSchedule}',
            style: TextStyle(
              fontSize: 14.sp,
              color: DColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD6E6F0)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              children: extendedLeaveDates.asMap().entries.map((entry) {
                int index = entry.key;
                DateTime date = entry.value;
                bool isFirst = index == 0;
                bool isLast = index == extendedLeaveDates.length - 1;

                return Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: index > 0 ? Border(top: BorderSide(color: Color(0xFFD6E6F0))) : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          DateFormat('dd MMM yyyy',tProvider.localeCode).format(date),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isFirst) ...[
                        Expanded(
                          child: _buildReadOnlyTimeField(
                            label: '${AppLocalizations.of(context)!.startHour}',
                            time: descriptionData['fStartHour'] ?? '',
                            isSmall: true,
                          ),
                        ),
                        Expanded(
                          child: _buildReadOnlyTimeField(
                            label: '${AppLocalizations.of(context)!.endHour}',
                            time: descriptionData['fEndHour'] ?? '',
                            isSmall: true,
                          ),
                        ), // Empty space
                      ] else if (isLast) ...[
                        Expanded(
                          child: _buildReadOnlyTimeField(
                            label: '${AppLocalizations.of(context)!.startHour}',
                            time: descriptionData['lStartHour'] ?? '',
                            isSmall: true,
                          ),
                        ), // Empty space
                        Expanded(
                          child: _buildReadOnlyTimeField(
                            label: '${AppLocalizations.of(context)!.endHour}',
                            time: descriptionData['lEndHour'] ?? '',
                            isSmall: true,
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: Text(
                              '${AppLocalizations.of(context)!.fullDay}',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReadOnlyTimeField({
    required String label,
    required String time,
    bool isSmall = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSmall ? 10.sp : 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 8 : 16,
            vertical: isSmall ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                time.isNotEmpty ? time : '${AppLocalizations.of(context)!.nA}',
                style: TextStyle(
                  fontSize: isSmall ? 10.sp : 12.sp,
                  color: time.isNotEmpty ? Colors.black87 : Colors.grey,
                ),
              ),
              Icon(
                Icons.access_time,
                color: DColors.primary,
                size: isSmall ? 14 : 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> sendNotificationToEmployee(String type,{required String acceptedBy ,required String macId}) async {
    final adminApiService = AdminLoginService();
    await adminApiService.notifyLateEmployees(
      employeeIds: [widget.employeeId],
      deviceMAC: macId,
      title: "${AppLocalizations.of(context)!.leaveNotification}",
      messageBody:
      "${AppLocalizations.of(context)!.yourLeaveApplicationIs} ${(type == 'approve') ? "${AppLocalizations.of(context)!.approve}" : "${AppLocalizations.of(context)!.reject}"} ${AppLocalizations.of(context)!.by} ${acceptedBy}",
    );
  }

  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyTextField({
    required String label,
    required String value,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          constraints: BoxConstraints(
            minHeight: maxLines > 1 ? 100.h : 48.h,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyDropdownField1({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            getLeaveTypeLanguage(context,value),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.normal,
              color: DColors.fBlack,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyDropdownField2({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            getLeaveCategoryLanguage(context,value),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.normal,
              color: DColors.fBlack,
            ),
          ),
        ),
      ],
    );
  }

  String getEmployeeType(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case 'Full-Time':
        return loc.fullTime;
      case 'Part-Time':
        return loc.partTime;
      case 'Contractual':
        return loc.contractual;
      case 'Intern':
        return loc.intern;
      default:
        return type; // fallback if unknown
    }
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

  Widget _buildReadOnlyDateField(BuildContext context,{
    required String label,
    required DateTime date,
  }) {
    final tProvider = Provider.of<TimeProvider>(context,listen: false);
    final formattedDate = DateFormat('dd MMMM yyyy',tProvider.localeCode).format(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            formattedDate,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Future<bool> requestNecessaryPermissions() async {
    if (Platform.isAndroid) {
      return true;
    } else if (Platform.isIOS) {
      final photosPermission = Permission.photos;
      if (await photosPermission.isDenied ||
          await photosPermission.isPermanentlyDenied) {
        final result = await photosPermission.request();
        if (!result.isGranted) {
          print("Photos permission denied on iOS.");
          return false;
        }
      }
      return true;
    }

    print("Unsupported platform.");
    return false;
  }

  Future<void> downloadAndOpenFile(String url) async {
    try {
      bool granted = await requestNecessaryPermissions();
      if (!granted) {
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.pleaseGiveNecessaryPermission}!");
        return;
      }

      // Get appropriate directory
      Directory dir;
      if (Platform.isAndroid) {
        dir = Directory(
            '/storage/emulated/0/Download'); // Android downloads folder
        if (!await dir.exists()) {
          dir = await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory(); // iOS
      }

      String fileName = p.basename(url);
      String filePath = '${dir.path}/$fileName';

      await downloadFileWithDialog(
        context: context,
        url: url,
        filePath: filePath,
      );

      print("Downloaded to: $filePath");

      // Verify file exists before opening
      if (await File(filePath).exists()) {
        await OpenFile.open(filePath);
      } else {
        print("Downloaded file not found");
      }
    } catch (e) {
      print("Error downloading: $e");
    }
  }

  Future<void> downloadFileWithDialog({
    required BuildContext context,
    required String url,
    required String filePath,
  }) async {
    final ValueNotifier<double> progress = ValueNotifier<double>(0.0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            "${AppLocalizations.of(context)!.downloadingFile}",
            style: TextStyle(
                color: Colors.black.withOpacity(0.6),
                fontSize: 20.sp,
                fontWeight: FontWeight.w600),
          ),
          content: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LinearProgressIndicator(value: value),
                  const SizedBox(height: 16),
                  Text("${(value * 100).toStringAsFixed(0)}%",
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.popUpBody)),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Allow canceling the dialog
              },
              child:  Text(AppLocalizations.of(context)!.close),
            ),
          ],
        );
      },
    );

    try {
      Dio dio = Dio();
      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            progress.value = received / total;
          }
        },
      );

      Navigator.of(context).pop(); // Close dialog on success

      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.downloadCompletedSuccessfully}!");
    } catch (e) {
      Navigator.of(context).pop(); // Close dialog on failure

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            AppLocalizations.of(context)!.downloadFailed,
            style: TextStyle(
                color: Colors.black.withOpacity(0.6),
                fontSize: 20.sp,
                fontWeight: FontWeight.w600),
          ),
          content: Text("${AppLocalizations.of(context)!.anErrorOccurred}:\n$e",
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: DColors.popUpBody)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child:  Text("${AppLocalizations.of(context)!.oK}"),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildAttachmentPreview() {
    return GestureDetector(
      onTap: () async {
        final fileUrl = widget.documentUrl;
        print('Downloading from: $fileUrl');
        await downloadAndOpenFile(fileUrl);
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(
              Icons.file_present,
              color: DColors.primary,
              size: 20.h,
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getFileNameWithExtension(widget.documentUrl),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            Icon(
              Icons.download,
              color: DColors.primary,
              size: 20.h,
            ),
            SizedBox(width: 5.w,),
          ],
        ),
      ),
    );
  }

  String getFileNameWithExtension(String url) {
    final uri = Uri.parse(url);
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
  }

  Future<void> getRulesForThisEmployeeAndSetLeavesDayFromHere(int id,String empId,String macId,String leaveType,String leaveCategory) async{
    final userDatabase = UserDatabase();

    // first download this employee from server
    Employee? currentEmployee =await employeeApiService.fetchEmployeeById(deviceMac: macId,employeeId: empId);
    if(currentEmployee!=null)
    {
      final payPeriodString = currentEmployee.payPeriod;
      final employeeConfigRules = currentEmployee.salaryRules;
      await userDatabase.insertOrUpdateUserWithoutSync(currentEmployee.toMap());
      if (payPeriodString != null && payPeriodString != "999") {
        // print('Before decodedPayperiod: $userPayPeriod');

        final decodedPayPeriod = jsonDecode(payPeriodString);
        // print('decodedPayperiod: $decodedPayPeriod');
        await databaseHelper.deleteEmployee(int.parse(currentEmployee.employeeId), macId: macId);

        await databaseHelper.insertOrUpdateEmployee(decodedPayPeriod,macId: macId);


      }

      if (employeeConfigRules != null &&
          employeeConfigRules != "999") {
        await syncEmployeeConfigRulesToLocal(employeeConfigRules,fromAdminNavigation: true,macId: macId);
      }

    }
    // if this employee have 999 rules then need to change this to his own
    await _autoSavePayPeriod(macId: macId,empId: empId);
    await _autoSaveRule(macId: macId,empId: empId);

    if(leaveType=='Hourly Leave')
    {
      DateTime leaveDate = DateTime.parse(widget.startDate);
      String? fromTime = descriptionData['fromTime'];
      String? toTime = descriptionData['toTime'];

      Map<String, dynamic> extraMap = {
        'date': leaveDate.toIso8601String(),
        'start':fromTime,
        'end': toTime,
      };
      if (leaveCategory == 'Maternity Leave') {
        await databaseHelper.insertMaternalLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Marriage Leave') {
        await databaseHelper.insertMarriageLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Paternity Leave') {

        await databaseHelper.insertPaternalLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Sick Leave') {
        await databaseHelper.createOrUpdateSickLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Casual Leave') {
        await databaseHelper.createOrUpdateCasualLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Earned leave') {
        await databaseHelper.createOrUpdateEarnedLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Without Pay Leave') {
        await databaseHelper.createOrUpdateWithoutPayLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Rest Leave') {
        await databaseHelper.createOrUpdateRestLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Others') {
        await databaseHelper.createOrUpdateOtherLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else {
        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.unknownCategory}");
      }

    }
    else if(leaveType=='Full Day Leave')
    {
      DateTime leaveDate = DateTime.parse(widget.startDate);
      Map<String, dynamic> extraMap = {
        'date': leaveDate.toIso8601String(),
        'start':null,
        'end': null,
      };
      if (leaveCategory == 'Maternity Leave') {
        await databaseHelper.insertMaternalLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Marriage Leave') {
        await databaseHelper.insertMarriageLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Paternity Leave') {

        await databaseHelper.insertPaternalLeaveDay(
            int.parse(empId), jsonEncode(extraMap),macId: macId);
      } else if (leaveCategory == 'Sick Leave') {
        await databaseHelper.createOrUpdateSickLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Casual Leave') {
        await databaseHelper.createOrUpdateCasualLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Earned leave') {
        await databaseHelper.createOrUpdateEarnedLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Without Pay Leave') {
        await databaseHelper.createOrUpdateWithoutPayLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Rest Leave') {
        await databaseHelper.createOrUpdateRestLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else if (leaveCategory == 'Others') {
        await databaseHelper.createOrUpdateOtherLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
      } else {
        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.unknownCategory}");
      }

    }
    else if(leaveType=='Extended Leave')
    {
      DateTime startDate = DateTime.parse(widget.startDate);
      DateTime endDate = DateTime.parse(widget.endDate);
      String? fStartHour = descriptionData['fStartHour'];
      String? fEndHour = descriptionData['fEndHour'];
      String? lStartHour = descriptionData['lStartHour'];
      String? lEndHour = descriptionData['lEndHour'];

      for (DateTime date = startDate; !date.isAfter(endDate); date = date.add(const Duration(days: 1))) {

        Map<String, dynamic> extraMap = {
          'date': date.toIso8601String(),
          'start':null,
          'end': null,
        };
        if(date.isAtSameMomentAs(startDate))
        {
          extraMap['start']=fStartHour;
          extraMap['end']=fEndHour;
        }
        else if(date.isAtSameMomentAs(endDate))
        {
          extraMap['start']=lStartHour;
          extraMap['end']=lEndHour;
        }

        if (leaveCategory == 'Maternity Leave') {
          await databaseHelper.insertMaternalLeaveDay(
              int.parse(empId), jsonEncode(extraMap),macId: macId);
        } else if (leaveCategory == 'Marriage Leave') {
          await databaseHelper.insertMarriageLeaveDay(
              int.parse(empId), jsonEncode(extraMap),macId: macId);
        } else if (leaveCategory == 'Paternity Leave') {

          await databaseHelper.insertPaternalLeaveDay(
              int.parse(empId), jsonEncode(extraMap),macId: macId);
        } else if (leaveCategory == 'Sick Leave') {
          await databaseHelper.createOrUpdateSickLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else if (leaveCategory == 'Casual Leave') {
          await databaseHelper.createOrUpdateCasualLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else if (leaveCategory == 'Earned leave') {
          await databaseHelper.createOrUpdateEarnedLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else if (leaveCategory == 'Without Pay Leave') {
          await databaseHelper.createOrUpdateWithoutPayLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else if (leaveCategory == 'Rest Leave') {
          await databaseHelper.createOrUpdateRestLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else if (leaveCategory == 'Others') {
          await databaseHelper.createOrUpdateOtherLeaveDay(int.parse(empId), jsonEncode(extraMap), "0", "0", macId: macId);
        } else {
          DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.unknownCategory}");
        }


      }


    }




    Map<String,dynamic>? map =await sendToApi(empId: int.parse(empId));
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
    Employee? leaveEmp = empProvider.profiles.firstWhere((element) => element.employeeId.toString() == empId);
    if(leaveEmp==null)
    {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.employeeNotFound);
      return;
    }
    leaveEmp.salaryRules = jsonEncode(map);
    await empProvider.updateEmployee(leaveEmp);

  }

  Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
    final decoded = jsonDecode(jsonResponse);
    // print('decoded: $decoded');
    // print('function: ${decoded['rules']}');
    final _databaseHelper = faceDatabaseHelper();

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

  // Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
  //   final decoded = jsonDecode(jsonResponse);
  //   // print('decoded: $decoded');
  //   // print('function: ${decoded['rules']}');
  //
  //   int empId = decoded['empId'];
  //   // print('currentIdinrules: $empId');
  //   final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
  //   // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');
  //
  //   await databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
  //   for (var ruleJson in rulesJson) {
  //     // print('rulejson type for loop ${ruleJson.runtimeType}');
  //     // print("ruleJson get from server: $ruleJson");
  //     // // Assuming ruleJson is a Map<String, dynamic>
  //     // ruleJson.forEach((key, value) {
  //     //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
  //     // });
  //
  //     RulesModel rulesModel = RulesModel.fromMap(ruleJson);
  //     await databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);
  //
  //   }
  //
  //   // print('before : ${decoded['holidays']}');
  //   final holidays = jsonDecode(decoded['holidays']??"[]");
  //   final generalDays = jsonDecode(decoded['generalDays']??"[]");
  //   final  replaceDays = jsonDecode(decoded['replaceDays']??"[]");
  //   final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
  //   final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
  //   final timeTables = jsonDecode(decoded['timeTables']??"[]");
  //   final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
  //   final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
  //   final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
  //   final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
  //   final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
  //   final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
  //   final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
  //   final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
  //   final others_leaves = jsonDecode(decoded['o_leaves']??"[]");
  //
  //
  //   // print('holidays : ${holidays.runtimeType}');
  //
  //   // Insert holidays
  //   if (holidays != null) {
  //     await databaseHelper.deleteHolidays(empId,macId: macId);
  //     for (var date in holidays) {
  //       // print("for loop ${date.runtimeType}");
  //
  //       await databaseHelper.insertHoliday(empId, date,macId:macId);
  //
  //
  //     }
  //   }
  //
  //   // Insert general days
  //   if (generalDays != null) {
  //
  //     await databaseHelper.deleteGeneralDay(empId, macId: macId);
  //     for (var date in generalDays) {
  //
  //       await databaseHelper.insertGeneralDay(empId, date,macId: macId);
  //
  //     }
  //   }
  //
  //   // Insert replace days
  //   // print('replaceDays : $replaceDays');
  //   if (replaceDays != null) {
  //     // print('notNull');
  //     for (var temp in replaceDays) {
  //       // print('temp: $temp type :${temp.runtimeType}');
  //       Map<String,dynamic> now={};
  //       if (temp.length <=25) {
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
  //       // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
  //       // print('rdate type: ${now['rdate']}');
  //       // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
  //       // // Check if 'rdate' is a string or DateTime
  //
  //       int tempId = int.tryParse(now['empId'].toString()) ?? empId;
  //
  //       await databaseHelper.insertReplaceDay(
  //         tempId,
  //         now['date'],
  //         rdate: now['rdate'] ?? "",
  //         macId: macId,
  //
  //       );
  //
  //     }
  //   }
  //
  //   // print('punchDocuments prev : $punchDocuments');
  //
  //   if(punchDocuments!=null)
  //   {
  //     for(var data in punchDocuments)
  //     {
  //       // print('rawData : $data');
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //       await databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
  //           nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);
  //
  //     }
  //   }
  //
  //   // print("latePunchDocuments : $latePunchDocuments");
  //   if(latePunchDocuments!=null)
  //   {
  //     for(var data in latePunchDocuments)
  //     {
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //       await databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);
  //
  //     }
  //   }
  //
  //   if(timeTables!=null)
  //   {
  //     await databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
  //     for(var data in timeTables)
  //     {
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //
  //       await databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);
  //
  //     }
  //   }
  //
  //   // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}
  //
  //   if(maternity_leaves!=null)
  //   {
  //     for(var data in maternity_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(marriage_leaves!=null)
  //   {
  //     for(var data in marriage_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(paternity_leaves!=null)
  //   {
  //     for(var data in paternity_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(sick_leaves!=null)
  //   {
  //     for(var data in sick_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateSickLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   if(casual_leaves!=null)
  //   {
  //     for(var data in casual_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //       try {
  //         await databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay']??"0", now['deductMoney']??"0",
  //             macId: macId);
  //       } catch (e) {
  //         print("inserting casual leave error : $e");
  //       }
  //     }
  //   }
  //
  //   if(earn_leaves!=null)
  //   {
  //     for(var data in earn_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   // print("withoutLeaves  : $without_leaves");
  //   if(without_leaves!=null)
  //   {
  //     for(var data in without_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //       await databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //   // print("rest leaves  : $rest_leaves");
  //
  //
  //   if(rest_leaves!=null)
  //   {
  //     for(var data in rest_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   if(others_leaves!=null)
  //   {
  //     for(var data in others_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //   // print('complete punch works;00');
  // }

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


  Future<bool> _autoSavePayPeriod({required String macId,required String empId}) async {
    // Retrieve rules for employee with employeeId = 999
    final Map<String, dynamic>? payDatawithId =
    await databaseHelper.getEmployeeById(
        int.parse(empId),macId: macId);
    if (payDatawithId != null) {
      return true;
    }

    final Map<String, dynamic>? payData =
    await databaseHelper.getEmployeeById(999,macId: macId);

    // Insert rules for the new employee only if ruleStatus is 1
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': int.parse(empId),
        'name': payData['name'],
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

      await databaseHelper.insertOrUpdateEmployee( payPeriod,macId: macId);
    }
    return true;
  }


  Future<bool> _autoSaveRule({required String macId,required String empId}) async {
    int id = int.parse(empId);

    final List<Map<String, dynamic>>? rulewithid =
    await databaseHelper.getRule(id,macId: macId);
    if (rulewithid != null) return true;

    // Retrieve rules for employee with employeeId = 999
    final List<Map<String, dynamic>>? rules = await databaseHelper.getRule(999,macId: macId);

    // Insert rules for the new employee only if ruleStatus is 1
    if (rules != null && rules.isNotEmpty) {
      for (var rule in rules) {
        if (rule['ruleStatus'] == 1) {
          final newRule = {
            'empId': id,
            'ruleId': rule['ruleId'],
            'ruleStatus': rule['ruleStatus'],
            'param1': rule['param1'],
            'param2': rule['param2'],
            'param3': rule['param3'],
            'param4': rule['param4'],
            'param5': rule['param5'],
            'param6': rule['param6'],
          };

          await databaseHelper.insertOrUpdateRule(newRule,macId: macId);
        }
      }
    }

    // Retrieve and insert holidays for employee with employeeId = 999
    final List<Map<String, dynamic>> holidays =
    await databaseHelper.getHolidays(999,macId: FaceLocalData.adminMacId);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await databaseHelper.insertHoliday(id, holiday['date'],macId: FaceLocalData.adminMacId);
      }
    }



    return true;
  }

}