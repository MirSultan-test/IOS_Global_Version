import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/dateNow.dart';
import '../../../widgets/notificationpopup.dart';

class MyActivityPage extends StatefulWidget {
  const MyActivityPage({super.key});

  @override
  State<MyActivityPage> createState() => _MyActivityPageState();
}

class _MyActivityPageState extends State<MyActivityPage> {
  final EmployeeApiService employeeApiService = EmployeeApiService();
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  Timer? _timer;
  DateTime _selectedMonth = DateTime.now();
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  // DateTime _weeklyMonth = DateTime.now();
  String selectedRangeText = DateNow.getWeekRangeString();

  List<String> decryptStrings(String s) {
    if (s.isEmpty) {
      return [];
    }
    return s
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((element) => element.isNotEmpty)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    // pushDoneAttendancesToApi();
    // _checkForLogout();
    _loadAttendance();
  }

  Future<void> pushDoneAttendancesToApi() async {
    final employeeApiService = EmployeeApiService();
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

        int code = await employeeApiService.punchAttendancetoAPI(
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
    _timer?.cancel();
    super.dispose();
  }


  Future<void> _loadAttendance() async {
    await Provider.of<EmployeeAttendanceProvider>(context, listen: false)
        .loadAttendance(context,macId: FaceLocalData.employeeMacId,);
    if(!mounted) {
      return;
    }
    setState(() {
    });
  }

  @override
  Widget build(BuildContext context) {
    print('MyActivityPage build called');
    final width = MediaQuery.of(context).size.width;
    final provider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);
    final tProvider = Provider.of<TimeProvider>(context,listen: false);
    final attendanceData = provider.attendanceData;
    final visibleDataTypes =
        provider.employee?.visibleDataTypes.toString().toLowerCase() ?? '';
    final listOfDataTypes = decryptStrings(visibleDataTypes);

    final filteredAttendanceData = attendanceData
        .where((data) => listOfDataTypes.contains(data['type']))
        .toList();

    final bool showWeeklyAttendance =
    listOfDataTypes.contains('weekly activities');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.myActivities}',
          style:
          TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        actions: [
          InkWell(
            onTap: () async {
              showDialog(
                context: context,
                builder: (_) => NotificationPopup(),
              );
            },
            child: Stack(
              children: [
                SvgPicture.asset(
                  DIcons.notification_employee,
                  color: DColors.primary,
                  width: 20.sp,
                  height: 20.sp,
                ),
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
          SizedBox(width: 10.w),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAttendance,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${AppLocalizations.of(context)?.myActivities}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.primary,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final picked = await showMonthPicker(
                          context: context,
                          initialDate: _selectedMonth,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedMonth = picked;
                          });
                          await _loadMonthlyData(picked);
                          if(mounted)
                          {
                            setState(() {
                            });
                          }
                        }
                      },
                      icon: SvgPicture.asset(
                        DIcons.calender_employee,
                        height: 20.sp,
                      ),
                      label: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('MMMM yyyy',tProvider.localeCode).format(_selectedMonth),
                            style:
                            TextStyle(fontSize: 12.sp, color: Colors.black),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: DColors.primary.withOpacity(0.6),
                          ),
                        ],
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0.5,
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.sp, vertical: 5.sp),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(
                              width: 1, color: Color(0xFF668EA4)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Divider(
                  height: 2.h,
                  color: DColors.primary.withOpacity(0.1),
                ),
                SizedBox(height: 20.h),
                if (filteredAttendanceData.isNotEmpty)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: filteredAttendanceData.length,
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
                      final data = filteredAttendanceData[index];
                      return attendanceCard(
                        getDashboardItemLabel(context, data['title']),
                        data['count'],
                        data['icon'],
                      );
                    },
                  ),
                SizedBox(height: 20.h),
                if (showWeeklyAttendance) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppLocalizations.of(context)?.weeklyAttendance}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: DColors.primary,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: startDate,
                            firstDate: DateTime(2023),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              startDate = picked;
                              endDate = picked.add(Duration(days: 6));

                              final start =
                                  "${startDate.day.toString().padLeft(2, '0')}";
                              final end =
                                  "${endDate.day.toString().padLeft(2, '0')}";
                              final monthName =
                              DateFormat('MMMM').format(startDate);
                              // selectedRangeText = "$start to $end $monthName";
                              selectedRangeText = "$start to $end ";
                            });
                          }
                        },
                        icon: SvgPicture.asset(
                          DIcons.calender_employee,
                          height: 20.sp,
                        ),
                        label: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedRangeText,
                              style: TextStyle(
                                  fontSize: 12.sp, color: DColors.black),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: DColors.primary.withOpacity(0.6),
                            ),
                          ],
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0.5,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.sp, vertical: 5.sp),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side:
                            BorderSide(width: 1, color: Color(0xFF668EA4)),
                          ),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: Color(0xFF668EA4)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Divider(
                    height: 2.h,
                    color: DColors.primary.withOpacity(0.1),
                  ),
                  SizedBox(height: 20.h),
                  _buildAttendanceList(provider),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadMonthlyData(DateTime dt) async {

    final attendanceProvider =Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    await attendanceProvider.loadAttendance(context,macId: FaceLocalData.employeeMacId,);
    await attendanceProvider.updateAttendanceSummary(context, month: dt);
  }

  Color getIconColor(String title) {
    switch (title) {
      case 'Absent':
        return Color(0x1A44AEF9);
      case 'Late in':
        return Color(0x1A534FEB);
      case 'Leaves':
        return Color(0x1A534FEB);
      case 'Overtime':
        return Color(0x1AFF9500);
      default:
        return Colors.black;
    }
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
            offset: Offset(0, 4),
            blurRadius: 12,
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
            child: SvgPicture.asset(svgAssets,
                height: 20.sp, color: DColors.primary),
          ),
          SizedBox(height: 16.h),
          Text(title, style: TextStyle(fontSize: 12.sp, color: DColors.fBlack)),
          SizedBox(height: 4.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                count,
                style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w700,
                    color: DColors.fBlack),
              ),
              SizedBox(width: 5.w),
              Text(
                (title == 'Overtime') ? '${AppLocalizations.of(context)?.hours}' : '${AppLocalizations.of(context)?.days}',
                style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAttendanceList(EmployeeAttendanceProvider provider) {
    List<AttendanceModel> attendanceData = provider.apiAllAttendance;

    if (startDate == null || endDate == null ) {
      return  Text('${AppLocalizations.of(context)?.pleaseSelectDateRangeAndMonth}.');
    }
    print('start: ${startDate.toIso8601String()} and end : ${endDate.toIso8601String()}');
    List<AttendanceModel> filteredList = attendanceData.where((attendance) {
      final date = attendance.date;
      return date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          date.isBefore(endDate.add(const Duration(days: 1))) &&
          date.year == endDate.year &&attendance.empId ==FaceLocalData.employeeId&&
          attendance.checkIn != null;
    }).toList();

    if (filteredList.isEmpty) {
      return  SizedBox(
        height: MediaQuery.of(context).size.height * 0.6, // enough height to enable pull
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                DIcons.no_attendance,
                height: 150.h,
                width: 150.w,
              ),
              SizedBox(height: 20.h),
              Text(
                '${AppLocalizations.of(context)?.noAttendanceData}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );


    }

    return Column(
      children: filteredList.map(_buildAttendanceItem).toList(),
    );
  }

  Widget _buildAttendanceItem(AttendanceModel attendanceModel) {
    final List<String> punchesAsStrings = attendanceModel.checkIn != null
        ? List<String>.from(jsonDecode(attendanceModel.checkIn!))
        : [];
    final List<String> punchesAsStrings2 = attendanceModel.checkOut != null
        ? List<String>.from(jsonDecode(attendanceModel.checkOut!))
        : [];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 52.h,
      decoration: BoxDecoration(
        color: DColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            height: 52.h,
            width: 50.w,
            decoration: BoxDecoration(
              color: const Color(0xFF0A4E7C),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  attendanceModel.date.day.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                ),
                Text(
                  getWeekdayName(context,attendanceModel.date).substring(0, 3),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: punchesAsStrings.asMap().entries.map((entry) {
                  int index = entry.key;
                  String time = entry.value;
                  return _buildTimeColumn(
                      time,
                      '${AppLocalizations.of(context)?.punch} ${index + 1}',
                      DColors.primary.withOpacity(0.1),
                      punchesAsStrings2
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String formatTimeOfDay(TimeOfDay? time) {
    return time != null
        ? "${time.hour}:${time.minute.toString().padLeft(2, '0')}"
        : "-:-";
  }

  String getWeekdayName(BuildContext context, DateTime date) {
    final loc = AppLocalizations.of(context)!;

    final List<String> weekdayNames = [
      loc.monday,
      loc.tuesday,
      loc.wednesday,
      loc.thursday,
      loc.friday,
      loc.saturday,
      loc.sunday,
    ];

    return weekdayNames[date.weekday - 1];
  }

  String getDashboardItemLabel(BuildContext context, String key) {
    final loc = AppLocalizations.of(context)!;

    final Map<String, String> labelsMap = {
      'absent': loc.absent,
      'late in': loc.latePunch,
      'leaves': loc.leaves,
      'overtime': loc.overtime,
      'weekly activities': loc.weeklyActivities,
    };

    return labelsMap[key.toLowerCase()] ?? key;
  }



  Widget _buildTimeColumn(String time, String label, Color bgColor,List<String> punchesAsStrings2) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
                color: !punchesAsStrings2.contains(time)?DColors.primary:DColors.grey,
                fontWeight: FontWeight.w400,
                fontSize: 8.sp),
          ),
          SizedBox(
            height: 5.h,
          ),
          Text(
            time,
            style: TextStyle(
                color: !punchesAsStrings2.contains(time)?DColors.primary:DColors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}
