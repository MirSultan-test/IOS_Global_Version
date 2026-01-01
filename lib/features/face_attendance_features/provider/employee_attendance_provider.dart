import 'dart:async';
import 'dart:convert';

import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/overtimeemployee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../attendance_machine/calculation/calculation_function_provider.dart';
import '../../../utility/constants/icon_string.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../database/OvertimeEmployeeDatabase.dart';
import '../database/all_admin_database.dart';
import '../database/all_attendance_database.dart';
import '../database/currentEmployeeattendance_database.dart';
import '../database/currentemployeedatabase.dart';
import '../database/device_database.dart';
import '../database/facedatabasehelper.dart';
import '../database/leave_application_database.dart';
import '../database/notification_db_helper.dart';
import '../database/userdatabase.dart';
import '../localData/face_localdata.dart';
import '../models/attendance_entry.dart';
import '../models/attendance_model.dart';
import '../models/employee.dart';
import '../models/employeeStatus.dart';
import '../models/notification_model.dart';
import '../models/rules.dart';
import '../services/admin_login_service.dart';
import '../services/employee_api_service.dart';
import '../services/employee_notification_service.dart';
import 'employee_provider.dart';
import 'employee_side_leave_provider.dart';

class EmployeeAttendanceProvider extends ChangeNotifier {

  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectedGeneralDays = [];
  double normalOvertimeRate = 0.0;
  bool overtimePayOrNot = false;
  final List<bool> daysChecked = List<bool>.filled(7, false);
  final List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  // Variables
  final databaseHelper = faceDatabaseHelper();
  late Timer _timer;
  String _currentTime = _formattedTime();
  String _currentDate = _formattedDate();
  Employee? _employee;
  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  List<AttendanceModel> all_Attendance = [];
  List<Employee> presentList = [];
  List<Employee> absentList = [];
  List<AttendanceModel> _onlyDepartmentAttendance = [];
  List<AttendanceModel> presentAttendance = [];
  List<EmployeeStatus> filteredPresentList = [];
  List<OvertimeEmployee> CurrentOvertimeEmployee = [];

  PayPeriodModel? _payPeriodModel;

  PayPeriodModel? get payPeriodModel => _payPeriodModel;

  final List<Map<String, dynamic>> _attendanceData = [
    {
      'title': 'Absent',
      'count': '0',
      'icon': DIcons.absent,
      'type': 'absent',
    },
    /*{
      'title': 'Tasks',
      'count': '0',
      'icon': DIcons.taskManagement,
      'type': 'tasks',
    },*/
    {
      'title': 'Leaves',
      'count': '0',
      'icon': DIcons.leaves,
      'type': 'leaves',
    },
    {
      'title': 'Overtime',
      'count': '0',
      'icon': DIcons.overtime,
      'type': 'overtime',
    },
  ];
  int _unreadCount = 0;

  final CurrentEmployeeDatabase _db = CurrentEmployeeDatabase();

  final EmployeeApiService employeeApiService = EmployeeApiService();
  final adminApiService = AdminLoginService();

  final EmployeeNotificationService _notificationService =
  EmployeeNotificationService();

  // final currentEmployeeattendanceDatabase = CurrentEmployeeAttendanceDatabase();
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();

  final allAttendanceData = AllAttendanceDatabase();
  final overTimeEmployeeDatabase = OvertimeEmployeeDatabase();

  bool _selectedLateFilter = false;
  String? selectedTimeFilter;

  void updateSelectedDate(DateTime newDate) {
    _selectedDate = newDate;
    // print("_selectedDate : $_selectedDate");
    notifyListeners();
  }

  Future<void> resetOvertimeLoaded() async {
    // print("resetting overtime loaded");
    notifyListeners();
  }

  void setTimeFilter(String? timeFilter) {
    selectedTimeFilter = timeFilter;
    notifyListeners();
  }

  void setSelectedLateFilter(bool value) async {
    _selectedLateFilter = value;
    notifyListeners();
  }

  bool get selectedLateFilter => _selectedLateFilter;

  // Filter method to get filtered present list
  Future<void> getFilteredPresentList(BuildContext context,{required String macID}) async {
    // print('_selectlatefilter ${_selectedLateFilter}');

    // Case 2: Time filter selected (with or without late filter)
    List<EmployeeStatus> filtered = [];

    for (var employee in presentList) {
      Map<String, dynamic>? perPersonStartTimeRules;
      // print('name : ${employee.name}');
      // print("macId before get RulesDetails:  ${FaceLocalData.employeeMacId}");
      if (employee.salaryRules == '999') {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.employeeMacId);
      } else {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(
            int.parse(employee.employeeId), 0,macId: FaceLocalData.employeeMacId);
      }

      if (perPersonStartTimeRules == null || perPersonStartTimeRules.isEmpty) {
        continue;
      }

      // "08:00"
      final filterTime = selectedTimeFilter;

      String? allowedStartTime = perPersonStartTimeRules['param1']; // "08:00"
      if(allowedStartTime==null)
      {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.employeeMacId);

        allowedStartTime =  "08:00";

      }

      if (selectedTimeFilter == null) {
        bool isLate = await checkLateOnNot(employee,context);
        filtered.add(EmployeeStatus(employee: employee, isLate: isLate));
        continue;
      }

      try {
        List<Map<String,dynamic>> now = [];
        if(perPersonStartTimeRules?['param3']=='normal')
        {
          now = List<Map<String,dynamic>>.from(jsonDecode(allowedStartTime!));
          if(now.isNotEmpty)
          {
            allowedStartTime = now[0]['start'];
          }
        }
        else if(perPersonStartTimeRules?['param3']=='special')
        {
          List<Map<String, dynamic>> oneEmployeeData = await databaseHelper
              .getAllSpecialForEmployee(employee.salaryRules == '999' ? "999" : employee.employeeId,macId: FaceLocalData.employeeMacId);

          if (oneEmployeeData[0]['date'] == _selectedDate?.toIso8601String().split('T').first) {
            // print('Inside');
            List<dynamic> workingDecoded = jsonDecode(oneEmployeeData[0]['param1'] ?? '[]');
            // Convert back into your slots format
            allowedStartTime = workingDecoded[0]['start'];
          }
        }
        final parsedAllowed = DateFormat.Hm().parse(allowedStartTime!);
        final parsedFilter = DateFormat.jm().parse('$filterTime AM');

        final formattedAllowed = DateFormat.Hm().format(parsedAllowed);
        final formattedFilter = DateFormat.Hm().format(parsedFilter);

        if (formattedAllowed == formattedFilter) {
          bool isLate = await checkLateOnNot(employee,context);
          filtered.add(EmployeeStatus(employee: employee, isLate: isLate));
        }
      } catch (e) {
        print('Time parsing error: $e');
      }
    }

    // Case 3: If late filter is enabled, filter out only late ones
    if (_selectedLateFilter) {
      filtered = filtered.where((e) => e.isLate).toList();
    }

    filteredPresentList = filtered;
    notifyListeners();
  }

  Future<bool> checkLateOnNot(Employee employee,BuildContext context) async {
    Map<String, dynamic>? perPersonStartTimeRules;
    Map<String, dynamic>? afterwhichtimelateCount;
    List<String> punchtimes = getThePunchedTimes(employee.employeeId,employee.macAddress!);
    if (punchtimes.isEmpty) {
      return false;
    }

    if (employee.salaryRules == '999') {
      perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.employeeMacId);
      afterwhichtimelateCount = await databaseHelper.getRuleDetail(999, 4,macId:FaceLocalData.employeeMacId);
    } else {
      perPersonStartTimeRules =
      await databaseHelper.getRuleDetail(int.parse(employee.employeeId), 0,macId: FaceLocalData.employeeMacId);
      afterwhichtimelateCount =
      await databaseHelper.getRuleDetail(int.parse(employee.employeeId), 4,macId: FaceLocalData.employeeMacId);
    }

    if (perPersonStartTimeRules == null || perPersonStartTimeRules.isEmpty) {
      // DSnackBar.informationSnackBar(title: "${employee.name!.split("<").first}No rules",duration: 1);
      return false;
    }
    int extraMinutes = 0;
    if (afterwhichtimelateCount != null && afterwhichtimelateCount.isNotEmpty) {
      // print('afterwhichtimelateCount: $afterwhichtimelateCount');
      // print('afterwhichtimelateCount: ${afterwhichtimelateCount['param1']}');
      extraMinutes = int.tryParse(afterwhichtimelateCount['param1'] ?? "0")??0;
    }

    String? allowedStartTime = perPersonStartTimeRules['param1'];

    if(allowedStartTime==null)
    {
      perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.employeeMacId);

      allowedStartTime =  "08:00";

    }
    if(perPersonStartTimeRules?['param3']=='normal'||perPersonStartTimeRules=='special')
    {
      String type = perPersonStartTimeRules?['param3'];
      TimeOfDay startTime = TimeOfDay(hour: 08, minute: 00);
      if(type=="normal")
      {
        try {
          List<dynamic> workingDecoded = jsonDecode(perPersonStartTimeRules?['param1'] ?? '[]');
          // print('workingDecoded');
          allowedStartTime = workingDecoded[0]['start'];

        } catch (e) {
          allowedStartTime = "08:00";
        }
        //check need with temp time

      }
      else
      {
        try {
          TimeProvider timeProvider = Provider.of<TimeProvider>(context, listen: false);
          List<Map<String, dynamic>> oneEmployeeData = await databaseHelper
              .getAllSpecialForEmployee(employee.salaryRules == '999' ? "999" : employee.employeeId,macId: FaceLocalData.employeeMacId);
          // print('oneEmployeeData :  $oneEmployeeData');
          // print('timeProvider : ${timeProvider}');
          if (oneEmployeeData[0]['date'] == timeProvider.currentDate.split('T').first) {
            // print('Inside');
            List<dynamic> workingDecoded = jsonDecode(oneEmployeeData[0]['param1'] ?? '[]');
            // Convert back into your slots format
            allowedStartTime = workingDecoded[0]['start'];
          }
        } catch (e) {
          allowedStartTime = "08:00";
        }
      }

    }

    // print('checkingLateOrNot');

    final late = isLate(allowedStartTime!, extraMinutes, punchtimes[0]);
    return late;
  }

  List<String> getThePunchedTimes(String empID,String macId) {
    if (presentAttendance.isEmpty) {
      return [];
    }

    try {
      // print('empID : $empID');
      final entry = presentAttendance.firstWhere((e) => e.empId == empID&&e.macId ==macId);
      if (entry.checkIn == null) return [];

      // print('afterempID : $empID');

      // print('${entry.checkIn}');
      final List<dynamic> decoded = jsonDecode(entry.checkIn!);
      return decoded.cast<String>();
    } catch (e) {
      print('No matching employee or decoding error: $e');
      return [];
    }
  }
  List<String> getThePunchedOutTimes(String empID,String macId) {
    if (presentAttendance.isEmpty) {
      return [];
    }

    try {
      // print('empID : $empID');
      final entry = presentAttendance.firstWhere((e) => e.empId == empID&&e.macId ==macId);
      if (entry.checkOut == null) return [];

      // print('afterempID : $empID');

      // print('${entry.checkIn}');
      final List<dynamic> decoded = jsonDecode(entry.checkOut!);
      return decoded.cast<String>();
    } catch (e) {
      print('No matching employee or decoding error: $e');
      return [];
    }
  }

  bool isLate(
      String allowedStartTime, int extraMinutes, String firstPunchTime) {
    try {
      // First parse both times assuming 24-hour format
      final allowed = DateFormat.Hm().parseStrict(allowedStartTime.trim());
      final adjustedAllowed = allowed.add(Duration(minutes: extraMinutes));
      final punch = DateFormat.Hm().parseStrict(firstPunchTime.trim());

      // Then convert both to 12-hour format string
      final allowed12 =
      DateFormat.jm().format(adjustedAllowed); // e.g. "8:10 AM"
      final punch12 = DateFormat.jm().format(punch); // e.g. "8:15 AM"

      // Parse them back to compare
      final allowedParsed = DateFormat.jm().parseStrict(allowed12);
      final punchParsed = DateFormat.jm().parseStrict(punch12);

      return punchParsed.isAfter(allowedParsed);
    } catch (e) {
      print('Error parsing or formatting time: $e');
      return false;
    }
  }

  // Getters
  List<Map<String, dynamic>> get attendanceData => _attendanceData;

  String get currentTime => _currentTime;

  String get currentDate => _currentDate;

  Employee? get employee => _employee;

  List<AttendanceModel> get apiAllAttendance => all_Attendance;

  bool get hasEmployee => _employee != null;

  bool get isConnected => _notificationService.isConnected;

  bool get isConnecting => _notificationService.isConnecting;

  int get unreadCount => _unreadCount;

  AttendanceModel? todayAttendance(BuildContext context) {
    // print('Fetching today\'s attendance');
    // final today = DateTime.now();

    final today =
        Provider.of<TimeProvider>(context, listen: false).currentDateTime;
    try {
      return all_Attendance.firstWhere((attendance) =>
      attendance.date.year == today.year &&
          attendance.date.month == today.month &&
          attendance.date.day == today.day &&
          attendance.macId == _employee?.macAddress &&
          attendance.empId == _employee?.employeeId);
    } catch (e) {
      return null;
    }
  }

  // Setters
  Future<void> setEmployee(Employee employee) async {
    // print('setEmployee');
    await _db.save(employee);
    _employee = employee;
    FaceLocalData.employeeDepartment = employee.department??"";
    FaceLocalData.saveEmployeeData();
    notifyListeners();
  }

  Future<void> loadCurrentEmployee({required String macId, required String empId}) async {
    try {
      Employee? emp = await employeeApiService.fetchEmployeeById(deviceMac: macId, employeeId: empId);
      if (emp != null) {
        await setEmployee(emp);
      }
    } catch (e) {
      Employee? emp = await _db.get();
      if (emp != null) {
        await setEmployee(emp);
      }
    }
  }

  // Functions
  EmployeeAttendanceProvider() {
    loadUnreadCount();
    _startTimer();
  }

  void setPayPeriodModel(PayPeriodModel value) {
    // print('setPayPeriodModel');
    _payPeriodModel = value;
  }

  Future<void> setEmployeeFromLocalData() async {
    final employee = await _db.get();
    if (employee != null) {
      _employee = employee;
      notifyListeners();
    } else {
      print('No employee found in local data');
    }
  }

  void clearData() {
    _timer.cancel(); // Cancel the timer if it's running
    _currentTime = _formattedTime(); // Reset to current
    _currentDate = _formattedDate(); // Reset to current
    _employee = null; // Clear employee data
    all_Attendance.clear();
    CurrentOvertimeEmployee.clear(); // Clear overtime employee data
    _unreadCount = 0; // Reset unread message count

    // Reset attendanceData counts to 0
    for (var item in _attendanceData) {
      item['count'] = '0';
    }

    notifyListeners();
  }

  // Future<void> loadAttendance(
  //   BuildContext context,
  // ) async {
  //   print('result:empid:${_employee?.employeeId ?? "test"}');
  //   try {
  //     try {
  //       all_Attendance = (await employeeApiService.fetchAttendanceForDepartment(
  //           macId: _employee!.macAddress!));
  //       if (all_Attendance.isNotEmpty) {
  //         print("insertall");
  //         currentEmployeeattendanceDatabase.clearAttendanceTable();
  //         await currentEmployeeattendanceDatabase
  //             .insertMultipleAttendances(all_Attendance);
  //       }
  //       print("department: ${FaceLocalData.employeeDepartment}");
  //       if (FaceLocalData.employeeDepartment.isNotEmpty) {
  //         print('✅ FaceLocalData.employeeDepartment is NOT empty');
  //
  //         final employeeProvider =
  //             Provider.of<EmployeeProvider>(context, listen: false);
  //         await employeeProvider.loadProfiles();
  //         employeeProvider
  //             .getOnlyOneDepartment(FaceLocalData.employeeDepartment);
  //         List<Employee> department_Employee =
  //             Provider.of<EmployeeProvider>(context, listen: false).department;
  //
  //         print('📌 Department employees count: ${department_Employee.length}');
  //         print(
  //             '📌 Department employee IDs: ${department_Employee.map((e) => e.employeeId).toList()}');
  //
  //         _onlyDepartmentAttendance = await all_Attendance
  //             .where(
  //               (at) => department_Employee
  //                   .map((e) => e.employeeId)
  //                   .contains(at.empId),
  //             )
  //             .toList();
  //
  //         print('📋 All Attendance count: ${all_Attendance.length}');
  //         print(
  //             '📋 _onlyDepartmentAttendance count: ${_onlyDepartmentAttendance.length}');
  //         for (var at in _onlyDepartmentAttendance) {
  //           print('   → empId: ${at.empId}, date: ${at.date}');
  //         }
  //
  //         String selectedDateStr =
  //             selectedDate.toIso8601String().split('T').first;
  //         print('📅 Selected date: $selectedDateStr');
  //
  //         presentAttendance = _onlyDepartmentAttendance.where((at)=>at.date.toIso8601String().split('T').first == selectedDateStr).toList();
  //         final presentEmpIds = _onlyDepartmentAttendance
  //             .where((at) =>
  //                 at.date.toIso8601String().split('T').first == selectedDateStr)
  //             .map((at) => at.empId)
  //             .toSet();
  //
  //         print('✅ Present employee IDs on $selectedDateStr: $presentEmpIds');
  //
  //         presentList = department_Employee
  //             .where((emp) => presentEmpIds.contains(emp.employeeId))
  //             .toList();
  //
  //         print('👥 Present list count: ${presentList.length}');
  //         print(
  //             '👥 Present list IDs: ${presentList.map((e) => e.employeeId).toList()}');
  //
  //         await getFilteredPresentList();
  //       } else {
  //         print('❌ FaceLocalData.employeeDepartment is empty');
  //       }
  //     } catch (e) {
  //       all_Attendance = await currentEmployeeattendanceDatabase
  //           .getAllAttendance(macID: FaceLocalData.employeeMacId);
  //     }
  //     // print('result:$all_Attendance');
  //     try {
  //       CurrentOvertimeEmployee =
  //           (await adminApiService.GetSingleEmployeeOvertime(
  //               macId: _employee!.macAddress!,
  //               employeeId: _employee!.employeeId));
  //       if (CurrentOvertimeEmployee.isNotEmpty) {
  //         overTimeEmployeeDatabase.clear();
  //         await overTimeEmployeeDatabase
  //             .insertMultiple(CurrentOvertimeEmployee);
  //       }
  //     } catch (e) {
  //       CurrentOvertimeEmployee = await overTimeEmployeeDatabase.getAll();
  //     }
  //
  //     updateAttendanceSummary(context);
  //     notifyListeners();
  //   } catch (e) {
  //     print("Error loading attendance: $e");
  //   }
  // }

  Future<void> setBasicValue(String salaryRules) async {

    final result;
    if (salaryRules == '999') {
      result = await databaseHelper.getRule(999,macId:employee!.macAddress??FaceLocalData.employeeMacId);
    } else {
      result = await databaseHelper.getRule(int.parse(salaryRules),macId: employee!.macAddress??FaceLocalData.employeeMacId);
    }

    if (result != null) {
      for (var rule in result) {
        int ruleId = int.parse(rule['ruleId']);
        switch (ruleId) {
          case 2:
            String savedDays = rule['param1'] ?? '';
            List<String> savedDaysList = savedDays.split(',');

            List<int> weekendDayIndices = [];
            for (String day in savedDaysList) {
              int dayIndex = weekdays.indexOf(day) +
                  1; // +1 because DateTime's Monday is 1
              if (dayIndex > 0) {
                weekendDayIndices.add(dayIndex);
              }
            }

            // Update daysChecked array
            for (int i = 0; i < weekdays.length; i++) {
              daysChecked[i] = savedDaysList.contains(weekdays[i]);
            }

            break;
          case 23:
            overtimePayOrNot = bool.tryParse(rule['param1'] ?? '') ?? false;
            normalOvertimeRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;
        }
      }
    }


    final generalDay;
    if (salaryRules == '999') {
      generalDay = await databaseHelper.getGeneralDay(999,macId: FaceLocalData.employeeMacId);
    } else {
      generalDay =
      await databaseHelper.getGeneralDay(int.parse(salaryRules),macId: FaceLocalData.employeeMacId);
    }
    // print('generalDay :${generalDay.toString()}');

    // generalDay
    //     .map((item) =>
    // 'Date: ${item['date']}, Type: ${item['date'].runtimeType}')
    //     .forEach(print);
    // print('generalDay 1');

    _selectedGeneralDays = generalDay
        .map<DateTime>((item) => DateTime.parse(item['date']))
        .toList();

    // print('generalDay 2');

    final holidays;
    if (salaryRules == '999') {
      holidays = await databaseHelper.getHolidays(999,macId: FaceLocalData.employeeMacId);
    } else {
      holidays =
      await databaseHelper.getHolidays(int.parse(salaryRules),macId: FaceLocalData.employeeMacId);
    }

    _selectedHolidays = holidays
        .map<DateTime>((holiday) => DateTime.parse(holiday['date']))
        .toList();


  }

  bool _isHoliday(DateTime date) {
    return _selectedHolidays.any((holiday) => isSameDay(date, holiday));
  }

  bool _isWeekend(DateTime date) {
    return daysChecked[date.weekday - 1];
  }

  Future<void> loadAttendance(BuildContext context, {required String macId}) async {
    FaceLocalData.employeeMacId = macId;
    FaceLocalData.saveEmployeeData();
    print("[loadAttendance] Starting for macId=$macId");
    // final eProvider = Provider.of<EmployeeProvider>(context,listen: false);
    // try{
    //   final prefs = await SharedPreferences.getInstance();
    //   prefs.setBool('firstTime', false);
    //   eProvider.loadProfiles(fromAdminNavigation: false, macId: macId);
    // }catch(e)
    // {
    //   print('load issue');
    // }

    try {
      // Step 1: Load from API
      try {
        print("Fetching attendance from API...");
        all_Attendance = await employeeApiService.fetchAttendanceForDepartment(
          macId: _employee!.macAddress!,
        );
        print("API success: ${all_Attendance.length} records fetched");

        if (all_Attendance.isNotEmpty) {
          print("💾 Inserting attendance into local DB...");
          await allEmployeeattendanceDatabase.insertMultipleAttendances(all_Attendance, macId: macId);
        }
      } catch (e) {
        print("Attendance API failed: $e — loading from local DB");
        all_Attendance = await allEmployeeattendanceDatabase.getAllAttendance(macId: macId);
        print("📋 Loaded ${all_Attendance.length} records from local DB");
      }

      // Step 2: Department logic
      if (FaceLocalData.employeeDepartment.isNotEmpty) {
        print("Department: ${FaceLocalData.employeeDepartment}");
        if(!context.mounted)
        {
          return;
        }
        final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

        await employeeProvider.loadProfiles(
          fromAdminNavigation: false,
          macId: macId,
        );

        employeeProvider.getOnlyOneDepartment(FaceLocalData.employeeDepartment);
        List<Employee> department_Employee = employeeProvider.department;
        print("Department employees: ${department_Employee.length}");

        _onlyDepartmentAttendance = all_Attendance
            .where((at) => department_Employee.map((e) => e.employeeId).contains(at.empId))
            .toList();
        print("Department attendance: ${_onlyDepartmentAttendance.length}");

        String selectedDateStr = selectedDate.toIso8601String().split('T').first;

        presentAttendance = _onlyDepartmentAttendance
            .where((at) => at.date.toIso8601String().split('T').first == selectedDateStr)
            .toList();

        final presentEmpIds = presentAttendance.map((at) => at.empId).toSet();

        presentList = department_Employee
            .where((emp) => presentEmpIds.contains(emp.employeeId))
            .toList();
        absentList = department_Employee
            .where((emp) => !presentEmpIds.contains(emp.employeeId)&&isValidEmployee(emp))
            .toList();

        print("Present: ${presentList.length}, Absent: ${absentList.length}");
        await Future.wait([
          getFilteredPresentList(context,macID: macId),
          FilterAbsentListFromLocal(FaceLocalData.employeeMacId, selectedDateStr),
        ]);
      } else {
        print("FaceLocalData.employeeDepartment is empty");
      }

      updateAttendanceSummary(context);
      if (context.mounted) notifyListeners();

      print("[loadAttendance] Completed successfully");

    } catch (e, st) {
      print("Error loading attendance: $e");
      print("Stacktrace: $st");
    }
  }

  Future<void> FilterAbsentListFromLocal(String macId, String date) async {

    List<Employee> tempAbsent = [];
    DateTime tempDateTime = DateTime.parse(date);

    for (var emp in absentList) {
      print('name : ${emp.name}');

      bool punchTimeNotOver = await checkthisEmployeePunchTimeOverOrnot(tempDateTime,emp.employeeId,macId: macId);
      if(!punchTimeNotOver)
      {
        continue;
      }
      // Check if the employee is on leave by matching the employee ID and date
      bool isOnLeave = false;

      // print('date cheching on leaves : $date');
      final results = await Future.wait([
        databaseHelper.checkMaternalLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkMarriageLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkPaternalLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkSickLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkCasualLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkEarnedLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkWithoutPayLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkRestLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkOtherLeaveExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkHolidayExists(macId: macId, empId: int.parse(emp.employeeId), date: date),
        databaseHelper.checkGeneralDayExists(macId: macId,empId:int.parse(emp.employeeId), date: date )
      ]);

      Map<String,dynamic>? rule3 =await  databaseHelper.getRuleDetail( int.parse(emp.employeeId), 2, macId: macId);
      if(rule3!=null && rule3['ruleStatus']==1){
        String savedDays = rule3['param1'] ?? '';
        List<String> savedDaysList = savedDays.split(',');
        isOnLeave = isOnLeave|| isWeekend(DateTime.parse(date),savedDaysList);
      }

      isOnLeave = isOnLeave||results.any((exists) => exists);

      // If the employee is not on leave, add them to the tempAbsent list
      if (!isOnLeave) {
        tempAbsent.add(emp);
      }
    }

    absentList = tempAbsent;
    notifyListeners();
  }

  Future<bool> checkthisEmployeePunchTimeOverOrnot(DateTime tempDateTime, String empId,{required String macId}) async {

    final Map<String, dynamic>? perPersonStartTimeRules = await databaseHelper.getRuleDetail(int.parse(empId), 0,macId: macId);

    if (perPersonStartTimeRules == null || perPersonStartTimeRules.isEmpty) {
      return true;
    }

    // print('perPersonStartTimeRules empID:$empId: $perPersonStartTimeRules');
    if (perPersonStartTimeRules['param3'] != null &&
        perPersonStartTimeRules['param3'] != "" &&
        (perPersonStartTimeRules['param3'] == 'normal' || perPersonStartTimeRules['param3'] == 'special')) {
      return OtherRules(tempDateTime,perPersonStartTimeRules,empId);
    }


    final String allowedStartTime = perPersonStartTimeRules['param1']??"08:00";


    DateTime allowedStartDateTime = DateTime(
        0, 1, 1,
        int.parse(allowedStartTime.split(":")[0]),
        int.parse(allowedStartTime.split(":")[1])
    );

    DateTime currentTime = DateTime.now();
    DateTime currentTimeOnly = DateTime(0, 1, 1, currentTime.hour, currentTime.minute);

    // print('finish punch time: ${currentTimeOnly.isAfter(allowedStartDateTime)} $currentTimeOnly and $allowedStartDateTime');
    return currentTimeOnly.isAfter(allowedStartDateTime);
  }

  Future<bool> OtherRules(DateTime tempDateTime, Map<String, dynamic> perPersonStartTimeRules,String empId) async {
    String type = perPersonStartTimeRules['param3'];
    TimeOfDay startTime = TimeOfDay(hour: 08, minute: 00);
    if(type=="normal")
    {
      try{
        List<dynamic> workingDecoded = jsonDecode(perPersonStartTimeRules['param1'] ?? '[]');
        // print('workingDecode: $workingDecoded');
        startTime = _parseTimeOfDay(workingDecoded[0]['start']);
      }catch(e)
      {
        print('Normal Rule failed');
      }
      //check need with temp time

    }
    else
    {
      try {
        List<Map<String, dynamic>> oneEmployeeData = await databaseHelper.getAllSpecialForEmployee(
          empId,
          macId: FaceLocalData.employeeMacId,
        );

        if (oneEmployeeData.isEmpty) {
          print('No special data for employee.');
          // fallback behavior: leave startTime as-is or set a default
        } else {
          final targetDate = tempDateTime.toIso8601String().split('T').first;

          // find a record with matching date; if none, use the first record as fallback
          final Map<String, dynamic> selectedRecord = oneEmployeeData.firstWhere(
                (r) => r['date'] == targetDate,
            orElse: () => oneEmployeeData[0],
          );

          // print('Selected record: $selectedRecord');

          // safe JSON decode
          List<dynamic> workingDecoded;
          try {
            workingDecoded = jsonDecode(selectedRecord['param1'] ?? '[]') as List<dynamic>;
          } catch (err) {
            print('JSON decode failed: $err');
            workingDecoded = [];
          }

          // check array and expected structure before accessing
          if (workingDecoded.isNotEmpty && workingDecoded[0] is Map && workingDecoded[0]['start'] != null) {
            startTime = _parseTimeOfDay(workingDecoded[0]['start']);
            print('startTime set to $startTime');
          } else {
            print('No valid start time in selected record. Consider fallback behavior here.');
            // fallback: try other entries or set default startTime if needed
          }
        }
      } catch (e, st) {
        print('crash: $e\n$st');
      }

    }

    DateTime allowedStartDateTime = convertTimeOfDayToDateTime(startTime);
    // print('allowedStartDateTime : ${allowedStartDateTime.toIso8601String()}');

    DateTime currentTime = DateTime.now();
    DateTime currentTimeOnly = DateTime(0, 1, 1, currentTime.hour, currentTime.minute);

    // print('finish punch time: ${currentTimeOnly.isAfter(allowedStartDateTime)} $currentTimeOnly and $allowedStartDateTime');
    return currentTimeOnly.isAfter(allowedStartDateTime);

  }

  TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  DateTime convertTimeOfDayToDateTime(TimeOfDay time) {
    final now = DateTime.now();
    return DateTime(
      0,
      1,
      1,
      time.hour,
      time.minute,
    );
  }


  bool isWeekend(DateTime date, List<String> savedDaysList) {
    final weekdayName = _getWeekdayName(date);


    return savedDaysList.contains(weekdayName);
  }

  String _getWeekdayName(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return weekdays[date.weekday - 1];
  }



  Future<void> updateAttendanceSummary(BuildContext context,
      {DateTime? month}) async {
    final eProvider = Provider.of<EmployeeProvider>(context,listen:false);
    // print('updateAttendanceSummary');
    if(employee!.salaryRules!.length>3)
    {
      await setBasicValue(employee!.employeeId);
    }
    else
    {
      await setBasicValue("999");
    }
    if(!context.mounted)
      return;
    final now =
    await Provider.of<TimeProvider>(context, listen: false).currentDateTime;
    final targetMonth = month ?? DateTime(now.year, now.month);

    final employeeSideLeaveProvider = Provider.of<EmployeeSideLeaveProvider>(
      context,
      listen: false,
    );

    final List<AttendanceModel> monthlyAttendance = all_Attendance.where((att) =>
    att.date.year == targetMonth.year &&
        att.date.month == targetMonth.month &&
        att.empId == _employee?.employeeId &&
        att.macId == _employee?.macAddress).toList();

    final attendedDays = monthlyAttendance.map((e) => e.date.day).toSet();

    final isCurrentMonth =
        targetMonth.year == now.year && targetMonth.month == now.month;

    final totalDaysInMonth =
        DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
    final lastDayToCheck = isCurrentMonth ? now.day : totalDaysInMonth;

    int absentCount = 0;
    int lateInCount = 0;
    int leavesCount = 0;
    double overtimeCount = 0;
    List<LeaveApplication> all =await databaseHelper.getApplicationsByMac(FaceLocalData.employeeMacId);
    for (int day = 1; day <= lastDayToCheck; day++) {
      DateTime date = DateTime(targetMonth.year, targetMonth.month, day);
      bool onLeave = await _isOnLeave(all,date,macId:FaceLocalData.employeeMacId,empId: _employee!.employeeId!);
      if (!attendedDays.contains(day)&&!_isHoliday(date)&&!_isWeekend(date)&&!onLeave) {
        absentCount++;
        print('Absent detected on day $day');
      }
    }

    // leaves Count
    employeeSideLeaveProvider.currentEmployeeLeaves
        .forEach((l) => print("time ${l.startDate} - ${l.endDate}"));
    print('length of leave: ${employeeSideLeaveProvider.currentEmployeeLeaves.length}');
    final leavesCountInTargetMonth = employeeSideLeaveProvider.currentEmployeeLeaves
        .where((l) => l.status.toLowerCase() == 'approved_admin')
        .fold<int>(0, (total, l) {
      DateTime? start;
      DateTime? end;

      try {
        start = DateTime.parse(l.startDate);
      } catch (_) {
        return total; // skip invalid startDate
      }

      if (l.endDate != null && l.endDate!.isNotEmpty) {
        try {
          end = DateTime.parse(l.endDate!);
        } catch (_) {
          end = start; // fallback to 1 day
        }
      } else {
        end = start; // count as 1 day if no endDate
      }

      // Count only days in the target month
      for (DateTime d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
        if (d.year == targetMonth.year && d.month == targetMonth.month) {
          total += 1;
        }
      }

      return total;
    });

    print('Total leave days in target month: $leavesCountInTargetMonth');
    leavesCount = leavesCountInTargetMonth;
    print('leave count : $leavesCount');
    if(absentCount>=leavesCount)
    {
      absentCount-=leavesCount;
    }

    // Overtime Counts



    // for (var overtime in CurrentOvertimeEmployee) {
    //   final overtimeDate = DateTime.parse(overtime.date!);
    //   if (overtimeDate.year == targetMonth.year &&
    //       overtimeDate.month == targetMonth.month) {
    //     overtimeCount += (getTotalHour(overtime.start_time, overtime.end_time));
    //   }
    // }

    // First day of month
    DateTime fromDate = DateTime(targetMonth.year, targetMonth.month, 1);

// Last day of month
    DateTime toDate = DateTime(targetMonth.year, targetMonth.month + 1, 0);
    List<AttendanceEntry> currentEmployeeCurrentMonth = await SaveLocally(
      eProvider,
      filteredListAll: all_Attendance,
      filteredList: monthlyAttendance,
      selectedMonth: targetMonth,
      fromDate: fromDate,
      toDate: toDate,
    );
    double totalOvertime =calculateTotalOvertime(currentEmployeeCurrentMonth);

    // Update _attendanceData
    for (var item in _attendanceData) {
      switch (item['type']) {
        case 'absent':
          item['count'] = absentCount.toString();
          break;
        case 'late in':
          item['count'] = lateInCount.toString();
          break;
        case 'leaves':
          item['count'] = leavesCount.toString();
          break;
        case 'overtime':
          item['count'] = totalOvertime.toStringAsFixed(2).toString();
          break;
      }
    }

    if(context.mounted)
    {
      notifyListeners();
    }
  }


  Future<List<AttendanceEntry>> SaveLocally(
      EmployeeProvider employeeProvider, {
        required List<AttendanceModel> filteredListAll,
        required List<AttendanceModel> filteredList,
        required DateTime selectedMonth,
        required DateTime fromDate,
        required DateTime toDate
      }) async {
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();

    List<AttendanceEntry> attendanceEntries = [];
    List<Map<String, dynamic>> oneEmployeeData = await databaseHelper.getAllSpecialForEmployee(
        employee!.employeeId,
        macId: FaceLocalData.employeeMacId
    );

    DateTime start = fromDate ?? DateTime.now();
    DateTime end = toDate ?? DateTime.now();

    for (DateTime date = start; !date.isAfter(end); date = date.add(Duration(days: 1))) {
      bool haveThisDate = filteredList.map((at) => at.date).contains(date);
      List<String> punchesAsStrings = [];
      List<String> previousPunchesAsStrings = [];

      Map<String, dynamic>? rule0Map = await databaseHelper.getRuleDetail(
          int.parse(employee!.employeeId),
          0,
          macId: FaceLocalData.employeeMacId
      );
      rule0Map ??= await databaseHelper.getRuleDetail(999, 0, macId: FaceLocalData.employeeMacId);
      if(rule0Map==null)
      {
        return [];
      }
      RulesModel rulesModel = RulesModel.fromMap(rule0Map!);

      if (haveThisDate) {
        AttendanceModel attendanceModel = filteredList.firstWhere((at) => at.date == date);
        AttendanceModel? previousAttendanceModel = filteredListAll.firstWhereOrNull(
              (at) => at.date == date.subtract(Duration(days: 1)),
        );

        punchesAsStrings = attendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(attendanceModel.checkIn!))
            : [];
        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];

        AttendanceEntry? attendanceEntry = await convertPunchesWithStrictRules(
            punchesAsStrings,
            previousPunchesAsStrings,
            rulesModel,
            attendanceModel.date,
            oneEmployeeData
        );

        if (attendanceEntry == null) {
          return [];
        }
        attendanceEntries.add(attendanceEntry);
      } else {
        AttendanceModel? previousAttendanceModel = filteredListAll.firstWhereOrNull(
              (at) => at.date == date.subtract(Duration(days: 1)),
        );

        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];

        AttendanceEntry? attendanceEntry = await convertPunchesWithStrictRules(
            punchesAsStrings,
            previousPunchesAsStrings,
            rulesModel,
            date,
            oneEmployeeData
        );

        if (attendanceEntry == null) {
          return [];
        }
        attendanceEntries.add(attendanceEntry);
      }
    }


    return attendanceEntries;
  }


  Future<AttendanceEntry?> convertPunchesWithStrictRules(
      List<String> punchesAsStrings,
      List<String> previousDayPunchesAsStrings,
      RulesModel rulesModel,
      DateTime date,
      List<Map<String, dynamic>> oneEmployeeData) async {

    // print('--- START convertPunchesWithStrictRules ---');
    // print('Input punches: $punchesAsStrings');
    // print('Previous day punches: $previousDayPunchesAsStrings');
    // print('Date: $date');
    // print('RulesModel: ${rulesModel.toString()}');

    String? _selectedType;
    List<String> normalAllRules = [];
    Set<int> overtimeIndices = {};

    // ========== PARSE RULES ==========
    if (rulesModel.param3 == 'normal') {
      _selectedType = rulesModel.param3;
      // print('Rule type: $_selectedType');

      List<dynamic> workingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
      List<dynamic> overtimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

      for (var now in workingDecoded) {
        normalAllRules.add(now['start']);
        normalAllRules.add(now['end']);
      }

      for (var now in overtimeDecoded) {
        overtimeIndices.add(normalAllRules.length);
        normalAllRules.add(now['start']);
        overtimeIndices.add(normalAllRules.length);
        normalAllRules.add(now['end']);
      }
    } else if (rulesModel.param3 == 'special') {
      _selectedType = rulesModel.param3;
      // print('Rule type: $_selectedType');
      bool found = false;

      for (var now in oneEmployeeData) {
        if (now['date'] == date.toIso8601String().split('T').first) {
          found = true;

          List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
          List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');

          for (var now in workingDecoded) {
            normalAllRules.add(now['start']);
            normalAllRules.add(now['end']);
          }

          for (var now in overtimeDecoded) {
            overtimeIndices.add(normalAllRules.length);
            normalAllRules.add(now['start']);
            overtimeIndices.add(normalAllRules.length);
            normalAllRules.add(now['end']);
          }

          break;
        }
      }

      if (!found) {
        // print('No special rule found for this employee, loading default rule 0.');
        Map<String, dynamic>? rule0Map = await faceDatabaseHelper().getRuleDetail(
            999, 0, macId: FaceLocalData.employeeMacId);
        RulesModel rulesModel = RulesModel.fromMap(rule0Map!);

        List<dynamic> tempWorkingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
        List<dynamic> tempOvertimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

        for (var now in tempWorkingDecoded) {
          normalAllRules.add(now['start']);
          normalAllRules.add(now['end']);
        }

        for (var now in tempOvertimeDecoded) {
          overtimeIndices.add(normalAllRules.length);
          normalAllRules.add(now['start']);
          overtimeIndices.add(normalAllRules.length);
          normalAllRules.add(now['end']);
        }
      }
    } else {
      print('Legacy rule format');
      normalAllRules.add(rulesModel.param1 ?? "00:00");
      normalAllRules.add(rulesModel.param2 ?? "00:00");
      normalAllRules.add(rulesModel.param3 ?? "00:00");
      normalAllRules.add(rulesModel.param4 ?? "00:00");

      String param5 = rulesModel.param5 ?? "00:00";
      String param6 = rulesModel.param6 ?? "00:00";

      if (param5 != "00:00" || param6 != "00:00") {
        overtimeIndices.add(4);
        overtimeIndices.add(5);
      }

      normalAllRules.add(param5);
      normalAllRules.add(param6);
    }

    print('Parsed normalAllRules: $normalAllRules');
    print('Parsed overtimeIndices: $overtimeIndices');

    if (normalAllRules.isEmpty || checkAllZeroZero(normalAllRules)) {
      print('No valid rules found, returning null.');
      return null;
    }

    // ========== Handle overnight shift ==========
    print('Before overnight handling punches: $punchesAsStrings');
    if (isTimeGreater(normalAllRules[0], normalAllRules.last)) {
      final targetTime = parseTime(normalAllRules[0]);
      final oneHourBefore = targetTime.subtract(const Duration(hours: 1));
      final oneHourAfter = targetTime.add(const Duration(hours: 1));

      // Remove closest punch
      String? closestPunchToRemove;
      Duration smallestDifferenceToRemove = const Duration(days: 365);
      for (final punchTimeStr in punchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);
        final isWithinWindow = (currentPunchTime.isAfter(oneHourBefore) ||
            currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
            (currentPunchTime.isBefore(oneHourAfter) ||
                currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();
          if (difference < smallestDifferenceToRemove) {
            smallestDifferenceToRemove = difference;
            closestPunchToRemove = punchTimeStr;
          }
        }
      }
      if (closestPunchToRemove != null) {
        print('Removed punch for overnight: $closestPunchToRemove');
        punchesAsStrings.remove(closestPunchToRemove);
      }

      // Add previous day punch if exists
      String? closestPreviousPunch;
      Duration smallestDifference = const Duration(days: 365);
      for (final punchTimeStr in previousDayPunchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);
        final isWithinWindow = (currentPunchTime.isAfter(oneHourBefore) ||
            currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
            (currentPunchTime.isBefore(oneHourAfter) ||
                currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();
          if (difference < smallestDifference) {
            smallestDifference = difference;
            closestPreviousPunch = punchTimeStr;
          }
        }
      }
      if (closestPreviousPunch != null) {
        print('Added previous day punch for overnight: $closestPreviousPunch');
        punchesAsStrings.insert(0, closestPreviousPunch);
      }
    }

    List<String> punches = List.from(punchesAsStrings);
    punches.sort();
    print('Sorted punches after overnight handling: $punches');

    // ========== Match punches to rules ==========
    List<String> takenPunches = [];
    for (int i = 0; i < normalAllRules.length; i++) {
      String previousTime = normalAllRules[(i - 1 + normalAllRules.length) % normalAllRules.length];
      String currentTime = normalAllRules[i];
      String nextTime = normalAllRules[(i + 1) % normalAllRules.length];

      String leftSideBorder = findMiddleTime(previousTime, currentTime);
      String rightSideBorder = findMiddleTime(currentTime, nextTime);

      bool matchone = false;
      for (int j = 0; j < punches.length; j++) {
        if (inclusiveInorNot(leftSideBorder, rightSideBorder, punches[j])) {
          matchone = true;
          takenPunches.add(punches[j]);
          punches.removeAt(j);
          break;
        }
      }

      if (!matchone) {
        for (int j = punches.length - 1; j >= 0; j--) {
          if (inclusiveInorNot(previousTime, currentTime, punches[j])) {
            matchone = true;
            takenPunches.add(punches[j]);
            punches.removeAt(j);
            break;
          }
        }
      }

      if (!matchone) {
        takenPunches.add('00:00');
      }
    }

    print('Taken punches matched to rules: $takenPunches');

    // ========== Calculate overtime ==========
    String overtimeHours = "0:00";
    List<int> sortedIndices = [];

    if (overtimeIndices.isNotEmpty) {
      Duration totalOvertime = Duration.zero;
      sortedIndices = overtimeIndices.toList()..sort();
      print('Sorted overtime indices: $sortedIndices');

      for (int i = 0; i < sortedIndices.length; i += 2) {
        if (i + 1 >= sortedIndices.length) break;

        int inIndex = sortedIndices[i];
        int outIndex = sortedIndices[i + 1];

        if (inIndex >= takenPunches.length || outIndex >= takenPunches.length) continue;

        String inTime = takenPunches[inIndex];
        String outTime = takenPunches[outIndex];

        if (inTime == '00:00' || outTime == '00:00') continue;

        try {
          List<String> startParts = inTime.split(':');
          List<String> endParts = outTime.split(':');
          int startMinutes = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
          int endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
          if (endMinutes < startMinutes) endMinutes += 24 * 60;
          totalOvertime += Duration(minutes: endMinutes - startMinutes);
        } catch (e) {
          print('Error calculating overtime: $e');
        }
      }

      int hours = totalOvertime.inHours;
      int minutes = totalOvertime.inMinutes % 60;
      overtimeHours = "$hours:${minutes.toString().padLeft(2, '0')}";
    }

    print('Overtime hours: $overtimeHours');
    print('--- END convertPunchesWithStrictRules ---');

    return AttendanceEntry(
      empId: rulesModel.empId!,
      in1: jsonEncode(takenPunches),
      out1: "${takenPunches.length > 0 ? takenPunches.length : null}",
      in2: overtimeHours,
      out2: jsonEncode(sortedIndices),
      in3: "",
      out3: "",
      date: date.toIso8601String(),
    );
  }


  double calculateTotalOvertime(List<AttendanceEntry> currentEmployeeCurrentMonth) {
    double totalOvertime = 0.0;

    for (AttendanceEntry entry in currentEmployeeCurrentMonth) {
      // Get overtime hours from in2 field (stored as "3:40" format)
      String overtimeStr = entry.in2 ?? "0:00";

      try {
        List<String> parts = overtimeStr.split(':');
        if (parts.length == 2) {
          int hours = int.parse(parts[0]);
          int minutes = int.parse(parts[1]);

          // Convert to decimal hours
          double dayOvertime = hours + (minutes / 60.0);
          totalOvertime += dayOvertime;
        }
      } catch (e) {
        print('Error parsing overtime for date ${entry.date}: $e');
      }
    }

    return totalOvertime;
  }


  DateTime parseTime(String timeString) {
    // Use a fixed date (like Jan 1, 2000) for all time comparisons
    const fixedYear = 2000;
    const fixedMonth = 1;
    const fixedDay = 1;

    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Creates a DateTime object based only on the time components
    return DateTime(fixedYear, fixedMonth, fixedDay, hour, minute);
  }

  bool isTimeGreater(String time1, String time2) {
    // Parse hours and minutes
    final parts1 = time1.split(':').map(int.parse).toList();
    final parts2 = time2.split(':').map(int.parse).toList();

    final totalMinutes1 = parts1[0] * 60 + parts1[1];
    final totalMinutes2 = parts2[0] * 60 + parts2[1];

    return totalMinutes1 > totalMinutes2;
  }

  bool checkAllZeroZero(List<String> normalAllRules) {
    for (var element in normalAllRules) {
      if (element != '00:00') {
        return false;
      }
    }
    return true;
  }

  // Future<List<List<String>>> saveLocally({required List<AttendanceModel> attModel}) async {
  //   final faceDatabaseHelper dbHelper = faceDatabaseHelper();
  //
  //   List<List<String>> all = [];
  //   List<Map<String, dynamic>> oneEmployeeData = await databaseHelper.getAllSpecialForEmployee(employee!.employeeId,macId: employee!.macAddress!);
  //
  //
  //   for (AttendanceModel attendanceModel in attModel) {
  //     final List<String> punchesAsStrings = attendanceModel.checkIn != null ? List<String>.from(jsonDecode(attendanceModel.checkIn!)) : [];
  //     // print("CheckIn Times : $punchesAsStrings");
  //
  //     Map<String, dynamic>? rule0Map = await dbHelper.getRuleDetail(int.parse(attendanceModel.empId), 0,macId:  attendanceModel.macId!);
  //     // print('rule0Map $rule0Map');
  //
  //     rule0Map ??= await dbHelper.getRuleDetail(999, 0,macId: attendanceModel.macId!);
  //
  //     RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
  //
  //
  //     List<String> now = await convertPunchesWithStrictRules(punchesAsStrings, rulesModel, attendanceModel.date, oneEmployeeData);
  //     // print('overtime Times : $now');
  //     all.add(now);
  //
  //   }
  //
  //
  //
  //   return all;
  // }
  //
  // Future<List<String>> convertPunchesWithStrictRules(List<String> punchesAsStrings, RulesModel rulesModel,
  //     DateTime date, List<Map<String, dynamic>> oneEmployeeData) async {
  //   String? _selectedType;
  //   List<String> punches = List.from(punchesAsStrings);
  //   punches.sort();
  //   List<String> normalAllRules = [];
  //   int normalTimeLength = 0;
  //
  //   if (rulesModel.param3 == 'normal') {
  //     _selectedType = rulesModel.param3;
  //     // print('now1 : $_selectedType');
  //     List<dynamic> workingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
  //     List<dynamic> overtimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');
  //
  //     for (var now in workingDecoded) {
  //       normalAllRules.add(now['start']);
  //       normalAllRules.add(now['end']);
  //       normalTimeLength+=2;
  //     }
  //
  //     for (var now in overtimeDecoded) {
  //       normalAllRules.add(now['start']);
  //       normalAllRules.add(now['end']);
  //     }
  //
  //     // print('now5 : $_selectedType');
  //   } else if (rulesModel.param3 == 'special') {
  //     _selectedType = rulesModel.param3;
  //     bool found = false;
  //     for (Map<String, dynamic> now in oneEmployeeData) {
  //       if (now['date'] == date.toIso8601String().split('T').first) {
  //         found = true;
  //         List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
  //         List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');
  //
  //         for (var now in workingDecoded) {
  //           normalAllRules.add(now['start']);
  //           normalAllRules.add(now['end']);
  //           normalTimeLength+=2;
  //         }
  //
  //         for (var now in overtimeDecoded) {
  //           normalAllRules.add(now['start']);
  //           normalAllRules.add(now['end']);
  //         }
  //
  //         break;
  //       }
  //     }
  //     if (!found) {
  //       Map<String, dynamic>? rule0Map = await faceDatabaseHelper().getRuleDetail(999, 0,macId: FaceLocalData.employeeMacId);
  //       RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
  //       List<dynamic> tempWorkingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
  //       List<dynamic> tempOvertimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');
  //
  //       for (var now in tempWorkingDecoded) {
  //         normalAllRules.add(now['start']);
  //         normalAllRules.add(now['end']);
  //       }
  //
  //       for (var now in tempOvertimeDecoded) {
  //         normalAllRules.add(now['start']);
  //         normalAllRules.add(now['end']);
  //       }
  //     }
  //     // if (!found) {
  //     //   DSnackBar.informationSnackBar(title: 'Please Select all dates Time');
  //     // }
  //   } else {
  //     normalAllRules.add(rulesModel.param1 ?? "00:00");
  //     normalAllRules.add(rulesModel.param2 ?? "00:00");
  //     normalAllRules.add(rulesModel.param3 ?? "00:00");
  //     normalAllRules.add(rulesModel.param4 ?? "00:00");
  //     normalAllRules.add(rulesModel.param5 ?? "00:00");
  //     normalAllRules.add(rulesModel.param6 ?? "00:00");
  //   }
  //
  //
  //   List<String> takenPunches = [];
  //   for (int i = 0; i < normalAllRules.length; i++) {
  //     String previousTime = normalAllRules[(i - 1 + normalAllRules.length) % normalAllRules.length];
  //     String currentTime = normalAllRules[i];
  //     String nextTime = normalAllRules[(i + 1) % normalAllRules.length];
  //
  //     String leftSideBorder = findMiddleTime(previousTime, currentTime);
  //     String rightSideBorder = findMiddleTime(currentTime, nextTime);
  //
  //     bool matchone = false;
  //     for (int i = 0; i < punches.length; i++) {
  //       bool yesIn = inclusiveInorNot(leftSideBorder, rightSideBorder, punches[i]);
  //       if (yesIn) {
  //         matchone = true;
  //         takenPunches.add(punches[i]);
  //         punches.removeAt(i);
  //         break;
  //       }
  //     }
  //     if (!matchone) {
  //       for (int i = punches.length - 1; i >= 0; i--) {
  //         bool yesIn = inclusiveInorNot(previousTime, currentTime, punches[i]);
  //         if (yesIn) {
  //           matchone = true;
  //           takenPunches.add(punches[i]);
  //           punches.removeAt(i);
  //           break;
  //         }
  //       }
  //     }
  //     if(!matchone)
  //     {
  //       takenPunches.add('00:00');
  //     }
  //   }
  //   List<String> overtimeOnes = [];
  //   if (takenPunches.length > normalTimeLength) {
  //     overtimeOnes = takenPunches.sublist(normalTimeLength);
  //   }
  //
  //   // print('overtimeOnes: $overtimeOnes');
  //   return overtimeOnes;
  //
  // }

  String findMiddleTime(String startTime, String endTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1)); // Adjust for the next day
    }

    int differenceInMinutes = end.difference(start).inMinutes;

    if (differenceInMinutes < 0) {
      throw ArgumentError("End time cannot be before start time.");
    }

    DateTime middleTime = start.add(Duration(minutes: differenceInMinutes ~/ 2));
    return timeFormat.format(middleTime);
  }

  bool inclusiveInorNot(String startTime, String endTime, String punchTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);
    DateTime punch = timeFormat.parse(punchTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1));
      if (punch.isBefore(start)) {
        punch = punch.add(Duration(days: 1));
      }
    }

    return (punch.isAfter(start) || punch.isAtSameMomentAs(start)) &&
        (punch.isBefore(end) || punch.isAtSameMomentAs(end));
  }

  void setNotificationHandler(Function(String) handler) {
    // print('setNotificationHandler');
    _notificationService.onNotificationReceived = (message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);
      debugPrint(
          'NotificationModel => '
              'id: ${model.id}, '
              'title: ${model.title}, '
              'content: ${model.content}, '
              'seen: ${model.seen}, '
              'receiver: ${model.receiver}, '
              'type: ${model.type}, '
              'date: ${model.date}'
      );

      await NotificationDbHelper().insertNotification(model);

      // Check if content contains "deleted"
      if ((model.content ?? '').toLowerCase().contains('deleted')) {
        // print('foundDelete');
        FaceLocalData.logOut = true;
        return;
      } else if ((model.content ?? '').toLowerCase().contains('updated')) {
        // print('updateNeedfound');
        FaceLocalData.updateNeed = true;
      }

      _unreadCount = await NotificationDbHelper().getUnreadCount();
      // notifyListeners();
      if (FaceLocalData.updateNeed) {
        // print('debug5');

        try {
          Employee? employee = await employeeApiService.fetchEmployeeById(
              deviceMac: FaceLocalData.employeeMacId, employeeId: FaceLocalData.employeeId);
          // print('debug6');
          if(employee==null)
          {
            return;
          }

          await setEmployee(employee!);

          await Future.delayed(Duration(milliseconds: 10));
          // print('debug7');
          FaceLocalData.updateNeed = false;
          FaceLocalData.employeeDepartment = employee.department!;
          FaceLocalData.employeeId = employee.employeeId!;
          FaceLocalData.employeeName = employee.name?.split("<").first ?? "";
          FaceLocalData.employeeMacId = employee.macAddress!;
          FaceLocalData.employeeEmail = LocalData.userEmail;
          await FaceLocalData.saveEmployeeData();
        } catch (e) {
          print('');
        }
      }

      handler(message); // if needed externally
    };
  }

  Future<void> loadUnreadCount() async {
    _unreadCount = await NotificationDbHelper().getUnreadCount();
    notifyListeners();
  }

  Future<void> connectNotificationSocket(
      String macId, String employeeId) async {
    await _notificationService.connect(macId, employeeId);
  }

  void disconnectNotificationSocket() {
    _notificationService.disconnect();
  }

  Future<void> pushDoneAttendancesToApi(BuildContext context) async {
    bool someChanges = false;
    List<AttendanceModel> tempAllAttendance =
    await allEmployeeattendanceDatabase.getAllAttendance(macId: FaceLocalData.employeeMacId);
    final doneList = tempAllAttendance.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      // debugPrint('No complete records to sync.');
      return;
    }

    // debugPrint('Total complete records to sync: ${doneList.length}');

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
        else
        {
          someChanges = true;
        }
        // await Future.delayed(Duration(milliseconds: 100));

        await changethestatustoSynced(context,empId, macId, date);
      } catch (e) {
        print('attendace data not update to server');
        return;
      }
    }

    // debugPrint('✅ All complete attendance records pushed.');
  }

  Future<void> changethestatustoSynced(
      BuildContext context,String empId, String macId, String date) async {
    await allEmployeeattendanceDatabase.changethestatustoSynced(
        empId: empId, date: date, macId: macId);
    await loadAttendance(context,macId: macId);
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }

  String? timeOfDayToString(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> loadEmployee() async {
    _employee = await _db.get();
    notifyListeners();
  }

  Future<void> clearEmployee() async {
    await _db.clear();
    _employee = null;
    notifyListeners();
  }

  Future<void> fetchAndSetEmployee({
    required String deviceMac,
    required String employeeId,
  }) async {
    final employee = await employeeApiService.fetchEmployeeById(
      deviceMac: deviceMac,
      employeeId: employeeId,
    );

    if (employee != null) {
      await setEmployee(employee);
    } else {
      print('No matching employee found');
    }
  }

  static String _formattedTime() {
    return DateFormat('hh : mm : ss a').format(DateTime.now());
  }

  static String _formattedDate() {
    return DateFormat('d MMMM y, EEEE').format(DateTime.now());
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      _currentTime = DateFormat('hh : mm :ss a').format(now);
      _currentDate = DateFormat('d MMMM y, EEEE').format(now);
      notifyListeners();
    });
  }

  Future<void> insertEmployeeAttendance(AttendanceModel attendanceModel,
      {List<List<String>>? listOfDevices,required String macId}) async {
    if (listOfDevices == null) {
      await allEmployeeattendanceDatabase.insertOrUpdateAttendance(attendanceModel,macId:macId);
    } else {
      for (var now in listOfDevices) {
        attendanceModel.macId = now.first;
        await allEmployeeattendanceDatabase
            .insertOrUpdateAttendance(attendanceModel,macId:macId);
      }
    }
    await loadAttendanceData(); // Reload attendance data after insertion
  }

  Future<void> updateCheckInByEmpDateMacId(
      {required String empId,
        required String date, // Format: yyyy-MM-dd
        required String macId,
        required String updatedCheckInJson,
        required String updatedCheckOut,
        List<List<String>>? currentEmployeeDeviceList}) async {
    if (currentEmployeeDeviceList == null) {
      await allEmployeeattendanceDatabase.updateCheckInByEmpDateMacId(
          macId: macId,
          date: date,
          empId: empId,
          updatedCheckInJson: updatedCheckInJson,
          updatedCheckOutJson: updatedCheckOut);
    } else {
      for (var now in currentEmployeeDeviceList) {
        await allEmployeeattendanceDatabase.updateCheckInByEmpDateMacId(
            macId: now.first,
            date: date,
            empId: empId,
            updatedCheckInJson: updatedCheckInJson,
            updatedCheckOutJson: updatedCheckOut
        );
      }
    }

    loadAttendanceData();
  }

  Future<AttendanceModel?> getTodayAttendanceDataIfGiven(
      String empId, DateTime dateTime,{required String macId}) async {
    // print('all_Attendance length: ${all_Attendance.length}');
    DateTime today = dateTime;

    // Normalize today's date (remove time part)
    DateTime normalizedToday = DateTime(today.year, today.month, today.day);
    AttendanceModel? tempModel = await allEmployeeattendanceDatabase.getAttendanceByDateAndDateWise(empId, today,macId:macId);

    // for (var attendance in all_Attendance) {
    //   // print('attendance.empId: ${attendance.empId}');
    //   if (attendance.empId == empId) {
    //     DateTime attendanceDate = DateTime(
    //       attendance.date.year,
    //       attendance.date.month,
    //       attendance.date.day,
    //     );
    //
    //     if (attendanceDate == normalizedToday) {
    //       return attendance;
    //     }
    //   }
    // }
    print('attendanceMOdel : ${tempModel?.checkIn??""}');

    return tempModel; // No matching record found
  }

  Future<AttendanceModel?> getAttendanceDatabyDate(
      String empId, DateTime dateTime,{required String macId}) async {
    final attendance = await allEmployeeattendanceDatabase
        .getAttendanceByDateAndDateWise(empId, dateTime,macId:macId);
    return attendance;
  }

  Future<void> loadAttendanceData() async {
    all_Attendance = await allEmployeeattendanceDatabase.getAllAttendance(
        macId: FaceLocalData.employeeMacId);
    notifyListeners();
  }

  Future<bool> setPhoneLogValidity(String email, bool value) async {
    return await employeeApiService.updatePhoneLogValidity(
        email: email, value: value);
  }

  void showLoadingAndLogout(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Logging out...',
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ],
          ),
        ),
      ),
    );
    await Future.delayed(Duration(seconds: 1));

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
          (Route<dynamic> route) => false,
    );
    clearEmployee();
    await LocalData.clearLocalData('faceAttendanceEmployeeId');
    LocalData.faceAttendanceEmployeeId = null;
    FaceLocalData.resetEmployee();
    await NotificationDbHelper().clearAllNotifications();
    CurrentEmployeeDatabase().clear();
    clearData();
    FaceLocalData.logOut = false;
    resetFullData();
  }

  Future<void> resetFullData() async {
    // final currentEmployeeAtDatabase = CurrentEmployeeAttendanceDatabase();
    final allAttendanceDatabase = AllAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final deviceDatabase = DeviceDatabase();
    final notiDbHelper = NotificationDbHelper();
    final uDatabase = UserDatabase();

    await allAttendanceDatabase.clearAllAttendanceTables();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    await FaceLocalData.resetAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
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

  Future<bool> _isOnLeave(List<LeaveApplication> all, DateTime tempDateTime,{required String macId,required String empId})  async {

    for (var leaveApplication in all) {
      DateTime startDate = DateTime.parse(leaveApplication.startDate);
      if(leaveApplication.endDate.isEmpty)
      {
        leaveApplication.endDate = leaveApplication.startDate;
      }
      DateTime endDate = DateTime.parse(leaveApplication.endDate);
      // print('parse check2: $startDate');
      // print('parse check3: $endDate');

      // Check if the employee is on leave and the punch time status is true
      // print('leaveApplication: ${leaveApplication.employeeId} and status : ${leaveApplication.status} &&');
      if (leaveApplication.employeeId == empId &&
          !tempDateTime.isBefore(startDate) &&
          !tempDateTime.isAfter(endDate) &&
          leaveApplication.status.toLowerCase() == 'approved_admin') {

        return true;
        print(' leave have');
        break;

      } else {
        // print(' condition failed:');
        // print('employeeId match: ${leaveApplication.employeeId == empId} ');
        //
        // print('not before start: ${!tempDateTime.isBefore(startDate)} '
        //     '(${tempDateTime} vs ${startDate})');
        // print('not after end: ${!tempDateTime.isAfter(endDate)} '
        //     '(${tempDateTime} vs ${endDate})');
        // print('status check: ${leaveApplication.status.toLowerCase() == "approved_admin"} '
        //     '(${leaveApplication.status.toLowerCase()})');
      }

      String date = tempDateTime.toIso8601String().split('T').first;
      final results = await Future.wait([
        databaseHelper.checkMaternalLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkMarriageLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkPaternalLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkSickLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkCasualLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkEarnedLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkWithoutPayLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkRestLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkOtherLeaveExists(macId: macId, empId: int.parse(empId), date: date),
        databaseHelper.checkHolidayExists(macId: macId, empId: int.parse(empId), date: date)
      ]);
      return results.any((exists) => exists);


    }

    return false;
  }
}
