import 'dart:convert';

import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/employeeStatus.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/mac_and_empid.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/OvertimeEmployeeDatabase.dart';
import '../database/admin_as_employee_database.dart';
import '../database/all_attendance_database.dart';
import '../database/leave_application_database.dart';
import '../localData/face_localdata.dart';
import '../models/attendance_model.dart';
import '../models/employee.dart';
import '../models/overtimeemployee.dart';
import '../services/admin_login_service.dart';
import '../services/employee_api_service.dart';

class DailyAttendanceProvider extends ChangeNotifier {
  final employeeApiServive = EmployeeApiService();
  final adminApiService = AdminLoginService();
  final databaseHelper = faceDatabaseHelper();
  final allAttendanceLocalStorage = AllAttendanceDatabase();
  final overtimeEmployeeDatabase = OvertimeEmployeeDatabase();
  final adminAsEmployeeDatabase = AdminAsEmployeeDatabase();
  DateTime? _selectedDate;
  bool _selectedLateFilter =false;

  DateTime? get selectedDate => _selectedDate;
  final String tempPicture =
      "https://img.freepik.com/premium-vector/avatar-profile-icon-flat-style-female-user-profile-vector-illustration-isolated-background-women-profile-sign-business-concept_157943-38866.jpg";

  List<Employee> presentList = [];
  List<EmployeeStatus> filteredPresentList = [];
  List<AttendanceModel> presentAttendance = [];
  List<AttendanceModel> allEmployeeAttendances = [];
  List<AttendanceModel> onlyAdminAsEmployeeAttendances = [];
  List<Employee> absentList = [];

  bool doingApiPushAlready = false;

  String? selectedTimeFilter;

  void setTimeFilter(String? timeFilter) {
    selectedTimeFilter = timeFilter;
    notifyListeners();
  }

  void setSelectedLateFilter(bool value) async
  {
    _selectedLateFilter = value;
    notifyListeners();
  }

  bool get selectedLateFilter =>_selectedLateFilter;

  // Filter method to get filtered present list
  Future<void> getFilteredPresentList(BuildContext context) async {

    // print('_selectlatefilter ${_selectedLateFilter}');

    // Case 2: Time filter selected (with or without late filter)
    List<EmployeeStatus> filtered = [];

    for (var employee in presentList) {
       Map<String, dynamic>? perPersonStartTimeRules;

      if (employee.salaryRules == '999') {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.adminMacId);
      } else {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(
            int.parse(employee.employeeId), 0,macId: FaceLocalData.adminMacId);
      }

      if (perPersonStartTimeRules == null || perPersonStartTimeRules.isEmpty) {
        continue;
      }


      String? allowedStartTime = perPersonStartTimeRules['param1']; // "08:00"
      if(allowedStartTime==null)
      {
        perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.adminMacId);

        allowedStartTime =  "08:00";

      }
      final filterTime = selectedTimeFilter;

      if(selectedTimeFilter==null)
      {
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
                .getAllSpecialForEmployee(employee.salaryRules == '999' ? "999" : employee.employeeId,macId: FaceLocalData.adminMacId);

            if (oneEmployeeData[0]['date'] == _selectedDate?.toIso8601String().split('T').first) {
              print('Inside');
              List<dynamic> workingDecoded = jsonDecode(oneEmployeeData[0]['param1'] ?? '[]');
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
    // print('filter length : ${filtered.length}');



    filteredPresentList = filtered;
    notifyListeners();
  }


  void updateSelectedDate(DateTime newDate) {
    _selectedDate = newDate;
    notifyListeners();
  }

  Future<String> giveMeTheName(BuildContext context, String empId) async {
    final employeeProvider =
    Provider.of<EmployeeProvider>(context, listen: false);

    final employee = findEmployeeById(employeeProvider.profiles, empId);
    return employee?.name?.split("<").first ?? "not found";
  }

  Employee? findEmployeeById(List<Employee> profiles, String empId) {
    for (var e in profiles) {
      if (e.id == empId) return e;
    }
    return null; // Not found
  }

  Employee? _employee;
  Employee? get employee => _employee;

  Future<void> setAdMinAsEmployee(Employee employee) async
  {
    _employee = employee;
    notifyListeners();
    adminAsEmployeeDatabase.insertOrUpdateEmployeeAsAdmin(employee.toMap());
    FaceLocalData.adminEmployeeId = employee.employeeId;
    FaceLocalData.adminAsEmployeeMacId = employee.macAddress??"";
    FaceLocalData.saveAdminData();
  }
  Future<void> refreshAdminEmployee(BuildContext context) async
  {
    if(_employee!=null)
      {
        if(!context.mounted)
          {
            return;
          }
        final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
        for(Employee e in employeeProvider.profiles)
          {
            if(e.employeeId==_employee?.employeeId&& e.macAddress==_employee?.macAddress)
              {
                _employee = e;
                notifyListeners();
                break;
              }
          }
      }
    else
      {
        final tempMap = await adminAsEmployeeDatabase.getEmployeeAsAdminByEmployeeId(FaceLocalData.adminEmployeeId);
        if(tempMap!=null)
          {
            _employee = Employee.fromMap(tempMap);
            notifyListeners();
          }

      }

  }
  Future<void> refreshAdminEmployeeAttendanceOnlyLocal(
      BuildContext context,
      ) async {
    if (_employee != null) {
      try {
        adminAllAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(
            empId: _employee!.employeeId!, macId: _employee!.macAddress!);
        notifyListeners();
      } catch (e) {
        print('local not found');
      }
    }
  }

  Future<void> refreshAdminEmployeeAttendance(
    BuildContext context,
  ) async {
    if (_employee != null) {
      try {
        adminAllAttendances =
            await getOnlyAdminEmployeeAttendanceData(macId: _employee!.macAddress!, empId: _employee!.employeeId!);
        notifyListeners();
        if (adminAllAttendances.isNotEmpty) {
          allAttendanceLocalStorage.insertMultipleAttendances(adminAllAttendances, macId: _employee!.macAddress!);
        }
        // print('adminAllAttendance: $adminAllAttendances');
      } catch (e) {
        adminAllAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(
            empId: _employee!.employeeId!, macId: _employee!.macAddress!);
        notifyListeners();
      }
    }
  }

  List<AttendanceModel> adminAllAttendances = [];

  AttendanceModel? todayAttendanceAdmin(BuildContext context) {
    if(_employee==null) {
      return null;
    }

    final today =
        Provider.of<TimeProvider>(context, listen: false).currentDateTime;
    try {
      return adminAllAttendances.firstWhere((attendance) =>
      attendance.date.year == today.year &&
          attendance.date.month == today.month &&
          attendance.date.day == today.day &&
          attendance.macId == _employee?.macAddress &&
          attendance.empId == _employee?.employeeId);
    } catch (e) {
      return null;
    }
  }


  Future<void> fetchAttendanceByDateAndDevice(
      BuildContext context, {
        required String macId,
        required String date,
      }) async {
    //   final eProvider = Provider.of<EmployeeProvider>(context,listen: false);
    // try{
    //   final prefs = await SharedPreferences.getInstance();
    //    prefs.setBool('firstTime', false);
    //   eProvider.loadProfiles(fromAdminNavigation: true, macId: macId);
    // }catch(e)
    // {
    //   print('load issue');
    // }
    try {
      allEmployeeAttendances =
      await employeeApiServive.getAllAttendanceDataFromApi(macId: macId);

      await allAttendanceLocalStorage
          .insertMultipleAttendances(allEmployeeAttendances,macId: macId);
    } catch (e) {
      allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: macId);
      print('Internet Or server not theire: $e');
    }
    if(_employee!=null)
      {
        onlyAdminAsEmployeeAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(empId: _employee!.employeeId!, macId: _employee!.macAddress!);
      }

    // if(!context.mounted)
    // {
    //   return;
    // }

        try{
      presentAttendance = allEmployeeAttendances
          .where((at) => at.macId == macId && at.date.toIso8601String().split('T').first == date)
          .toList();
    }catch(e)
    {
      presentAttendance=[];
    }
    // print('allAtten: ${allEmployeeAttendances.length} ${presentAttendance.length}');

    if(!context.mounted)
    {
      return;
    }
    // Get all employees
    List<Map<String,dynamic>> tempData = await UserDatabase().getMacIdUsers(macId);
    List<Employee> allEmployees = tempData.map((e)=>Employee.fromMap(e)).toList();
    List<String> presentEmpIds = presentAttendance.map((a) => a.empId).toList();

    // print('presentEMPid : ${presentEmpIds.length} $presentEmpIds');
    // print('all Employees : $allEmployees');

    presentList = allEmployees
        .where((emp) => presentEmpIds.contains(emp.employeeId.toString())&&isValidEmployee(emp))
        .toList();
    absentList = allEmployees
        .where((emp) => !presentEmpIds.contains(emp.employeeId.toString())&&isValidEmployee(emp))
        .toList();
    // print('allEmployee : $allEmployees ${allEmployees.length}');
    // print('presentEmployee : $presentList ${presentList.length}');
    // print('absentEmployee : $absentList ${absentList.length}');

    await Future.wait([
      FilterAbsentListFromLocal(macId, date),
      getFilteredPresentList(context),

    ]);
    // print('present : $presentList absentListFromServer: $absentList');

    await setShiftData(all:allEmployees,present:presentList,absent:absentList);
    // await FilterAbsentListFromLocal(macId, date);
    //
    // await getFilteredPresentList(context);

    if(!context.mounted)
    {
      return;
    }
    notifyListeners();
  }

  Future<void> fetchAttendanceByDateAndDeviceOffline(
      BuildContext context, {
        required String macId,
        required String date,
      }) async {
    // print('fetch attendanceCall');

      allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: macId);

    // if(!context.mounted)
    // {
    //   return;
    // }

    presentAttendance =
    await allAttendanceLocalStorage.getAllAttendanceFromAllDateWise(
      macId: macId,
      date: date,
    );
    if(_employee!=null){
    adminAllAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(empId: _employee!.employeeId!, macId: _employee!.macAddress!);
    }
    // print('allAtten: ${allEmployeeAttendances.length} ${presentAttendance.length}');

    if(!context.mounted)
    {
      return;
    }
    // Get all employees
    List<Map<String,dynamic>> tempData = await UserDatabase().getMacIdUsers(macId);
    List<Employee> allEmployees = tempData.map((e)=>Employee.fromMap(e)).toList();
    // print("present: ${allEmployees[0].employeeId}");
    // print('length: ${allEmployees.length}');
    // await Future.delayed(Duration(milliseconds: 20));

    // Extract present empIds from attendance list
    List<String> presentEmpIds = presentAttendance.map((a) => a.empId).toList();
    // print('present:$presentEmpIds');
    // print('presentEMPid : ${presentEmpIds.length}');

    // Filter employees who are present
    presentList = allEmployees
        .where((emp) => presentEmpIds.contains(emp.employeeId.toString()))
        .toList();
    absentList = allEmployees
        .where((emp) => !presentEmpIds.contains(emp.employeeId.toString()))
        .toList();
    // print('present:${presentList.length} absent: ${absentList.length}');

    await FilterAbsentListFromLocal(macId, date);

    await getFilteredPresentList(context);
    // print('Afterfilter: present:${presentList.length} absent: ${absentList.length}');

    if(!context.mounted)
    {
      return;
    }
    notifyListeners();
  }

  Future<void> FilterAbsentListFromLocal(String macId, String date) async {
    List<LeaveApplication> all = await databaseHelper.getApplicationsByMac(macId);
    List<Employee> tempAbsent = [];
    DateTime tempDateTime = DateTime.parse(date);
    // print('parse check1: $tempDateTime');

    // Iterate through the absentList and filter out employees who are on leave
    for (var emp in absentList) {
      // Check if the employee is on leave by matching the employee ID and date
      bool isOnLeave = false;

      // print('name : ${emp.name}');
      // Get punch time status for the employee asynchronously
      bool punchTimeOverorNot = await checkthisEmployeePunchTimeOverOrnot(tempDateTime,emp.salaryRules!.length>5?emp.employeeId:"999");

      // // Now check if the employee is on leave
      // for (var leaveApplication in all) {
      //   DateTime startDate = DateTime.parse(leaveApplication.startDate);
      //   if(leaveApplication.endDate.isEmpty)
      //   {
      //     leaveApplication.endDate = leaveApplication.startDate;
      //   }
      //   DateTime endDate = DateTime.parse(leaveApplication.endDate);
      //   // print('parse check2: $startDate');
      //   // print('parse check3: $endDate');
      //
      //   // Check if the employee is on leave and the punch time status is true
      //   // print('leaveApplication: ${leaveApplication.employeeId} and status : ${leaveApplication.status} &&');
      //   if (leaveApplication.employeeId == emp.employeeId &&
      //       !tempDateTime.isBefore(startDate) &&
      //       !tempDateTime.isAfter(endDate) &&
      //       leaveApplication.status.toLowerCase() == 'approved_admin') {
      //
      //     isOnLeave = true;
      //     // print(' leave have');
      //     break;
      //
      //   } else {
      //     // print(' condition failed:');
      //     // print('employeeId match: ${leaveApplication.employeeId == emp.employeeId} '
      //     //     '(${leaveApplication.employeeId} vs ${emp.id})');
      //     // print('not before start: ${!tempDateTime.isBefore(startDate)} '
      //     //     '(${tempDateTime} vs ${startDate})');
      //     // print('not after end: ${!tempDateTime.isAfter(endDate)} '
      //     //     '(${tempDateTime} vs ${endDate})');
      //     // print('status check: ${leaveApplication.status.toLowerCase() == "approved_admin"} '
      //     //     '(${leaveApplication.status.toLowerCase()})');
      //   }
      //
      //
      // }
      // check Locals also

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
      if (!isOnLeave&& punchTimeOverorNot) {
        tempAbsent.add(emp);
      }
      // print('results : $results');
    }

    // Update the absentList to only include employees who are not on leave
    absentList = tempAbsent;
    notifyListeners();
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


  Future<bool> checkthisEmployeePunchTimeOverOrnot(DateTime tempDateTime, String empId) async {

    final Map<String, dynamic>? perPersonStartTimeRules = await databaseHelper.getRuleDetail(int.parse(empId), 0,macId: FaceLocalData.adminMacId);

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





  Future<void> getAllAttendanceDataFromApi({required String macId}) async {
    try {
      allEmployeeAttendances =
      await employeeApiServive.getAllAttendanceDataFromApi(macId: macId);
      allAttendanceLocalStorage
          .insertMultipleAttendances(allEmployeeAttendances,macId: macId);

      if(_employee!=null)
        {
          adminAllAttendances =await allAttendanceLocalStorage.getAttendanceByEmpId(empId: _employee!.employeeId!, macId: _employee!.macAddress!);
        }
    } catch (e) {
      print('Error fetching all attendance data: $e');
      DSnackBar.errorSnackBar(title: "Failed to load all attendance data");
    }
  }

  // Future<AttendanceModel?> getTodayAttendanceDataIfGiven(
  //     String macId,String empId, DateTime dateTime) async {
  //   // print('all_Attendance length: ${allEmployeeAttendances.length}');
  //   DateTime today = dateTime;
  //
  //   // Normalize today's date (remove time part)
  //   DateTime normalizedToday = DateTime(today.year, today.month, today.day);
  //   List<AttendanceModel> OneTempEmployeeAttendances = await allAttendanceLocalStorage.getAttendanceByDateAndDateWise(empId: empId, macId: macId,);
  //
  //   for (var attendance in OneTempEmployeeAttendances) {
  //     // print('attendance.empId: ${attendance.empId}');
  //     if (attendance.empId == empId&&attendance.macId==macId) {
  //       DateTime attendanceDate = DateTime(
  //         attendance.date.year,
  //         attendance.date.month,
  //         attendance.date.day,
  //       );
  //
  //       if (attendanceDate == normalizedToday) {
  //         return attendance;
  //       }
  //     }
  //   }
  //
  //   return null; // No matching record found
  // }

  Future<AttendanceModel?> getTodayAttendanceDataIfGiven(
      String macId,String empId, DateTime dateTime) async {
    // print('all_Attendance length: ${allEmployeeAttendances.length}');
    DateTime today = dateTime;

    // Normalize today's date (remove time part)
    DateTime normalizedToday = DateTime(today.year, today.month, today.day);
    AttendanceModel? OneTempEmployeeAttendances = await allAttendanceLocalStorage.getAttendanceByDateAndDateWise( empId,today, macId: macId,);

    // for (var attendance in OneTempEmployeeAttendances) {
    //   // print('attendance.empId: ${attendance.empId}');
    //   if (attendance.empId == empId&&attendance.macId==macId) {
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

    return OneTempEmployeeAttendances; // No matching record found
  }



  Future<void> insertEmployeeAttendanceToAllEmployeeAttendance(AttendanceModel attendanceModel) async {
    await allAttendanceLocalStorage.insertOrUpdateAttendance(attendanceModel,macId: attendanceModel.macId!);
    // print('attendanceModel : ${attendanceModel.macId} ,${attendanceModel.empId}');
    allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: attendanceModel.macId!);
    notifyListeners();
    // Reload attendance data after insertion
  }

  Future<void> updateCheckInByEmpDateMacIdFromAdmin({
    required String empId,
    required String date, // Format: yyyy-MM-dd
    required String macId,
    required String updatedCheckInJson,
    required String updatedCheckOutJson
  }) async {
    await allAttendanceLocalStorage.updateCheckInByEmpDateMacId(
        macId: macId,
        date: date,
        empId: empId,
        updatedCheckInJson: updatedCheckInJson,
      updatedCheckOutJson: updatedCheckOutJson
    );
    allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: macId);
    notifyListeners();

  }

  Future<bool> pushDoneAttendancesToApifromAdmin(BuildContext context) async {
    if (doingApiPushAlready) return false;
    bool someChanges = false;

    doingApiPushAlready = true;

    try {
      List<AttendanceModel> tempAllAttendances =
      await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);

      final doneList = tempAllAttendances.where((a) => a.status == "sync_need").toList();

      if (doneList.isEmpty) {
        // debugPrint('No complete records to sync.');
        return false;
      }

      // debugPrint('Total complete records to sync: ${doneList.length}');

      for (var attendance in doneList) {
        try {
          final empId = attendance.empId;
          final date = dateToString(attendance.date);
          final macId = attendance.macId!;

          int code = await employeeApiServive.punchAttendancetoAPI(
            empId: empId,
            date: date,
            macId: macId,
            checkIn: attendance.checkIn,
            lunchTimeCheckIn: null,
            lunchTimeCheckOut: null,
            status: "synced",
          );

          if (code != 200) {
            return false;
          }
          else
            {
              someChanges = true;
            }

          await allAttendanceLocalStorage.changethestatustoSynced(
            empId: empId,
            macId: macId,
            date: date,
          );
        } catch (e) {
          debugPrint('Attendance data not updated to server: $e');
        }
      }

      // Refresh local cache after successful push
      allEmployeeAttendances =
      await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);
      if(_employee!=null){
        adminAllAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(
            empId: _employee!.employeeId!, macId: _employee!.macAddress!);
      }

      if(context.mounted) {
        notifyListeners();
      }

      return true;
    } catch (e) {
      debugPrint('Error in pushDoneAttendancesToApifromAdmin: $e');
      return false;
    } finally {
      // This runs no matter what
      doingApiPushAlready = false;
      if(someChanges)setAllAttendanceProviderValues(context);
      // You can do other cleanup here if needed
    }
  }



  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }



  List<String> getThePunchedTimes(String empID) {
    if (presentAttendance.isEmpty) {
      return [];
    }

    try {
      // print('empID : $empID');
      final entry = presentAttendance.firstWhere((e) => e.empId == empID);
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

  List<String> getThePunchedOutTimes(String empID) {
    if (presentAttendance.isEmpty) {
      return [];
    }

    try {
      // print('empID : $empID');
      final entry = presentAttendance.firstWhere((e) => e.empId == empID);
      if (entry.checkOut == null) return [];

      // print('afterempID : $empID');
      //
      // print('${entry.checkOut}');
      final List<dynamic> decoded = jsonDecode(entry.checkOut!);
      return decoded.cast<String>();
    } catch (e) {
      print('No matching employee or decoding error: $e');
      return [];
    }
  }

  Future<bool> checkLateOnNot(Employee employee,BuildContext context) async {
    // print('checkLateONNot');
    Map<String, dynamic>? perPersonStartTimeRules;
    Map<String, dynamic>? afterwhichtimelateCount;
    List<String> punchtimes = getThePunchedTimes(employee.employeeId);
    if (punchtimes.isEmpty) {
      return false;
    }

    if (employee.salaryRules == '999') {
      perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId: FaceLocalData.adminMacId);
      afterwhichtimelateCount = await databaseHelper.getRuleDetail(999, 4,macId: FaceLocalData.adminMacId);
    } else {
      perPersonStartTimeRules =
      await databaseHelper.getRuleDetail(int.parse(employee.employeeId), 0,macId: FaceLocalData.adminMacId);
      afterwhichtimelateCount =
      await databaseHelper.getRuleDetail(int.parse(employee.employeeId), 4,macId: FaceLocalData.adminMacId);
    }

    if (perPersonStartTimeRules == null || perPersonStartTimeRules.isEmpty) {
      print("id : ${employee.employeeId} and name : ${employee.name}");
      // DSnackBar.informationSnackBar(title: "a${employee.name!.split("<").first} No rules found for this employee");
      return false;
    }
    int extraMinutes = 0;
    if (afterwhichtimelateCount != null && afterwhichtimelateCount.isNotEmpty) {
      // print('afterwhichtimelateCount: $afterwhichtimelateCount');
      // print('afterwhichtimelateCount: ${afterwhichtimelateCount['param1']}');
      extraMinutes = int.tryParse(afterwhichtimelateCount['param1']??"0")??0;
    }

    String? allowedStartTime = perPersonStartTimeRules['param1'];

    if(allowedStartTime==null)
    {
      perPersonStartTimeRules = await databaseHelper.getRuleDetail(999, 0,macId:FaceLocalData.adminMacId);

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
          if(!context.mounted)
            {
              return false;
            }
          TimeProvider timeProvider = Provider.of<TimeProvider>(context, listen: false);
          List<Map<String, dynamic>> oneEmployeeData = await databaseHelper
              .getAllSpecialForEmployee(employee.salaryRules == '999' ? "999" : employee.employeeId,macId: FaceLocalData.adminMacId);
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
      print('Error parsing or formatting time $allowedStartTime , t:$firstPunchTime : $e');
      return false;
    }
  }

  // OVERTIME MANAGEMENT

  List<OvertimeEmployee> _overtimeList = [];

  List<Map<OvertimeEmployee,Employee>> _filterdOvertimeList = [];

  bool _overtimeIsLoaded = false;

  bool get overtimeIsLoaded => _overtimeIsLoaded;

  List<OvertimeEmployee> get overtimeList => _overtimeList;

  List<Map<OvertimeEmployee,Employee>> get filterdOvertimeList => _filterdOvertimeList;

  Future<void> resetOvertimeLoaded() async {
    // print("resetting overtime loaded");
    _overtimeIsLoaded = false;
    _overtimeList.clear()
    ;
    _filterdOvertimeList.clear();
    notifyListeners();
  }
  Future<void> setfilterOvertimeList(List<Map<OvertimeEmployee,Employee>> nowList) async
  {
    _filterdOvertimeList = nowList;
  }

  bool isOvertimeLoading = false;

  Future<void> loadOvertimeData(BuildContext context,String date, {required String macID}) async {
    if (_overtimeIsLoaded) return;
    isOvertimeLoading = true;
    notifyListeners();
    // print('date : $date');
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

    try {
      _overtimeList = await adminApiService.getOverTimeData(macID);
      // print('_overtimeList: $_overtimeList');

      // employeeProvider.profiles;
      // _filterdOvertimeList =
      //     _overtimeList.where((e){
      //       return e.date == date;
      //     }).toList();


      _filterdOvertimeList = _overtimeList.where((overtime) => overtime.date?.split('T').first == date)
          .map((overtime) {
        final employee = employeeProvider.profiles.firstWhere(
              (emp) => emp.employeeId.toString() == overtime.employee_id,
        );
        return {overtime: employee};
      }).toList();

      // print('filterOvertimeList : $_filterdOvertimeList');
      // print('OvertimeList : $_overtimeList');
      await overtimeEmployeeDatabase.insertMultiple(_overtimeList);

      _overtimeIsLoaded = true;
    } catch (e) {
      _overtimeList = await overtimeEmployeeDatabase.getByDeviceMac(macID);
      _filterdOvertimeList = _overtimeList.where((overtime) => overtime.date?.split('T').first == date)
          .map((overtime) {
        final employee = employeeProvider.profiles.firstWhere(
              (emp) => emp.employeeId.toString() == overtime.employee_id,
        );
        return {overtime: employee};
      }).toList();
      print('Error loading overtime data: $e');
      // DSnackBar.errorSnackBar(title: "Failed to load overtime data");
    } finally {
      isOvertimeLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOvertimeDataOffline(BuildContext context,String date, {required String macID}) async {
    if (_overtimeIsLoaded) return;
    isOvertimeLoading = true;
    notifyListeners();
    // print('date : $date');
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

    try {
      _overtimeList = await overtimeEmployeeDatabase.getByDeviceMac(macID);
      _filterdOvertimeList = _overtimeList.where((overtime) => overtime.date?.split('T').first == date)
          .map((overtime) {
        final employee = employeeProvider.profiles.firstWhere(
              (emp) => emp.employeeId.toString() == overtime.employee_id,
        );
        return {overtime: employee};
      }).toList();

    } finally {
      isOvertimeLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateOvertimeData(
      {required OvertimeEmployee oEmployee, required String macID}) async {
    try {
      await adminApiService.updateOvertimeInfo(oEmployee, macID: macID);

      DSnackBar.successSnackBar(title: "Overtime data updated successfully");
    } catch (e) {
      print('Error updating overtime data: $e');
      DSnackBar.errorSnackBar(title: "Failed to update overtime data");
    }
  }

  Future<void> deleteOvertimeData(
      {required OvertimeEmployee oEmployee, required String macId}) async {
    try {
      await adminApiService.deleteOvertimeInfo(oEmployee, macId: macId);
      DSnackBar.successSnackBar(title: "Overtime data deleted successfully");
    } catch (e) {
      print('Error deleting overtime data: $e');
      DSnackBar.errorSnackBar(title: "Failed to delete overtime data");
    }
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
          macId: FaceLocalData.adminMacId,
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



  List<Employee> regularDayAllEmployees=[];
  List<Employee> regularDayPresentEmployees=[];
  List<Employee> regularDayAbsentEmployees=[];

  List<Employee> regularNightAllEmployees =[];
  List<Employee> regularNightPresentEmployees =[];
  List<Employee> regularNightAbsentEmployees =[];

  List<Employee> customShiftAllEmployees =[];
  List<Employee> customShiftPresentEmployees =[];
  List<Employee> customShiftAbsentEmployees =[];

  Future<void> setShiftData({required List<Employee> all, required List<Employee> present, required List<Employee> absent}) async {
    regularDayAllEmployees.clear();
    regularDayPresentEmployees.clear();
    regularDayAbsentEmployees.clear();
    regularNightAllEmployees.clear();
    regularNightPresentEmployees.clear();
    regularNightAbsentEmployees.clear();
    customShiftAllEmployees.clear();
    customShiftPresentEmployees.clear();
    customShiftAbsentEmployees.clear();

    for (Employee e in all) {
      if(!isValidEmployee(e))
        {
          continue;
        }

      Map<String, dynamic>? rule0 = await databaseHelper.getRuleDetail(int.parse(e.employeeId), 0, macId: e.macAddress!);
      rule0 ??= await databaseHelper.getRuleDetail(999, 0, macId: e.macAddress!);

      if (rule0 != null) {
        if (rule0['param3'] == "normal") {
          List<dynamic>  decoded= jsonDecode(rule0['param1'] ?? "[]");
          List<Map<String, dynamic>> workingSlots = List<Map<String,dynamic>>.from(decoded);
          if (workingSlots.isNotEmpty) {
            bool beforeMidSunStart = await beforeOrEqualMidSun(workingSlots[0]['start'] ?? "00:00");
            if (beforeMidSunStart) {
              regularDayAllEmployees.add(e);
            } else {
              regularNightAllEmployees.add(e);
            }
          }
        } else if (rule0['param3'] != 'special') {
          bool beforeMidSunStart = await beforeOrEqualMidSun(rule0['param1'] ?? "00:00");
          if (beforeMidSunStart) {
            regularDayAllEmployees.add(e);
          } else {
            regularNightAllEmployees.add(e);
          }
        } else if (rule0['param3'] == 'special') {
          customShiftAllEmployees.add(e);
        }
      }
    }


    for (Employee e in present) {

      Map<String, dynamic>? rule0 = await databaseHelper.getRuleDetail(int.parse(e.employeeId), 0, macId: e.macAddress!);
      rule0 ??= await databaseHelper.getRuleDetail(999, 0, macId: e.macAddress!);

      if (rule0 != null) {
        if (rule0['param3'] == "normal") {
          List<dynamic>  decoded= jsonDecode(rule0['param1'] ?? "[]");
          List<Map<String, dynamic>> workingSlots = List<Map<String,dynamic>>.from(decoded);
          if (workingSlots.isNotEmpty) {
            bool beforeMidSunStart = await beforeOrEqualMidSun(workingSlots[0]['start'] ?? "00:00");
            if (beforeMidSunStart) {
              regularDayPresentEmployees.add(e);
            } else {
              regularNightPresentEmployees.add(e);
            }
          }
        } else if (rule0['param3'] != 'special') {
          bool beforeMidSunStart = await beforeOrEqualMidSun(rule0['param1'] ?? "00:00");
          if (beforeMidSunStart) {
            regularDayPresentEmployees.add(e);
          } else {
            regularNightPresentEmployees.add(e);
          }
        } else if (rule0['param3'] == 'special') {
          customShiftPresentEmployees.add(e);
        }
      }
    }


    for (Employee e in absent) {

      Map<String, dynamic>? rule0 = await databaseHelper.getRuleDetail(int.parse(e.employeeId), 0, macId: e.macAddress!);
      rule0 ??= await databaseHelper.getRuleDetail(999, 0, macId: e.macAddress!);

      if (rule0 != null) {
        if (rule0['param3'] == "normal") {
          List<dynamic>  decoded= jsonDecode(rule0['param1'] ?? "[]");
          List<Map<String, dynamic>> workingSlots = List<Map<String,dynamic>>.from(decoded);
          if (workingSlots.isNotEmpty) {
            bool beforeMidSunStart = await beforeOrEqualMidSun(workingSlots[0]['start'] ?? "00:00");
            if (beforeMidSunStart) {
              regularDayAbsentEmployees.add(e);
            } else {
              regularNightAbsentEmployees.add(e);
            }
          }
        } else if (rule0['param3'] != 'special') {
          bool beforeMidSunStart = await  beforeOrEqualMidSun(rule0['param1'] ?? "00:00");
          if (beforeMidSunStart) {
            regularDayAbsentEmployees.add(e);
          } else {
            regularNightAbsentEmployees.add(e);
          }
        } else if (rule0['param3'] == 'special') {
          customShiftAbsentEmployees.add(e);
        }
      }
    }


  }

  // Method to refresh data
  // Future<void> refreshShiftData() async {
  //
  // }

  Future<void> setAllAttendanceProviderValues(BuildContext context) async{
    String date = _selectedDate==null?DateTime.now().toIso8601String().split('T').first:_selectedDate!.toIso8601String().split('T').first;
      allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);

      presentAttendance =
    await allAttendanceLocalStorage.getAllAttendanceFromAllDateWise(
      macId: FaceLocalData.adminMacId,
      date: date,
    );
      if(_employee!=null)
        {
          adminAllAttendances = await allAttendanceLocalStorage.getAttendanceByEmpId(empId: _employee!.employeeId!, macId: _employee!.macAddress!);
        }
      if(!context.mounted)
      {
        return;
      }
    // Get all employees
    List<Employee> allEmployees = Provider.of<EmployeeProvider>(context, listen: false).profiles;
    // print("present: ${allEmployees[0].employeeId}");
    await Future.delayed(Duration(milliseconds: 20));

    // Extract present empIds from attendance list
    List<String> presentEmpIds = presentAttendance.map((a) => a.empId).toList();
    // print('present:$presentEmpIds');
    print('allEmployee : $allEmployees');

    // Filter employees who are present
    presentList = allEmployees
        .where((emp) => presentEmpIds.contains(emp.employeeId.toString()))
        .toList();
    absentList = allEmployees
        .where((emp) => !presentEmpIds.contains(emp.employeeId.toString()))
        .toList();
    await FilterAbsentListFromLocal(FaceLocalData.adminMacId, date);
    print('present:$presentList');
      if(!context.mounted)
      {
        return;
      }
    await getFilteredPresentList(context);

  }

  bool beforeOrEqualMidSun(String ruleTime) {

    final parts = ruleTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    const refHour = 12;
    const refMinute = 0;

    if (hour < refHour) return true;
    if (hour == refHour && minute <= refMinute) return true;
    return false;
  }

  Future<List<AttendanceModel>> getOnlyAdminEmployeeAttendanceData({required String macId ,required String empId}) async{
    return await employeeApiServive.fetchAttendance(macId: macId,employeeId: empId);
  }


}