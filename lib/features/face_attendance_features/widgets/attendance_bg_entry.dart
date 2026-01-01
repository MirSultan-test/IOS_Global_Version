// import 'dart:developer' as dev;
//
// import 'package:com.grozziie.printer/features/face_attendance_features/models/attendance_model.dart';
// import 'package:flutter/widgets.dart';
//
// import '../database/currentEmployeeattendance_database.dart';
// import '../localData/face_localdata.dart';
// import '../services/employee_api_service.dart';
//
// final EmployeeApiService employeeApiService = EmployeeApiService();
// final currentEmployeeattendanceDatabase = CurrentEmployeeAttendanceDatabase();
//
// @pragma('vm:entry-point')
// Future<bool> runAttendanceSyncBackground() async {
//   WidgetsFlutterBinding.ensureInitialized();        // ✅ init the isolate first
//   dev.log('[WM] background isolate started', name: 'WM');
//   // print('[WM] background isolate started');      // optional, but dev.log preferred
//
//   try {
//     await pushDoneAttendancesToApi();               // your existing function
//     dev.log('[WM] sync OK', name: 'WM');
//     return true;
//   } catch (e, st) {
//     dev.log('[WM] sync ERROR: $e', name: 'WM', stackTrace: st);
//     return false;
//   }
// }
// Future<void> pushDoneAttendancesToApi() async {
//
// dev.log('Come push Done Attendance function ',name: 'WM');
//   await CurrentEmployeeAttendanceDatabase().database;
//
//
//   List<AttendanceModel> all_Attendance =await CurrentEmployeeAttendanceDatabase().getAllAttendance(
//     macID: FaceLocalData.employeeMacId,
//   );
//
// dev.log('Come push Done Attendance function1 ${all_Attendance.length}',name: 'WM');
//
//   final doneList =
//   all_Attendance.where((a) => a.status == "sync_need").toList();
// dev.log('Come push Done Attendance function2 ',name: 'WM');
//
//
//   if (doneList.isEmpty) {
//     dev.log('No complete records to sync.', name: 'WM');
//     return;
//   }
// dev.log('Come push Done Attendance function3',name: 'WM');
//
//
//   dev.log('Total complete records to sync: ${doneList.length}',name: 'WM');
//
//   for (var attendance in doneList) {
//     try {
//       final empId = attendance.empId;
//       final date = dateToString(attendance.date);
//       final macId = attendance.macId!;
//
//       int code = await employeeApiService.punchAttendancetoAPI(
//         empId: empId,
//         date: date,
//         macId: macId,
//         checkIn: attendance.checkIn,
//         checkOut: null,
//         lunchTimeCheckIn: null,
//         lunchTimeCheckOut: null,
//         status: "synced",
//       );
//       if (code != 200) {
//         return;
//       }
//       await Future.delayed(Duration(milliseconds: 100));
//
//       await changethestatustoSynced(empId, macId, date);
//     } catch (e) {
//       print('attendace data not update to server');
//       return;
//     }
//   }
//
//   debugPrint('✅ All complete attendance records pushed.');
// }
//
// String dateToString(DateTime date) {
//   return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
// }
//
// Future<void> changethestatustoSynced(
//     String empId, String macId, String date) async {
//   await currentEmployeeattendanceDatabase.changethestatustoSynced(
//       empId: empId, date: date, macId: macId);
// }
