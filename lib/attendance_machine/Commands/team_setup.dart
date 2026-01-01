// import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
// import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
// import 'package:flutter/material.dart';
// import '../../common_function/style/app_bar/app_bar.dart';
// import '../../default/app_bar.dart';
// import '../../utility/snackbar_toast/snack_bar.dart';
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
//       DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
//     } catch (e) {
//       reconnect();
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
//       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
//     return Scaffold(
//       appBar: DAppBar.appBar(context,AppLocalizations.of(context)!.setupTeam),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(AppLocalizations.of(context)!.setUpTeamSize, style: Theme.of(context).textTheme.titleSmall),
//               SizedBox(height: DSizes.spaceBtwItems),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   SizedBox(
//                     width: 120,
//                     child: Text(AppLocalizations.of(context)!.enterNumberOfMember,
//                         style: Theme.of(context).textTheme.bodyLarge),
//                   ),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width / 2.1,
//                     child: TextField(
//                       controller: teamNumberController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         labelText: AppLocalizations.of(context)!.enterNumber,
//                         border: OutlineInputBorder(),
//                         floatingLabelBehavior: FloatingLabelBehavior.never,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: DSizes.spaceBtwItems),
//               Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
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
//               SizedBox(height: DSizes.spaceBtwItems),
//               PrimaryButton(
//                   height: DSizes.buttonHeight,
//                   onPressed: sendSetupTeamCommand,
//                   tittleText: Text(AppLocalizations.of(context)!.set))
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
