// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../default/app_bar.dart';
// import '../../default/toaster.dart';
// import '../utils/blu_constant.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// class TeamSetupScreen extends StatefulWidget {
//   @override
//   _TeamSetupScreenState createState() => _TeamSetupScreenState();
// }
//
// class _TeamSetupScreenState extends State<TeamSetupScreen> {
//   final TextEditingController teamNumberController = TextEditingController();
//   String askTeamResult = '';
//
//   // Command to send SetupTeam
//   Future<void> sendSetupTeamCommand() async {
//     try {
//       final int teamNumber = int.tryParse(teamNumberController.text) ?? 0;
//       List<int> setupCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x53, teamNumber];
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//       await characteristic.write(setupCommand);
//       Navigator.pop(context);
//       Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
//     } catch (e) {
//       BluetoothConstants.connectedDevice!.connect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   // Command to send AskTeam
//   Future<void> sendAskTeamCommand() async {
//     try {
//       List<int> askCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x41, 0x54];
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//       await characteristic.write(askCommand);
//       List<int> response = await BluetoothConstants.characteristicForRead!.read();
//       teamNumberController.text = response[5].toString();
//       setState(() {
//         askTeamResult = response.toString();
//       });
//     } catch (e) {
//       reconnect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   @override
//   void initState() {
//     sendAskTeamCommand();
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     teamNumberController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         FocusScope.of(context).unfocus();
//       },
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: appBar2(AppLocalizations.of(context)!.setupTeam, context),
//         body: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // SetupTeam Command UI
//               Text(
//                 AppLocalizations.of(context)!.setUpTeamSize,
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
//               ),
//               SizedBox(height: 10.h),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(AppLocalizations.of(context)!.enterNumberOfMember,
//                       style: const TextStyle(
//                         fontSize: 18,
//                       )),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width / 4.1,
//                     child: TextField(
//                       controller: teamNumberController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         labelText: AppLocalizations.of(context)!.enterNumber,
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 10.h),
//               Text(
//                 AppLocalizations.of(context)!.details,
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
//               ),
//               SizedBox(height: 10.h),
//               Text.rich(
//                 TextSpan(
//                   children: [
//                     const TextSpan(text: '\n• '),
//                     TextSpan(
//                       text: AppLocalizations.of(context)!.teamD1,
//                     ),
//                     const TextSpan(text: '\n\n• '),
//                     TextSpan(
//                       text: AppLocalizations.of(context)!.teamD2,
//                     ),
//                     const TextSpan(text: '\n\n• '),
//                     TextSpan(
//                       text: AppLocalizations.of(context)!.teamD2,
//                     ),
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
//                   onPressed: sendSetupTeamCommand,
//                   child: Text(AppLocalizations.of(context)!.set),
//                 ),
//               ),
//               SizedBox(height: 10.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
