// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../default/app_bar.dart';
// import '../../default/toaster.dart';
// import '../utils/blu_constant.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// class WeekSetupScreen extends StatefulWidget {
//   @override
//   _WeekSetupScreenState createState() => _WeekSetupScreenState();
// }
//
// class _WeekSetupScreenState extends State<WeekSetupScreen> {
//   late String startDay;
//   late String endDay;
//
//   List<String> get days => [
//         AppLocalizations.of(context)!.sunday,
//         AppLocalizations.of(context)!.monday,
//         AppLocalizations.of(context)!.tuesday,
//         AppLocalizations.of(context)!.wednesday,
//         AppLocalizations.of(context)!.thursday,
//         AppLocalizations.of(context)!.friday,
//         AppLocalizations.of(context)!.saturday
//       ];
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       sendAskWeekFormatCommand();
//     });
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     startDay = days[0]; // Initialize with the localized value
//     endDay = days[6];
//   }
//
//   Future<void> sendAskWeekFormatCommand() async {
//     try {
//       List<int> askCommand = [0x1B, 0x0A, 0x02, 0x0E, 0x41, 0x57, 0x46, 0x53, 0x45];
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//       await characteristic.write(askCommand);
//       List<int> response = await BluetoothConstants.characteristicForRead!.read();
//
//       setState(() {
//         if (response.length >= 9) {
//           startDay = days[response[7] - 1];
//           endDay = days[response[8] - 1];
//         }
//       });
//     } catch (e) {
//       reconnect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   Future<void> sendSetupWeekFormatCommand() async {
//     try {
//       List<int> setupCommand = [
//         0x1B,
//         0x0A,
//         0x02,
//         0x0E,
//         0x53,
//         0x01,
//         0x00,
//         days.indexOf(startDay) + 1,
//         days.indexOf(endDay) + 1
//       ];
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//       await characteristic.write(setupCommand);
//       Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
//       Navigator.pop(context);
//     } catch (e) {
//       reconnect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     startDay = startDay ?? days[0];
//     endDay = endDay ?? days[6];
//
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: appBar2(AppLocalizations.of(context)!.weekSetup, context),
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(AppLocalizations.of(context)!.weekSetup,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xffb004368),
//                 )),
//             SizedBox(height: 10),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(AppLocalizations.of(context)!.weekStartDay, style: TextStyle(fontSize: 18)),
//                 SizedBox(
//                   width: MediaQuery.of(context).size.width / 2.8,
//                   child: DropdownButtonFormField<String>(
//                     value: startDay,
//                     decoration: InputDecoration(
//                       labelText: AppLocalizations.of(context)!.selectStartDayOfWeek,
//                       border: OutlineInputBorder(),
//                     ),
//                     items: days.map((String day) {
//                       return DropdownMenuItem<String>(
//                         value: day,
//                         child: Text(day),
//                       );
//                     }).toList(),
//                     onChanged: (String? newValue) {
//                       setState(() {
//                         startDay = newValue!;
//                       });
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20.h),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(AppLocalizations.of(context)!.weekEndDay, style: TextStyle(fontSize: 18)),
//                 SizedBox(
//                   width: MediaQuery.of(context).size.width / 2.8,
//                   child: DropdownButtonFormField<String>(
//                     value: endDay,
//                     decoration: InputDecoration(
//                       labelText: AppLocalizations.of(context)!.selectEndDay,
//                       border: OutlineInputBorder(),
//                     ),
//                     items: days.map((String day) {
//                       return DropdownMenuItem<String>(
//                         value: day,
//                         child: Text(day),
//                       );
//                     }).toList(),
//                     onChanged: (String? newValue) {
//                       setState(() {
//                         endDay = newValue!;
//                       });
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 10.h),
//             Text(
//               AppLocalizations.of(context)!.details,
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
//             ),
//             SizedBox(height: 10.h),
//             Text.rich(
//               TextSpan(
//                 children: [
//                   TextSpan(text: '\n${AppLocalizations.of(context)!.weekD1}'),
//                   TextSpan(text: '\n${AppLocalizations.of(context)!.weekD2}'),
//                   TextSpan(text: '\n${AppLocalizations.of(context)!.weekD3}'),
//                 ],
//               ),
//             ),
//             SizedBox(height: 10.h),
//             Center(
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                 ),
//                 onPressed: sendSetupWeekFormatCommand,
//                 child: Text(AppLocalizations.of(context)!.set),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
