// import 'package:com.grozziie.printer/default/toaster.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../default/app_bar.dart';
// import '../utils/blu_constant.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
//
// class SetupMusic extends StatefulWidget {
//   @override
//   _SetupMusicState createState() => _SetupMusicState();
// }
//
// class _SetupMusicState extends State<SetupMusic> {
//   final List<TextEditingController> inTimeControllers = [
//     TextEditingController(),
//     TextEditingController(),
//     TextEditingController()
//   ];
//
//   final List<TextEditingController> musicAfterControllers = [
//     TextEditingController(),
//     TextEditingController(),
//     TextEditingController()
//   ];
//
//   final List<TextEditingController> outTimeControllers = [
//     TextEditingController(),
//     TextEditingController(),
//     TextEditingController()
//   ];
//
//   final List<TextEditingController> musicDurationControllers = [
//     TextEditingController(),
//     TextEditingController(),
//     TextEditingController()
//   ];
//
//   @override
//   void dispose() {
//     // Dispose each inTimeControllers
//     for (var controller in inTimeControllers) {
//       controller.dispose();
//     }
//
//     // Dispose each musicAfterControllers
//     for (var controller in musicAfterControllers) {
//       controller.dispose();
//     }
//
//     // Dispose each outTimeControllers
//     for (var controller in outTimeControllers) {
//       controller.dispose();
//     }
//
//     // Dispose each musicDurationControllers
//     for (var controller in musicDurationControllers) {
//       controller.dispose();
//     }
//
//     super.dispose();
//   }
//
//   Widget _buildTimeInputRow(String label, TextEditingController afterController, TextEditingController forController) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: REdgeInsets.symmetric(horizontal: 5.0, vertical: 8.0),
//           child: Text(
//             label,
//             style: TextStyle(
//               fontSize: 16.sp,
//               fontWeight: FontWeight.w500,
//               color: Theme.of(context).primaryColor,
//             ),
//           ),
//         ),
//         Padding(
//           padding: REdgeInsets.symmetric(horizontal: 5.0, vertical: 8.0),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildTimeField(
//                   AppLocalizations.of(context)!.playMusicAfter, afterController, AppLocalizations.of(context)!.min),
//               SizedBox(
//                 width: 2.w,
//               ),
//               _buildTimeField(
//                   AppLocalizations.of(context)!.playMusicFor, forController, AppLocalizations.of(context)!.sec),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTimeField(String label, TextEditingController controller, String unit) {
//     return Row(
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 14.sp,
//             color: Colors.black54,
//           ),
//         ),
//         SizedBox(width: 5.w),
//         Container(
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey.shade300),
//             borderRadius: BorderRadius.circular(4),
//           ),
//           child: Row(
//             children: [
//               SizedBox(
//                 width: MediaQuery.of(context).size.width / 10,
//                 child: TextField(
//                   controller: controller,
//                   keyboardType: TextInputType.number,
//                   decoration: const InputDecoration(
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(horizontal: 8),
//                   ),
//                   style: TextStyle(fontSize: 14),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.only(right: 8),
//                 child: Text(unit, style: TextStyle(color: Colors.black54)),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildRichTextSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       child: RichText(
//         text: TextSpan(
//           style: const TextStyle(
//             fontSize: 16,
//             color: Colors.black87,
//           ),
//           children: [
//             TextSpan(
//               text: AppLocalizations.of(context)!.details,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//                 color: Theme.of(context).primaryColor,
//               ),
//             ),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD1}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD2}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD3}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD4}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD5}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD6}'),
//             TextSpan(text: '\n${AppLocalizations.of(context)!.musicD7}'),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     readInAndOutTimes();
//   }
//
//   Future<void> readInAndOutTimes() async {
//     for (int i = 1; i <= 3; i++) {
//       await readInTimeCommand(i);
//       await readOutTimeCommand(i);
//     }
//     setState(() {});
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
//         appBar: appBar2(AppLocalizations.of(context)!.musicTimeSetting, context),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: REdgeInsets.all(8.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.stInTime, inTimeControllers[0], musicAfterControllers[0]),
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.stOutTime, outTimeControllers[0], musicDurationControllers[0]),
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.ndInTime, inTimeControllers[1], musicAfterControllers[1]),
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.ndOutTime, outTimeControllers[1], musicDurationControllers[1]),
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.rdInTime, inTimeControllers[2], musicAfterControllers[2]),
//                 _buildTimeInputRow(
//                     AppLocalizations.of(context)!.rdOutTime, outTimeControllers[2], musicDurationControllers[2]),
//                 _buildRichTextSection(),
//                 SizedBox(height: 10.h),
//                 Center(
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       padding: REdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                     ),
//                     onPressed: () async {
//                       if (BluetoothConstants.connectedDevice != null &&
//                           !BluetoothConstants.connectedDevice!.isConnected) {
//                         await BluetoothConstants.connectedDevice!.connect();
//                         return;
//                       }
//                       for (int i = 1; i <= 3; i++) {
//                         await sendInTimeCommand(i);
//                         await sendOutTimeCommand(i);
//                       }
//                       Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
//                       Navigator.pop(context);
//                     },
//                     child: Text(
//                       AppLocalizations.of(context)!.set,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 10.h),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> sendInTimeCommand(int index) async {
//     try {
//       int timeAfterMinute = int.tryParse(inTimeControllers[index - 1].text) ?? 0;
//       int musicAfter = int.tryParse(musicAfterControllers[index - 1].text) ?? 0;
//
//       List<int> command;
//
//       // Define specific command for each index
//       switch (index) {
//         case 1:
//           command = [0x1B, 0x0A, 0x02, 0x11, 0x53, timeAfterMinute, musicAfter];
//           break;
//         case 2:
//           command = [0x1B, 0x0A, 0x02, 0x19, 0x53, timeAfterMinute, musicAfter];
//           break;
//         case 3:
//           command = [0x1B, 0x0A, 0x02, 0x21, 0x53, timeAfterMinute, musicAfter];
//           break;
//         default:
//           return;
//       }
//
//       await BluetoothConstants.characteristicForWrite!.write(command);
//     } catch (e) {
//       reconnect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   Future<void> sendOutTimeCommand(int index) async {
//     try {
//       int timeAfterMinute = int.tryParse(outTimeControllers[index - 1].text) ?? 0;
//       int musicAfter = int.tryParse(musicDurationControllers[index - 1].text) ?? 0;
//
//       List<int> command;
//
//       switch (index) {
//         case 1:
//           command = [0x1B, 0x0A, 0x02, 0x14, 0x53, timeAfterMinute, musicAfter];
//           break;
//         case 2:
//           command = [0x1B, 0x0A, 0x02, 0x1C, 0x53, timeAfterMinute, musicAfter];
//           break;
//         case 3:
//           command = [0x1B, 0x0A, 0x02, 0x24, 0x53, timeAfterMinute, musicAfter];
//           break;
//         default:
//           return; // Exit if index is invalid
//       }
//       await BluetoothConstants.characteristicForWrite!.write(command);
//     } catch (e) {
//       // reconnect();
//       // Toaster.success('Check your Device and Try Again');
//     }
//   }
//
//   Future<void> readInTimeCommand(int index) async {
//     try {
//       var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
//       List<int> command;
//
//       // Define specific command for each index
//       switch (index) {
//         case 1:
//           command = [0x1B, 0x0A, 0x02, 0x11, 0x41, 0x4D, 0x53];
//           break;
//         case 2:
//           command = [0x1B, 0x0A, 0x02, 0x19, 0x41, 0x4D, 0x53];
//           break;
//         case 3:
//           command = [0x1B, 0x0A, 0x02, 0x21, 0x41, 0x4D, 0x53];
//           break;
//         default:
//           return; // Exit if index is invalid
//       }
//
//       await characteristic.write(command);
//       List<int> response = await BluetoothConstants.characteristicForRead!.read();
//
//       if (response.length >= 7) {
//         setState(() {
//           inTimeControllers[index - 1].text = response[5].toString();
//           musicAfterControllers[index - 1].text = response[6].toString();
//         });
//       }
//     } catch (e) {
//       reconnect();
//       Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
//     }
//   }
//
//   Future<void> readOutTimeCommand(int index) async {
//     try {
//       List<int> command;
//
//       // Define specific command for each index
//       switch (index) {
//         case 1:
//           command = [0x1B, 0x0A, 0x02, 0x14, 0x41, 0x4D, 0x53];
//           break;
//         case 2:
//           command = [0x1B, 0x0A, 0x02, 0x1C, 0x41, 0x4D, 0x53];
//           break;
//         case 3:
//           command = [0x1B, 0x0A, 0x02, 0x24, 0x41, 0x4D, 0x53];
//           break;
//         default:
//           return; // Exit if index is invalid
//       }
//
//       await BluetoothConstants.characteristicForWrite!.write(command);
//       List<int> response = await BluetoothConstants.characteristicForRead!.read();
//
//       if (response.length >= 7) {
//         setState(() {
//           outTimeControllers[index - 1].text = response[5].toString();
//           musicDurationControllers[index - 1].text = response[6].toString();
//         });
//       }
//     } catch (e) {
//       // reconnect();
//       // Toaster.success('Check your Device and Try Again');
//     }
//   }
// }

import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../default/app_bar.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SetupMusic extends StatefulWidget {
  @override
  _SetupMusicState createState() => _SetupMusicState();
}

class _SetupMusicState extends State<SetupMusic> {
  final List<TextEditingController> inTimeControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController()
  ];

  final List<TextEditingController> musicAfterControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController()
  ];

  final List<TextEditingController> outTimeControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController()
  ];

  final List<TextEditingController> musicDurationControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController()
  ];

  @override
  void dispose() {
    // Dispose each inTimeControllers
    for (var controller in inTimeControllers) {
      controller.dispose();
    }

    // Dispose each musicAfterControllers
    for (var controller in musicAfterControllers) {
      controller.dispose();
    }

    // Dispose each outTimeControllers
    for (var controller in outTimeControllers) {
      controller.dispose();
    }

    // Dispose each musicDurationControllers
    for (var controller in musicDurationControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  Widget _buildTimeInputRow(String label, TextEditingController afterController, TextEditingController forController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        _buildTimeField(
            AppLocalizations.of(context)!.playMusicAfter, afterController, AppLocalizations.of(context)!.min),
        SizedBox(height: 16.h),
        _buildTimeField(AppLocalizations.of(context)!.playMusicFor, forController, AppLocalizations.of(context)!.sec),
      ],
    );
  }

  Widget _buildTimeField(String label, TextEditingController controller, String unit) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        Row(
          children: [
            Container(
              width: 150.w,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade300, // You can change the color here
                  width: 1.0, // You can adjust the width of the border here
                ),
                borderRadius: BorderRadius.circular(8.0), // Optional: adds rounded corners
              ),
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                ),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(width: 4),
            Center(child: Text(unit, style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      ],
    );
  }

  Widget _buildRichTextSection() {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyLarge,
        children: [
          TextSpan(text: AppLocalizations.of(context)!.musicD1),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD2}'),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD3}'),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD4}'),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD5}'),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD6}'),
          TextSpan(text: '\n${AppLocalizations.of(context)!.musicD7}'),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    readInAndOutTimes();
  }

  Future<void> readInAndOutTimes() async {
    for (int i = 1; i <= 3; i++) {
      await readInTimeCommand(i);
      await readOutTimeCommand(i);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: appBar2(AppLocalizations.of(context)!.musicTimeSetting, context),
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.stInTime, inTimeControllers[0], musicAfterControllers[0]),
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.stOutTime, outTimeControllers[0], musicDurationControllers[0]),
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.ndInTime, inTimeControllers[1], musicAfterControllers[1]),
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.ndOutTime, outTimeControllers[1], musicDurationControllers[1]),
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.rdInTime, inTimeControllers[2], musicAfterControllers[2]),
                _buildTimeInputRow(
                    AppLocalizations.of(context)!.rdOutTime, outTimeControllers[2], musicDurationControllers[2]),
                Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: 16),
                _buildRichTextSection(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding:  REdgeInsets.all(16),
          child: PrimaryButton(
            height: 44,
            onPressed: () async {
              if (BluetoothConstants.connectedDevice != null && !BluetoothConstants.connectedDevice!.isConnected) {
                await BluetoothConstants.connectedDevice!.connect();
                return;
              }
              for (int i = 1; i <= 3; i++) {
                await sendInTimeCommand(i);
                await sendOutTimeCommand(i);
              }
              Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
              Navigator.pop(context);
            },
            tittleText: Text(AppLocalizations.of(context)!.set),
          ),
        ),
      ),
    );
  }

  Future<void> sendInTimeCommand(int index) async {
    try {
      int timeAfterMinute = int.tryParse(inTimeControllers[index - 1].text) ?? 0;
      int musicAfter = int.tryParse(musicAfterControllers[index - 1].text) ?? 0;

      List<int> command;

      // Define specific command for each index
      switch (index) {
        case 1:
          command = [0x1B, 0x0A, 0x02, 0x11, 0x53, timeAfterMinute, musicAfter];
          break;
        case 2:
          command = [0x1B, 0x0A, 0x02, 0x19, 0x53, timeAfterMinute, musicAfter];
          break;
        case 3:
          command = [0x1B, 0x0A, 0x02, 0x21, 0x53, timeAfterMinute, musicAfter];
          break;
        default:
          return;
      }

      await BluetoothConstants.characteristicForWrite!.write(command);
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> sendOutTimeCommand(int index) async {
    try {
      int timeAfterMinute = int.tryParse(outTimeControllers[index - 1].text) ?? 0;
      int musicAfter = int.tryParse(musicDurationControllers[index - 1].text) ?? 0;

      List<int> command;

      switch (index) {
        case 1:
          command = [0x1B, 0x0A, 0x02, 0x14, 0x53, timeAfterMinute, musicAfter];
          break;
        case 2:
          command = [0x1B, 0x0A, 0x02, 0x1C, 0x53, timeAfterMinute, musicAfter];
          break;
        case 3:
          command = [0x1B, 0x0A, 0x02, 0x24, 0x53, timeAfterMinute, musicAfter];
          break;
        default:
          return; // Exit if index is invalid
      }
      await BluetoothConstants.characteristicForWrite!.write(command);
    } catch (e) {
      // reconnect();
      // Toaster.success('Check your Device and Try Again');
    }
  }

  Future<void> readInTimeCommand(int index) async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> command;

      // Define specific command for each index
      switch (index) {
        case 1:
          command = [0x1B, 0x0A, 0x02, 0x11, 0x41, 0x4D, 0x53];
          break;
        case 2:
          command = [0x1B, 0x0A, 0x02, 0x19, 0x41, 0x4D, 0x53];
          break;
        case 3:
          command = [0x1B, 0x0A, 0x02, 0x21, 0x41, 0x4D, 0x53];
          break;
        default:
          return; // Exit if index is invalid
      }

      await characteristic.write(command);
      List<int> response = await BluetoothConstants.characteristicForRead!.read();

      if (response.length >= 7) {
        setState(() {
          inTimeControllers[index - 1].text = response[5].toString();
          musicAfterControllers[index - 1].text = response[6].toString();
        });
      }
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> readOutTimeCommand(int index) async {
    try {
      List<int> command;

      // Define specific command for each index
      switch (index) {
        case 1:
          command = [0x1B, 0x0A, 0x02, 0x14, 0x41, 0x4D, 0x53];
          break;
        case 2:
          command = [0x1B, 0x0A, 0x02, 0x1C, 0x41, 0x4D, 0x53];
          break;
        case 3:
          command = [0x1B, 0x0A, 0x02, 0x24, 0x41, 0x4D, 0x53];
          break;
        default:
          return; // Exit if index is invalid
      }

      await BluetoothConstants.characteristicForWrite!.write(command);
      List<int> response = await BluetoothConstants.characteristicForRead!.read();

      if (response.length >= 7) {
        setState(() {
          outTimeControllers[index - 1].text = response[5].toString();
          musicDurationControllers[index - 1].text = response[6].toString();
        });
      }
    } catch (e) {
      // reconnect();
      // Toaster.success('Check your Device and Try Again');
    }
  }
}
