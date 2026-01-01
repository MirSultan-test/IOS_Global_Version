import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../localData/face_localdata.dart';
import '../models/attendance_model.dart';
import '../models/attendance_response.dart';
import '../models/employee.dart';
import '../models/leave_application.dart';
import '../models/phonelog.dart';

class EmployeeApiService {
  int totalemployeeApiService = 0;
  // final String _baseUrl = FaceLocalData.apiBase;
  String get _baseUrl => FaceLocalData.apiBase;

  // create Employee (post)
  void printEmployeeData(Employee employee) {
    print("macAddress: ${employee.macAddress}");
    print("name: ${employee.name}");
    print("employeeId: ${employee.employeeId}");
    print("designation: ${employee.designation}");
    print("address: ${employee.address}");
    print("email: ${employee.contactEmail}");
    print("contactNumber: ${employee.contactNumber}");
    print("deviceName: ${employee.deviceName}");
    print("salary: ${employee.salary}");
    print("overtimeRate: ${employee.overtimeRate}");
    print("startDate: ${employee.startDate}");
    print("startTime: ${employee.startTime}");

    print("imageFile (Base64): ${base64Encode(employee.imageFile!)}");

    print("employeeType: ${employee.employeeType}");
    print("allowedAttendanceModes: ${employee.allowedAttendanceModes}");
    print("allowedAttendanceActions: ${employee.allowedAttendanceActions}");
    print("visibleDataTypes: ${employee.visibleDataTypes}");
    print("addedBy: ${employee.addedBy}");

    print("embedding: ${employee.embedding}");
    print('lengthofrules: ${employee.salaryRules?.length}');
    print('isLeader : ${employee.isLeader}');
    print('listOfDevices :${employee.listOfDevices}');
    print('asAdmin :${employee.asAdmin}');
  }

  Future<bool> createEmployee(Employee employee) async {
    FaceLocalData.incrementCountApi();

    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();
    // print('total count: $totalemployeeApiService');
    // printEmployeeData(employee);
    final response = await http.post(
      Uri.parse('$_baseUrl/employee/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "deviceMAC": employee.macAddress,
        "deviceName": employee.deviceName,
        "name": employee.name,
        "employeeId": employee.employeeId,
        "designation": employee.designation,
        "address": employee.address,
        "email": employee.contactEmail,
        "contactNumber": employee.contactNumber,
        "salary": employee.salary,
        "overtimeRate": employee.overtimeRate,
        "startDate": employee.startDate,
        "startTime": employee.startTime,
        "imageFile": base64Encode(employee.imageFile!),
        "employeeType": employee.employeeType,
        "allowedAttendanceModes": employee.allowedAttendanceModes,
        "allowedAttendanceActions": employee.allowedAttendanceActions,
        "visibleDataTypes": employee.visibleDataTypes,
        "addedBy": employee.addedBy,
        "embedding": jsonEncode(employee.embedding),
        "payPeriod": employee.payPeriod,
        "salaryRules": employee.salaryRules,
        "department": employee.department,
        "isLeader": employee.isLeader == 1 ? true : false,
        "listOfDevices":employee.listOfDevices,
        "asAdmin":employee.asAdmin
      }),
    );


    if (response.statusCode == 200) {
      print('Employee created successfully');
    } else {
      print('Failed to create employee: ${response.body}');
    }
    return response.statusCode == 200;
  }

  // Future<bool> updateEmployee(Employee employee) async {
  //   totalemployeeApiService++;
  //   FaceLocalData.incrementCountApi();
  //
  //   // Prepare the JSON payload
  //   final Map<String, dynamic> payload = {
  //     "name": employee.name,
  //     "designation": employee.designation,
  //     "address": employee.address,
  //     "email": employee.contactEmail,
  //     "contactNumber": employee.contactNumber,
  //     "salary": employee.salary,
  //     "overtimeRate": employee.overtimeRate,
  //     "startDate": employee.startDate,
  //     "startTime": employee.startTime,
  //     "imageFile": base64Encode(employee.imageFile!),
  //     "employeeType": employee.employeeType,
  //     "allowedAttendanceModes": employee.allowedAttendanceModes,
  //     "allowedAttendanceActions": employee.allowedAttendanceActions,
  //     "visibleDataTypes": employee.visibleDataTypes,
  //     "addedBy": employee.addedBy,
  //     "embedding": jsonEncode(employee.embedding),
  //     "payPeriod": employee.payPeriod,
  //     "salaryRules": employee.salaryRules,
  //     "department": employee.department,
  //     "isLeader": employee.isLeader == 1 ? true : false,
  //     "listOfDevices": employee.listOfDevices,
  //     "asAdmin": employee.asAdmin
  //   };
  //
  //   // Convert payload to pretty JSON string
  //   final String prettyJson = JsonEncoder.withIndent('  ').convert(payload);
  //
  //   // Save to local file
  //   try {
  //     final directory = Directory('/storage/emulated/0/Download'); // Android Downloads
  //     if (!await directory.exists()) {
  //       await directory.create(recursive: true);
  //     }
  //
  //     final fileName = 'employee_update_payload_${employee.name}_${DateTime.now().millisecondsSinceEpoch}.json';
  //     final file = File('${directory.path}/$fileName');
  //     await file.writeAsString(prettyJson);
  //     print('JSON payload saved to Downloads: ${file.path}');
  //
  //     // Optional: Show notification or toast to user
  //     // ScaffoldMessenger.of(context).showSnackBar(
  //     //   SnackBar(content: Text('Payload saved to Downloads/$fileName')),
  //     // );
  //   } catch (e) {
  //     print('Error saving JSON payload: $e');
  //   }
  //
  //   // Send the request
  //   final response = await http.patch(
  //     Uri.parse(
  //         '$_baseUrl/employee/update/${employee.macAddress}/${employee.employeeId}'),
  //     headers: {'Content-Type': 'application/json'},
  //     body: jsonEncode(payload),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     print('Employee updated successfully');
  //   } else {
  //     print(
  //         'Failed to update employee: ${response.statusCode} ${response.body}');
  //   }
  //   return response.statusCode == 200;
  // }

  Future<bool> updateEmployee(Employee employee) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();
    // print('total count: $totalemployeeApiService');

    // print(
    //     "update url : $_baseUrl/employee/update/${employee.macAddress}/${employee.employeeId}");

    // print('employee payload : ${employee.payPeriod?.length} << employee rules : ${employee.salaryRules}');
    // employee.salaryRules = "test";
    final response = await http.patch(
      Uri.parse(
          '$_baseUrl/employee/update/${employee.macAddress}/${employee.employeeId}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "name": employee.name,
        "designation": employee.designation,
        "address": employee.address,
        "email": employee.contactEmail,
        "contactNumber": employee.contactNumber,
        "salary": employee.salary,
        "overtimeRate": employee.overtimeRate,
        "startDate": employee.startDate,
        "startTime": employee.startTime,
        "imageFile": base64Encode(employee.imageFile!),
        "employeeType": employee.employeeType,
        "allowedAttendanceModes": employee.allowedAttendanceModes,
        "allowedAttendanceActions": employee.allowedAttendanceActions,
        "visibleDataTypes": employee.visibleDataTypes,
        "addedBy": employee.addedBy,
        "embedding": jsonEncode(employee.embedding),
        "payPeriod": employee.payPeriod,
        "salaryRules": employee.salaryRules,
        "department": employee.department,
        "isLeader": employee.isLeader == 1 ? true : false,
        "listOfDevices" :employee.listOfDevices,
        "asAdmin":employee.asAdmin
      }),
    );

    if (response.statusCode == 200) {
      print('Employee updated successfully');
    } else {
      print(
          'Failed to update employee: ${response.statusCode} ${response.body}');
    }
    return response.statusCode == 200;
  }

  // Future<bool> updateEmployee(Employee employee) async {
  //   totalemployeeApiService++;
  //   FaceLocalData.incrementCountApi();
  //   print('updateEmployeeApi : call');
  //   printEmployeeData(employee);
  //
  //   try {
  //     final response = await http
  //         .patch(
  //       Uri.parse(
  //           '$_baseUrl/employee/update/${employee.macAddress}/${employee.employeeId}'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         "name": employee.name,
  //         "designation": employee.designation,
  //         "address": employee.address,
  //         "email": employee.contactEmail,
  //         "contactNumber": employee.contactNumber,
  //         "salary": employee.salary,
  //         "overtimeRate": employee.overtimeRate,
  //         "startDate": employee.startDate,
  //         "startTime": employee.startTime,
  //         "imageFile": base64Encode(employee.imageFile!),
  //         "employeeType": employee.employeeType,
  //         "allowedAttendanceModes": employee.allowedAttendanceModes,
  //         "allowedAttendanceActions": employee.allowedAttendanceActions,
  //         "visibleDataTypes": employee.visibleDataTypes,
  //         "addedBy": employee.addedBy,
  //         "embedding": jsonEncode(employee.embedding),
  //         "payPeriod": employee.payPeriod,
  //         "salaryRules": employee.salaryRules,
  //         "department": employee.department,
  //         "isLeader": employee.isLeader == 1 ? true : false,
  //         "listOfDevices": employee.listOfDevices,
  //         "asAdmin": employee.asAdmin
  //       }),
  //     )
  //         .timeout(const Duration(seconds: 5));
  //
  //     if (response.statusCode == 200) {
  //       print('Employee updated successfully');
  //     } else {
  //       print('Failed to update employee: ${response.statusCode} ${response.body}');
  //     }
  //     return response.statusCode == 200;
  //   }  catch (e) {
  //     print('Error updating employee: $e\n');
  //     return false;
  //   }
  // }

  Future<bool> deleteEmployee(
      {required String DeviceMAC, required String employeeId}) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalemployeeApiService');

    final response = await http.delete(
      Uri.parse('$_baseUrl/employee/delete/$DeviceMAC/$employeeId'),
    );

    if (response.statusCode == 200) {
      print('Employee deleted successfully');
    } else {
      print('Failed to delete employee: ${response.statusCode}');
    }
    return response.statusCode == 200;
  }

  Future<Uint8List?> getImageBytesFromUrl(String url) async {
    FaceLocalData.incrementCountApi();

    if(url.isEmpty)
      {
        return null;
      }
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return response.bodyBytes; // already Uint8List
    } else {
      return Uint8List(0);
      throw Exception("Failed to load image from $url");
    }
  }

  String getFileNameFromUrl(String url) {
    FaceLocalData.incrementCountApi();

    Uri uri = Uri.parse(url);
    String path = uri.path; // full path after domain/port
    print("file name : ${path.split('/').last}");
    return path.split('/').last; // last part = filename.ext
  }

  Future<List<Employee>> getEmployees(String deviceMac) async {
    FaceLocalData.incrementCountApi();

    totalemployeeApiService++;
    // print('total count: $totalemployeeApiService');

    final url = Uri.parse('$_baseUrl/employee/all/$deviceMac');
    // print('full link : $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // print('data : $data');

        // Convert to mutable maps
        final tempList = data.map((e) => Map<String, dynamic>.from(e)).toList();

        // Process in batches of 50
        final updatedList = <Map<String, dynamic>>[];
        for (int i = 0; i < tempList.length; i += 25) {
          final batch = tempList.skip(i).take(25).toList();

          final results = await Future.wait(batch.map((empMap) async {
            try {
              String url = empMap['imageFile'] as String;
              String fullUrl =
                  "${FaceLocalData.apiBase}/media/$url";
              // https://grozziie.zjweiting.com:3091/grozziie-attendance-debug/media/

              // print('full Url check : $fullUrl');
              empMap['imageFile'] = await getImageBytesFromUrl(fullUrl);

              // Map 'email' to 'contactEmail'
              empMap['contactEmail'] = empMap['email'];
              // print('check all : ${empMap['payPeriod']}');
            } catch (e) {
              print("Image fetch failed for ${empMap['employeeId']}: $e");
              empMap['imageFile'] = Uint8List(0); // fallback empty bytes
            }
            return empMap;
          }));

          updatedList.addAll(results);
        }

        // Convert final list into Employee objects
        final employees = updatedList.map((empMap) {
          return Employee(
            macAddress: empMap['deviceMAC'],
            name: empMap['name'],
            employeeId: empMap['employeeId'],
            designation: empMap['designation'],
            address: empMap['address'],
            contactEmail: empMap['contactEmail'],
            contactNumber: empMap['contactNumber'],
            deviceName: empMap['deviceName'],
            salary: (empMap['salary'] as num?)?.toDouble(),
            overtimeRate: (empMap['overtimeRate'] as num?)?.toDouble(),
            startDate: empMap['startDate'],
            startTime: empMap['startTime'],
            imageFile: empMap['imageFile'],
            employeeType: empMap['employeeType'],
            allowedAttendanceModes: empMap['allowedAttendanceModes'],
            allowedAttendanceActions: empMap['allowedAttendanceActions'],
            visibleDataTypes: empMap['visibleDataTypes'],
            addedBy: empMap['addedBy'],
            embedding: List<double>.from(
                jsonDecode(empMap['embedding'] ?? '[]')),
            payPeriod: empMap['payPeriod'],
            salaryRules: empMap['salaryRules'],
            department: empMap["department"],
            isLeader: empMap['isLeader'] ? 1 : 0,
            listOfDevices: empMap['listOfDevices'],
            asAdmin: empMap['asAdmin'],
          );
        }).toList();

        return employees;
      } else {
        print('Failed to load employees: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
    }

    return [];
  }

  //
  // Future<List<Employee>> getEmployees(String deviceMac) async {
  //   totalemployeeApiService++;
  //   print('total count: $totalemployeeApiService');
  //
  //   print('full link : $_baseUrl/employee/all/$deviceMac');
  //   final url = Uri.parse('$_baseUrl/employee/all/$deviceMac');
  //
  //   try {
  //     final response = await http.get(url);
  //
  //     if (response.statusCode == 200) {
  //       final List<dynamic> data = jsonDecode(response.body);
  //       print('data : ${data.toString()}');
  //       // Map the data to a list of employees
  //       List<Employee> employees = [];
  //       for (var empMap in data) {
  //         // Decode imageFile from base64 to Uint8List
  //         // empMap['imageFile'] = base64Decode(empMap['imageFile']);
  //        // https://grozziie.zjweiting.com:3091/grozziie-attendance-debug/api/files/download/10957dfb-d867-4b6b-a75a-38f171133eb3.jpg
  //        //  String url  = getFileNameFromUrl(empMap['imageFile'] as String);
  //         String url  = empMap['imageFile'] as String;
  //         String fullUrl;
  //         //https://grozziie.zjweiting.com:3091/grozziie-attendance-debug/api/files/download/device-wise/image?filename=71_b2_d5_b8_0f_e1%2F4ebfd20a-81db-4315-8d95-b20926625e9a.jpg
  //         // if(url.contains("_"))
  //         // {
  //           fullUrl = "${FaceLocalData.apiBase}/api/files/download/device-wise/image?filename=${url}";
  //         // }
  //         // else {
  //         //   fullUrl = "${FaceLocalData.apiBase}/api/files/download/${url}";
  //         // }
  //          // fullUrl = "${FaceLocalData.apiBase}/api/files/download/${url}";
  //         print('full Url check : ${fullUrl}');
  //         empMap['imageFile'] = await getImageBytesFromUrl(fullUrl);
  //
  //         // Map 'email' to 'contactEmail'
  //         empMap['contactEmail'] = empMap['email'];
  //         print('check all : ${empMap['payPeriod']}');
  //
  //         final employee = Employee(
  //           macAddress: empMap['deviceMAC'],
  //           name: empMap['name'],
  //           employeeId: empMap['employeeId'],
  //           designation: empMap['designation'],
  //           address: empMap['address'],
  //           contactEmail: empMap['contactEmail'],
  //           contactNumber: empMap['contactNumber'],
  //           deviceName: empMap['deviceName'],
  //           salary: (empMap['salary'] as num?)?.toDouble(),
  //           overtimeRate: (empMap['overtimeRate'] as num?)?.toDouble(),
  //           startDate: empMap['startDate'],
  //           startTime: empMap['startTime'],
  //           imageFile: empMap['imageFile'],
  //           employeeType: empMap['employeeType'],
  //           allowedAttendanceModes: empMap['allowedAttendanceModes'],
  //           allowedAttendanceActions: empMap['allowedAttendanceActions'],
  //           visibleDataTypes: empMap['visibleDataTypes'],
  //           addedBy: empMap['addedBy'],
  //           embedding: List<double>.from(jsonDecode(empMap['embedding']?? '[]') ),
  //           payPeriod: empMap['payPeriod'],
  //           salaryRules: empMap['salaryRules'],
  //           department: empMap["department"],
  //           isLeader: empMap['isLeader'] ? 1 : 0,
  //           listOfDevices: empMap['listOfDevices'],
  //           asAdmin: empMap['asAdmin']
  //         );
  //
  //         employees.add(employee);
  //       }
  //
  //       return employees;
  //     } else {
  //       print('Failed to load employees: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('API Error: $e');
  //   }
  //
  //   return [];
  // }

  Future<int> getRegisteredEmployeeCount(String deviceMac) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    // print('full link : $_baseUrl/employee/all/$deviceMac');
    final url = Uri.parse('$_baseUrl/employee/all/$deviceMac');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data.length;
      } else {
        print('Failed to load employees: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error:3 $e');
    }

    return 0;
  }

  Future<Employee?> fetchEmployeeById({
    required String deviceMac,
    required String employeeId,
  }) async {
    FaceLocalData.incrementCountApi();

    final url = Uri.parse('$_baseUrl/employee/by/mac-employeId?employeeId=$employeeId&mac=$deviceMac');
    // print('url$url');

    try {
      final response = await http.get(url);
      // print("api url : $url");

      if (response.statusCode == 200) {
        final  empMap = jsonDecode(response.body);

            try {
              String url = empMap['imageFile'] as String;
              String fullUrl =
                  "${FaceLocalData.apiBase}/media/$url";
              // print('full Url check : $fullUrl');

              empMap['imageFile'] = await getImageBytesFromUrl(fullUrl);
              empMap['contactEmail'] = empMap['email'];
            } catch (e) {
              print("Image fetch failed for ${empMap['employeeId']}: $e");
              empMap['imageFile'] = Uint8List(0); // fallback
            }

              return Employee(
                macAddress: empMap['deviceMAC'],
                name: empMap['name'],
                employeeId: empMap['employeeId'],
                designation: empMap['designation'],
                address: empMap['address'],
                contactEmail: empMap['contactEmail'],
                contactNumber: empMap['contactNumber'],
                deviceName: empMap['deviceName'],
                salary: (empMap['salary'] as num?)?.toDouble(),
                overtimeRate: (empMap['overtimeRate'] as num?)?.toDouble(),
                startDate: empMap['startDate'],
                startTime: empMap['startTime'],
                imageFile: empMap['imageFile'],
                employeeType: empMap['employeeType'],
                allowedAttendanceModes: empMap['allowedAttendanceModes'],
                allowedAttendanceActions: empMap['allowedAttendanceActions'],
                visibleDataTypes: empMap['visibleDataTypes'],
                addedBy: empMap['addedBy'],
                embedding: List<double>.from(jsonDecode(empMap['embedding'] ?? '[]')),
                department: empMap['department'],
                isLeader: empMap['isLeader'] ? 1 : 0,
                payPeriod: empMap['payPeriod'],
                salaryRules: empMap['salaryRules'],
                listOfDevices: empMap['listOfDevices'],
                asAdmin: empMap['asAdmin'],
              );
            } else {
        DSnackBar.errorSnackBar(title: "Please check Network connection");
        print('Failed to fetch employees: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
    }

    return null;
  }



  // Save phone log using the PhoneLog model
  Future<bool> savePhoneLog(PhoneLog phoneLog) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    final url = Uri.parse('$_baseUrl/phoneLog/save');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(phoneLog.toJson()),
      );

      if (response.statusCode == 200) {
        print('Phone log saved successfully');
        return true;
      } else {
        print('Failed to save phone log. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error saving phone log: $e');
      return false;
    }
  }

  Future<PhoneLog?> checkForPreviousCreate(String idOrEmail) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalemployeeApiService');

    final url = Uri.parse('$_baseUrl/phoneLog/get/$idOrEmail');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200 &&
          response.body.isNotEmpty &&
          response.body != 'null') {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return PhoneLog.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      DSnackBar.errorSnackBar(
          title: "Please Check your network connection and try again");
    }
  }

  Future<PhoneLog?> checkPhoneLog(
      BuildContext context, String idOrEmail) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    final url = Uri.parse('$_baseUrl/phoneLog/get/$idOrEmail');
    // print('urlphonelog: $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200 &&
          response.body.isNotEmpty &&
          response.body != 'null') {
        // print('response body : ${response.body}');
        final Map<String, dynamic> data = jsonDecode(response.body);

        return PhoneLog.fromJson(data);
      } else {
        return PhoneLog(
            empId: "empty", deviceMAC: 'empty', email: "empty", valid: false);
      }
    } catch (e) {
      DSnackBar.errorSnackBar(
          title: "Please Check your network connection and try again");

      print('Error checking phone log: $e');
    }
    return null;
  }

  Future<bool> updatePhoneLogValidity({
    required String email,
    required bool value,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    final uri = Uri.parse(
      '$_baseUrl/phoneLog/valid?email=$email&value=$value',
    );

    try {
      final response = await http.put(uri);

      if (response.statusCode == 200) {
        return true; // Success
      } else {
        print(
            'Failed to update phone log validity. Status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error occurred while updating phone log validity: $e');
      return false;
    }
  }

  Future<void> deletePhoneLog(
      {required String deviceMAC, required String empId}) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    // Replace localhost with your machine's IP address when testing on a physical device
    final String url = '$_baseUrl/phoneLog/delete/$deviceMAC/$empId';

    try {
      final response = await http.delete(
        Uri.parse(url),
      );

      if (response.statusCode == 200) {
        // Successfully deleted
        print("Phone log deleted successfully");
      } else {
        // Error occurred
        print("Failed to delete phone log: ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred while deleting phone log: $e");
    }
  }

  Future<AttendanceResponse> previousOnlyOneCheck({
    required String empId,
    required String macId,
    required String date,
    String? checkIn,
    String? checkOut,
    String? lunchTimeCheckIn,
    String? lunchTimeCheckOut,
    String? status,
  }) async {
    final url = Uri.parse('$_baseUrl/attendance/emp?macId=$macId&empId=$empId&date=$date');
    FaceLocalData.incrementCountApi();


    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // print('before decode: Previous data : ${response.statusCode}');
        // print('data : ${response.body}');

        final decodedData = jsonDecode(response.body);
        final Map<String, dynamic> data = decodedData.length == 1 ? decodedData[0] : {};

        // print('Previous data : $data');
        return AttendanceResponse(
          data: AttendanceModel.fromMap(data),
          statusCode: response.statusCode,
        );
      } else {
        print('Failed to load data: ${response.statusCode}');
        return AttendanceResponse(data: null, statusCode: response.statusCode);
      }
    } catch (e) {
      print('Error fetching attendance2: $e');
      return AttendanceResponse(data: null, statusCode: 400); // or 500 depending on your convention
    }
  }


  Future<int> punchAttendancetoAPI({
    required String empId,
    required String macId,
    required String date,
    String? checkIn,
    String? lunchTimeCheckIn,
    String? lunchTimeCheckOut,
    String? status,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    AttendanceResponse prevOne = await previousOnlyOneCheck(macId: macId,empId: empId,date: date,checkIn: checkIn);
    if(prevOne.data==null&&prevOne.statusCode!=200&&prevOne.statusCode!=404)
      {
        return 400;
      }

    // Replace with your server IP if not using emulator
    final url = Uri.parse('$_baseUrl/attendance/punch');

    // print('checkInApiService: $checkIn && ${checkIn.runtimeType}');

     Map<String, dynamic> body = {
      "empId": empId,
      "macId": macId,
      "date": date,
      "checkIn": checkIn,
      "lunchTimeCheckIn": lunchTimeCheckIn,
      "lunchTimeCheckOut": lunchTimeCheckOut,
      "checkOut":null,
      "status": status,
    };
    // Check if there's a previous attendance record
    if (prevOne.data != null) {
      // Decode the previous check-in list (it's a string that needs decoding)
      List<dynamic> prevCheckInList = jsonDecode(prevOne.data!.checkIn!);
      List<String> totalList = List<String>.from(prevCheckInList);

// Add the new check-in to the list if it's not null
      if (checkIn != null) {
        List<dynamic> nowCheckInlist = jsonDecode(checkIn);
        List<String> nowInList = List<String>.from(nowCheckInlist);
        totalList.addAll(nowInList);
      }

// Remove duplicates by converting to a Set, then back to a List
      totalList = totalList.toSet().toList();

// Sort the check-in times in ascending order (lexicographical sorting)
      totalList.sort((a, b) => a.compareTo(b));


      body = {
          "empId": empId,
          "macId": macId,
          "date": date,
          "checkIn": jsonEncode(totalList),
          "lunchTimeCheckIn": lunchTimeCheckIn,
          "lunchTimeCheckOut": lunchTimeCheckOut,
          "checkOut": null,
          "status": status,
        };

    }

    // body.forEach((key, value) {
    //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
    // });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print("Attendance punched successfully.");
        return response.statusCode;
      } else {
        print("Failed to punch attendance: ${response.body}");
        return response.statusCode;
      }
    } catch (e) {
      print("Error while punching attendance: $e");
    }
    return 400;
  }

  Future<List<AttendanceModel>> fetchAttendance({
    required String macId,
    required String employeeId,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalemployeeApiService');

    try{
      final url = Uri.parse(
          "$_baseUrl/attendance/attendance-by-device-employee?deviceMAC=$macId&empId=$employeeId");
      // print(
      //     'attendanceUrl: $_baseUrl/attendance/attendance-by-device-employee?deviceMAC=$macId&empId=$employeeId');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        // print('200response $data');
        if (data.isEmpty) {
          return [];
        }

        // print(data.toString());
        return data.map((e) => AttendanceModel.fromMap(e)).toList();
      } else {
        throw Exception("Failed to fetch attendance");
      }
    }catch(e)
    {
      throw Exception("Error fetching attendance1: $e");
    }
  }


  Future<List<AttendanceModel>> fetchAttendanceForDepartment({
    required String macId}) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');

    try{

      final url = Uri.parse(
          "$_baseUrl/attendance/attendance-by-device?deviceId=$macId");


      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        // print('200response $data');
        if (data.isEmpty) {
          return [];
        }

        // print("from department: ${data.toString()}");
        return data.map((e) => AttendanceModel.fromMap(e)).toList();
      } else {
        throw Exception("Failed to fetch attendance");
      }
    }catch(e)
    {
      throw Exception("Error fetching attendance3: $e");
    }
  }

  Future<List<AttendanceModel>> fetchAttendanceByDateAndDevice({
    required String macId,
    required String date,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');


    final url = Uri.parse(
        "$_baseUrl/attendance/attendance-by-date-device?macId=$macId&date=$date");

    // print('attendanceByDateUrl: $url');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      // print('200 response: $data');
      if (data.isEmpty) {
        return [];
      }

      return data.map((e) => AttendanceModel.fromMap(e)).toList();
    } else {
      return [];
      throw Exception("Failed to fetch attendance by date and device");
    }
  }

  Future<List<AttendanceModel>> getAllAttendanceDataFromApi({
    required String macId,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalemployeeApiService');


    final url =
        Uri.parse("$_baseUrl/attendance/attendance-by-device?deviceId=$macId");

    // print('attendanceByMacIdUrl: $url');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      // print('200 response: $data');
      if (data.isEmpty) {
        return [];
      }

      return data.map((e) => AttendanceModel.fromMap(e)).toList();
    } else {
      return [];
      throw Exception("Failed to fetch attendance by date and device");
    }
  }

  Future<bool> createLeaveApplication(LeaveApplication leave) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();


    final url = Uri.parse('$_baseUrl/leave/apply');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: utf8.encode(jsonEncode(leave.toJsonWithOutCreatedAtAndID())),
      );

      // print('response : ${response.statusCode} ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {

        return true;
      } else {

        // print('Response: ${response.body}');
        return false;
      }
    } catch (e) {

      return false;
    }
  }


  Future<bool> updateLeaveApplication(LeaveApplication leave) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    // print('total count: $totalemployeeApiService');

    final url = Uri.parse('$_baseUrl/leave/update');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: utf8.encode(jsonEncode(leave.toJsonWithOutCreatedAt())),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // print('Leave application submitted successfully');
        return true;
      } else {
        print('[problem] Failed to submit leave application: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('[problem] Error submitting leave application: $e');
      return false;
    }
  }

  Future<List<LeaveApplication>> getLeaveByEmployeeAndDevice({
    required String employeeId,
    required String deviceMAC,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');


    final url = Uri.parse(
        '$_baseUrl/leave/by-EmpID-DeviceMAC?employeeId=$employeeId&deviceMAC=$deviceMAC');
    List<LeaveApplication> leaveApllications = [];

    try {
      final response = await http.get(url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        // final List<dynamic> data = jsonDecode(response.body);
        leaveApllications.clear();
        leaveApllications.addAll(
          data.map((json) => LeaveApplication.fromJson(json)).toList(),
        );

        return leaveApllications;
      } else {
        print("Error ${response.statusCode}: ${response.body}");
        return leaveApllications;
      }
    } catch (e) {
      print("Request failed: $e");
      return leaveApllications;
    }
  }

  Future<List<LeaveApplication>> getLeaveByEmployeeAndDeviceEmpSide({
    required String employeeId,
    required String deviceMAC,
  }) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');


    final url = Uri.parse(
        '$_baseUrl/leave/by-EmpID-DeviceMAC?employeeId=$employeeId&deviceMAC=$deviceMAC');
    print("urL leave : $url");
    List<LeaveApplication> leaveApllications = [];

    try {
      final response = await http.get(url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        // final List<dynamic> data = jsonDecode(response.body);
        leaveApllications.clear();
        leaveApllications.addAll(
          data.map((json) => LeaveApplication.fromJson(json)).toList(),
        );

        return leaveApllications;
      } else {
        leaveApllications.clear();
        print("Error ${response.statusCode}: ${response.body}");
        return leaveApllications;
      }
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }


  Future<String?> uploadFile(File file) async {
    totalemployeeApiService++;
    FaceLocalData.incrementCountApi();

    print('total count: $totalemployeeApiService');


    final uri = Uri.parse('$_baseUrl/api/files/upload');

    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        print("Upload success: $responseBody");
        return responseBody; //  download URL like: http://192.168.1.80:8181/api/files/download/xxxx.png
      } else {
        print("Upload failed with status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error uploading file: $e");
      return null;
    }
  }
}
