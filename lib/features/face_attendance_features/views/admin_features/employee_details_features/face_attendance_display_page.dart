// import 'dart:io';
//
// import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
// import 'package:excel/excel.dart' as ex;
// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
// import 'package:jiffy/jiffy.dart';
// import 'package:permission_handler/permission_handlerizations.dart';
//
// import '../../../../../attendance_machine/calculation/calculation_function_provider.dart';
// import '../../../database/facedatabasehelper.dart';
// import '../../../models/employee.dart';
//
// class FaceAttendanceDisplayPage extends StatefulWidget {
//   final Employee employee;
//   final String month;
//
//   const FaceAttendanceDisplayPage({
//     super.key,
//     required this.employee,
//     required this.month,
//   });
//
//   @override
//   State<FaceAttendanceDisplayPage> createState() =>
//       _FaceAttendanceDisplayPageState();
// }
//
// class _FaceAttendanceDisplayPageState extends State<FaceAttendanceDisplayPage> {
//   Jiffy currentMonth = Jiffy.now();
//   List<List<String>> valuesList = [];
//   List<List<String>> displayValuesList = [];
//   List<int> weekendDayIndices = [];
//   double standardPay = 0.0;
//   double overtimePay = 0.0;
//
//   double deduction = 0.0;
//   double totalOvertimePay = 0.0;
//   Duration totalStandardTime = Duration.zero;
//   Duration totalOvertime = Duration.zero;
//   int lateCount = 0;
//   List<int> dailyLateMinutes = [];
//   int earlyDepartureCount = 0;
//   double totalLatenessHours = 0;
//
//   String startAMTime = "00:00";
//   String endAMTime = "00:00";
//   String startPMTime = "00:00";
//   String endPMTime = "00:00";
//   String startOvertime = "00:00";
//   String endOvertime = "00:00";
//
//   double workingDaysInMonth = 0;
//   double workingDaysInWeek = 0;
//   double workingDaysInSemiMonth = 0;
//   int leaveDay = 0;
//
//   int unitProduce = 0;
//   double unitRate = 0;
//   int weeklyWorkingDay = 0;
//
//   double latePenalty = 0;
//   double earlyPenalty = 0;
//
//   double hourlyRateForLate = 0;
//   double hourlyLateTime = 0;
//
//   double graceTime = 0;
//   double fixedPenalty = 0;
//
//   double incrementalRate = 0;
//
//   String shift = '';
//   double dayRate = 0;
//   double nightRate = 0;
//   String lastLateTime = '00:00';
//   String lastLatePMTime = '00:00';
//
//   String name = "";
//
//   List<DateTime> _selectedHolidays = [];
//   List<DateTime> _selectedGeneralDays = [];
//   List<DateTime> _selectedPunchDocument = [];
//
//   List<DateTime> _selectedPaternalLeave = [];
//   List<DateTime> _selectedMaternalLeave = [];
//   List<DateTime> _selectedMarriageLeave = [];
//   List<DateTime> _selectedCompanyLeave = [];
//   List<DateTime> _selectedSickLeave = [];
//   List<DateTime> _selectedOtherLeave = [];
//
//   final List<bool> daysChecked = List<bool>.filled(7, false);
//   final List<String> weekdays = [
//     'Monday',
//     'Tuesday',
//     'Wednesday',
//     'Thursday',
//     'Friday',
//     'Saturday',
//     'Sunday',
//   ];
//
//   double weekendOvertimeRate = 0.0;
//   double holidayOvertimeRate = 0.0;
//   double normalOvertimeRate = 0.0;
//
//   int missedPunch = 0;
//   int missedFullPunch = 0;
//   int missedHalfPunch = 0;
//   int noReasonHalf = 0;
//   int noReasonFull = 0;
//   int missedPunchAcceptance = 0;
//   double castPerMissPunch = 0;
//
//   int minuteLate = 0;
//   int goAfterMinute = 0;
//
//   int overtimeCounter = 60;
//
//   int lateTimeForCastOverTime = 0;
//   int castTimeForLateTime = 0;
//
//   int overTimeCountPer = 1;
//
//   double overtimeRate = 0;
//   bool overtimePayOrNot = false;
//
//   double sickLeaveCostDay = 0;
//   double sickLeaveCost = 0;
//
//   double otherLeaveCostDay = 0;
//   double otherLeaveCost = 0;
//
//   Duration normalOverTime = Duration.zero;
//   Duration weekendOverTime = Duration.zero;
//   Duration holyDayOverTime = Duration.zero;
//
//   Duration TotalnormalOverTime = Duration.zero;
//   Duration TotalweekendOverTime = Duration.zero;
//   Duration TotalholyDayOverTime = Duration.zero;
//
//   double fixedWorkingDay = 0;
//   bool isSelectedFixedHourlyRate = false;
//
//   bool isMonthly = true;
//   bool isSemiMonthly = false;
//   int currentWeekIndex = 0;
//   int currentSemiIndex = 0;
//   List<String> weekLength = [];
//   List<String> semiLength = [];
//
//   double monthlySalaryBasic = 0;
//   double monthlySalaryOther = 0;
//   double overtimeSalaryByBasic = 0;
//   double overtimeSalaryFixed = 0;
//   double selectedOvertimeOption = 0;
//   String payPeriod = '';
//   String weekStartDay = '';
//
//   bool showSecondSection = false;
//
//   List<Map<String, dynamic>> _selectMissPunchDocuments = [];
//
//   final faceDatabaseHelper dbHelper = faceDatabaseHelper();
//
//   @override
//   void initState() {
//     super.initState();
//
//     int initialMonthNumber = convertMonthNameToNumber(widget.month);
//     currentMonth = Jiffy.parseFromDateTime(
//         DateTime(DateTime.now().year, initialMonthNumber, 1));
//
//     callMethod();
//   }
//
//   void callMethod() async {
//     await setBasicValue();
//     await _loadAttendanceData();
//   }
//
//   Future<void> setBasicValue() async {
//     // Fetch employee data
//     Map<String, dynamic>? employeeData;
//     if (widget.employee.payPeriod == '999') {
//       employeeData = await dbHelper.getEmployeeById(999);
//     } else {
//       employeeData =
//           await dbHelper.getEmployeeById(int.parse(widget.employee.employeeId));
//     }
//
//     if (employeeData != null) {
//       name = widget.employee.name ?? "No name";
//       payPeriod = employeeData['payPeriod'] ?? 'monthly';
//       monthlySalaryBasic = double.tryParse(employeeData['salary'] ?? '') ?? 0;
//       monthlySalaryOther =
//           double.tryParse(employeeData['otherSalary'] ?? '') ?? 0;
//       fixedWorkingDay = double.tryParse(employeeData['hourlyRate'] ?? '') ?? 0;
//       overtimeSalaryByBasic =
//           double.tryParse(employeeData['overtimeSalary'] ?? '') ?? 0;
//       overtimeSalaryFixed =
//           double.tryParse(employeeData['overtimeFixed'] ?? '') ?? 0;
//
//       weekStartDay = employeeData['leave'] ?? '';
//       selectedOvertimeOption =
//           double.tryParse(employeeData['selectedOvertimeOption'] ?? '') ?? 0;
//       isSelectedFixedHourlyRate =
//           bool.tryParse(employeeData['isSelectedFixedHourlyRate'] ?? '') ??
//               false;
//
//       shift = employeeData['shift'];
//
//       isMonthly =
//           (payPeriod == 'monthly' || payPeriod == 'hourly') ? true : false;
//       isSemiMonthly = (payPeriod == 'semiMonthly') ? true : false;
//
//       if (fixedWorkingDay != 0) {
//         workingDaysInMonth = fixedWorkingDay;
//       }
//     }
//
//     final result;
//     if (widget.employee.salaryRules == '999') {
//       result = await dbHelper.getRule(999);
//     } else {
//       result = await dbHelper.getRule(int.parse(widget.employee.employeeId));
//     }
//
//     if (result != null) {
//       for (var rule in result) {
//         int ruleId = int.parse(rule['ruleId']);
//         switch (ruleId) {
//           case 0:
//             startAMTime =
//                 rule['param1']?.isEmpty ?? true ? '00:00' : rule['param1'];
//             endAMTime =
//                 rule['param2']?.isEmpty ?? true ? '00:00' : rule['param2'];
//             startPMTime =
//                 rule['param3']?.isEmpty ?? true ? '00:00' : rule['param3'];
//             endPMTime =
//                 rule['param4']?.isEmpty ?? true ? '00:00' : rule['param4'];
//             startOvertime =
//                 rule['param5']?.isEmpty ?? true ? '00:00' : rule['param5'];
//             endOvertime =
//                 rule['param6']?.isEmpty ?? true ? '00:00' : rule['param6'];
//             lastLateTime = startAMTime;
//             lastLatePMTime = startPMTime;
//
//             break;
//
//           case 2:
//             String savedDays = rule['param1'] ?? '';
//             List<String> savedDaysList = savedDays.split(',');
//
//             List<int> weekendDayIndices = [];
//             for (String day in savedDaysList) {
//               int dayIndex = weekdays.indexOf(day) +
//                   1; // +1 because DateTime's Monday is 1
//               if (dayIndex > 0) {
//                 weekendDayIndices.add(dayIndex);
//               }
//             }
//
//             // Update daysChecked array
//             for (int i = 0; i < weekdays.length; i++) {
//               daysChecked[i] = savedDaysList.contains(weekdays[i]);
//             }
//
//             break;
//
//           case 4:
//             // Check for empty param1 and use it for time adjustment
//             var addTime =
//                 (rule['param1']?.isEmpty ?? true) ? '0' : rule['param1'];
//
//             // Use DateFormat with 'HH:mm' for 24-hour format
//             final dateFormat = DateFormat('HH:mm');
//
//             DateTime parsedStartAMTime = dateFormat.parse(lastLateTime);
//             DateTime parsedStartPMTime = dateFormat.parse(lastLatePMTime);
//
//             DateTime newTimeAM =
//                 parsedStartAMTime.add(Duration(minutes: int.parse(addTime)));
//             DateTime newTimePM =
//                 parsedStartPMTime.add(Duration(minutes: int.parse(addTime)));
//
//             lastLateTime = dateFormat.format(newTimeAM).toString();
//             lastLatePMTime = dateFormat.format(newTimePM).toString();
//
//             break;
//
//           case 5:
//             minuteLate = int.tryParse(rule['param1'] ?? '') ?? 0;
//             goAfterMinute = int.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 6:
//             lateTimeForCastOverTime = int.tryParse(rule['param1'] ?? '') ?? 0;
//             castTimeForLateTime = int.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 7:
//             overTimeCountPer = int.tryParse(rule['param1'] ?? '') ?? 1;
//             break;
//
//           case 8:
//             weekendOvertimeRate = double.tryParse(rule['param1'] ?? '') ?? 0.0;
//             break;
//
//           case 9:
//             holidayOvertimeRate = double.tryParse(rule['param1'] ?? '') ?? 0.0;
//             break;
//
//           case 10:
//             sickLeaveCostDay = double.tryParse(rule['param1'] ?? '') ?? 0;
//             sickLeaveCost = double.tryParse(rule['param2'] ?? '') ?? 0;
//             otherLeaveCostDay = double.tryParse(rule['param3'] ?? '') ?? 0;
//             otherLeaveCost = double.tryParse(rule['param4'] ?? '') ?? 0;
//             break;
//
//           case 13:
//             leaveDay = int.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 14:
//             unitProduce = int.tryParse(rule['param1'] ?? '') ?? 0;
//             unitRate = double.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 15:
//             latePenalty = double.tryParse(rule['param1'] ?? '') ?? 0;
//             break;
//
//           case 16:
//             earlyPenalty = double.tryParse(rule['param1'] ?? '') ?? 0;
//             break;
//
//           case 18:
//             hourlyLateTime = double.tryParse(rule['param1'] ?? '') ?? 0;
//             hourlyRateForLate = double.tryParse(rule['param2'] ?? '') ?? 0;
//
//             break;
//
//           case 19:
//             graceTime = double.tryParse(rule['param1'] ?? '') ?? 0;
//             fixedPenalty = double.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 20:
//             incrementalRate = double.tryParse(rule['param1'] ?? '') ?? 0;
//             break;
//
//           case 21:
//             dayRate = double.tryParse(rule['param1'] ?? '') ?? 0;
//             nightRate = double.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//
//           case 22:
//             castPerMissPunch = double.tryParse(rule['param1'] ?? '') ?? 0;
//             missedPunchAcceptance = int.tryParse(rule['param2'] ?? '') ?? 0;
//             break;
//           case 23:
//             overtimePayOrNot = bool.tryParse(rule['param1'] ?? '') ?? false;
//             normalOvertimeRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
//             break;
//         }
//       }
//     }
//
//     if (widget.employee.salaryRules == '999') {
//       _selectMissPunchDocuments = await dbHelper.getPunchDocumentsByEmpId(999);
//     } else {
//       _selectMissPunchDocuments = await dbHelper
//           .getPunchDocumentsByEmpId(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedPunchDocument = _selectMissPunchDocuments
//         .map((punchData) => DateTime.parse(punchData['date']))
//         .toList();
//
//     final generalDay;
//     if (widget.employee.salaryRules == '999') {
//       generalDay = await dbHelper.getGeneralDay(999);
//     } else {
//       generalDay =
//           await dbHelper.getGeneralDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedGeneralDays = generalDay
//         .map((generalDay) => DateTime.parse(generalDay['date']))
//         .toList();
//     final holidays;
//     if (widget.employee.salaryRules == '999') {
//       holidays = await dbHelper.getHolidays(999);
//     } else {
//       holidays =
//           await dbHelper.getHolidays(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedHolidays =
//         holidays.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final paternal;
//     if (widget.employee.salaryRules == '999') {
//       paternal = await dbHelper.getPaternalLeaveDay(999);
//     } else {
//       paternal = await dbHelper
//           .getPaternalLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedPaternalLeave =
//         paternal.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final maternal;
//     if (widget.employee.salaryRules == '999') {
//       maternal = await dbHelper.getMaternalLeaveDay(999);
//     } else {
//       maternal = await dbHelper
//           .getMaternalLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedMaternalLeave =
//         maternal.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final marriage;
//     if (widget.employee.salaryRules == '999') {
//       marriage = await dbHelper.getMarriageLeaveDay(999);
//     } else {
//       marriage = await dbHelper
//           .getMarriageLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedMarriageLeave =
//         marriage.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final company;
//     if (widget.employee.salaryRules == '999') {
//       company = await dbHelper.getCompanyHolidayLeaveDay(999);
//     } else {
//       company = await dbHelper
//           .getCompanyHolidayLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedCompanyLeave =
//         company.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final sick;
//     if (widget.employee.salaryRules == '999') {
//       sick = await dbHelper.getSickLeaveDay(999);
//     } else {
//       sick =
//           await dbHelper.getSickLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedSickLeave =
//         sick.map((holiday) => DateTime.parse(holiday['date'])).toList();
//
//     final other;
//     if (widget.employee.salaryRules == 999) {
//       other = await dbHelper.getOtherLeaveDay(999);
//     } else {
//       other = await dbHelper
//           .getOtherLeaveDay(int.parse(widget.employee.employeeId));
//     }
//
//     _selectedOtherLeave =
//         other.map((holiday) => DateTime.parse(holiday['date'])).toList();
//   }
//
//   Future<void> assignValue() async {
//     weekendDayIndices = daysChecked
//         .asMap()
//         .entries
//         .where((entry) => entry.value)
//         .map((entry) => entry.key + 1) // +1 because DateTime's Monday is 1
//         .toList();
//
//     workingDaysInMonth = calculateWorkingDaysInMonth(
//         currentMonth.year,
//         currentMonth.month,
//         _selectedHolidays,
//         weekendDayIndices,
//         _selectedGeneralDays);
//
//     workingDaysInWeek = calculateWorkingDaysInWeek(weekendDayIndices);
//
//     print('working day in month :$workingDaysInMonth');
//     print('working day in week :$workingDaysInWeek');
//   }
//
//   double calculateWorkingDaysInMonth(
//       int year,
//       int month,
//       List<DateTime> holidays,
//       List<int> weekendDays,
//       List<DateTime> generalDays) {
//     double workingDays = 0;
//     int daysInMonth = DateTime(year, month + 1, 0).day;
//
//     for (int day = 1; day <= daysInMonth; day++) {
//       DateTime date = DateTime(year, month, day);
//
//       // Check if the date is not a weekend day
//       if (!weekendDays.contains(date.weekday)) {
//         // Check if the date is not in the list of holidays
//         if (!holidays.any((holiday) => isSameDay(date, holiday))) {
//           // Check if the date is a general day
//           workingDays++;
//         }
//       }
//       if (generalDays.any((generalDay) => isSameDay(date, generalDay))) {
//         workingDays++;
//       }
//     }
//     if (isSelectedFixedHourlyRate) {
//       workingDays = fixedWorkingDay; //rule1
//     }
//
//     return workingDays;
//   }
//
//   double calculateWorkingDaysInSemiMonth(
//     int year,
//     int month,
//     List<DateTime> holidays,
//     List<int> weekendDays,
//     List<DateTime> generalDays,
//   ) {
//     double workingDays = 0;
//
//     // Get the first valid date from valuesList
//     DateTime firstValidDate =
//         DateTime(year, month, int.parse(valuesList.first[0]));
//
//     int daysInMonth = DateTime(year, month + 1, 0).day;
//
//     if (firstValidDate.day < fixedWorkingDay) {
//       // Calculate working days in the first period (1st day to fixedWorkingDay)
//       for (int day = firstValidDate.day; day <= fixedWorkingDay; day++) {
//         DateTime date = DateTime(year, month, day);
//
//         if (!weekendDays.contains(date.weekday)) {
//           if (!holidays.any((holiday) => isSameDay(date, holiday))) {
//             // Check if the date is a general day
//             workingDays++;
//           }
//         }
//         if (generalDays.any((generalDay) => isSameDay(date, generalDay))) {
//           workingDays++;
//         }
//       }
//     } else {
//       // Calculate working days in the second period (fixedWorkingDay+1 to end of month)
//       for (int day = firstValidDate.day; day <= daysInMonth; day++) {
//         DateTime date = DateTime(year, month, day);
//
//         if (!weekendDays.contains(date.weekday)) {
//           // Check if the date is not in the list of holidays
//           if (!holidays.any((holiday) => isSameDay(date, holiday))) {
//             // Check if the date is a general day
//             workingDays++;
//           }
//         }
//         if (generalDays.any((generalDay) => isSameDay(date, generalDay))) {
//           workingDays++;
//         }
//       }
//     }
//
//     return workingDays;
//   }
//
//   double calculateWorkingDaysInWeek(
//     List<int> weekendDays,
//   ) {
//     double workingDays = 0;
//
//     workingDays = 7 - double.parse(weekendDays.length.toString());
//
//     return workingDays * fixedWorkingDay;
//   }
//
//   Future<List<Map<String, dynamic>>> _getActiveRules() async {
//     final rules = await dbHelper.getRule(widget.empID);
//     final activeRules =
//         rules?.where((rule) => rule['ruleStatus'] == 1).toList() ?? [];
//
//     // Sort activeRules by id numerically
//     activeRules.sort((a, b) => int.parse(a['ruleId'].toString())
//         .compareTo(int.parse(b['ruleId'].toString())));
//
//     return activeRules;
//   }
//
//   Future<void> _loadAttendanceData() async {
//     await assignValue();
//     List<Map<String, dynamic>> allAttendanceData;
//
//     if (isMonthly) {
//       final year = currentMonth.year;
//       final month = currentMonth.month;
//
//       // Fetch attendance data by month
//       allAttendanceData =
//           await dbHelper.getAttendanceByMonth(widget.empID, year, month);
//     } else if (isSemiMonthly) {
//       semiLength.clear();
//       semiLength = await dbHelper.getDistinctSemiIDs(widget.empID);
//
//       if (currentSemiIndex == 0) {
//         currentSemiIndex = currentSemiIndex + semiLength.length;
//       }
//       allAttendanceData = await dbHelper.getAttendanceBySemiID(
//           widget.empID, currentSemiIndex.toString());
//
//       // Set currentMonth based on weekly data
//       if (allAttendanceData.isNotEmpty) {
//         String firstDate = allAttendanceData.first['date'];
//         DateTime firstDateTime = DateTime.parse(firstDate);
//         currentMonth = Jiffy.parseFromDateTime(
//             DateTime(firstDateTime.year, firstDateTime.month));
//       }
//     } else {
//       //String weekID = (currentWeekIndex + 1).toString();
//       weekLength.clear();
//       weekLength = await dbHelper.getDistinctWeekIDs(widget.empID);
//
//       if (currentWeekIndex == 0) {
//         currentWeekIndex = currentWeekIndex + weekLength.length;
//       }
//       allAttendanceData = await dbHelper.getAttendanceByWeekID(
//           widget.empID, currentWeekIndex.toString());
//
//       // Set currentMonth based on weekly data
//       if (allAttendanceData.isNotEmpty) {
//         String firstDate = allAttendanceData.first['date'];
//         DateTime firstDateTime = DateTime.parse(firstDate);
//         currentMonth = Jiffy.parseFromDateTime(
//             DateTime(firstDateTime.year, firstDateTime.month));
//       }
//     }
//
//     List<Map<String, dynamic>> activeRules = await _getActiveRules();
//     // List<Map<String, dynamic>> inActiveRules = await _getInactiveRules();
//
//     double daySalary = 0;
//     double monthlySalary = monthlySalaryBasic + monthlySalaryOther;
//
//     displayValuesList = allAttendanceData.map((row) {
//       List<String> times = [
//         row['in1'] ?? '00:00',
//         row['out1'] ?? '00:00',
//         row['in2'] ?? '00:00',
//         row['out2'] ?? '00:00',
//         row['in3'] ?? '00:00',
//         row['out3'] ?? '00:00',
//       ];
//       return [row['date'].toString().split('-').last.padLeft(2, '0'), ...times];
//     }).toList();
//
//     valuesList = allAttendanceData.map((row) {
//       List<String> times = [
//         row['in1'] ?? '00:00',
//         row['out1'] ?? '00:00',
//         row['in2'] ?? '00:00',
//         row['out2'] ?? '00:00',
//         row['in3'] ?? '00:00',
//         row['out3'] ?? '00:00',
//       ];
//       return [row['date'].toString().split('-').last.padLeft(2, '0'), ...times];
//     }).toList();
//
//     if (payPeriod == 'semiMonthly') {
//       workingDaysInSemiMonth = calculateWorkingDaysInSemiMonth(
//           currentMonth.year,
//           currentMonth.month,
//           _selectedHolidays,
//           weekendDayIndices,
//           _selectedGeneralDays);
//     }
//     print('working day in semi month :$workingDaysInSemiMonth');
//
//     if (payPeriod == 'monthly') {
//       if (isSelectedFixedHourlyRate) {
//         daySalary = overtimeSalaryByBasic;
//       } else {
//         daySalary = (monthlySalary / workingDaysInMonth);
//       }
//       if (selectedOvertimeOption == 1) {
//         overtimeRate = overtimeSalaryFixed;
//       } else {
//         overtimeRate = (daySalary / 8);
//       }
//       _calculatePayMonthly(activeRules, overtimeRate, monthlySalary);
//     } else if (payPeriod == 'hourly') {
//       if (selectedOvertimeOption == 1) {
//         overtimeRate = overtimeSalaryFixed;
//       } else {
//         overtimeRate = monthlySalary;
//       }
//       _calculatePayHourly(overtimeRate, monthlySalary);
//     } else if (payPeriod == 'weekly') {
//       if (isSelectedFixedHourlyRate) {
//         daySalary = overtimeSalaryByBasic;
//       } else {
//         daySalary = (monthlySalary / workingDaysInWeek);
//       }
//
//       if (selectedOvertimeOption == 1) {
//         overtimeRate = overtimeSalaryFixed;
//       } else {
//         overtimeRate = (daySalary / 8);
//       }
//       _calculatePayWeekly(
//           activeRules, overtimeRate, monthlySalary, weekStartDay);
//     } else if (payPeriod == 'semiMonthly') {
//       if (isSelectedFixedHourlyRate) {
//         daySalary = overtimeSalaryByBasic;
//       } else {
//         daySalary = (monthlySalary / workingDaysInSemiMonth);
//       }
//
//       if (selectedOvertimeOption == 1) {
//         overtimeRate = overtimeSalaryFixed;
//       } else {
//         overtimeRate = (daySalary / 8);
//       }
//       _calculatePaySemiMonthly(activeRules, overtimeRate, monthlySalary);
//     }
//     // });
//   }
//
//   void _calculatePayMonthly(List<Map<String, dynamic>> activeRules,
//       double overtimeRateOfUser, double monthlySalary) {
//     int sickReaduceSalary = 0;
//     int othersReaduceSalary = 0;
//     Duration Weekgroup1 = Duration.zero;
//     Duration Weekgroup2 = Duration.zero;
//     Duration Holidaygroup1 = Duration.zero;
//     Duration Holidaygroup2 = Duration.zero;
//
//     if (valuesList.isEmpty) {
//       return;
//     }
//
//     DateTime start = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.first[0]));
//     DateTime end = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.last[0]));
//
//     dbHelper.deleteReplaceDayByTime(
//         widget.empID, start.toString(), end.toString());
//
//     for (var dayData in valuesList) {
//       DateTime date = DateTime(
//           currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//       bool hasPunchDocument = _selectedPunchDocument.contains(date);
//       bool hasCutSalary = false;
//
//       for (var document in _selectMissPunchDocuments) {
//         final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
//         String formattedDate = dateFormatter.format(date);
//
//         if (document['date'] == formattedDate &&
//             document['CutSalary'] == 'Yes') {
//           hasCutSalary = true;
//           break;
//         }
//       }
//
//       if (((_isWeekend(date) || (_isHoliday(date))) && !_isGeneralDay(date))) {
//         // Adjust dayData based on start and end times
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isBefore(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] = startAMTime;
//         }
//
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isAfter(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] =
//               roundTimeToNearestInterval((dayData[1]), overTimeCountPer);
//         }
//
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isAfter(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] = endAMTime;
//         }
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isBefore(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] =
//               roundTimeDownToNearestInterval((dayData[2]), overTimeCountPer);
//         }
//         //roundTimeDownToNearestInterval
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isBefore(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] = startPMTime;
//         }
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isAfter(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] =
//               roundTimeToNearestInterval((dayData[3]), overTimeCountPer);
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isAfter(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] = endPMTime;
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isBefore(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] =
//               roundTimeDownToNearestInterval((dayData[4]), overTimeCountPer);
//         }
//
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isWeekend(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isHoliday(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//       } else {
//         if (dayData[1] != '00:00' &&
//             isLate(dayData[1], parseTimeString(lastLateTime))) {
//           lateCount++;
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes);
//
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes;
//         }
//
//         if (dayData[3] != '00:00' &&
//             isLate(dayData[3], parseTimeString(lastLatePMTime))) {
//           lateCount++;
//
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLateTime), dayData[3])
//                   .inMinutes);
//
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLatePMTime), dayData[3])
//                   .inMinutes;
//         }
//
//         if (dayData[2] != '00:00' && isEarlyDeparture(dayData[2], endAMTime)) {
//           earlyDepartureCount++;
//         }
//
//         if (dayData[4] != '00:00' &&
//             isEarlyDeparture(dayData[4], (parseTimeString(endPMTime)))) {
//           earlyDepartureCount++;
//         }
//
//         int presentPunchCount = 0;
//
//         for (int i = 1; i <= 4; i++) {
//           if (dayData[i] != '00:00') {
//             presentPunchCount++;
//           }
//         }
//
//         // Calculate missed punches
//
//         if (!_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           int missedPunchesInDay = 4 - presentPunchCount;
//
//           // Add the missed punches to the overall count
//           missedPunch += missedPunchesInDay;
//         }
//
//         if (presentPunchCount > 0 &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           if ((dayData[1]) == '00:00' || (dayData[2]) == '00:00') {
//             noReasonHalf++;
//           }
//           if ((dayData[3]) == '00:00' || (dayData[4]) == '00:00') {
//             noReasonHalf++;
//           }
//         }
//
//         // Calculate missed full punches
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           missedFullPunch++;
//         }
//
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           noReasonFull++;
//         }
//       }
//
//       if (overtimePayOrNot && dayData[5] != '00:00' && dayData[6] != '00:00') {
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isBefore(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] = startOvertime;
//         }
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isAfter(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] =
//               roundTimeToNearestInterval((dayData[5]), overTimeCountPer);
//         }
//         Duration overtime = timeDifferenceDay(dayData[5], dayData[6]);
//
//         print('overtime $overtime');
//
//         // Calculate the number of complete increments of overtime
//         int fullThresholds = overTimeCountPer != null && overTimeCountPer > 0
//             ? (overtime?.inMinutes ?? 0) ~/ overTimeCountPer
//             : 0;
//         Duration countedOvertime =
//             Duration(minutes: fullThresholds * overTimeCountPer);
//
//         if (countedOvertime > Duration.zero) {
//           totalOvertime += countedOvertime;
//
//           if (!_isGeneralDay(date)) {
//             if (_isHoliday(date)) {
//               // Add to holiday overtime if it's a holiday
//               holyDayOverTime += countedOvertime;
//             } else if (_isWeekend(date)) {
//               // Add to weekend overtime if it's a weekend
//               weekendOverTime += countedOvertime;
//             } else {
//               // Otherwise, add to normal overtime
//               normalOverTime += countedOvertime;
//             }
//           } else {
//             normalOverTime += countedOvertime;
//           }
//         }
//
//         //totalOvertimePay += overtimePayForDay;
//       }
//
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isSickDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//
//         sickReaduceSalary += 1;
//       }
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isOtherDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//         othersReaduceSalary += 1;
//       }
//
//       //dbHelper.deleteReplaceDay(widget.empID);
//
//       ///for replace day
//       if (!overtimePayOrNot &&
//           dayData[1] != '00:00' &&
//           dayData[4] != '00:00' &&
//           (_isHoliday(date) || _isWeekend(date)) &&
//           !_isGeneralDay(date)) {
//         // If overtimeRateOfUser is 0 and valid times are present, and specific conditions are met, add to replacement table
//         dbHelper.insertReplaceDay(widget.empID, date.toString());
//         continue; // Skip further processing for this entry
//       }
//     }
//
//     TotalnormalOverTime = normalOverTime;
//
//     TotalweekendOverTime = Weekgroup1 + Weekgroup2 + weekendOverTime;
//     TotalholyDayOverTime = Holidaygroup1 + Holidaygroup2 + holyDayOverTime;
//
//     for (var rule in activeRules) {
//       switch (rule['ruleId']) {
//         case '5': // 'Late Come Go Later' rule
//           lateCount = 0;
//           totalLatenessHours = 0;
//
//           int percent = (minuteLate != 0) ? goAfterMinute ~/ minuteLate : 0;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 (!_isHoliday(date) || _isGeneralDay(date)) &&
//                 (!_isWeekend(date) || _isGeneralDay(date))) {
//               // Parse start AM, start PM, and end work times
//               DateTime startWorkAM = DateFormat('HH:mm').parse(dayData[1]);
//               DateTime startWorkPM = DateFormat('HH:mm').parse(dayData[3]);
//               DateTime endWorkTime = DateFormat('HH:mm').parse(dayData[4]);
//
//               // Fixed start and end times (assuming fixedStartAM and lastLatePMTime are 'HH:mm' format)
//               DateTime fixedStartAM =
//                   DateFormat('HH:mm').parse(lastLateTime); // AM start time
//               DateTime fixedStartPM =
//                   DateFormat('HH:mm').parse(lastLatePMTime); // PM start time
//               DateTime fixedEndTime =
//                   DateFormat('HH:mm').parse(endPMTime); // Official end time
//
//               // Initialize late minutes for both sessions
//               int totalMinutesLateAM = 0;
//               int totalMinutesLatePM = 0;
//
//               // Check lateness for AM session
//               if (startWorkAM.isAfter(fixedStartAM)) {
//                 totalMinutesLateAM =
//                     startWorkAM.difference(fixedStartAM).inMinutes;
//               }
//
//               // Check lateness for PM session
//               if (startWorkPM.isAfter(fixedStartPM)) {
//                 totalMinutesLatePM =
//                     startWorkPM.difference(fixedStartPM).inMinutes;
//               }
//
//               // If there is no lateness in both AM and PM, skip further checks
//               if (totalMinutesLateAM == 0 && totalMinutesLatePM == 0) {
//                 continue; // Skip to the next dayData if not late
//               }
//
//               // Total lateness (AM + PM)
//               int totalMinutesLate = totalMinutesLateAM + totalMinutesLatePM;
//
//               // Adjust end work time based on lateness and the percentage rule
//               DateTime adjustedEndWorkTime = fixedEndTime
//                   .add(Duration(minutes: totalMinutesLate * percent));
//
//               // Convert end work time and adjusted end time to TimeOfDay for comparison
//               TimeOfDay timeOfDay1 =
//                   TimeOfDay(hour: endWorkTime.hour, minute: endWorkTime.minute);
//               TimeOfDay timeOfDay2 = TimeOfDay(
//                   hour: adjustedEndWorkTime.hour,
//                   minute: adjustedEndWorkTime.minute);
//
//               // Check if the employee is late based on adjusted end time
//               bool isLate = timeOfDay1.hour < timeOfDay2.hour ||
//                   (timeOfDay1.hour == timeOfDay2.hour &&
//                       timeOfDay1.minute < timeOfDay2.minute);
//
//               // If late, increase late count and add to total lateness hours
//               if (isLate) {
//                 // Increment late count based on AM and PM lateness
//                 if (totalMinutesLateAM > 0) {
//                   lateCount++;
//                 }
//                 if (totalMinutesLatePM > 0) {
//                   lateCount++;
//                 }
//
//                 // Add lateness to total lateness hours (in minutes)
//                 totalLatenessHours +=
//                     (adjustedEndWorkTime.difference(endWorkTime).inMinutes)
//                         .abs();
//               }
//             }
//           }
//
//           break;
//
//         case '6':
//           double percent = (lateTimeForCastOverTime != 0)
//               ? castTimeForLateTime / lateTimeForCastOverTime
//               : 0;
//           var time = totalLatenessHours * percent;
//
//           // Ensure no NaN or Infinity value before using
//           if (time.isNaN || time.isInfinite) {
//             time = 0.0;
//           }
//
//           for (int i = 0; i < dailyLateMinutes.length; i++) {
//             double lateness = dailyLateMinutes[i] * percent;
//
//             // Ensure no NaN or Infinity value for lateness
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             // Apply holy day overtime
//             if (TotalholyDayOverTime > Duration.zero && lateness > 0) {
//               if (TotalholyDayOverTime.inMinutes > lateness) {
//                 TotalholyDayOverTime = Duration(
//                     minutes:
//                         (TotalholyDayOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalholyDayOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalholyDayOverTime = Duration.zero;
//               }
//               TotalholyDayOverTime =
//                   roundOvertime(TotalholyDayOverTime, overTimeCountPer);
//             }
//
//             // Apply weekend overtime
//             if (lateness > 0 && TotalweekendOverTime > Duration.zero) {
//               if (TotalweekendOverTime.inMinutes > lateness) {
//                 TotalweekendOverTime = Duration(
//                     minutes:
//                         (TotalweekendOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalweekendOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalweekendOverTime = Duration.zero;
//               }
//               TotalweekendOverTime =
//                   roundOvertime(TotalweekendOverTime, overTimeCountPer);
//             }
//
//             // Apply normal overtime
//             if (lateness > 0 && TotalnormalOverTime > Duration.zero) {
//               if (TotalnormalOverTime.inMinutes > lateness) {
//                 TotalnormalOverTime = Duration(
//                     minutes:
//                         (TotalnormalOverTime.inMinutes - lateness).toInt());
//                 totalLatenessHours = 0;
//                 lateness = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalnormalOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalnormalOverTime = Duration.zero;
//               }
//               TotalnormalOverTime =
//                   roundOvertime(TotalnormalOverTime, overTimeCountPer);
//             }
//
//             // Ensure valid lateness value before assigning to array
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             dailyLateMinutes[i] = lateness.toInt(); // Safe conversion to Int
//           }
//
//           // If dailyLateMinutes is empty, assign 0.0 for time
//           if (dailyLateMinutes.isNotEmpty) {
//             time = (dailyLateMinutes.reduce((a, b) => a + b)).toDouble();
//           } else {
//             time = 0.0;
//           }
//           break;
//
//         case '13':
//           var deductionValue = basicSalaryWithLeaveDeductions(monthlySalary,
//               workingDaysInMonth, leaveDay, noReasonFull, noReasonHalf);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '14': // pieceRatePayWithLeaveImpact
//
//           var deductionValue =
//               pieceRatePayWithLeaveImpact(unitProduce, unitRate);
//           standardPay = deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '15': // calculateLateAttendancePenalty
//
//           var deductionValue =
//               calculateLateAttendancePenalty(latePenalty, lateCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '16': // calculateEarlyDepartureDeduction
//
//           var deductionValue = calculateEarlyDepartureDeduction(
//               earlyPenalty, earlyDepartureCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '17': // 'Half or full days'
//           var daySalary = monthlySalary / workingDaysInMonth;
//           var deductHalf = daySalary / 2;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[1]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime = DateFormat('hh:mm').parse(lastLateTime);
//
//               if (startWorkTime.isAfter((fixedStartTime)) &&
//                   !_isHoliday(date) &&
//                   !_isWeekend(date)) {
//                 deduction += deductHalf;
//               }
//             } else if (dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 !_isHoliday(date) &&
//                 !_isWeekend(date)) {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[3]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime =
//                   DateFormat('hh:mm').parse(lastLatePMTime);
//
//               if (startWorkTime.isAfter(fixedStartTime)) {
//                 deduction += daySalary;
//               }
//             }
//           }
//
//           break;
//
//         case '18': // calculateLatenessDeduction
//           var rate = hourlyRateForLate / hourlyLateTime;
//
//           var deductionValue =
//               calculateLatenessDeduction(rate, totalLatenessHours / 60);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '19': // applyNoTolerancePolicy
//           var deductionValue = applyNoTolerancePolicy(
//               graceTime, totalLatenessHours, fixedPenalty);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '20': // calculateIncrementalLatenessPenalty
//           var deductionValue =
//               calculateIncrementalLatenessPenalty(lateCount, incrementalRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '21': // calculateShiftLateness
//           var deductionValue =
//               calculateShiftLateness(shift, lateCount, dayRate, nightRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//
//           break;
//
//         case '22':
//           var deductionValue = calculateMissPunchDeduction(
//               castPerMissPunch, missedPunch, missedPunchAcceptance);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         //case '23':
//         // double amount = 0;
//         // if (castPerMissAmount == 0) {
//         //   var daySalary = monthlySalary / workingDaysInMonth;
//         //   amount = daySalary * deductForOneDay;
//         // } else {
//         //   amount = castPerMissAmount;
//         // }
//         //
//         // var deductionValue = calculateMissedFullDayDeduction(missedFullPunch, amount);
//         // deduction += deductionValue.isNaN ? 0 : deductionValue;
//         // break;
//       }
//     }
//
//     holidayOvertimeRate = (normalOvertimeRate > 0 && holidayOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : holidayOvertimeRate;
//     weekendOvertimeRate = (normalOvertimeRate > 0 && weekendOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : weekendOvertimeRate;
//
//     print('normalOverTime $normalOverTime');
//     print('holyDayOverTime $holyDayOverTime');
//     print('weekendOverTime $weekendOverTime');
//
//     setState(() {
//       double xxx = sickReaduceSalary *
//           sickLeaveCostDay *
//           (monthlySalary / workingDaysInMonth);
//       double yyy = sickReaduceSalary * sickLeaveCost;
//
//       double aaa = othersReaduceSalary *
//           otherLeaveCostDay *
//           (monthlySalary / workingDaysInMonth);
//       double bbb = othersReaduceSalary * otherLeaveCost;
//
//       standardPay = monthlySalary - deduction - xxx - yyy - aaa - bbb;
//
//       overtimePay = ((TotalnormalOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               normalOvertimeRate) +
//           ((TotalholyDayOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               holidayOvertimeRate) +
//           ((TotalweekendOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               weekendOvertimeRate);
//
//       if (!overtimePayOrNot) {
//         overtimePay = 0;
//       }
//       savePay();
//     });
//   }
//
//   void _calculatePayWeekly(List<Map<String, dynamic>> activeRules,
//       double overtimeRateOfUser, double monthlySalary, String weekStartDay) {
//     int sickReaduceSalary = 0;
//     int othersReaduceSalary = 0;
//     Duration Weekgroup1 = Duration.zero;
//     Duration Weekgroup2 = Duration.zero;
//     Duration Holidaygroup1 = Duration.zero;
//     Duration Holidaygroup2 = Duration.zero;
//
//     if (valuesList.isEmpty) {
//       return;
//     }
//
//     DateTime start = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.first[0]));
//     DateTime end = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.last[0]));
//
//     dbHelper.deleteReplaceDayByTime(
//         widget.empID, start.toString(), end.toString());
//
//     for (var dayData in valuesList) {
//       DateTime date = DateTime(
//           currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//       bool hasPunchDocument = _selectedPunchDocument.contains(date);
//       bool hasCutSalary = false;
//
//       for (var document in _selectMissPunchDocuments) {
//         final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
//         String formattedDate = dateFormatter.format(date);
//
//         if (document['date'] == formattedDate &&
//             document['CutSalary'] == 'Yes') {
//           hasCutSalary = true;
//           break;
//         }
//       }
//
//       if (((_isWeekend(date) || (_isHoliday(date))) && !_isGeneralDay(date))) {
//         // Adjust dayData based on start and end times
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isBefore(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] = startAMTime;
//         }
//
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isAfter(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] =
//               roundTimeToNearestInterval((dayData[1]), overTimeCountPer);
//         }
//
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isAfter(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] = endAMTime;
//         }
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isBefore(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] =
//               roundTimeDownToNearestInterval((dayData[2]), overTimeCountPer);
//         }
//         //roundTimeDownToNearestInterval
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isBefore(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] = startPMTime;
//         }
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isAfter(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] =
//               roundTimeToNearestInterval((dayData[3]), overTimeCountPer);
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isAfter(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] = endPMTime;
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isBefore(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] =
//               roundTimeDownToNearestInterval((dayData[4]), overTimeCountPer);
//         }
//
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isWeekend(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isHoliday(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//       } else {
//         if (dayData[1] != '00:00' &&
//             isLate(dayData[1], parseTimeString(lastLateTime))) {
//           lateCount++;
//
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes);
//
//           print('dailyLateMinutes $dailyLateMinutes');
//
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes;
//         }
//
//         if (dayData[3] != '00:00' &&
//             isLate(dayData[3], parseTimeString(lastLatePMTime))) {
//           lateCount++;
//
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLatePMTime), dayData[3])
//                   .inMinutes);
//
//           print('dailyLateMinutes $dailyLateMinutes');
//
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLatePMTime), dayData[3])
//                   .inMinutes;
//         }
//
//         if (dayData[2] != '00:00' && isEarlyDeparture(dayData[2], endAMTime)) {
//           earlyDepartureCount++;
//         }
//
//         if (dayData[4] != '00:00' &&
//             isEarlyDeparture(dayData[4], (parseTimeString(endPMTime)))) {
//           earlyDepartureCount++;
//         }
//
//         /// miss punch logic
//         int presentPunchCount = 0;
//
//         for (int i = 1; i <= 4; i++) {
//           if (dayData[i] != '00:00') {
//             presentPunchCount++;
//           }
//         }
//
//         // Calculate missed punches
//
//         if (!_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           int missedPunchesInDay = 4 - presentPunchCount;
//
//           // Add the missed punches to the overall count
//           missedPunch += missedPunchesInDay;
//
//           print('missedPunch $missedPunch');
//         }
//
//         if (presentPunchCount > 0 &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           if ((dayData[1]) == '00:00' || (dayData[2]) == '00:00') {
//             noReasonHalf++;
//           }
//           if ((dayData[3]) == '00:00' || (dayData[4]) == '00:00') {
//             noReasonHalf++;
//           }
//         }
//
//         // Calculate missed full punches
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           missedFullPunch++;
//         }
//
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           noReasonFull++;
//         }
//       }
//
//       // Overtime calculation using dayData[5] (in) and dayData[6] (out)
//
//       if (overtimePayOrNot && dayData[5] != '00:00' && dayData[6] != '00:00') {
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isBefore(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] = startOvertime;
//         }
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isAfter(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] =
//               roundTimeToNearestInterval((dayData[5]), overTimeCountPer);
//         }
//         Duration overtime = timeDifferenceDay(dayData[5], dayData[6]);
//
//         // Calculate the number of complete increments of overtime
//         int fullThresholds = overTimeCountPer != null && overTimeCountPer > 0
//             ? (overtime?.inMinutes ?? 0) ~/ overTimeCountPer
//             : 0;
//         Duration countedOvertime =
//             Duration(minutes: fullThresholds * overTimeCountPer);
//
//         if (countedOvertime > Duration.zero) {
//           totalOvertime += countedOvertime;
//
//           if (!_isGeneralDay(date)) {
//             if (_isHoliday(date)) {
//               // Add to holiday overtime if it's a holiday
//               holyDayOverTime += countedOvertime;
//             } else if (_isWeekend(date)) {
//               // Add to weekend overtime if it's a weekend
//               weekendOverTime += countedOvertime;
//             } else {
//               // Otherwise, add to normal overtime
//               normalOverTime += countedOvertime;
//             }
//           } else {
//             normalOverTime += countedOvertime;
//           }
//         }
//       }
//
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isSickDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//
//         sickReaduceSalary += 1;
//       }
//
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isOtherDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//         othersReaduceSalary += 1;
//       }
//
//       ///for replace day
//       if (!overtimePayOrNot &&
//           dayData[1] != '00:00' &&
//           dayData[4] != '00:00' &&
//           (_isHoliday(date) || _isWeekend(date)) &&
//           !_isGeneralDay(date)) {
//         // If overtimeRateOfUser is 0 and valid times are present, and specific conditions are met, add to replacement table
//         dbHelper.insertReplaceDay(widget.empID, date.toString());
//         continue; // Skip further processing for this entry
//       }
//     }
//
//     TotalnormalOverTime = normalOverTime;
//
//     TotalweekendOverTime = Weekgroup1 + Weekgroup2 + weekendOverTime;
//     TotalholyDayOverTime = Holidaygroup1 + Holidaygroup2 + holyDayOverTime;
//
//     for (var rule in activeRules) {
//       switch (rule['ruleId']) {
//         case '5': // 'Late Come Go Later' rule
//           lateCount = 0;
//           totalLatenessHours = 0;
//
//           int percent = (minuteLate != 0) ? goAfterMinute ~/ minuteLate : 0;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 (!_isHoliday(date) || _isGeneralDay(date)) &&
//                 (!_isWeekend(date) || _isGeneralDay(date))) {
//               // Parse start AM, start PM, and end work times
//               DateTime startWorkAM = DateFormat('HH:mm').parse(dayData[1]);
//               DateTime startWorkPM = DateFormat('HH:mm').parse(dayData[3]);
//               DateTime endWorkTime = DateFormat('HH:mm').parse(dayData[4]);
//
//               // Fixed start and end times (assuming fixedStartAM and lastLatePMTime are 'HH:mm' format)
//               DateTime fixedStartAM =
//                   DateFormat('HH:mm').parse(lastLateTime); // AM start time
//               DateTime fixedStartPM =
//                   DateFormat('HH:mm').parse(lastLatePMTime); // PM start time
//               DateTime fixedEndTime =
//                   DateFormat('HH:mm').parse(endPMTime); // Official end time
//
//               // Initialize late minutes for both sessions
//               int totalMinutesLateAM = 0;
//               int totalMinutesLatePM = 0;
//
//               // Check lateness for AM session
//               if (startWorkAM.isAfter(fixedStartAM)) {
//                 totalMinutesLateAM =
//                     startWorkAM.difference(fixedStartAM).inMinutes;
//               }
//
//               // Check lateness for PM session
//               if (startWorkPM.isAfter(fixedStartPM)) {
//                 totalMinutesLatePM =
//                     startWorkPM.difference(fixedStartPM).inMinutes;
//               }
//
//               // If there is no lateness in both AM and PM, skip further checks
//               if (totalMinutesLateAM == 0 && totalMinutesLatePM == 0) {
//                 continue; // Skip to the next dayData if not late
//               }
//
//               // Total lateness (AM + PM)
//               int totalMinutesLate = totalMinutesLateAM + totalMinutesLatePM;
//
//               // Adjust end work time based on lateness and the percentage rule
//               DateTime adjustedEndWorkTime = fixedEndTime
//                   .add(Duration(minutes: totalMinutesLate * percent));
//
//               // Convert end work time and adjusted end time to TimeOfDay for comparison
//               TimeOfDay timeOfDay1 =
//                   TimeOfDay(hour: endWorkTime.hour, minute: endWorkTime.minute);
//               TimeOfDay timeOfDay2 = TimeOfDay(
//                   hour: adjustedEndWorkTime.hour,
//                   minute: adjustedEndWorkTime.minute);
//
//               // Check if the employee is late based on adjusted end time
//               bool isLate = timeOfDay1.hour < timeOfDay2.hour ||
//                   (timeOfDay1.hour == timeOfDay2.hour &&
//                       timeOfDay1.minute < timeOfDay2.minute);
//
//               // If late, increase late count and add to total lateness hours
//               if (isLate) {
//                 // Increment late count based on AM and PM lateness
//                 if (totalMinutesLateAM > 0) {
//                   lateCount++;
//                 }
//                 if (totalMinutesLatePM > 0) {
//                   lateCount++;
//                 }
//
//                 // Add lateness to total lateness hours (in minutes)
//                 totalLatenessHours +=
//                     (adjustedEndWorkTime.difference(endWorkTime).inMinutes)
//                         .abs();
//               }
//             }
//           }
//
//           break;
//
//         case '6':
//           double percent = (lateTimeForCastOverTime != 0)
//               ? castTimeForLateTime / lateTimeForCastOverTime
//               : 0;
//           var time = totalLatenessHours * percent;
//
//           // Ensure no NaN or Infinity value before using
//           if (time.isNaN || time.isInfinite) {
//             time = 0.0;
//           }
//
//           for (int i = 0; i < dailyLateMinutes.length; i++) {
//             double lateness = dailyLateMinutes[i] * percent;
//
//             // Ensure no NaN or Infinity value for lateness
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             // Apply holy day overtime
//             if (TotalholyDayOverTime > Duration.zero && lateness > 0) {
//               if (TotalholyDayOverTime.inMinutes > lateness) {
//                 TotalholyDayOverTime = Duration(
//                     minutes:
//                         (TotalholyDayOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalholyDayOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalholyDayOverTime = Duration.zero;
//               }
//               TotalholyDayOverTime =
//                   roundOvertime(TotalholyDayOverTime, overTimeCountPer);
//             }
//
//             // Apply weekend overtime
//             if (lateness > 0 && TotalweekendOverTime > Duration.zero) {
//               if (TotalweekendOverTime.inMinutes > lateness) {
//                 TotalweekendOverTime = Duration(
//                     minutes:
//                         (TotalweekendOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalweekendOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalweekendOverTime = Duration.zero;
//               }
//               TotalweekendOverTime =
//                   roundOvertime(TotalweekendOverTime, overTimeCountPer);
//             }
//
//             // Apply normal overtime
//             if (lateness > 0 && TotalnormalOverTime > Duration.zero) {
//               if (TotalnormalOverTime.inMinutes > lateness) {
//                 TotalnormalOverTime = Duration(
//                     minutes:
//                         (TotalnormalOverTime.inMinutes - lateness).toInt());
//                 totalLatenessHours = 0;
//                 lateness = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalnormalOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalnormalOverTime = Duration.zero;
//               }
//               TotalnormalOverTime =
//                   roundOvertime(TotalnormalOverTime, overTimeCountPer);
//             }
//
//             // Ensure valid lateness value before assigning to array
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             dailyLateMinutes[i] = lateness.toInt(); // Safe conversion to Int
//           }
//
//           // If dailyLateMinutes is empty, assign 0.0 for time
//           if (dailyLateMinutes.isNotEmpty) {
//             time = (dailyLateMinutes.reduce((a, b) => a + b)).toDouble();
//           } else {
//             time = 0.0;
//           }
//           break;
//
//         case '13':
//           var deductionValue = basicSalaryWithLeaveDeductions(monthlySalary,
//               workingDaysInWeek, leaveDay, noReasonFull, noReasonHalf);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '14': // pieceRatePayWithLeaveImpact
//
//           var deductionValue =
//               pieceRatePayWithLeaveImpact(unitProduce, unitRate);
//           standardPay = deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '15': // calculateLateAttendancePenalty
//
//           var deductionValue =
//               calculateLateAttendancePenalty(latePenalty, lateCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '16': // calculateEarlyDepartureDeduction
//
//           var deductionValue = calculateEarlyDepartureDeduction(
//               earlyPenalty, earlyDepartureCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '17': // 'Half or full days'
//           var daySalary = monthlySalary / workingDaysInWeek;
//           var deductHalf = daySalary / 2;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[1]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime = DateFormat('hh:mm').parse(lastLateTime);
//
//               if (startWorkTime.isAfter((fixedStartTime)) &&
//                   !_isHoliday(date) &&
//                   !_isWeekend(date)) {
//                 deduction += deductHalf;
//               }
//             } else if (dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 !_isHoliday(date) &&
//                 !_isWeekend(date)) {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[3]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime =
//                   DateFormat('hh:mm').parse(lastLatePMTime);
//
//               if (startWorkTime.isAfter(fixedStartTime)) {
//                 deduction += daySalary;
//               }
//             }
//           }
//
//           break;
//
//         case '18': // calculateLatenessDeduction
//           var rate = hourlyRateForLate / hourlyLateTime;
//
//           var deductionValue =
//               calculateLatenessDeduction(rate, totalLatenessHours / 60);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '19': // applyNoTolerancePolicy
//           var deductionValue = applyNoTolerancePolicy(
//               graceTime, totalLatenessHours, fixedPenalty);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '20': // calculateIncrementalLatenessPenalty
//           var deductionValue =
//               calculateIncrementalLatenessPenalty(lateCount, incrementalRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '21': // calculateShiftLateness
//           var deductionValue =
//               calculateShiftLateness(shift, lateCount, dayRate, nightRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//
//           break;
//
//         case '22':
//           var deductionValue = calculateMissPunchDeduction(
//               castPerMissPunch, missedPunch, missedPunchAcceptance);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//       }
//     }
//
//     holidayOvertimeRate = (normalOvertimeRate > 0 && holidayOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : holidayOvertimeRate;
//     weekendOvertimeRate = (normalOvertimeRate > 0 && weekendOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : weekendOvertimeRate;
//
//     setState(() {
//       double xxx = sickReaduceSalary *
//           sickLeaveCostDay *
//           (monthlySalary / workingDaysInWeek);
//       double yyy = sickReaduceSalary * sickLeaveCost;
//
//       double aaa = othersReaduceSalary *
//           otherLeaveCostDay *
//           (monthlySalary / workingDaysInWeek);
//       double bbb = othersReaduceSalary * otherLeaveCost;
//
//       standardPay = monthlySalary - deduction - xxx - yyy - aaa - bbb;
//
//       overtimePay = ((TotalnormalOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               normalOvertimeRate) +
//           ((TotalholyDayOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               holidayOvertimeRate) +
//           ((TotalweekendOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               weekendOvertimeRate);
//
//       if (!overtimePayOrNot) {
//         overtimePay = 0;
//       }
//
//       savePay();
//     });
//   }
//
//   void _calculatePayHourly(double overtimeRate, double monthlySalary) {
//     double totalHoursWorked = 0;
//
//     for (var dayData in valuesList) {
//       // Assuming dayData contains time in format 'HH:mm'
//       String startAM = dayData[1];
//       String endAM = dayData[2];
//       String startPM = dayData[3];
//       String endPM = dayData[4];
//       String startOver = dayData[5];
//       String endOver = dayData[6];
//
//       Duration amShift = calculateShiftDuration(startAM, endAM);
//       Duration pmShift = calculateShiftDuration(startPM, endPM);
//       Duration overShift = calculateShiftDuration(startOver, endOver);
//
//       // Add hours if the duration meets or exceeds the specified count
//       totalHoursWorked += _getValidHours(amShift) +
//           _getValidHours(pmShift) +
//           _getValidHours(overShift);
//     }
//
//     double totalPay = totalHoursWorked * monthlySalary;
//
//     savePay();
//
//     setState(() {
//       standardPay = totalPay;
//       overtimePay = 0; // No overtime calculation in this version
//     });
//   }
//
//   void _calculatePaySemiMonthly(List<Map<String, dynamic>> activeRules,
//       double overtimeRateOfUser, double monthlySalary) {
//     int sickReaduceSalary = 0;
//     int othersReaduceSalary = 0;
//     Duration Weekgroup1 = Duration.zero;
//     Duration Weekgroup2 = Duration.zero;
//     Duration Holidaygroup1 = Duration.zero;
//     Duration Holidaygroup2 = Duration.zero;
//
//     if (valuesList.isEmpty) {
//       return;
//     }
//
//     DateTime start = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.first[0]));
//     DateTime end = DateTime(
//         currentMonth.year, currentMonth.month, int.parse(valuesList.last[0]));
//
//     dbHelper.deleteReplaceDayByTime(
//         widget.empID, start.toString(), end.toString());
//
//     for (var dayData in valuesList) {
//       DateTime date = DateTime(
//           currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//       bool hasPunchDocument = _selectedPunchDocument.contains(date);
//       bool hasCutSalary = false;
//
//       for (var document in _selectMissPunchDocuments) {
//         final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
//         String formattedDate = dateFormatter.format(date);
//
//         if (document['date'] == formattedDate &&
//             document['CutSalary'] == 'Yes') {
//           hasCutSalary = true;
//           break;
//         }
//       }
//
//       if (((_isWeekend(date) || (_isHoliday(date))) && !_isGeneralDay(date))) {
//         // Adjust dayData based on start and end times
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isBefore(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] = startAMTime;
//         }
//
//         if (dayData[1] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[1]))
//                 .isAfter(DateFormat('HH:mm').parse(startAMTime))) {
//           dayData[1] =
//               roundTimeToNearestInterval((dayData[1]), overTimeCountPer);
//         }
//
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isAfter(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] = endAMTime;
//         }
//         if (dayData[2] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[2]))
//                 .isBefore(DateFormat('HH:mm').parse(endAMTime))) {
//           dayData[2] =
//               roundTimeDownToNearestInterval((dayData[2]), overTimeCountPer);
//         }
//         //roundTimeDownToNearestInterval
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isBefore(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] = startPMTime;
//         }
//         if (dayData[3] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[3]))
//                 .isAfter(DateFormat('HH:mm').parse(startPMTime))) {
//           dayData[3] =
//               roundTimeToNearestInterval((dayData[3]), overTimeCountPer);
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isAfter(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] = endPMTime;
//         }
//         if (dayData[4] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[4]))
//                 .isBefore(DateFormat('HH:mm').parse(endPMTime))) {
//           dayData[4] =
//               roundTimeDownToNearestInterval((dayData[4]), overTimeCountPer);
//         }
//
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isWeekend(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Weekgroup1 = Weekgroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Weekgroup2 = Weekgroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//         if (overtimePayOrNot &&
//             (dayData[1] != '00:00' ||
//                 dayData[2] != '00:00' ||
//                 dayData[3] != '00:00' ||
//                 dayData[4] != '00:00') &&
//             _isHoliday(date)) {
//           if (dayData[1] == '00:00' &&
//               dayData[2] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startAMTime), (dayData[2]));
//           } else if (dayData[1] != '00:00' &&
//               dayData[2] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound(
//                     (dayData[1]), parseTimeString(endAMTime));
//           } else if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//             Holidaygroup1 = Holidaygroup1 +
//                 timeDifferenceWithRound((dayData[1]), (dayData[2]));
//           }
//
//           if (dayData[3] == '00:00' &&
//               dayData[4] != '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     parseTimeString(startPMTime), (dayData[4]));
//           } else if (dayData[3] != '00:00' &&
//               dayData[4] == '00:00' &&
//               hasPunchDocument) {
//             if (hasCutSalary) {
//               missedPunch++;
//             }
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound(
//                     (dayData[3]), parseTimeString(endPMTime));
//           } else if (dayData[3] != '00:00' && dayData[4] != '00:00') {
//             Holidaygroup2 = Holidaygroup2 +
//                 timeDifferenceWithRound((dayData[3]), (dayData[4]));
//           }
//         }
//       } else {
//         if (dayData[1] != '00:00' &&
//             isLate(dayData[1], parseTimeString(lastLateTime))) {
//           lateCount++;
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes);
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLateTime), dayData[1])
//                   .inMinutes;
//         }
//
//         if (dayData[3] != '00:00' &&
//             isLate(dayData[3], parseTimeString(lastLatePMTime))) {
//           lateCount++;
//           dailyLateMinutes.add(
//               timeDifference(parseTimeString(lastLatePMTime), dayData[3])
//                   .inMinutes);
//           totalLatenessHours +=
//               timeDifference(parseTimeString(lastLatePMTime), dayData[3])
//                   .inMinutes;
//         }
//
//         if (dayData[2] != '00:00' && isEarlyDeparture(dayData[2], endAMTime)) {
//           earlyDepartureCount++;
//         }
//
//         if (dayData[4] != '00:00' &&
//             isEarlyDeparture(dayData[4], (parseTimeString(endPMTime)))) {
//           earlyDepartureCount++;
//         }
//
//         int presentPunchCount = 0;
//
//         for (int i = 1; i <= 4; i++) {
//           if (dayData[i] != '00:00') {
//             presentPunchCount++;
//           }
//         }
//
//         // Check if there are missed punches and calculate missed half day
//         if (!_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           // Calculate the number of missed punches in a day
//           int missedPunchesInDay = 4 - presentPunchCount;
//
//           // Add the missed punches to the overall count
//           missedPunch += missedPunchesInDay;
//         }
//
//         if (presentPunchCount > 0 &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           //noReasonHalf++;
//
//           if ((dayData[1]) == '00:00' || (dayData[2]) == '00:00') {
//             noReasonHalf++;
//           }
//           if ((dayData[3]) == '00:00' || (dayData[4]) == '00:00') {
//             noReasonHalf++;
//           }
//         }
//
//         // Calculate missed full punches
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             hasPunchDocument &&
//             hasCutSalary) {
//           missedFullPunch++;
//         }
//         if ((dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] == '00:00' &&
//                 dayData[4] == '00:00') &&
//             !_isPaternalDay(date) &&
//             !_isMaternalDay(date) &&
//             !_isMarriageDay(date) &&
//             !_isCompanyDay(date) &&
//             !hasPunchDocument) {
//           noReasonFull++;
//         }
//       }
//
//       // Overtime calculation using dayData[5] (in) and dayData[6] (out)
//
//       if (overtimePayOrNot && dayData[5] != '00:00' && dayData[6] != '00:00') {
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isBefore(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] = startOvertime;
//         }
//         if (dayData[5] != '00:00' &&
//             (DateFormat('HH:mm').parse(dayData[5]))
//                 .isAfter(DateFormat('HH:mm').parse(startOvertime))) {
//           dayData[5] =
//               roundTimeToNearestInterval((dayData[5]), overTimeCountPer);
//         }
//         Duration overtime = timeDifferenceDay(dayData[5], dayData[6]);
//
//         // Calculate the number of complete increments of overtime
//         int fullThresholds = overTimeCountPer != null && overTimeCountPer > 0
//             ? (overtime?.inMinutes ?? 0) ~/ overTimeCountPer
//             : 0;
//         Duration countedOvertime =
//             Duration(minutes: fullThresholds * overTimeCountPer);
//
//         if (countedOvertime > Duration.zero) {
//           totalOvertime += countedOvertime;
//
//           if (!_isGeneralDay(date)) {
//             if (_isHoliday(date)) {
//               // Add to holiday overtime if it's a holiday
//               holyDayOverTime += countedOvertime;
//             } else if (_isWeekend(date)) {
//               // Add to weekend overtime if it's a weekend
//               weekendOverTime += countedOvertime;
//             } else {
//               // Otherwise, add to normal overtime
//               normalOverTime += countedOvertime;
//             }
//           } else {
//             normalOverTime += countedOvertime;
//           }
//         }
//
//         //totalOvertimePay += overtimePayForDay;
//       }
//
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isSickDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//
//         sickReaduceSalary += 1;
//       }
//       if ((dayData[1] == '00:00' &&
//               dayData[2] == '00:00' &&
//               dayData[3] == '00:00' &&
//               dayData[4] == '00:00') &&
//           _isOtherDay(date)) {
//         if (missedFullPunch == 0) {
//         } else {
//           missedFullPunch -= 1;
//         }
//         othersReaduceSalary += 1;
//       }
//
//       // dbHelper.deleteReplaceDay(widget.empID);
//
//       ///for replace day
//       if (!overtimePayOrNot &&
//           dayData[1] != '00:00' &&
//           dayData[4] != '00:00' &&
//           (_isHoliday(date) || _isWeekend(date)) &&
//           !_isGeneralDay(date)) {
//         // If overtimeRateOfUser is 0 and valid times are present, and specific conditions are met, add to replacement table
//         dbHelper.insertReplaceDay(widget.empID, date.toString());
//         continue; // Skip further processing for this entry
//       }
//     }
//
//     TotalnormalOverTime = normalOverTime;
//
//     TotalweekendOverTime = Weekgroup1 + Weekgroup2 + weekendOverTime;
//     TotalholyDayOverTime = Holidaygroup1 + Holidaygroup2 + holyDayOverTime;
//
//     for (var rule in activeRules) {
//       switch (rule['ruleId']) {
//         case '5': // 'Late Come Go Later' rule
//           lateCount = 0;
//           totalLatenessHours = 0;
//
//           int percent = (minuteLate != 0) ? goAfterMinute ~/ minuteLate : 0;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 (!_isHoliday(date) || _isGeneralDay(date)) &&
//                 (!_isWeekend(date) || _isGeneralDay(date))) {
//               // Parse start AM, start PM, and end work times
//               DateTime startWorkAM = DateFormat('HH:mm').parse(dayData[1]);
//               DateTime startWorkPM = DateFormat('HH:mm').parse(dayData[3]);
//               DateTime endWorkTime = DateFormat('HH:mm').parse(dayData[4]);
//
//               // Fixed start and end times (assuming fixedStartAM and lastLatePMTime are 'HH:mm' format)
//               DateTime fixedStartAM =
//                   DateFormat('HH:mm').parse(lastLateTime); // AM start time
//               DateTime fixedStartPM =
//                   DateFormat('HH:mm').parse(lastLatePMTime); // PM start time
//               DateTime fixedEndTime =
//                   DateFormat('HH:mm').parse(endPMTime); // Official end time
//
//               // Initialize late minutes for both sessions
//               int totalMinutesLateAM = 0;
//               int totalMinutesLatePM = 0;
//
//               // Check lateness for AM session
//               if (startWorkAM.isAfter(fixedStartAM)) {
//                 totalMinutesLateAM =
//                     startWorkAM.difference(fixedStartAM).inMinutes;
//               }
//
//               // Check lateness for PM session
//               if (startWorkPM.isAfter(fixedStartPM)) {
//                 totalMinutesLatePM =
//                     startWorkPM.difference(fixedStartPM).inMinutes;
//               }
//
//               // If there is no lateness in both AM and PM, skip further checks
//               if (totalMinutesLateAM == 0 && totalMinutesLatePM == 0) {
//                 continue; // Skip to the next dayData if not late
//               }
//
//               // Total lateness (AM + PM)
//               int totalMinutesLate = totalMinutesLateAM + totalMinutesLatePM;
//
//               // Adjust end work time based on lateness and the percentage rule
//               DateTime adjustedEndWorkTime = fixedEndTime
//                   .add(Duration(minutes: totalMinutesLate * percent));
//
//               // Convert end work time and adjusted end time to TimeOfDay for comparison
//               TimeOfDay timeOfDay1 =
//                   TimeOfDay(hour: endWorkTime.hour, minute: endWorkTime.minute);
//               TimeOfDay timeOfDay2 = TimeOfDay(
//                   hour: adjustedEndWorkTime.hour,
//                   minute: adjustedEndWorkTime.minute);
//
//               // Check if the employee is late based on adjusted end time
//               bool isLate = timeOfDay1.hour < timeOfDay2.hour ||
//                   (timeOfDay1.hour == timeOfDay2.hour &&
//                       timeOfDay1.minute < timeOfDay2.minute);
//
//               // If late, increase late count and add to total lateness hours
//               if (isLate) {
//                 // Increment late count based on AM and PM lateness
//                 if (totalMinutesLateAM > 0) {
//                   lateCount++;
//                 }
//                 if (totalMinutesLatePM > 0) {
//                   lateCount++;
//                 }
//
//                 // Add lateness to total lateness hours (in minutes)
//                 totalLatenessHours +=
//                     (adjustedEndWorkTime.difference(endWorkTime).inMinutes)
//                         .abs();
//               }
//             }
//           }
//
//           break;
//
//         case '6':
//           double percent = (lateTimeForCastOverTime != 0)
//               ? castTimeForLateTime / lateTimeForCastOverTime
//               : 0;
//           var time = totalLatenessHours * percent;
//
//           // Ensure no NaN or Infinity value before using
//           if (time.isNaN || time.isInfinite) {
//             time = 0.0;
//           }
//
//           for (int i = 0; i < dailyLateMinutes.length; i++) {
//             double lateness = dailyLateMinutes[i] * percent;
//
//             // Ensure no NaN or Infinity value for lateness
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             // Apply holy day overtime
//             if (TotalholyDayOverTime > Duration.zero && lateness > 0) {
//               if (TotalholyDayOverTime.inMinutes > lateness) {
//                 TotalholyDayOverTime = Duration(
//                     minutes:
//                         (TotalholyDayOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalholyDayOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalholyDayOverTime = Duration.zero;
//               }
//               TotalholyDayOverTime =
//                   roundOvertime(TotalholyDayOverTime, overTimeCountPer);
//             }
//
//             // Apply weekend overtime
//             if (lateness > 0 && TotalweekendOverTime > Duration.zero) {
//               if (TotalweekendOverTime.inMinutes > lateness) {
//                 TotalweekendOverTime = Duration(
//                     minutes:
//                         (TotalweekendOverTime.inMinutes - lateness).toInt());
//                 lateness = 0;
//                 totalLatenessHours = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalweekendOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalweekendOverTime = Duration.zero;
//               }
//               TotalweekendOverTime =
//                   roundOvertime(TotalweekendOverTime, overTimeCountPer);
//             }
//
//             // Apply normal overtime
//             if (lateness > 0 && TotalnormalOverTime > Duration.zero) {
//               if (TotalnormalOverTime.inMinutes > lateness) {
//                 TotalnormalOverTime = Duration(
//                     minutes:
//                         (TotalnormalOverTime.inMinutes - lateness).toInt());
//                 totalLatenessHours = 0;
//                 lateness = 0;
//                 lateCount--;
//               } else {
//                 lateness -= TotalnormalOverTime.inMinutes;
//                 totalLatenessHours = lateness;
//                 TotalnormalOverTime = Duration.zero;
//               }
//               TotalnormalOverTime =
//                   roundOvertime(TotalnormalOverTime, overTimeCountPer);
//             }
//
//             // Ensure valid lateness value before assigning to array
//             if (lateness.isNaN || lateness.isInfinite) {
//               lateness = 0.0;
//             }
//
//             dailyLateMinutes[i] = lateness.toInt(); // Safe conversion to Int
//           }
//
//           // If dailyLateMinutes is empty, assign 0.0 for time
//           if (dailyLateMinutes.isNotEmpty) {
//             time = (dailyLateMinutes.reduce((a, b) => a + b)).toDouble();
//           } else {
//             time = 0.0;
//           }
//           break;
//
//         case '13':
//           var deductionValue = basicSalaryWithLeaveDeductions(monthlySalary,
//               workingDaysInSemiMonth, leaveDay, noReasonFull, noReasonHalf);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '14': // pieceRatePayWithLeaveImpact
//
//           var deductionValue =
//               pieceRatePayWithLeaveImpact(unitProduce, unitRate);
//           standardPay = deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '15': // calculateLateAttendancePenalty
//
//           var deductionValue =
//               calculateLateAttendancePenalty(latePenalty, lateCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '16': // calculateEarlyDepartureDeduction
//
//           var deductionValue = calculateEarlyDepartureDeduction(
//               earlyPenalty, earlyDepartureCount);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '17': // 'Half or full days'
//           var daySalary = monthlySalary / workingDaysInSemiMonth;
//           var deductHalf = daySalary / 2;
//
//           for (var dayData in valuesList) {
//             DateTime date = DateTime(
//                 currentMonth.year, currentMonth.month, int.parse(dayData[0]));
//
//             if (dayData[1] != '00:00' && dayData[2] != '00:00') {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[1]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime = DateFormat('hh:mm').parse(lastLateTime);
//
//               if (startWorkTime.isAfter((fixedStartTime)) &&
//                   !_isHoliday(date) &&
//                   !_isWeekend(date)) {
//                 deduction += deductHalf;
//               }
//             } else if (dayData[1] == '00:00' &&
//                 dayData[2] == '00:00' &&
//                 dayData[3] != '00:00' &&
//                 dayData[4] != '00:00' &&
//                 !_isHoliday(date) &&
//                 !_isWeekend(date)) {
//               DateTime startWorkTime = DateFormat('HH:mm').parse(dayData[3]);
//
//               // Fixed start time (assuming lastLateTime and endPMTime are in 'hh:mm a' format)
//               DateTime fixedStartTime =
//                   DateFormat('hh:mm').parse(lastLatePMTime);
//
//               if (startWorkTime.isAfter(fixedStartTime)) {
//                 deduction += daySalary;
//               }
//             }
//           }
//
//           break;
//
//         case '18': // calculateLatenessDeduction
//           var rate = hourlyRateForLate / hourlyLateTime;
//
//           var deductionValue =
//               calculateLatenessDeduction(rate, totalLatenessHours / 60);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '19': // applyNoTolerancePolicy
//           var deductionValue = applyNoTolerancePolicy(
//               graceTime, totalLatenessHours, fixedPenalty);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '20': // calculateIncrementalLatenessPenalty
//           var deductionValue =
//               calculateIncrementalLatenessPenalty(lateCount, incrementalRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//
//         case '21': // calculateShiftLateness
//           var deductionValue =
//               calculateShiftLateness(shift, lateCount, dayRate, nightRate);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//
//           break;
//
//         case '22':
//           var deductionValue = calculateMissPunchDeduction(
//               castPerMissPunch, missedPunch, missedPunchAcceptance);
//           deduction += deductionValue.isNaN ? 0 : deductionValue;
//           break;
//       }
//     }
//
//     holidayOvertimeRate = (normalOvertimeRate > 0 && holidayOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : holidayOvertimeRate;
//     weekendOvertimeRate = (normalOvertimeRate > 0 && weekendOvertimeRate == 0.0)
//         ? normalOvertimeRate
//         : weekendOvertimeRate;
//
//     setState(() {
//       double xxx = sickReaduceSalary *
//           sickLeaveCostDay *
//           (monthlySalary / workingDaysInSemiMonth);
//       double yyy = sickReaduceSalary * sickLeaveCost;
//
//       double aaa = othersReaduceSalary *
//           otherLeaveCostDay *
//           (monthlySalary / workingDaysInSemiMonth);
//       double bbb = othersReaduceSalary * otherLeaveCost;
//
//       standardPay = monthlySalary - deduction - xxx - yyy - aaa - bbb;
//
//       overtimePay = ((TotalnormalOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               normalOvertimeRate) +
//           ((TotalholyDayOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               holidayOvertimeRate) +
//           ((TotalweekendOverTime.inMinutes / 60) *
//               overtimeRateOfUser *
//               weekendOvertimeRate);
//
//       if (!overtimePayOrNot) {
//         overtimePay = 0;
//       }
//       savePay();
//     });
//   }
//
//   double _getValidHours(Duration shiftDuration) {
//     if (shiftDuration == Duration.zero) {
//       return 0.0;
//     }
//     int totalMinutes = shiftDuration.inMinutes;
//
//     int validMinutes =
//         (totalMinutes ~/ fixedWorkingDay.toInt()) * fixedWorkingDay.toInt();
//
//     return validMinutes / 60.0;
//   }
//
//   Duration timeDifferenceWithRound(String start, String end) {
//     // Split the time strings and convert them to integers
//     List<int> startParts = start.split(':').map(int.parse).toList();
//     List<int> endParts = end.split(':').map(int.parse).toList();
//
//     // Create DateTime objects for the start and end times
//     DateTime startTime = DateTime(2022, 1, 1, startParts[0], startParts[1]);
//     DateTime endTime = DateTime(2022, 1, 1, endParts[0], endParts[1]);
//
//     // Calculate the difference between the end and start times
//     Duration difference = endTime.difference(startTime);
//
//     // Apply the rounding logic based on overTimeCountPer
//     final roundedMinutes =
//         ((difference.inMinutes + overTimeCountPer ~/ 2) ~/ overTimeCountPer) *
//             overTimeCountPer;
//
//     // Return the rounded duration
//     return Duration(minutes: roundedMinutes);
//   }
//
//   Future<void> savePay() async {
//     final payDetails = {
//       'standardPay': standardPay.toStringAsFixed(2),
//       'empId': widget.empID,
//       'overtimePay': overtimePay.toStringAsFixed(2),
//       'grandTotalPay': (standardPay + overtimePay).toStringAsFixed(2),
//       'normalOvertime': formatDuration(TotalnormalOverTime),
//       'weekendOvertime': formatDuration(TotalweekendOverTime),
//       'holidayOvertime': formatDuration(TotalholyDayOverTime),
//       'lateCount': lateCount,
//       'earlyDepartureCount': earlyDepartureCount,
//       'totalLatenessHours': totalLatenessHours,
//       'missedPunch': missedPunch,
//       'noReasonFull': noReasonFull + noReasonHalf / 2,
//       'date': currentMonth.format(pattern: 'MM-yyyy'),
//     };
//
//     try {
//       await DatabaseHelper().insertOrUpdatePayDetails(payDetails);
//     } catch (e) {
//       print(e.toString());
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: DAppBar.appBar(
//           context, AppLocalizations.of(context)!.attendenceDisplay),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: Theme.of(context).primaryColor.withOpacity(0.05),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildNavButton(Icons.arrow_back_ios_new, () {
//                     setState(() {
//                       if (isMonthly) {
//                         currentMonth = currentMonth.subtract(months: 1);
//                       } else if (isSemiMonthly) {
//                         currentSemiIndex = (currentSemiIndex - 1)
//                             .clamp(0, (semiLength.length - 1));
//                       } else {
//                         currentWeekIndex = (currentWeekIndex - 1)
//                             .clamp(0, (weekLength.length - 1));
//                       }
//                       _updatePayPeriodState();
//                       _resetValues();
//                       setState(() {});
//                     });
//                   }),
//                   Expanded(
//                     child: ListTile(
//                       title: Center(
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: isMonthly
//                               ? _buildMonthlyTitles()
//                               : isSemiMonthly
//                                   ? _buildSemiTitles()
//                                   : _buildWeeklyTitles(),
//                         ),
//                       ),
//                     ),
//                   ),
//                   _buildNavButton(Icons.arrow_forward_ios, () {
//                     if (isMonthly) {
//                       currentMonth = currentMonth.add(months: 1);
//                     } else if (isSemiMonthly) {
//                       currentSemiIndex =
//                           (currentSemiIndex + 1).clamp(0, semiLength.length);
//                     } else {
//                       currentWeekIndex =
//                           (currentWeekIndex + 1).clamp(0, weekLength.length);
//                     }
//                     _updatePayPeriodState();
//                     _resetValues();
//                     setState(() {});
//                   }),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 10),
//             // Header Row
//             displayValuesList.isNotEmpty
//                 ? Padding(
//                     padding: REdgeInsets.all(8.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         const Text(
//                           '          ',
//                           style: TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.inTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.outTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.inTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.outTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.inTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                         Text(
//                           AppLocalizations.of(context)!.outTime,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 14),
//                           softWrap: true,
//                         ),
//                       ],
//                     ),
//                   )
//                 : Container(),
//             const SizedBox(height: 10),
//             // ListView
//             displayValuesList.isNotEmpty
//                 ? Expanded(
//                     child: ListView.builder(
//                       itemCount: displayValuesList.length,
//                       itemBuilder: (context, index) {
//                         return ListTile(
//                           horizontalTitleGap: 0.0,
//                           dense: true,
//                           title: Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(8.r),
//                               border: Border.all(
//                                 color: Colors.grey,
//                                 width: 0.4.w,
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                               children: List.generate(
//                                 displayValuesList[index].length * 2 - 1,
//                                 (i) {
//                                   if (i.isEven) {
//                                     final colIndex = i ~/ 2;
//                                     if (i == 0) {
//                                       return Expanded(
//                                         flex: 3,
//                                         child: Container(
//                                           padding: EdgeInsets.all(5.sp),
//                                           decoration: BoxDecoration(
//                                             color:
//                                                 Theme.of(context).primaryColor,
//                                             borderRadius: BorderRadius.only(
//                                               bottomLeft: Radius.circular(8.r),
//                                               topLeft: Radius.circular(8.r),
//                                             ),
//                                           ),
//                                           child: Column(
//                                             children: [
//                                               isMonthly
//                                                   ? Text(
//                                                       DateFormat(
//                                                               'dd',
//                                                               Localizations
//                                                                       .localeOf(
//                                                                           context)
//                                                                   .toString())
//                                                           .format(
//                                                         DateTime(
//                                                           currentMonth.year,
//                                                           currentMonth.month,
//                                                           int.parse(
//                                                               displayValuesList[
//                                                                       index]
//                                                                   [colIndex]),
//                                                         ),
//                                                       ),
//                                                       style: TextStyle(
//                                                         fontSize: 14.sp,
//                                                         color: Colors.white,
//                                                       ),
//                                                     )
//                                                   : isSemiMonthly
//                                                       ? Text(
//                                                           DateFormat(
//                                                                   'dd/M',
//                                                                   Localizations
//                                                                           .localeOf(
//                                                                               context)
//                                                                       .toString())
//                                                               .format(
//                                                             DateTime(
//                                                               currentMonth.year,
//                                                               currentMonth
//                                                                   .month,
//                                                               int.parse(
//                                                                   displayValuesList[
//                                                                           index]
//                                                                       [
//                                                                       colIndex]),
//                                                             ),
//                                                           ),
//                                                           style: TextStyle(
//                                                             fontSize: 14.sp,
//                                                             color: Colors.white,
//                                                           ),
//                                                         )
//                                                       : Text(
//                                                           DateFormat(
//                                                                   'dd/M',
//                                                                   Localizations
//                                                                           .localeOf(
//                                                                               context)
//                                                                       .toString())
//                                                               .format(
//                                                             DateTime(
//                                                               currentMonth.year,
//                                                               currentMonth
//                                                                   .month,
//                                                               int.parse(
//                                                                   displayValuesList[
//                                                                           index]
//                                                                       [
//                                                                       colIndex]),
//                                                             ),
//                                                           ),
//                                                           style: TextStyle(
//                                                             fontSize: 14.sp,
//                                                             color: Colors.white,
//                                                           ),
//                                                         ),
//                                               Text(
//                                                 DateFormat(
//                                                         'EEE',
//                                                         Localizations.localeOf(
//                                                                 context)
//                                                             .toString())
//                                                     .format(
//                                                   DateTime(
//                                                     currentMonth.year,
//                                                     currentMonth.month,
//                                                     int.parse(
//                                                         displayValuesList[index]
//                                                             [colIndex]),
//                                                   ),
//                                                 ),
//                                                 style: TextStyle(
//                                                   fontSize: 14.sp,
//                                                   color: Colors.white,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       );
//                                     } else {
//                                       return Expanded(
//                                         flex: 2,
//                                         child: Text(
//                                           displayValuesList[index][colIndex],
//                                           style: TextStyle(
//                                               fontSize: 11.sp,
//                                               color: Theme.of(context)
//                                                   .primaryColor,
//                                               fontWeight: FontWeight.bold),
//                                         ),
//                                       );
//                                     }
//                                   } else {
//                                     return Text(
//                                       "|",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Theme.of(context)
//                                             .primaryColor
//                                             .withOpacity(0.3),
//                                       ),
//                                     );
//                                   }
//                                 },
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   )
//                 : Center(
//                     child: Text(AppLocalizations.of(context)!.noCardFound)),
//             SizedBox(height: 10.h),
//
//             displayValuesList.isNotEmpty
//                 ? Padding(
//                     padding: DPaddingTheme.bottomNavigationBarPadding(context),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // First Section
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               '${AppLocalizations.of(context)!.grandtotalPay} : ',
//                               style: const TextStyle(
//                                   fontWeight: FontWeight.bold, fontSize: 18),
//                             ),
//                             Text(
//                               (standardPay + overtimePay).toStringAsFixed(2),
//                               style: const TextStyle(
//                                   fontWeight: FontWeight.bold, fontSize: 18),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 10.0.h),
//
//                         SizedBox(
//                           width: double
//                               .infinity, // Make the button take full width
//                           child: Row(
//                             children: [
//                               Flexible(
//                                 child: PrimaryButton(
//                                   onPressed: () async {
//                                     /// need to export in excel function in here
//                                     try {
//                                       var excel = ex.Excel.createExcel();
//                                       var sheet = excel[
//                                           AppLocalizations.of(context)!.data];
//
//                                       List<String> headers = [
//                                         AppLocalizations.of(context)!.date,
//                                         AppLocalizations.of(context)!.inTime,
//                                         AppLocalizations.of(context)!.outTime,
//                                         AppLocalizations.of(context)!.inTime,
//                                         AppLocalizations.of(context)!.outTime,
//                                         AppLocalizations.of(context)!.inTime,
//                                         AppLocalizations.of(context)!.outTime
//                                       ];
//                                       sheet.appendRow(headers);
//
//                                       for (var row in displayValuesList) {
//                                         sheet.appendRow(row);
//                                       }
//
//                                       final storageStatus =
//                                           await Permission.storage.request();
//                                       final manageStorageStatus =
//                                           await Permission.manageExternalStorage
//                                               .request();
//
//                                       if (storageStatus.isGranted ||
//                                           manageStorageStatus.isGranted) {
//                                         Directory? downloadsDir = Directory(
//                                             '/storage/emulated/0/Download');
//
//                                         // Generate dynamic file name
//                                         String timestamp =
//                                             DateFormat('yyyyMMdd_HHmmss')
//                                                 .format(DateTime.now());
//                                         String outputPath =
//                                             '${downloadsDir.path}/${name}_${currentMonth.month}_${timestamp}.xlsx';
//
//                                         File(outputPath)
//                                           ..createSync(recursive: true)
//                                           ..writeAsBytesSync(excel.encode()!);
//
//                                         DSnackBar.successSnackBar(
//                                             title: AppLocalizations.of(context)!
//                                                 .downloadSuccessful);
//                                       } else {
//                                         DSnackBar.errorSnackBar(
//                                             title: AppLocalizations.of(context)!
//                                                 .permissionDenied);
//                                       }
//                                     } catch (e) {
//                                       DSnackBar.errorSnackBar(
//                                           title: AppLocalizations.of(context)!
//                                               .failedToPick);
//                                     }
//                                   },
//                                   height: DSizes.buttonHeight,
//                                   tittleText: Text(AppLocalizations.of(context)!
//                                       .exportToExcel),
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: DSizes.spaceBtwItems,
//                               ),
//                               Flexible(
//                                 child: PrimaryButton(
//                                   onPressed: () async {
//                                     showPayDetailsDialog(context);
//                                   },
//                                   height: DSizes.buttonHeight,
//                                   tittleText: Text(AppLocalizations.of(context)!
//                                       .showDetails),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         )
//                       ],
//                     ),
//                   )
//                 : Container(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _updatePayPeriodState() {
//     isMonthly = payPeriod == 'monthly' || payPeriod == 'hourly';
//     isSemiMonthly = payPeriod == 'semiMonthly';
//   }
//
//   String formatDuration(Duration duration) {
//     final int hours = duration.inHours;
//     final int minutes = duration.inMinutes.remainder(60);
//     return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
//   }
//
//   void showPayDetailsDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.0),
//           ),
//           child: Container(
//             width: MediaQuery.of(context).size.width * 0.7,
//             height: MediaQuery.of(context).size.height * 0.6,
//             padding: REdgeInsets.all(32.0), // Adjust padding if needed
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // First Section
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             '${AppLocalizations.of(context)!.totalStandardPay} : ',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                           Text(
//                             standardPay.toStringAsFixed(2),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 8.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             '${AppLocalizations.of(context)!.totalOvertimePay} :',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                           Text(
//                             overtimePay.toStringAsFixed(2),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             '${AppLocalizations.of(context)!.grandtotalPay} : ',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                           Text(
//                             (standardPay + overtimePay).toStringAsFixed(2),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       const Divider(thickness: 1, color: Colors.grey),
//                       SizedBox(height: 5.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.totalNormalOverTime,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             formatDuration(TotalnormalOverTime),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.totalWeekendOverTime,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             formatDuration(TotalweekendOverTime),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.totalHolidayOverTime,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             formatDuration(TotalholyDayOverTime),
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.lateAttendanceCount,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             '$lateCount',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.earlyLeaveCount,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             '$earlyDepartureCount',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.totalLateMinute,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             '$totalLatenessHours',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.missPunchCount,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             '$missedPunch',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 10.0.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             AppLocalizations.of(context)!.noReasonFull,
//                             style: TextStyle(fontSize: 12.r),
//                           ),
//                           Text(
//                             '${noReasonFull + noReasonHalf / 2}',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w500, fontSize: 12.r),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//
//                   // Button to close the dialog
//                   SizedBox(
//                     height: DSizes.spaceBtwItems,
//                   ),
//                   Row(
//                     children: [
//                       Flexible(
//                         child: PrimaryButton(
//                           onPressed: () async {
//                             /// need to export in excel function in here
//                             try {
//                               var excel = ex.Excel.createExcel();
//                               var sheet =
//                                   excel[AppLocalizations.of(context)!.details];
//
//                               List<String> headers = [
//                                 AppLocalizations.of(context)!.name,
//                                 AppLocalizations.of(context)!.data,
//                               ];
//                               sheet.appendRow(headers);
//
//                               // Add rows from your displayed column
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.totalStandardPay,
//                                 standardPay.toStringAsFixed(2)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.totalOvertimePay,
//                                 overtimePay.toStringAsFixed(2)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.grandtotalPay,
//                                 (standardPay + overtimePay).toStringAsFixed(2)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!
//                                     .totalNormalOverTime,
//                                 formatDuration(TotalnormalOverTime)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!
//                                     .totalWeekendOverTime,
//                                 formatDuration(TotalweekendOverTime)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!
//                                     .totalHolidayOverTime,
//                                 formatDuration(TotalholyDayOverTime)
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!
//                                     .lateAttendanceCount,
//                                 '$lateCount'
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.earlyLeaveCount,
//                                 '$earlyDepartureCount'
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.totalLateMinute,
//                                 '$totalLatenessHours'
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.missPunchCount,
//                                 '$missedPunch'
//                               ]);
//                               sheet.appendRow([
//                                 AppLocalizations.of(context)!.noReasonFull,
//                                 '${noReasonFull + noReasonHalf / 2}'
//                               ]);
//
//                               final storageStatus =
//                                   await Permission.storage.request();
//                               final manageStorageStatus = await Permission
//                                   .manageExternalStorage
//                                   .request();
//
//                               if (storageStatus.isGranted ||
//                                   manageStorageStatus.isGranted) {
//                                 Directory? downloadsDir =
//                                     Directory('/storage/emulated/0/Download');
//
//                                 // Generate dynamic file name
//                                 String timestamp = DateFormat('yyyyMMdd_HHmmss')
//                                     .format(DateTime.now());
//                                 String outputPath =
//                                     '${downloadsDir.path}/${name}_${currentMonth.month}_${timestamp}_${AppLocalizations.of(context)!.details}.xlsx';
//
//                                 File(outputPath)
//                                   ..createSync(recursive: true)
//                                   ..writeAsBytesSync(excel.encode()!);
//
//                                 Navigator.of(context).pop();
//
//                                 DSnackBar.successSnackBar(
//                                     title: AppLocalizations.of(context)!
//                                         .downloadSuccessful);
//                               } else {
//                                 DSnackBar.errorSnackBar(
//                                     title: AppLocalizations.of(context)!
//                                         .permissionDenied);
//                               }
//                             } catch (e) {
//                               DSnackBar.errorSnackBar(
//                                   title: AppLocalizations.of(context)!
//                                       .failedToPick);
//                             }
//                           },
//                           height: DSizes.buttonHeight,
//                           tittleText:
//                               Text(AppLocalizations.of(context)!.exportToExcel),
//                         ),
//                       ),
//                       SizedBox(
//                         width: DSizes.spaceBtwItems,
//                       ),
//                       Flexible(
//                         child: PrimaryButton(
//                           height: DSizes.buttonHeight,
//                           onPressed: () {
//                             Navigator.of(context)
//                                 .pop(); // Close the dialog when the button is pressed
//                           },
//                           tittleText: Text(AppLocalizations.of(context)!.oK),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   void _resetValues() {
//     // Reset all the values to their default states
//     standardPay = 0.0;
//     overtimePay = 0.0;
//     deduction = 0.0;
//     totalOvertimePay = 0.0;
//     totalStandardTime = Duration.zero;
//     totalOvertime = Duration.zero;
//     lateCount = 0;
//     earlyDepartureCount = 0;
//     totalLatenessHours = 0;
//
//     startAMTime = "00:00";
//     endAMTime = "00:00";
//     startPMTime = "00:00";
//     endPMTime = "00:00";
//     startOvertime = "00:00";
//     endOvertime = "00:00";
//
//     workingDaysInMonth = 0;
//     workingDaysInWeek = 0;
//     leaveDay = 0;
//
//     unitProduce = 0;
//     unitRate = 0;
//     weeklyWorkingDay = 0;
//
//     latePenalty = 0;
//     earlyPenalty = 0;
//
//     hourlyRateForLate = 0;
//     hourlyLateTime = 0;
//
//     graceTime = 0;
//     fixedPenalty = 0;
//
//     incrementalRate = 0;
//
//     shift = '';
//     dayRate = 0;
//     nightRate = 0;
//     lastLateTime = '00:00';
//     lastLatePMTime = '00:00';
//
//     // Ensure these lists are modifiable
//     _selectedHolidays = List.from(_selectedHolidays);
//     _selectedGeneralDays = List.from(_selectedGeneralDays);
//     _selectedPunchDocument = List.from(_selectedPunchDocument);
//     _selectedPaternalLeave = List.from(_selectedPaternalLeave);
//     _selectedMaternalLeave = List.from(_selectedMaternalLeave);
//     _selectedMarriageLeave = List.from(_selectedMarriageLeave);
//     _selectedCompanyLeave = List.from(_selectedCompanyLeave);
//     _selectedSickLeave = List.from(_selectedSickLeave);
//     _selectedOtherLeave = List.from(_selectedOtherLeave);
//     _selectMissPunchDocuments = List.from(_selectMissPunchDocuments);
//     weekLength = List.from(weekLength);
//     semiLength = List.from(semiLength);
//
//     // Clear all lists
//     _selectedHolidays.clear();
//     _selectedGeneralDays.clear();
//     _selectedPunchDocument.clear();
//     _selectedPaternalLeave.clear();
//     _selectedMaternalLeave.clear();
//     _selectedMarriageLeave.clear();
//     _selectedCompanyLeave.clear();
//     _selectedSickLeave.clear();
//     _selectedOtherLeave.clear();
//     _selectMissPunchDocuments.clear();
//     daysChecked.fillRange(0, daysChecked.length, false);
//
//     weekendOvertimeRate = 0.0;
//     holidayOvertimeRate = 0.0;
//     normalOvertimeRate = 0.0;
//
//     missedPunch = 0;
//     missedFullPunch = 0;
//     missedHalfPunch = 0;
//     missedPunchAcceptance = 0;
//     noReasonHalf = 0;
//     noReasonFull = 0;
//     castPerMissPunch = 0;
//
//     // castPerMissAmount = 0;
//     // deductForOneDay = 0;
//
//     minuteLate = 0;
//     goAfterMinute = 0;
//
//     overtimeCounter = 60;
//
//     lateTimeForCastOverTime = 0;
//     castTimeForLateTime = 0;
//
//     overTimeCountPer = 1;
//
//     overtimeRate = 0;
//     overtimePayOrNot = false;
//
//     sickLeaveCostDay = 0;
//     sickLeaveCost = 0;
//
//     otherLeaveCostDay = 0;
//     otherLeaveCost = 0;
//
//     normalOverTime = Duration.zero;
//     weekendOverTime = Duration.zero;
//     holyDayOverTime = Duration.zero;
//
//     fixedWorkingDay = 0;
//     isSelectedFixedHourlyRate = false;
//
//     isMonthly = true;
//     isSemiMonthly = true;
//
//     weekLength.clear();
//     semiLength.clear();
//
//     monthlySalaryBasic = 0;
//     monthlySalaryOther = 0;
//     overtimeSalaryByBasic = 0;
//     overtimeSalaryFixed = 0;
//     selectedOvertimeOption = 0;
//     payPeriod = '';
//     weekStartDay = '';
//
//     missedPunch = 0;
//     missedFullPunch = 0;
//     missedHalfPunch = 0;
//     noReasonHalf = 0;
//     noReasonFull = 0;
//     missedPunchAcceptance = 0;
//
//     valuesList = []; // Not reset
//     displayValuesList = []; // Not reset
//     weekendDayIndices = []; // Not reset
//     workingDaysInSemiMonth = 0; // Not reset
//
//     callMethod();
//   }
//
//   Widget _buildNavButton(IconData icon, VoidCallback onPressed) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Theme.of(context).primaryColor,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: IconButton(
//         icon: Icon(icon, color: Colors.white),
//         onPressed: onPressed,
//       ),
//     );
//   }
//
//   List<Widget> _buildMonthlyTitles() {
//     return List.generate(3, (index) {
//       int monthIndex = currentMonth.month - 1 + index;
//       DateTime monthDate = DateTime(currentMonth.year, monthIndex + 1, 1);
//
//       String monthName =
//           DateFormat('MMMM', Localizations.localeOf(context).toString())
//               .format(monthDate);
//
//       bool isSelectedMonth = monthDate.year == currentMonth.year &&
//           monthDate.month == currentMonth.month;
//
//       return Text(
//         monthName,
//         style: TextStyle(
//           fontWeight: isSelectedMonth ? FontWeight.bold : FontWeight.normal,
//           color: Theme.of(context).primaryColor,
//         ),
//       );
//     });
//   }
//
//   List<Widget> _buildSemiTitles() {
//     return [
//       Text(
//         '${AppLocalizations.of(context)!.group}$currentSemiIndex',
//         style: TextStyle(
//           fontWeight: FontWeight.bold,
//           color: Theme.of(context).primaryColor,
//         ),
//       ),
//     ];
//   }
//
//   List<Widget> _buildWeeklyTitles() {
//     return [
//       Text(
//         '${AppLocalizations.of(context)!.group}$currentWeekIndex',
//         style: TextStyle(
//           fontWeight: FontWeight.bold,
//           color: Theme.of(context).primaryColor,
//         ),
//       ),
//     ];
//   }
//
//   bool _isMaternalDay(DateTime date) {
//     return _selectedMaternalLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isPaternalDay(DateTime date) {
//     return _selectedPaternalLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isMarriageDay(DateTime date) {
//     return _selectedMarriageLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isCompanyDay(DateTime date) {
//     return _selectedCompanyLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isSickDay(DateTime date) {
//     return _selectedSickLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isOtherDay(DateTime date) {
//     return _selectedOtherLeave.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isHoliday(DateTime date) {
//     return _selectedHolidays.any((holiday) => isSameDay(date, holiday));
//   }
//
//   bool _isWeekend(DateTime date) {
//     return daysChecked[date.weekday - 1];
//   }
//
//   bool _isGeneralDay(DateTime date) {
//     return _selectedGeneralDays
//         .any((generalDay) => isSameDay(date, generalDay));
//   }
//
//   Duration roundOvertime(Duration duration, int overTimeCountPer) {
//     int minutes = duration.inMinutes;
//     int roundedMinutes =
//         ((minutes / overTimeCountPer).floor() * overTimeCountPer);
//     return Duration(minutes: roundedMinutes);
//   }
// }
