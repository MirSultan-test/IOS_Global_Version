import 'dart:async';
import 'dart:isolate';

import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/services.dart';

import '../models/employee.dart';

final adminApiService = AdminLoginService();
final employeeApiService = EmployeeApiService();
final userDataBase = UserDatabase();

// Flag to track if startEmployeeListSync is currently running
bool _isEmployeeListSyncRunning = false;

/// Start the data sync process
Future<void> startDataSync(String email) async {
  if (email.isEmpty) {
    email = "user@gmail.com";
  }
  final receivePort = ReceivePort();

  // Pass the email along with the SendPort to the isolate
  await Isolate.spawn(dataFetchIsolate, [receivePort.sendPort, email]);

  // Listen for messages from the isolate
  receivePort.listen((message) async {
    if (message is String) {
      print('Message: $message');
    } else if (message is Map<String, dynamic>) {

      final macId = message['macId'] as String;
      final employees = message['employees'] as List<Map<String, dynamic>>;

      print("Got ${employees.length} employees for macId=$macId");


      for (var emp in employees) {
        await userDataBase.insertOrUpdateUserWithoutSync(emp);
      }
      print("Inserted ${employees.length} employees for $macId into DB");
    }
  });
}


Future<List<Employee>> startEmployeeListSync({required String macId}) async {
  // Check if already running
  if (_isEmployeeListSyncRunning) {
    print('startEmployeeListSync is already running. Skipping this call.');
    return [];
  }

  // Set flag to indicate function is running
  _isEmployeeListSyncRunning = true;

  try {
    final receivePort = ReceivePort();
    final completer = Completer<List<Employee>>();

    // Get root isolate token for platform channel access
    final rootIsolateToken = ServicesBinding.rootIsolateToken;

    if (rootIsolateToken == null) {
      throw Exception('Root isolate token is null. Ensure Flutter is initialized.');
    }

    await Isolate.spawn(
      employeeListDataFetch,
      [receivePort.sendPort, macId, rootIsolateToken],
    );

    receivePort.listen((message) {
      if (message is String) {
        if (message.startsWith('Error:')) {
          if (!completer.isCompleted) {
            completer.completeError(Exception(message));
          }
          receivePort.close();
        } else {
          print('Message: $message');
        }
      } else if (message is Map && message.containsKey('employees')) {
        final employees = message['employees'] as List<Employee>;

        if (!completer.isCompleted) {
          completer.complete(employees);
        }

        receivePort.close();
      }
    });

    return await completer.future;
  } finally {
    // Always reset the flag when done (success or error)
    _isEmployeeListSyncRunning = false;
  }
}

Future<void> employeeListDataFetch(List<dynamic> args) async {
  final SendPort sendPort = args[0];
  final String macId = args[1];
  final RootIsolateToken rootIsolateToken = args[2];

  // Initialize background isolate binary messenger
  BackgroundIsolateBinaryMessenger.ensureInitialized(rootIsolateToken);

  try {
    sendPort.send("Starting API fetch for $macId...:isoLate");

    // Now SharedPreferences and other platform channels work
    List<Employee> allEmployees = await employeeApiService.getEmployees(macId);
    sendPort.send("Found ${allEmployees.length} employees for $macId:isoLate");

    sendPort.send({
      "macId": macId,
      "employees": allEmployees,
    });

    sendPort.send("Done fetching all data for $macId:isoLate");
  } catch (e) {
    sendPort.send("Error: $e");
  }
}

Future<void> dataFetchIsolate(List<dynamic> args) async {
  final SendPort sendPort = args[0];
  final String email = args[1];

  try {
    sendPort.send("Starting API fetch for $email...:isoLate");

    // Fetch all macIds for the email
    List<String> allMacIds = await adminApiService.getAllMacIdForGmail(email);
    sendPort.send("Found ${allMacIds.length} macIds for $email:isoLate");

    for (var macId in allMacIds) {
      // Fetch employees for the current macId
      List<Employee> currentDeviceEmployees =
      await employeeApiService.getEmployees(macId);

      // Send back employees to main isolate
      sendPort.send({
        "macId": macId,
        "employees": currentDeviceEmployees.map((e) => e.toMap()).toList(),
      });
    }

    sendPort.send("✅ Done fetching all data for $email:isoLate");
  } catch (e) {
    sendPort.send("Error: $e");
  }
}