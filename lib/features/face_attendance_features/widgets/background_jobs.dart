// import 'package:workmanager/workmanager.dart';
// import 'dart:developer' as dev;
//
// import 'attendance_bg_entry.dart';
//
// const String kAttendanceTaskName         = 'attendanceSyncOnce';
// const String kAttendanceOneOffUniqueName = 'grozziie.attendance.oneoff';
//
// // background_jobs.dart
// @pragma('vm:entry-point')
// void bgCallbackDispatcher() {
//   Workmanager().executeTask((taskName, inputData) async {
//     dev.log('WM start: $taskName', name: 'WM');
//
//     if (taskName == kAttendanceTaskName) {
//       final ok = await runAttendanceSyncBackground();
//       dev.log('WM done: $taskName => $ok', name: 'WM');
//       return ok;
//     }
//
//     dev.log('WM unknown task: $taskName', name: 'WM');
//     return false;
//   });
// }
//
//
// /// Called once in main() BEFORE runApp()
// Future<void> initWorkManagerForAttendance() async {
//   await Workmanager().initialize(
//     bgCallbackDispatcher,
//     isInDebugMode: true, // false in release
//   );
// }
//
// /// Schedule a one-off background sync (latest wins)
// Future<void> scheduleAttendanceOneOffSync() async {
//   await Workmanager().registerOneOffTask(
//     kAttendanceOneOffUniqueName,   // unique name
//     kAttendanceTaskName,           // delivered to dispatcher
//     // existingWorkPolicy: ExistingWorkPolicy.keep,
//     constraints:  Constraints(
//       networkType: NetworkType.connected, // change to not_required if offline OK
//     ),
//     inputData: const <String, dynamic>{
//       'reason': 'app_backgrounded',
//     },
//     // initialDelay: const Duration(seconds: 5), // optional
//   );
// }
