import 'dart:io';

import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:flutter/material.dart';

import '../database/leave_application_database.dart';
import '../models/leave_application.dart';
import '../models/uploadedMessages.dart';
import '../services/fileuploadservice.dart'; // Adjust path

class EmployeeSideLeaveProvider with ChangeNotifier {
  final employeeApiService = EmployeeApiService();
  final databaseHelper = faceDatabaseHelper();
  List<LeaveApplication> _currentEmployeeLeaves = [];

  List<LeaveApplication> get currentEmployeeLeaves => _currentEmployeeLeaves;

  Future<bool> createLeaveApplication(LeaveApplication leaveApplication) async {
    bool success = false;
    success =await employeeApiService.createLeaveApplication(leaveApplication);
    await fetchLeaveForEmployee(
        deviceMAC: leaveApplication.deviceMAC,
        employeeId: leaveApplication.employeeId);

    return success;
  }

  Future<void> fetchLeaveForEmployee({
    required String employeeId,
    required String deviceMAC,
  }) async {
    // print('fetchLeaveForEmployee called');
    try{
      List<LeaveApplication> now =
      await employeeApiService.getLeaveByEmployeeAndDeviceEmpSide(
          deviceMAC: deviceMAC, employeeId: employeeId);
      // print('from online: ${now.length}');
      // for(var t in now)
      //   {
      //     print("online $employeeId: $t");
      //   }
      if (now.isNotEmpty) {
        // leaveApplicationService.clearAll();
        await databaseHelper.deleteApplicationsByMac(deviceMAC);
        await databaseHelper.insertMultipleApplications(now,macId: deviceMAC);
        _currentEmployeeLeaves = List.from(now);
      }
      else
        {
          _currentEmployeeLeaves =[];
        }
      // for(var t in _currentEmployeeLeaves)
      // {
      //   print("after online $employeeId: $t");
      // }

    }catch(e)
    {
      print('from offline');
      _currentEmployeeLeaves = await databaseHelper.getLeaveApplicationsFromEmployeeId(deviceMAC: deviceMAC,employeeId: employeeId);
    }

    notifyListeners();
  }

  Future<UploadedMessages?> FileUploadangGetURL(String filePath) async {
    final message = {
      "messageId": 0,
      "chatId": 0,
      "sentBy": 0,
      "sentTo": 0,
      "sentId": 0,
      "message": "Test message",
      "msgType": "image",
      "timestamp": "2025-05-28T10:00:00Z",
      "server_timestamp": "2025-05-28T10:00:00Z",
      "totalPart": 1,
      "partNo": 1,
      "fileName": "image.jpg",
      "status": "SEEN"
    };

    try {
      final res = await FileUploadService.uploadFileManualStream(
        filePath: filePath,
        messageJson: message,
      );
      print('Uploaded: ${res.statusCode}');
      print(res.data);
      final uploadedMessage = UploadedMessages.fromJson(res.data);
      return uploadedMessage;
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<String?> uploadingfile(File file) async {
    return employeeApiService.uploadFile(file);
  }
}
