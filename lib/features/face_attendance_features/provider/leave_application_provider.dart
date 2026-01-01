import 'dart:convert';
import 'dart:typed_data';

import 'package:com.grozziie.printer/attendance_machine/database/attendance_db.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_status.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../utility/local_storage/local_data.dart';
import '../database/leave_application_database.dart';
import '../localData/face_localdata.dart';
import '../models/employee.dart';
import '../models/employeeConfigRules.dart';
import '../models/rules.dart';
import 'employee_provider.dart';

class LeaveApplicationProvider extends ChangeNotifier {
  final adminApiServer = AdminLoginService();
  final databaseHelper = faceDatabaseHelper();
  List<LeaveApplication> allEmployeeApllication = [];
  List<LeaveApplication> _departmentWiseApplication = [];
  bool _isCancelled = false;
  DateTime _selectedDate = DateTime.now();
  String _selectedLeaveType = "All";

///set getter for select date and selectleave type
  DateTime get getSelectedDate => _selectedDate;
  String get getSelectedLeaveType => _selectedLeaveType;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setSelectedLeaveType(String type) {
    _selectedLeaveType = type;
    notifyListeners();
  }


  Future<void> getAllApplication(String macId) async {
    try{
      allEmployeeApllication =  await adminApiServer.fetchAllLeaveApplications(macId);

      await databaseHelper.deleteApplicationsByMac(macId);
      await databaseHelper.insertMultipleApplications(allEmployeeApllication,macId: macId);
      // print('allapplications:if');
      // for(int i =0;i<allEmployeeApllication.length;i++)
      //   {
      //     print('get all application: ${allEmployeeApllication[i]}');
      //   }

    }
    catch(e)
    {
      allEmployeeApllication = await databaseHelper.getApplicationsByMac(macId);
      // print('allapplications:else');
    }

    notifyListeners();
  }

  Future<void> getAllApplicationOffline(String macId) async {
    allEmployeeApllication = await databaseHelper.getApplicationsByMac(macId);
    notifyListeners();
  }

  List<LeaveApplication> get departmentWiseApplication =>
      _departmentWiseApplication;

  Future<void> approveApplicationFromLeader(LeaveApplication leaveApplication) async {
    final now = jsonDecode(leaveApplication.approverName);
    now['leader'] = FaceLocalData.employeeName;
    Map<String, dynamic> leaveData = {
      "id": leaveApplication.id,
      "employeeId": leaveApplication.employeeId,
      "employeeName": leaveApplication.employeeName,
      "approverName": jsonEncode(now),
      "deviceMAC": leaveApplication.deviceMAC,
      "startDate": leaveApplication.startDate,
      "endDate": leaveApplication.endDate,
      "description": leaveApplication.description,
      "leaveCategory": leaveApplication.leaveCategory,
      "leaveType": leaveApplication.leaveType,
      "documentUrl": leaveApplication.documentUrl,
      "status": LeaveStatus.pendingAdmin.value,
    };
    await adminApiServer.updateLeave(leaveData);
    notifyListeners();
  }

  Future<void> approveApplicationFromAdmin(LeaveApplication leaveApplication) async {
    final now = jsonDecode(leaveApplication.approverName);
    now['admin'] = LocalData.userName;
    Map<String, dynamic> leaveData = {
      "id": leaveApplication.id,
      "employeeId": leaveApplication.employeeId,
      "employeeName": leaveApplication.employeeName,
      "approverName": jsonEncode(now),
      "deviceMAC": leaveApplication.deviceMAC,
      "startDate": leaveApplication.startDate,
      "endDate": leaveApplication.endDate,
      "description": leaveApplication.description,
      "leaveCategory": leaveApplication.leaveCategory,
      "leaveType": leaveApplication.leaveType,
      "documentUrl": leaveApplication.documentUrl,
      "status": LeaveStatus.approvedAdmin.value,
    };
    await adminApiServer.updateLeave(leaveData);
  }

  Future<void> declineApplicationFromLeader(LeaveApplication leaveApplication) async {
    final now = jsonDecode(leaveApplication.approverName);
    now['leader'] = FaceLocalData.employeeName;
    Map<String, dynamic> leaveData = {
      "id": leaveApplication.id,
      "employeeId": leaveApplication.employeeId,
      "employeeName": leaveApplication.employeeName,
      "approverName":jsonEncode(now),
      "deviceMAC": leaveApplication.deviceMAC,
      "startDate": leaveApplication.startDate,
      "endDate": leaveApplication.endDate,
      "description": leaveApplication.description,
      "leaveCategory": leaveApplication.leaveCategory,
      "leaveType": leaveApplication.leaveType,
      "documentUrl": leaveApplication.documentUrl,
      "status": LeaveStatus.rejectedLeader.value,
    };
    await adminApiServer.updateLeave(leaveData);
    notifyListeners();
  }

  Future<void> declineApplicationFromAdmin(LeaveApplication leaveApplication) async {
    final now = jsonDecode(leaveApplication.approverName);
    now['admin'] = LocalData.userName;
    Map<String, dynamic> leaveData = {
      "id": leaveApplication.id,
      "employeeId": leaveApplication.employeeId,
      "employeeName": leaveApplication.employeeName,
      "approverName": jsonEncode(now),
      "deviceMAC": leaveApplication.deviceMAC,
      "startDate": leaveApplication.startDate,
      "endDate": leaveApplication.endDate,
      "description": leaveApplication.description,
      "leaveCategory": leaveApplication.leaveCategory,
      "leaveType": leaveApplication.leaveType,
      "documentUrl": leaveApplication.documentUrl,
      "status": LeaveStatus.rejectedAdmin.value,
    };
    await adminApiServer.updateLeave(leaveData);
    notifyListeners();
  }


  Future<void> getOnlyDepartmentsLeaves(
      List<Employee> listOnlyDepartment) async {

    // Extract just the employee IDs for filtering
    final Set<String> departmentEmployeeIds =
    listOnlyDepartment.map((e) => e.employeeId).toSet();
    // print('departmentEmployeeIds : $departmentEmployeeIds');
    // Filter leave applications
    _departmentWiseApplication = allEmployeeApllication
        .where((leave) => departmentEmployeeIds.contains(leave.employeeId))
        .toList();
    // for(var now in allEmployeeApllication)
    //   {
    //     print('before: $now');
    //   }
    _departmentWiseApplication = _getFilteredApplications(_departmentWiseApplication);
    // for(var now in _departmentWiseApplication)
    // {
    //   print('after: $now');
    // }

    notifyListeners();
    // print('_departmentWiseApplication : $_departmentWiseApplication');
    // Optionally, store or use departmentLeaveApplications as needed
  }

  List<LeaveApplication> _getFilteredApplications(List<LeaveApplication> applications) {
    return applications.where((app) {
      // Filter by leave type
      bool matchesType = _selectedLeaveType == 'All' ||
          app.leaveCategory == _selectedLeaveType;
// print('matchesTypes : $matchesType ${app.employeeName}');
      // Filter by date if selected
      bool matchesDate = _isDateInRange(_selectedDate, app.startDate, app.endDate);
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

  Future<Uint8List?>? getImagefromEmployeeId(
      BuildContext context, String empID) async {
    final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
    for (Employee employee in eProvider.profiles) {
      if (employee.employeeId == empID) {
        return employee.imageFile;
      }
    }
    return null;
  }
}
