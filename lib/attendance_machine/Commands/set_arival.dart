// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../default/app_bar.dart';
// import '../../default/toaster.dart';
// import '../database/attendance_db.dart';
// import '../utils/blu_constant.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// class RestTimeSetupScreen extends StatefulWidget {
//   @override
//   _RestTimeSetupScreenState createState() => _RestTimeSetupScreenState();
// }
//
// class _RestTimeSetupScreenState extends State<RestTimeSetupScreen> {
//   TimeOfDay? middleTimeShift1;
//   TimeOfDay? middleTimeShift2;
//   TimeOfDay? middleTimeOvertime;
//
//   TimeOfDay shift1Start = const TimeOfDay(hour: 9, minute: 0);
//   TimeOfDay shift1End = const TimeOfDay(hour: 17, minute: 0);
//
//   TimeOfDay shift2Start = const TimeOfDay(hour: 17, minute: 0);
//   TimeOfDay shift2End = const TimeOfDay(hour: 21, minute: 0);
//
//   TimeOfDay overtimeStart = const TimeOfDay(hour: 21, minute: 0);
//   TimeOfDay overtimeEnd = const TimeOfDay(hour: 23, minute: 59);
//
//   final DatabaseHelper databaseHelper = DatabaseHelper();
//
//   List<TimeOfDay> timeList = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _readMiddleTime();
//     call();
//   }
//
//   Future<void> _readMiddleTime() async {
//     try {
//       List<List<int>> readCommands = [
//         [0x1B, 0x0A, 0x02, 0x15, 0x41, 0x48, 0x4D],
//         [0x1B, 0x0A, 0x02, 0x1D, 0x41, 0x48, 0x4D],
//         [0x1B, 0x0A, 0x02, 0x25, 0x41, 0x48, 0x4D],
//       ];
//
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//
//       for (int i = 0; i < readCommands.length; i++) {
//         await characteristic.write(readCommands[i]);
//         List<int> value = await BluetoothConstants.characteristicForRead!.read();
//
//         if (value.length >= 2) {
//           int hour = convertGetValueToint(value[5]);
//           int minute = convertGetValueToint(value[6]);
//           TimeOfDay time = TimeOfDay(hour: hour, minute: minute);
//
//           setState(() {
//             if (i == 0) {
//               middleTimeShift1 = time;
//             } else if (i == 1) {
//               middleTimeShift2 = time;
//             } else if (i == 2) {
//               middleTimeOvertime = time;
//             }
//           });
//         }
//       }
//     } catch (e) {
//       reconnect();
//       Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   Future<void> _setMiddleTime() async {
//     try {
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//
//       if (middleTimeShift1 != null) {
//         // Apply command for Shift 1 middle time if selected
//         List<int> shift1Command = [0x1B, 0x0A, 0x02, 0x15, 0x53, middleTimeShift1!.hour, middleTimeShift1!.minute];
//         await characteristic.write(shift1Command);
//       }
//
//       if (middleTimeShift2 != null) {
//         // Apply command for Shift 2 middle time if selected
//         List<int> shift2Command = [0x1B, 0x0A, 0x02, 0x1D, 0x53, middleTimeShift2!.hour, middleTimeShift2!.minute];
//         await characteristic.write(shift2Command);
//
//       }
//
//       if (middleTimeOvertime != null) {
//         // Apply command for Overtime middle time if selected
//         List<int> overtimeCommand = [
//           0x1B,
//           0x0A,
//           0x02,
//           0x25,
//           0x53,
//           middleTimeOvertime!.hour,
//           middleTimeOvertime!.minute
//         ];
//         await characteristic.write(overtimeCommand);
//
//       }
//
//       Navigator.pop(context);
//
//       Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
//     } catch (e) {
//       reconnect();
//       Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   void _selectTime(BuildContext context, Function(TimeOfDay?) setTime, TimeOfDay startTime, TimeOfDay endTime) async {
//     TimeOfDay? picked = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//       builder: (BuildContext context, Widget? child) {
//         return MediaQuery(
//           data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
//           child: child!,
//         );
//       },
//     );
//
//     if (picked != null) {
//       if (_isTimeInRange(picked, startTime, endTime)) {
//         setTime(picked);
//
//         // Immediately apply Bluetooth command based on selected time
//         if (setTime == (time) => middleTimeShift1 = time) {
//           List<int> shift1Command = [
//             0x1B,
//             0x0A,
//             0x02,
//             0x15,
//             0x53,
//             convertIntToHexStringInt(picked.hour),
//             convertIntToHexStringInt(picked.minute)
//           ];
//           await BluetoothConstants.characteristicForWrite!.write(shift1Command);
//         } else if (setTime == (time) => middleTimeShift2 = time) {
//           List<int> shift2Command = [
//             0x1B,
//             0x0A,
//             0x02,
//             0x1D,
//             0x53,
//             convertIntToHexStringInt(picked.hour),
//             convertIntToHexStringInt(picked.minute)
//           ];
//           await BluetoothConstants.characteristicForWrite!.write(shift2Command);
//         } else if (setTime == (time) => middleTimeOvertime = time) {
//           List<int> overtimeCommand = [
//             0x1B,
//             0x0A,
//             0x02,
//             0x25,
//             0x53,
//             convertIntToHexStringInt(picked.hour),
//             convertIntToHexStringInt(picked.minute)
//           ];
//           await BluetoothConstants.characteristicForWrite!.write(overtimeCommand);
//         }
//       } else {
//         Toaster.error(AppLocalizations.of(context)!.selectedTimeIsOutOfRange);
//       }
//     }
//   }
//
//   void call() async {
//     List<String> dbTimeList = await databaseHelper.getParamsForId0(999);
//
//     timeList = [];
//
//     for (String timeString in dbTimeList) {
//       String trimmedTimeString = timeString.trim();
//
//       if (trimmedTimeString.isEmpty) {
//         timeList.add(const TimeOfDay(hour: 0, minute: 0));
//         continue; // Skip to the next entry
//       }
//
//       final parts = trimmedTimeString.split(':');
//
//       if (parts.length != 2) {
//         timeList.add(const TimeOfDay(hour: 0, minute: 0));
//         continue;
//       }
//
//       try {
//         final hour = int.parse(parts[0]);
//         final minute = int.parse(parts[1]);
//
//         if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
//           throw  FormatException(AppLocalizations.of(context)!.errorUpdatingData);
//         }
//
//         timeList.add(TimeOfDay(hour: hour, minute: minute));
//       } catch (e) {
//         //print('Error parsing time "$trimmedTimeString": $e');
//
//         timeList.add(const TimeOfDay(hour: 0, minute: 0));
//       }
//     }
//
//     // Ensure that the time list has enough values to set the shifts
//     if (timeList.length >= 6) {
//       shift1Start = timeList[0];
//       shift1End = timeList[1];
//       shift2Start = timeList[2];
//       shift2End = timeList[3];
//       overtimeStart = timeList[4];
//       overtimeEnd = timeList[5];
//     } else {
//       middleTimeShift1 = TimeOfDay(hour: 0, minute: 0);
//       middleTimeShift2 = TimeOfDay(hour: 0, minute: 0);
//       middleTimeOvertime = TimeOfDay(hour: 0, minute: 0);
//     }
//     setState(() {}); // Refresh UI
//   }
//
//   bool _isTimeInRange(TimeOfDay picked, TimeOfDay start, TimeOfDay end) {
//     final pickedMinutes = picked.hour * 60 + picked.minute;
//     final startMinutes = start.hour * 60 + start.minute;
//     final endMinutes = end.hour * 60 + end.minute;
//     return pickedMinutes >= startMinutes && pickedMinutes <= endMinutes;
//   }
//
//   String formatTimeOfDay(TimeOfDay time) {
//     final hours = time.hour.toString().padLeft(2, '0');
//     final minutes = time.minute.toString().padLeft(2, '0');
//     return '$hours:$minutes';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: appBar2(AppLocalizations.of(context)!.setMiddleTime, context),
//       backgroundColor: Colors.grey[100],
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildTimeSection(
//                 title: AppLocalizations.of(context)!.setMiddleTimeOfFirstShift,
//                 timeRange: '${formatTimeOfDay(shift1Start)} - ${formatTimeOfDay(shift1End)}',
//                 selectedTime: middleTimeShift1,
//                 onSelect: (time) {
//                   setState(() {
//                     middleTimeShift1 = time;
//                   });
//                 },
//                 startTime: shift1Start, // Pass the start time
//                 endTime: shift1End, // Pass the end time
//               ),
//               SizedBox(height: 20.h),
//               _buildTimeSection(
//                 title: AppLocalizations.of(context)!.setMiddleTimeOfSecondShift,
//                 timeRange: '${formatTimeOfDay(shift2Start)} - ${formatTimeOfDay(shift2End)}',
//                 selectedTime: middleTimeShift2,
//                 onSelect: (time) {
//                   setState(() {
//                     middleTimeShift2 = time;
//                   });
//                 },
//                 startTime: shift2Start, // Pass the start time
//                 endTime: shift2End, // Pass the end time
//               ),
//               SizedBox(height: 20.h),
//               _buildTimeSection(
//                 title: AppLocalizations.of(context)!.setMiddleTimeOfOvertimeShift,
//                 timeRange: '${formatTimeOfDay(overtimeStart)} - ${formatTimeOfDay(overtimeEnd)}',
//                 selectedTime: middleTimeOvertime,
//                 onSelect: (time) {
//                   setState(() {
//                     middleTimeOvertime = time;
//                   });
//                 },
//                 startTime: overtimeStart, // Pass the start time
//                 endTime: overtimeEnd, // Pass the end time
//               ),
//               SizedBox(height: 10.h),
//               Text(
//                 AppLocalizations.of(context)!.details,
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
//               ),
//               SizedBox(height: 10.h),
//                Text.rich(
//                 TextSpan(
//                   children: [
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD1}'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD2}'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD3}'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD4}'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD5}'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.middleD6}'),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 20.h),
//               Center(
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                   ),
//                   onPressed: () {
//                     _setMiddleTime();
//                   },
//                   child: Text(AppLocalizations.of(context)!.set, style: TextStyle(fontSize: 16)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTimeSection({
//     required String title,
//     required String timeRange,
//     required TimeOfDay? selectedTime,
//     required Function(TimeOfDay?) onSelect,
//     required TimeOfDay startTime,
//     required TimeOfDay endTime,
//   }) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Padding(
//         padding: REdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               '${AppLocalizations.of(context)!.timeRange} $timeRange',
//               style: TextStyle(fontSize: 16, color: Theme.of(context).primaryColor.withOpacity(0.8)),
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedTime != null ? formatTimeOfDay(selectedTime) : AppLocalizations.of(context)!.selectTime,
//                     style: TextStyle(fontSize: 16, color: Theme.of(context).primaryColor),
//                   ),
//                 ),
//                 SizedBox(width: 10.w),
//                 ElevatedButton(
//                   onPressed: () => _selectTime(
//                     context,
//                     onSelect,
//                     startTime, // Use the passed startTime
//                     endTime, // Use the passed endTime
//                   ),
//                   child:  Text(AppLocalizations.of(context)!.select),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
