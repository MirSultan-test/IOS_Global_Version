// import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
// import 'package:com.grozziie.printer/utility/constants/colors.dart';
// import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
// import 'package:flutter/material.dart';
// import '../../common_function/style/app_bar/app_bar.dart';
// import '../../default/app_bar.dart';
// import '../../utility/snackbar_toast/snack_bar.dart';
// import '../utils/blu_constant.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// class WeekSetupScreen extends StatefulWidget {
//   const WeekSetupScreen({super.key});
//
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
//     startDay = days[0];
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
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
//       DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
//       Navigator.pop(context);
//     } catch (e) {
//       reconnect();
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
//       appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.weekSetup),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(DSizes.paddingMd),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(AppLocalizations.of(context)!.weekSetup, style: Theme.of(context).textTheme.titleSmall),
//               const SizedBox(height: DSizes.spaceBtwItems),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(AppLocalizations.of(context)!.weekStartDay, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Colors.black87)),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width / 2,
//                     child: DropdownButtonFormField<String>(
//                       value: startDay,
//                       decoration: InputDecoration(
//                         labelText: AppLocalizations.of(context)!.selectStartDayOfWeek,
//                         floatingLabelBehavior: FloatingLabelBehavior.never,
//                       ),
//                       items: days.map((String day) {
//                         return DropdownMenuItem<String>(
//                             value: day, child: Text(day, style: Theme.of(context).textTheme.bodyLarge));
//                       }).toList(),
//                       onChanged: (String? newValue) {
//                         setState(() {
//                           startDay = newValue!;
//                         });
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: DSizes.spaceBtwItems),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(AppLocalizations.of(context)!.weekEndDay, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Colors.black87)),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width / 2,
//                     child: DropdownButtonFormField<String>(
//                       value: endDay,
//                       decoration: InputDecoration(
//                         labelText: AppLocalizations.of(context)!.selectEndDay,
//                         border: OutlineInputBorder(),
//                         floatingLabelBehavior: FloatingLabelBehavior.never,
//                       ),
//                       items: days.map((String day) {
//                         return DropdownMenuItem<String>(
//                           value: day,
//                           child: Text(day, style: Theme.of(context).textTheme.bodyLarge),
//                         );
//                       }).toList(),
//                       onChanged: (String? newValue) {
//                         setState(() {
//                           endDay = newValue!;
//                         });
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: DSizes.spaceBtwItems),
//               Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
//               SizedBox(height: DSizes.spaceBtwItems),
//               Text.rich(
//                 TextSpan(
//                   children: [
//                     TextSpan(text: '${AppLocalizations.of(context)!.weekD1}\n'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.weekD2} \n'),
//                     TextSpan(text: '\n${AppLocalizations.of(context)!.weekD3}'),
//                   ],
//                 ),
//               ),
//               SizedBox(height: DSizes.spaceBtwItems),
//               PrimaryButton(
//                   height: DSizes.buttonHeight,
//                   onPressed: sendSetupWeekFormatCommand,
//                   tittleText: Text(AppLocalizations.of(context)!.set))
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
