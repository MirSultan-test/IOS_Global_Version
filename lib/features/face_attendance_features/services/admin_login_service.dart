import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/features/face_attendance_features/models/dept_designation_row.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/employeeConfigRules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/leave_application.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/rules.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../utility/local_storage/local_data.dart';
import '../database/device_database.dart';
import '../localData/face_localdata.dart';
import '../models/admin_model.dart';
import '../models/device_model.dart';
import '../models/overtimeemployee.dart';
import '../models/task_model.dart';

class AdminLoginService {
  int totalAdminApiService = 0;
  final deviceDatabase = DeviceDatabase();
  final String baseUrl =
      'https://grozziie.zjweiting.com:3091/Attendance-System-Management/api/dev/auth';

  // Change accordingly
  // final String _baseUrl = FaceLocalData.apiBase; // Change accord
  String get _baseUrl => FaceLocalData.apiBase;

  Future<bool> checkDeviceExists(String macAddress) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();
    // print('total count: $totalAdminApiService');
    // print("checking this device: $macAddress");
    final url = Uri.parse('$_baseUrl/devices/exists/$macAddress');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        print("device found: $macAddress");
        return true;
      } else {
        print('device not found');
        print('Failed to check device. Status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error checking device existence: $e');
      return false;
    }
  }

  Future<List<DeviceModel>> fetchDevices() async {
    print('Complete 200:start');
    FaceLocalData.incrementCountApi();

    totalAdminApiService++;
    // print('total count: $totalAdminApiService');
    // print('fetching all devices');

    final url = Uri.parse('$_baseUrl/devices/all');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        print('Complete 200:complete');
        return jsonData.map((json) => DeviceModel.fromMap(json)).toList();
      } else {
        print('Complete 200:${response.statusCode}');

        print('Error fetching devices: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Complete 200:error');
      print('Exception fetching devices1: $e');
      return [];
    }
  }

  Future<bool> isThisAdminAlreadyAssign(DeviceModel deviceModel) async {
    print('isThisAdminAlreadyAssign');
    FaceLocalData.incrementCountApi();

    totalAdminApiService++;
    // print('total count: $totalAdminApiService');

    ///admin/admins-by-device
    final url = Uri.parse(
        '$_baseUrl/admin/admins-by-device?mac=${deviceModel.macAddress}');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data.isEmpty) {
          print('No admin assigned to this device.');
          return false;
        }
        final List<String> adminEmails = List<String>.from(data);
        if (adminEmails.contains(LocalData.userEmail)) {
          print('Admin is already assigned to this device.');
          return true;
        } else {
          print('Admin is not assigned to this device.');
          return false;
        }
      } else {
        print('Failed to check admin assignment: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error checking admin assignment: $e');
      return false;
    }
  }

  Future<void> adminAssignDevice(DeviceModel deviceModel) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalAdminApiService');
    print('adminAssignDevice');
    final url = Uri.parse(
        '$_baseUrl/admin/assign-device'); // Replace with your actual URL

    final body = jsonEncode({
      "adminName": LocalData.userName,
      "phone": LocalData.userId,
      "adminEmail": LocalData.userEmail,
      "deviceMAC": deviceModel.macAddress,
    });
    print('assign device : body: $body');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Device assigned successfully');
    } else {
      print('Failed to assign device: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
  }

  Future<bool> adminRemoveDevice(String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalAdminApiService');
    final url = Uri.parse(
        '$_baseUrl/admin/unassign'); // replace with your actual base URL

    print("Unassigning device with MAC ID: $macId url: $url");
    final body = jsonEncode({
      "adminEmail": LocalData.userEmail,
      "deviceMAC": macId,
    });

    print('body: $body');
    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Device unassigned successfully');
        return true;
      } else {
        print('Failed to unassign device: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Exception while unassigning device: $e');
      return false;
    }
  }

  Future<bool> adminRemoveAdminfromDevice(
      {required String adminEmail, required String macId}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalAdminApiService');
    final url = Uri.parse(
        '$_baseUrl/admin/unassign'); // replace with your actual base URL

    print("Unassigning device with MAC ID: $macId url: $url");
    final body = jsonEncode({
      "adminEmail": adminEmail,
      "deviceMAC": macId,
    });

    print('body: $body');
    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Device unassigned successfully');
        await checkForDeviceIfNotThenSetFalse(adminEmail, macId);
        return true;
      } else {
        print('Failed to unassign device: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Exception while unassigning device: $e');
      return false;
    }
  }

  Future<bool> callApiForCreatingGroupWithDeviceMacId(
      DeviceModel deviceModel) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    try {
      final bool groupExists = await checkDeviceExists(deviceModel.macAddress!);

      if (!groupExists) {
        // If group doesn't exist, create it
        final url = Uri.parse('$_baseUrl/devices/store');

        final headers = {
          'Content-Type': 'application/json',
        };

        final body = jsonEncode({
          "deviceName": deviceModel.deviceName,
          "deviceMAC": deviceModel.macAddress,
          "deviceDescription": "Device Description"
        });

        final response = await http.post(url, headers: headers, body: body);

        if (response.statusCode == 200) {
          print('✅ Group created successfully.');
          //Give Default payPeriod and SalaryRules
          try {
            Map<String, dynamic> payPeriod = {
              "employeeId": 999,
              "name": "8",
              "startDay": "1",
              "startWeek": "27",
              "payPeriod": "monthly",
              "salary": "15000",
              "otherSalary": null,
              "leave": "Sunday",
              "hourlyRate": "30",
              "overtimeSalary": "0",
              "overtimeFixed": null,
              "selectedOvertimeOption": "0",
              "isSelectedFixedHourlyRate": "true",
              "status": null,
              "shift": "Morning",
            };
            Map<String, dynamic> rules = {
              "id": 1,
              "empId": "999",
              "ruleId": "0",
              "ruleStatus": 1,
              "param1": jsonEncode([
                {"start": "08:00", "end": "12:30"},
                {"start": "13:30", "end": "17:15"}
              ]),
              "param2": jsonEncode([
                {"start": "18:00", "end": "20:00"}
              ]),
              "param3": "normal",
              "param4": null,
              "param5": null,
              "param6": null,
            };
            RulesModel temp = RulesModel.fromMap(rules);
            final EmployeeConfigRules employeeConfigRules = EmployeeConfigRules(empId: 999, timeTables: [],rules: [temp]);
            await SendPayPeriodToApi(payPeriod,macId: deviceModel.macAddress);
            await SendRulesToApi(employeeConfigRules.toMap(),macId: deviceModel.macAddress);
          }catch(e)
          {
            print('FirstTime PayPeriod & SalaryRules SaveProblems$e');
          }
        } else {
          print('❌ Failed to create group. Status: ${response.statusCode}');
          print('Response: ${response.body}');
          return false;
        }
      } else {
        print('ℹ️ Group already exists.');
      }

      // ⚠️ Always check if admin is already assigned, regardless of group existence
      bool alreadyAssigned = false;
      try {
        alreadyAssigned = await isThisAdminAlreadyAssign(deviceModel);
      } catch (e) {
        print('❌ Error checking admin assignment: $e');
        return false;
      }

      if (!alreadyAssigned) {
        try {
          await adminAssignDevice(deviceModel);
        } catch (e) {
          print('❌ Error assigning admin to device: $e');
          return false;
        }
      } else {
        print('✅ Admin already assigned to this device.');
      }

      //     {
      //       "adminId": 1,
      //   "adminName": "sony3",
      //   "adminEmail": "s3@gmail.com",
      //   "phone": "60770",
      //   "loggedIn": true
      // }

      Map<String, dynamic> adminData = {};
      try {
        adminData = await getOneAdminData(LocalData.userEmail);
      } catch (e) {
        print('Error getting admin isLoginProblem');
      }
      try {
        adminData['loggedIn'] = true;
        adminData['phone'] =await getDeviceName();
        await updateAdminData(adminData);
      } catch (e) {
        print('Error Setting admin isLoginProblem');
      }

      print('✅ Everything done!');
      return true;
    } catch (e) {
      DSnackBar.errorSnackBar(title: 'Api not working');
      return false;
    }
  }

  Future<void> GetAdminDataAndSet(String email)async{
    FaceLocalData.incrementCountApi();

    Map<String, dynamic> adminData = {};
    try {
      adminData = await getOneAdminData(email);
    } catch (e) {
      print('Error getting admin isLoginProblem');
    }
    try {
      adminData['loggedIn'] = true;
      adminData['phone'] =await getDeviceName();
      await updateAdminData(adminData);
    } catch (e) {
      print('Error Setting admin isLoginProblem');
    }
  }

  Future<String?> getDeviceName() async {
    FaceLocalData.incrementCountApi();

    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.model.toLowerCase().toString();
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.name.toLowerCase().toString();
    }
    return null;
  }

  //payPeriod
  Future<bool> checkPayPeriod(String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final Uri url = Uri.parse('$_baseUrl/payPeriod/check/$macId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return true;
      } else {
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      return false;
      // print('⚠️ Error checking pay period: $e');
    }
  }

  Future<bool> updatePayPeriod(String payPeriod, String macid) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final String url = '$_baseUrl/payPeriod/update/$macid';

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    final Map<String, dynamic> body = {
      'payPeriod': payPeriod,
    };

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
        print('✅ Pay period updated successfully.');
      } else {
        print('❌ Failed to update. Status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('⚠️ Error while updating pay period: $e');
    }
    return false;
  }

  Future<bool> SendPayPeriodToApi(Map<String, dynamic> now,
      {String? macId}) async {
    FaceLocalData.incrementCountApi();

    totalAdminApiService++;
    print('total count: $totalAdminApiService');
    print('alreadycheck1');
    bool alreadyHave =
    await checkPayPeriod(macId == null ? FaceLocalData.adminMacId : macId!);
    print('alreadycheck2');

    if (alreadyHave) {
      print('alreadyHave');
      await updatePayPeriod(
          jsonEncode(now), macId == null ? FaceLocalData.adminMacId : macId!);
      return true;
    }

    final url = Uri.parse('$_baseUrl/payPeriod/store');

    final payload = {
      'deviceMAC': macId == null ? FaceLocalData.adminMacId : macId!,
      'payPeriod': jsonEncode(now),
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print('Pay period sent successfully!');
        return true;
      } else {
        print('Failed body: ${response.body}');
      }
    } catch (e) {
      print('Error occurred while sending pay period: $e');
    }
    return false;
  }

  Future<bool> sendPayPeriodToApiForOneEmployee(Map<String, dynamic> now,
      {String? macId}) async {



    final url = Uri.parse('$_baseUrl/payPeriod/store');

    final payload = {
      'deviceMAC': macId == null ? FaceLocalData.adminMacId : macId!,
      'payPeriod': jsonEncode(now),
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed body: ${response.body}');
      }
    } catch (e) {
      print('Error occurred while sending pay period: $e');
    }
    return false;
  }

  Future<void> onlySendPayPeriodToApi(Map<String, dynamic> now,
      {String? macId}) async {
    FaceLocalData.incrementCountApi();


    final url = Uri.parse('$_baseUrl/payPeriod/store');

    final payload = {
      'deviceMAC': macId == null ? FaceLocalData.adminMacId : macId!,
      'payPeriod': jsonEncode(now),
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print('Pay period sent successfully!');
      } else {
        print('Failed body: ${response.body}');
      }
    } catch (e) {
      print('Error occurred while sending pay period: $e');
    }
  }

  Future<String?> getDevicePayPeriod(String deviceMAC) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/payPeriod/all');

    try {
      final response = await http.get(url);
      // print('responsePayPeriod: ${response.body}');
      // print('macId : $deviceMAC');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // print('data $data');
        for (var item in data) {
          // print('item: $item');
          if (item['deviceMAC'] == deviceMAC) {
            return item['payPeriod'] as String?;
          }
        }

        print('No payPeriod found for deviceMAC: $deviceMAC');
        return null;
      } else {
        print(
            'Failed to get payPeriod: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error getting payPeriod: $e');
      return null;
    }
  }

  //Rules

  Future<bool> checkRules(String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final Uri url = Uri.parse('$_baseUrl/salaryRules/check/$macId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return true;
      } else {
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      return false;
      // print('⚠️ Error checking pay period: $e');
    }
  }

  Future<bool> updateRules(String macid, {required String salaryRules}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final String url = '$_baseUrl/salaryRules/update/$macid';

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    final Map<String, dynamic> body = {
      'salaryRules': salaryRules,
    };

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Rules updated successfully.');
        return true;
      } else {
        print('Rules Failed to update. Status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error while updating Rules: $e');
    }
    return false;
  }

  Future<bool> SendRulesToApi(Map<String, dynamic> now, {String? macId}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    print('alreadycheck1');
    bool alreadyHave =
    await checkRules(macId == null ? FaceLocalData.adminMacId : macId!);
    print('alreadycheck2');

    if (alreadyHave) {
      print('alreadyHave');
      bool success =await updateRules(
          salaryRules: jsonEncode(now),
          macId == null ? FaceLocalData.adminMacId : macId!);
      return success;
    }

    final url = Uri.parse('$_baseUrl/salaryRules/store');

    final payload = {
      'deviceMAC': macId == null ? FaceLocalData.adminMacId : macId!,
      'salaryRules': jsonEncode(now),
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print('Pay period sent successfully!');
        return true;
      } else {
        print('Failed body: ${response.body}');
      }
    } catch (e) {
      print('Error occurred while sending pay period: $e');
    }
    return false;
  }

  Future<void> onlySendRulesToApi(Map<String, dynamic> now, {String? macId}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    final url = Uri.parse('$_baseUrl/salaryRules/store');

    final payload = {
      'deviceMAC': macId == null ? FaceLocalData.adminMacId : macId!,
      'salaryRules': jsonEncode(now),
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print('Pay period sent successfully!');
      } else {
        print('Failed body: ${response.body}');
      }
    } catch (e) {
      print('Error occurred while sending pay period: $e');
    }
  }


  Future<String?> getDeviceRules(String deviceMAC) async {
    print("device Mac From Device Rules : $deviceMAC");
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/salaryRules/check/$deviceMAC');
    print("url rules $url");

    try {
      final response = await http.get(url);
      // print('responsesalaryRules: ${response.body}');
      // print('macId : $deviceMAC');

      if (response.statusCode == 200) {
        final  data = jsonDecode(response.body);
        return data['salaryRules'] as String?;


        print('No salaryRules found for deviceMAC: $deviceMAC');
        return null;
      } else {
        print(
            'Failed to get salaryRules: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error getting payPeriod: $e');
      return null;
    }
  }

  Future<List<LeaveApplication>> fetchAllLeaveApplications(String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalAdminApiService');
    // print('macId : $macId');
    final url = Uri.parse('$_baseUrl/leave/all/by-mac/$macId');
    // print('leaves : $url');
    List<LeaveApplication> DeviceEmployeeApplication = [];
    try {
      final response = await http.get(url,
          headers: {'Content-Type': 'application/json; charset=UTF-8'}
        // print('response: ${response.body}');
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        // final List<dynamic> data = jsonDecode(response.body);
        // print('data:$data');
        DeviceEmployeeApplication =
            data.map((item) => LeaveApplication.fromJson(item)).toList();
        return DeviceEmployeeApplication;
      } else {
        print('Failed to fetch: ${response.statusCode}');
        return DeviceEmployeeApplication;
      }
    } catch (e) {
      print('Error fetching leave applications: $e');
      throw Exception('Failed to fetch leave applications');
    }
  }

  Future<bool> updateLeave(Map<String, dynamic> leaveData) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    // print('leaveData update: $leaveData');
    // print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/leave/update');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(leaveData),
      );

      if (response.statusCode == 200) {
        // print('Leave updated successfully');
        return true;
      } else {
        print('Failed to update leave: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating leave: $e');
      return false;
    }
  }

  Future<void> notifyLateEmployees({
    required List<String> employeeIds,
    required String deviceMAC,
    required String title,
    required String messageBody,
  }) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    String url =
        '$_baseUrl/attendance/notify-late'; // Change to your actual URL

    final Map<String, dynamic> body = {
      "employeeIds": employeeIds,
      "deviceMAC": deviceMAC,
      "title": title,
      "messageBody": messageBody,
    };

    // print('url : $url');
    // print('notifyLateEmployees: $body');

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          // Add any auth headers here if needed
          // 'Authorization': 'Bearer YOUR_TOKEN',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print("Notification sent successfully.");
      } else {
        print("Failed to send notification. Status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      print("Error sending notification: $e");
    }
  }

  Future<List<TaskModel>> fetchTasks(String macAddress) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/tasks/getTask/$macAddress');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((json) => TaskModel.fromMap(json)).toList();
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<bool> createTask(Map<String, dynamic> taskData) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();
    print('task Map: $taskData');

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/tasks/create');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(taskData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Task created successfully.');
        return true;
      } else {
        print('Failed to create task: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error while creating task: $e');
      return false;
    }
  }

  Future<bool> deleteTaskById(int id,{required String macID}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/tasks/$id?deviceMAC=$macID');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        print('Task deleted successfully.');
        return true;
      } else {
        print('Failed to delete task. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error deleting task: $e');
      return false;
    }
  }

  Future<bool> updateTask(Map<String, dynamic> updatedTask) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');

    // 🔍 Debug: Print full map
    print('📌 Updated Task Map:');
    updatedTask.forEach((key, value) {
      print(' - $key : $value');
    });

    // Optional: print JSON body as string
    print('📌 JSON Body: ${jsonEncode(updatedTask)}');

    final url = Uri.parse('$_baseUrl/tasks/update');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updatedTask),
      );

      if (response.statusCode == 200) {
        print('Task updated successfully.');
        return true;
      } else {
        print('Failed to update task. Status: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating task: $e');
      return false;
    }
  }

  // Future<bool> updateTask(Map<String, dynamic> updatedTask) async {
  //   totalAdminApiService++;
  //   FaceLocalData.incrementCountApi();
  //
  //   print('total count: $totalAdminApiService');
  //   final url = Uri.parse('$_baseUrl/tasks/update');
  //
  //   try {
  //     final response = await http.put(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(updatedTask),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       print('Task updated successfully.');
  //       return true;
  //     } else {
  //       print('Failed to update task. Status: ${response.body}');
  //       return false;
  //     }
  //   } catch (e) {
  //     print('Error updating task: $e');
  //     return false;
  //   }
  // }

  Future<PlatformFile?> downloadAndPrepareFile(String fileUrl) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    try {
      final response = await http.get(Uri.parse(fileUrl));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final filename = path.basename(fileUrl);

        final dir = await getApplicationDocumentsDirectory();
        final filePath = path.join(dir.path, filename);

        final file = File(filePath);
        await file.writeAsBytes(bytes);

        // Prepare PlatformFile
        return PlatformFile(
          name: filename,
          size: bytes.length,
          path: filePath,
        );
      } else {
        throw Exception('Failed to download file');
      }
    } catch (e) {
      print('Download error: $e');
      return null;
    }
  }

  Future<List<DeviceModel>> getOnlyDevicesConnectWithTheDevice(
      String macID,{String? adminEmail}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    //http://192.168.1.133:8181/devices/all
    final url = Uri.parse('$_baseUrl/devices/all');
    try {
      final response = await http.get(url);
      // print('response: ${response.body}');
      final List<String> macIds =
      await getAllMacIdForGmail(adminEmail ?? LocalData.userEmail);

      // print('macIds: $macIds');
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        List<DeviceModel> allDevices = jsonData
            .map((json) => DeviceModel(
            deviceName: json['deviceName'],
            macAddress: json['deviceMAC'],
            createdAt: json['createdAt']
        ))
            .toList();

        // print('allDevices: $allDevices');
        // Filter devices that match the provided macID
        return allDevices
            .where((device) => macIds.contains(device.macAddress))
            .toList();
      } else {
        print('Error fetching devices: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception fetching devices2: $e');
      return [];
    }
  }

  Future<List<DeviceModel>> getAllDevices() async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/devices/all');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        List<DeviceModel> allDevices = jsonData
            .map((json) => DeviceModel(
            deviceName: json['deviceName'],
            macAddress: json['deviceMAC'],
            connectionStatus: json['createdAt']))
            .toList();

        return allDevices;
      } else {
        print('Error fetching devices: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception fetching devices3: $e');
      return [];
    }
  }

  Future<List<String>> getAllMacIdForGmail(String email) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    // http://192.168.1.133:8181/admin/devices-by-admin?email=sony%40gmail.com

    final url = Uri.parse('$_baseUrl/admin/devices-by-admin?email=$email');

    try {
      final response = await http.get(url);

      final List<dynamic> jsonData = jsonDecode(response.body);
      // print('jsonData Isolate: $jsonData');

      return List<String>.from(jsonData);
    } catch (e) {
      print('$email Exception fetching MAC IDs: $e ');
      return [];
    }
  }

  List<DeviceModel> findMatchesOnesOnly(
      List<DeviceModel> allDevices, List<String> macIds) {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    // Filter the devices based on the provided MAC IDs
    return allDevices
        .where((device) => macIds.contains(device.macAddress))
        .toList();
  }

  Future<List<AdminModel>> getAllAdmins() async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    // http://192.168.1.133:8181/admin/admins-device-map-by-device?mac=08_d6_5b_9d_30_7b

    final url = Uri.parse(
        '$_baseUrl/admin/admins-device-map-by-device?mac=${FaceLocalData.adminMacId}');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        // print('alldevice: json: $jsonData');
        List<DeviceModel> allDevices = await getAllDevices();
        // print('allDevices: $allDevices');

        // Wait for all AdminModel creations with async dependency
        final List<AdminModel> adminList =
        await Future.wait(jsonData.map((json) async {
          // print('json: $json');
          // print('json id : ${json['id']} type : ${json['id'].runtimeType}');
          final email = json['adminEmail'];

          // print('${json['devices']}');

          final List<DeviceModel> devices = (json['devices'] as List)
              .map((deviceJson) => DeviceModel(
            id: deviceJson['id'],
            deviceName: deviceJson['deviceName'],
            macAddress: deviceJson['deviceMAC'],
            connectionStatus: deviceJson['createdAt'],
          ))
              .toList();

          // print('devices: $devices');

          return AdminModel(
            id: json['id'],
            name: json['adminName'],
            email: email,
            macId: FaceLocalData.adminMacId,
            devices: devices,
          );
        }));

        return adminList;
      } else {
        throw Exception('Failed to fetch admins: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching admins: $e');
    }
  }

  Future<bool?> checkEmailExists(String email) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/admin/admin-info?email=$email');
    print('checkEmail : $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.isEmpty) {
          print('Email does not exist.');
          return null;
        } else {
          return data['loggedIn'];
        }
      } else {
        print('Email check failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error checking email: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> getOneAdminData(String email) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    // http://192.168.1.175:9191/admin/admin-info?email=s3%40gmail.com
    final url = Uri.parse("$_baseUrl/admin/admin-info?email=$email");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Admin data: $data');
        return data;
      } else {
        print('Failed to fetch admin data: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('Error fetching admin data: function(getOneAdminData)');
      return {};
    }
  }

  Future<void> updateAdminData(Map<String, dynamic> adminData) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/admin/admin-update');

    // print('adminData: $adminData');

    Map<String, dynamic> newAdminData = {
      "id": adminData['id'],
      "adminName": adminData['adminName'],
      "adminEmail": adminData['adminEmail'],
      "phone": adminData['phone'],
      "loggedIn": adminData['loggedIn']
    };
    // print('newAdminData: $newAdminData');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(newAdminData),
      );

      if (response.statusCode == 200) {
        print('Admin data updated successfully.');
      } else {
        print('Failed to update admin data: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error updating admin data: function(updateAdminData) $e');
    }
  }

  Future<void> checkForDeviceIfNotThenSetFalse(
      String adminEmail, String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    print('checkForDeviceIfNotThenSetFalse');
    //admin/devices-by-admin?email=s3%40gmail.com
    final url = Uri.parse(
        '$_baseUrl/admin/devices-by-admin?email=$adminEmail'); // Replace with your actual URL

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data.isEmpty) {
          await UpdateToFalse(adminEmail, macId);
        }
      } else {
        print('Failed to check admin assignment: ${response.statusCode}');
      }
    } catch (e) {
      print('Error checking admin assignment: $e');
    }
  }

  Future<void> UpdateToFalse(String adminEmail, String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    Map<String, dynamic> adminData = {};
    try {
      adminData = await getOneAdminData(adminEmail);
    } catch (e) {
      print('Error getting admin isLoginProblem');
    }
    try {
      adminData['loggedIn'] = false;
      await updateAdminData(adminData);
    } catch (e) {
      print('Error Setting admin isLoginProblem');
    }
  }

  //Overtime Api

  Future<void> sendOvertimeInfo(OvertimeEmployee overtimeEmployee) async {
    FaceLocalData.incrementCountApi();

    totalAdminApiService++;
    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/overtime');

    final map = {
      "deviceMAC": overtimeEmployee.deviceMAC,
      "employeeId": overtimeEmployee.employee_id,
      "startTime": overtimeEmployee.start_time,
      "endTime": overtimeEmployee.end_time,
      "date": overtimeEmployee.date,
      "duration": 0,
      "reason": overtimeEmployee.reason,
      "approvedBy": overtimeEmployee.approved_by,
      "status": overtimeEmployee.status,
      "paid": true
    };
    print('Overtime-map: $map');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(map),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Overtime info sent successfully.');
      } else {
        print('Failed to send overtime info: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error while sending overtime info: $e');
    }
  }

  Future<void> updateOvertimeInfo(OvertimeEmployee overtimeEmployee,
      {required String macID}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/overtime');

    final map = {
      "deviceMAC": macID,
      "overtimeId": overtimeEmployee.id ?? 0,
      "employeeId": overtimeEmployee.employee_id ?? "",
      "startTime": overtimeEmployee.start_time, // e.g., "10:20 AM"
      "endTime": overtimeEmployee.end_time, // e.g., "00:10 AM"
      "date": overtimeEmployee.date,
      "duration": 0,
      "reason": overtimeEmployee.reason ?? "",
      "approvedBy": overtimeEmployee.approved_by ?? "",
      "status": overtimeEmployee.status ?? "working",
      "paid": false
    };

    print('updateOvertimeInfo: $map');
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(map),
      );

      if (response.statusCode == 200) {
        print('Overtime info updated successfully.');
      } else {
        print('Failed to update overtime info: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error while updating overtime info: $e');
    }
  }

  Future<List<OvertimeEmployee>> getOverTimeData(String macId) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/overtime/$macId');
    print('fetchOvertimeEmployees: $url');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((item) => OvertimeEmployee(
          id: item['overtimeId'],
          employee_id: item['employeeId'],
          start_time: item['startTime'],
          end_time: item['endTime'],
          date: item['date'],
          duration: item['duration'],
          reason: item['reason'],
          approved_by: item['approvedBy'],
          status: item['status'],
          paid: item['paid'],
        ))
            .toList();
      } else {
        print('Failed to fetch overtime employees: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching overtime employees: $e');
      return [];
    }

  }

  Future<List<OvertimeEmployee>> GetSingleEmployeeOvertime({required String macId, required String employeeId}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/overtime?employeeId=$employeeId&deviceMAC=$macId');
    // print('fetchOvertimeEmployees: $url');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((item) => OvertimeEmployee(
          id: item['overtimeId'],
          employee_id: item['employeeId'],
          start_time: item['startTime'],
          end_time: item['endTime'],
          date: item['date'],
          duration: item['duration'],
          reason: item['reason'],
          approved_by: item['approvedBy'],
          status: item['status'],
          paid: item['paid'],
        ))
            .toList();
      } else {
        throw Exception("Failed to fetch overtime employees: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception('Error fetching overtime employees: $e');
    }
  }

  Future<void> deleteOvertimeInfo(OvertimeEmployee overtimeEmployee,
      {required String macId}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalAdminApiService');
    final url = Uri.parse('$_baseUrl/overtime/${macId}/${overtimeEmployee.id}');

    print('deleteOvertimeInfo: $url');
    try {
      final response = await http.delete(url);

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Overtime info deleted successfully.');
      } else {
        print('Failed to delete overtime info: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error while deleting overtime info: $e');
    }
  }


  //departments
  Future<DeptDesignationRow> getDepartments({required int macId6}) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    final url = Uri.parse('$_baseUrl/department');
    print('total count: $totalAdminApiService $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        // print('jsonData before $jsonData');
        for(var item in jsonData) {
          if(item['departmentId'] == macId6) {

            return DeptDesignationRow.fromMap(item);
          }
        }
        // print('jsonData department: ${jsonData}');
        return DeptDesignationRow(id: -1,departments: [],designations: {}, departmentId: -1);

      } else {
        throw Exception('${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Server Not working');
    }

  }
  //create
  Future<bool> createDepartments(DeptDesignationRow deptDesignationRow) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    final url = Uri.parse('$_baseUrl/department');
    print('total count: $totalAdminApiService $url');
    final body = {
      "departmentId" :deptDesignationRow.departmentId,
      "department": jsonEncode(deptDesignationRow.departments),
      "designation": jsonEncode(deptDesignationRow.designations),
    };
    print('create body: $body');


    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Departments created successfully.');
        return true;
      } else {
        print('Failed to create departments: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error while creating departments: $e');
      return false;
    }
  }
  //put
  Future<bool> updateDepartments(DeptDesignationRow deptDesignationRow) async {
    totalAdminApiService++;
    FaceLocalData.incrementCountApi();

    final url = Uri.parse('$_baseUrl/department/${deptDesignationRow.id}');
    print('total count: $totalAdminApiService $url');


    final body = deptDesignationRow.toMap();

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Departments updated successfully.');
        return true;
      } else {
        print('Failed to update departments: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error while updating departments: $e');
      return false;
    }
  }
//delete



}
