import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_notification_service.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../provider/employee_attendance_provider.dart';

class EmployeeData extends StatefulWidget {
  const EmployeeData({super.key});

  @override
  State<EmployeeData> createState() => _EmployeeDataState();
}

class _EmployeeDataState extends State<EmployeeData> {
  final employeeApiService = EmployeeApiService();
  Map<String, dynamic>? employeeData;
  File? selectedImageFile;
  bool isEditing = false;
  Timer? _timer;
  bool isLogOuting = false;
  String onlyAddress = "";


  TextEditingController nameController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController employeeNameController = TextEditingController();
  TextEditingController monthlySalaryController = TextEditingController();
  TextEditingController otherSalaryController = TextEditingController();
  TextEditingController overtimeController = TextEditingController();
  TextEditingController maxOvertimeHourController = TextEditingController();
  TextEditingController selectedShift = TextEditingController();
  TextEditingController shiftController = TextEditingController();
  TextEditingController activeStatusController = TextEditingController();
  TextEditingController _selectedStatus = TextEditingController();
  String payPeriod = '';

  @override
  void initState() {
    super.initState();
    // _checkForLogout();
  }


  @override
  void dispose() {
    // TODO: implement dispose
    _timer?.cancel();
    super.dispose();
  }

  Future<bool> isValidImage(Uint8List data) async {
    try {
      await decodeImageFromList(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  String getDay(String s) {
    try {
      DateTime date = DateTime.parse(s);
      return date.day.toString();
    } catch (e) {
      // Return today's day if parsing fails
      DateTime today = DateTime.now();
      return today.day.toString();
    }
  }

  String getMonth(BuildContext context, String s) {
    final loc = AppLocalizations.of(context)!;

    try {
      DateTime date = DateTime.parse(s);
      int month = date.month;

      return [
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
      ][month - 1];

    } catch (e) {
      // fallback month
      DateTime today = DateTime.now();
      int month = today.month;

      return [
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
      ][month - 1];
    }
  }


  @override
  Widget build(BuildContext context) {
    // print('full widget');
    return Consumer<EmployeeAttendanceProvider>(
      builder: (context, value, child) {
        // print('consumer data widget');
        if(value.employee==null)
          {
            return buildShimmer();
          }
        else
          {
            try{
              Map<String, dynamic> tempAddress = jsonDecode(value.employee?.address ?? "{}");
              onlyAddress = tempAddress['des']??"";
            }
            catch(e)
            {
              onlyAddress = value.employee?.address ??"";
              print('error address parsing');
            }
          }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)?.employee}',
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: RefreshIndicator(
            onRefresh: () async{
              value.loadAttendance(context,macId: FaceLocalData.employeeMacId);
              if(value.employee!=null)value.loadCurrentEmployee(empId: value.employee?.employeeId??"", macId: value.employee?.macAddress??"");
            },
            child: Container(
              margin: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Hero(
                          tag: 'employeeImageHero',
                          child: GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                barrierColor: Colors.black.withOpacity(0.9),
                                barrierDismissible: true,
                                builder: (_) => GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Center(
                                    child: Stack(
                                      children: [
                                        Hero(
                                          tag: 'employeeImageHero',
                                          child: Image.memory(
                                            value.employee!.imageFile!,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        Positioned(
                                          top: 10,
                                          right: 10,
                                          child: GestureDetector(
                                            onTap: () => Navigator.pop(context),  // Close the dialog
                                            child: Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 30,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: CircleAvatar(
                              radius: 50.h,
                              backgroundImage: MemoryImage(value.employee!.imageFile!),
                            ),
                          ),
                        ),

                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Text(
                              //   'Welcome',
                              //   style: TextStyle(
                              //     color: Colors.black.withOpacity(0.6),
                              //     fontSize: 12.sp,
                              //   ),
                              // ),
                              SizedBox(height: 2),
                              Text(
                                value.employee!.name!.split("<").first,
                                style: TextStyle(
                                  color: DColors.primary,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 5.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // January 01
                          Expanded(
                            flex: 1,
                            child: Container(
                              height: 130.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                color: Colors.white,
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
                                spacing: 1,
                                children: [
                                  Container(
                                    height: 50.h,
                                    decoration: BoxDecoration(
                                      color: DColors.primary,
                                      borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.zero,
                                        top: Radius.circular(13),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        getMonth(context,DateTime.now().toIso8601String()),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      getDay(DateTime.now().toIso8601String()),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: DColors.primary,
                                        fontSize: 35.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 10),

                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 130.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x1A44AEF9),
                                    offset: Offset(0, 4), // x: 0px, y: 4px
                                    blurRadius: 12, // blur: 12px
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    // Working Hours
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: Color(0xFFccd9e1),
                                          ),
                                          child: SvgPicture.asset(
                                            DIcons.work_history,
                                            width: 30.sp,
                                            height: 30.sp,
                                          ),
                                        ),
                                        Text(
                                          "${AppLocalizations.of(context)?.workingHours}",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                        Text(
                                          getTodayWorkingHours(value),
                                          style: TextStyle(
                                            color: DColors.primary,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Over Time
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: Color(0xFFccd9e1),
                                          ),
                                          child: SvgPicture.asset(
                                            DIcons.emp_dt_clock,
                                            width: 30.sp,
                                            height: 30.sp,
                                          ),
                                        ),
                                        Text(
                                          "${AppLocalizations.of(context)?.overtime}",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                        Text(
                                          gettodayOvertimeHours(value),
                                          style: TextStyle(
                                            color: DColors.primary,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    // _buildDetailTile(
                    //   icon: SvgPicture.asset(
                    //     DIcons.employeeId,
                    //     width: 25.sp,
                    //     height: 25.sp,
                    //   ),
                    //   title: "Id",
                    //   childTitle: "${value.employee!.employeeId}",
                    // ),
                    // Divider(
                    //     color: DColors.primary.withOpacity(0.1), thickness: 1),

                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.employeeId,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.employeeID}",
                      childTitle: value.employee!.contactEmail.toString().split('|').length>1?value.employee!.contactEmail.toString().split('|').last:"",
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.employeeAdmin,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.employeeName}",
                      childTitle: value.employee?.name!.split("<").first,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),

                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.calender,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.joiningDate}",
                      childTitle: value.employee!.startDate!.contains("-")?value.employee?.startDate:"",
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.address_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.address}",
                      childTitle: onlyAddress,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.monthly_salary,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${capitalize(getPayPeriodLabel(context,value.payPeriodModel?.payPeriod!.toString()))} ${AppLocalizations.of(context)?.salary}",
                     // title: "${capitalize(getPayPeriodLabel(context,provider.empPayPeriodMap?["payPeriod"].toString()))} ${AppLocalizations.of(context)!.salary}",

                      childTitle: calCulateTotalSalary(value.payPeriodModel),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.department_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.department}",
                      childTitle: value.employee!.department,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.designation_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.designation}",
                      childTitle: value.employee!.designation,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.contact_email_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.contactEmail}",
                      childTitle: value.employee!.contactEmail.toString().split('|').first,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.contact_number_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.contactNumber}",
                      childTitle: value.employee!.contactNumber,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.overtime_rate,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.overtimeRate}",
                      childTitle: value.payPeriodModel!.overtimeSalary,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1), thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.shift,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)?.shift}",
                      childTitle: value.payPeriodModel!.shift??"${AppLocalizations.of(context)?.morning}",
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(bottom: 20, left: 20, right: 20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (isLogOuting) return;

                      isLogOuting = true;
                      if (mounted) setState(() {});

                      final employeeNotificaitonProvider =
                      Provider.of<EmployeeAttendanceProvider>(context, listen: false);

                      bool done = await employeeApiService.updatePhoneLogValidity(
                        email: LocalData.userEmail,
                        value: false,
                      );

                      if (!done) {
                        DSnackBar.errorSnackBar(
                          title: "${AppLocalizations.of(context)?.pleaseCheckYourNetworkConnection}",
                        );
                        isLogOuting = false;
                        if (mounted) setState(() {});
                        return;
                      }

                      employeeNotificaitonProvider.disconnectNotificationSocket();
                      await Future.delayed(const Duration(seconds: 1));

                      isLogOuting = false;
                      if (mounted) setState(() {});

                      Provider.of<EmployeeAttendanceProvider>(context, listen: false)
                          .showLoadingAndLogout(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      foregroundColor: DColors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: 10.sp,
                        horizontal: 20.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                      side: BorderSide(color: DColors.primary),
                    ),
                    child: isLogOuting
                        ? SizedBox(
                      height: 20.sp,
                      width: 20.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(DColors.white),
                      ),
                    )
                        : Text(
                      "${AppLocalizations.of(context)?.logOut}",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailTile({
    required Widget icon,
    required String title,
    String? childTitle,
    Widget? child,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 25.sp,
            height: 25.sp,
            child: Center(child: icon),
          ),
          SizedBox(width: 16.w),
          Expanded(
            flex: 1,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: DColors.fBlack,
                height: 1.2,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (childTitle != null)
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.only(right: 20.w),
                child: Text(
                  childTitle,
                  style: TextStyle(fontSize: 14.sp),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          if (child != null)
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 28.h, // set your desired height here
                  child: child,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String getTodayWorkingHours(
      EmployeeAttendanceProvider employeeAttendanceProvider)  {
    try {
      final today = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(today);
      final attendanceData =
           employeeAttendanceProvider.todayAttendance(context);
      // print('Attendance Data: $attendanceData');
      // print('attendanceData.checkIn: ${attendanceData?.checkIn}');
      if (attendanceData != null) {

        List<String> checkInParts = List<String>.from(jsonDecode(attendanceData.checkIn!));
        // print('Check-in Parts: $checkInParts');
        if (checkInParts.length >= 2) {
          // Find the leftmost (earliest) and rightmost (latest) time, then calculate the difference
          List<DateTime> times = checkInParts.map((t) {
            final parts = t.split(':');
            return DateTime(today.year, today.month, today.day,
                int.parse(parts[0]), int.parse(parts[1]));
          }).toList();

          DateTime leftMostTime = times.reduce((a, b) => a.isBefore(b) ? a : b);
          DateTime rightMostTime = times.reduce((a, b) => a.isAfter(b) ? a : b);

          Duration diff = rightMostTime.difference(leftMostTime);
         return "${diff.inHours.toString().padLeft(2, '0')} H";
        } else {
          throw Exception("Invalid check-in data");
        }
      } else {
        print('else ');

        return "00 ${AppLocalizations.of(context)?.hours}";
      }
    } catch (e) {
      print('crash $e');
      return "00 H";
    }
  }

  String gettodayOvertimeHours(EmployeeAttendanceProvider employeeAttendanceProvider) {
    try {
      final today = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(today);

      final CurrentOvertimeEmployee = employeeAttendanceProvider.CurrentOvertimeEmployee;
      double totalOvertimeHours = 0;
      // print('CurrentOvertimeEmployee: $CurrentOvertimeEmployee');
      if (CurrentOvertimeEmployee.isNotEmpty) {
        for(var overtime in CurrentOvertimeEmployee) {
          final overtimeDate = DateTime.parse(overtime.date!);
          if (overtimeDate.year == today.year &&
              overtimeDate.month == today.month&&
              overtimeDate.day == today.day
          ) {

            totalOvertimeHours+=(getTotalHour(overtime.start_time, overtime.end_time));
          }
        }
        return "${totalOvertimeHours.toInt()} H";

      } else {
        return "0 ${AppLocalizations.of(context)?.hours}";
      }
    } catch (e) {
      return "0 H";
    }
  }
  
  double getTotalHour(String start_time, String end_time) {
    // "startTime": "18:00 PM",
    // "endTime": "20:00 PM",
    // Parse the start and end times and find total hours
    try {
      final start = DateFormat('HH:mm a').parse(start_time);
      final end = DateFormat('HH:mm a').parse(end_time);
      final diff = end.difference(start);
      return diff.inMinutes / 60.0;
    } catch (e) {
      return 0.0;
    }

  }

  String capitalize(String? s) {
    if (s == null || s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  Widget buildShimmer() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Circle avatar shimmer
              Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: CircleAvatar(
                  radius: 50.h,
                  backgroundColor: Colors.white,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: 20.h,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: 25.h,
                        width: 120.w,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          // Working hours & overtime container
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 130.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 130.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          // Detail tiles shimmer
          ...List.generate(
            8, // Number of tiles you want to show
                (index) => Column(
              children: [
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 50.h,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String calCulateTotalSalary(PayPeriodModel? payPeriodModel) {
    if(payPeriodModel==null)
    {
      return "0.0";
    }
    double total = double.tryParse(payPeriodModel.salary??"0.0")??0.0;
    try{
      final List<dynamic> decoded = jsonDecode(payPeriodModel.otherSalary ?? "[]");
      final List<Map<String, dynamic>> list = decoded.cast<Map<String, dynamic>>();
      for (var now in list) {
        total += double.tryParse(now['amount']) ?? 0.0;
      }
    }
    catch(e)
    {
      try {
        total += double.tryParse(payPeriodModel.otherSalary ?? "0") ?? 0;
      } catch (e) {
        total += 0;
      }
    }
    return total.toStringAsFixed(2);
  }

  String getPayPeriodLabel(BuildContext context, String? payPeriod) {
    print("payPeriod $payPeriod");
    final loc = AppLocalizations.of(context)!;


    switch (payPeriod?.toLowerCase()) {
      case 'normalmonthly':
        return loc.normalMonthly;
      case 'monthly':
        return loc.monthly;
      case 'semimonthly':
        return loc.semiMonthly;
      case 'biweekly':
        return loc.biWeekly;
      case 'weekly':
        return loc.weekly;
      case 'hourly':
        return loc.hourly;
      default:
        return ""; // or loc.unknown if you have one
    }
  }


}
