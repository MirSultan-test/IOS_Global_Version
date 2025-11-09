// import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
// import 'package:com.grozziie.printer/utility/constants/colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../utility/snackbar_toast/snack_bar.dart';
//
// class DeviceInfo extends StatefulWidget {
//   static const routeName = '/attDeviceInfo';
//   const DeviceInfo({super.key});
//
//   @override
//   State<DeviceInfo> createState() => _DeviceInfoState();
// }
//
// class _DeviceInfoState extends State<DeviceInfo> {
//   BluetoothCharacteristic? writeCharacteristic;
//   String softwere = '';
//   String hardwere = '';
//
//   @override
//   void initState() {
//     _connectToPrinter();
//     super.initState();
//   }
//
//   Future<void> _connectToPrinter() async {
//     await readSoftWere();
//     await readHardWere();
//   }
//
//   Future<void> readSoftWere() async {
//     try {
//       // Command to query software version date
//       List<int> command = [0x1B, 0x0A, 0x01, 0x01, 0x41, 0x59, 0x4D, 0x44];
//
//       BluetoothConstants.characteristicForWrite!.write(command);
//
//       // Reading the response
//       List<int> value = await BluetoothConstants.characteristicForRead!.read();
//
//       if (value.length >= 4) {
//         int year = 2000 + convertGetValueToint(value[6]); // Example: 0x18 = 24, year = 2024
//         int month = convertGetValueToint(value[7]);
//         int day = convertGetValueToint(value[8]);
//         int hour = convertGetValueToint(value[9]);
//         int minute = convertGetValueToint(value[10]);
//
//         String formattedMonth = month.toString().padLeft(2, '0');
//         String formattedDay = day.toString().padLeft(2, '0');
//         String formattedHour = hour.toString().padLeft(2, '0');
//         String formattedMinute = minute.toString().padLeft(2, '0');
//
//         setState(() {
//           softwere =
//               '${AppLocalizations.of(context)!.softwareVersionDate} $year- $formattedMonth- $formattedDay ($formattedHour:$formattedMinute)';
//         });
//       }
//     } catch (e) {
//       reconnect();
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   Future<void> readHardWere() async {
//     try {
//       // Command to query hardware version date
//       List<int> command = [0x1B, 0x0A, 0x01, 0x02, 0x41, 0x59, 0x4D, 0x44];
//
//       BluetoothConstants.characteristicForWrite!.write(command);
//
//       List<int> value = await BluetoothConstants.characteristicForRead!.read();
//
//       if (value.length >= 4) {
//         int year = 2000 + convertGetValueToint(value[6]); // Example: 0x18 = 24, year = 2024
//         int month = convertGetValueToint(value[7]);
//         int day = convertGetValueToint(value[8]);
//
//         String formattedMonth = month.toString().padLeft(2, '0');
//         String formattedDay = day.toString().padLeft(2, '0');
//
//         setState(() {
//           hardwere = '${AppLocalizations.of(context)!.hardwareVersionDate} $year- $formattedMonth- $formattedDay';
//         });
//       }
//     } catch (e) {
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       initialIndex: 1,
//       length: 2, // Number of tabs
//       child: Scaffold(
//         appBar: AppBar(
//           elevation: 0,
//           centerTitle: true,
//           backgroundColor: Colors.white,
//           shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
//           leading: IconButton(
//             icon: const Icon(
//               Icons.arrow_back_ios,
//               color: Colors.black,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//           title: Text(
//             AppLocalizations.of(context)!.deviceInfo,
//             style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
//           ),
//           bottom: TabBar(
//             //indicatorColor: Colors.transparent,
//             unselectedLabelColor: DColors.primary.withOpacity(0.5),
//             labelColor: DColors.primary,
//             indicatorSize: TabBarIndicatorSize.tab,
//             indicator: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(
//                   color: Colors.black, // Color of the underline border
//                   width: 2.0, // Thickness of the underline border
//                 ),
//               ),
//             ),
//             tabs: [
//               Tab(
//                 text: AppLocalizations.of(context)!.softwareVersion,
//               ),
//               Tab(
//                 text: AppLocalizations.of(context)!.hardwareVersion,
//               ),
//             ],
//           ),
//         ),
//         body: TabBarView(
//           children: [
//             Center(
//               child: Text(
//                 softwere,
//                 style: const TextStyle(fontSize: 16, color: Colors.black),
//               ),
//             ),
//             Center(
//               child: Text(
//                 hardwere,
//                 style: const TextStyle(fontSize: 16, color: Colors.black),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
