import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ColumnPosition extends StatefulWidget {
  const ColumnPosition({super.key});

  @override
  State<ColumnPosition> createState() => _ColumnPositionState();
}

class _ColumnPositionState extends State<ColumnPosition> {
  final TextEditingController startPositionController = TextEditingController();
  final TextEditingController gapToSecondController = TextEditingController();
  final TextEditingController gapToThirdController = TextEditingController();
  final TextEditingController gapToFourthController = TextEditingController();
  final TextEditingController gapToFifthController = TextEditingController();
  final TextEditingController gapToSixthController = TextEditingController();

  // Base positions for each column (default values)
  final List<int> basePositions = [20, 141, 262, 383, 505, 628];

  @override
  void initState() {
    super.initState();
    // Initialize by querying current values
    sendAskColumnCommand();
  }

  @override
  void dispose() {
    // Clean up controllers
    startPositionController.dispose();
    gapToSecondController.dispose();
    gapToThirdController.dispose();
    gapToFourthController.dispose();
    gapToFifthController.dispose();
    gapToSixthController.dispose();
    super.dispose();
  }

  // Convert gap value to position with base offset and 2's complement
  int encodePosition(int basePosition, String gapText) {
    if (gapText.isEmpty) return basePosition;

    // Convert gap to integer, default to 0 if invalid
    int gap = int.tryParse(gapText) ?? 0;

    // Calculate actual position: gap * 10 (since 10 dots = 1mm) + base position
    int position = (gap * 10) + basePosition;

    // Convert to 2's complement for negative numbers
    if (position < 0) {
      position = (1 << 16) + position; // 16-bit 2's complement
    }

    return position;
  }

  // Convert from position (possibly 2's complement) back to gap value
  String decodePosition(int basePosition, int position) {
    // Convert from 2's complement if it's a negative number
    if (position & (1 << 15) != 0) {
      position -= (1 << 16);
    }

    // Calculate gap value by subtracting base position and dividing by 10
    int gap = (position - basePosition) ~/ 10;
    return gap.toString();
  }

  // Command to send SetColum
  void sendSetColumnCommand() async {
    try {
      // Create command with header and calculated positions
      List<int> command = [
        0x1B, 0x0A, 0x01, 0x07, 0x53, // Command header
      ];

      var positions = [
        encodePosition(basePositions[0], startPositionController.text),
        encodePosition(basePositions[1], gapToSecondController.text),
        encodePosition(basePositions[2], gapToThirdController.text),
        encodePosition(basePositions[3], gapToFourthController.text),
        encodePosition(basePositions[4], gapToFifthController.text),
        encodePosition(basePositions[5], gapToSixthController.text),
      ];

      // Split each position into high and low bytes
      for (var position in positions) {
        command.add((position >> 8) & 0xFF); // High byte
        command.add(position & 0xFF); // Low byte
      }

      // Send command
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);

      // Wait briefly then query current values
      await Future.delayed(Duration(milliseconds: 100));
      await sendAskColumnCommand();

      Navigator.pop(context);

      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  // Command to send AskColum and process response
  Future<void> sendAskColumnCommand() async {
    try {
      // Send query command
      List<int> askCommand = [0x1B, 0x0A, 0x01, 0x07, 0x41, 0x43, 0x4D];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(askCommand);

      // Wait for and read response
      await Future.delayed(Duration(milliseconds: 100));
      List<int> response = await BluetoothConstants.characteristicForRead!.read();

      // Process response if valid
      if (response.length >= 17) {
        setState(() {
          // Combine pairs of bytes into 16-bit position values and decode
          startPositionController.text = decodePosition(basePositions[0], (response[5] << 8) | response[6]);
          gapToSecondController.text = decodePosition(basePositions[1], (response[7] << 8) | response[8]);
          gapToThirdController.text = decodePosition(basePositions[2], (response[9] << 8) | response[10]);
          gapToFourthController.text = decodePosition(basePositions[3], (response[11] << 8) | response[12]);
          gapToFifthController.text = decodePosition(basePositions[4], (response[13] << 8) | response[14]);
          gapToSixthController.text = decodePosition(basePositions[5], (response[15] << 8) | response[16]);
        });
      }
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.columnPosition),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    AppLocalizations.of(context)!.columnPosition,
                    style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),

                // Input fields for each position
                buildInputRow(AppLocalizations.of(context)!.startPosition, startPositionController),
                SizedBox(height: 8.h),
                buildInputRow(AppLocalizations.of(context)!.startTo2nd, gapToSecondController),
                SizedBox(height: 8.h),
                buildInputRow(AppLocalizations.of(context)!.ndTo3rd, gapToThirdController),
                SizedBox(height: 8.h),
                buildInputRow(AppLocalizations.of(context)!.rdTo4th, gapToFourthController),
                SizedBox(height: 8.h),
                buildInputRow(AppLocalizations.of(context)!.thTo5th, gapToFifthController),
                SizedBox(height: 8.h),
                buildInputRow(AppLocalizations.of(context)!.thTo6th, gapToSixthController),
                SizedBox(height: MediaQuery.of(context).size.height / 30),

                // Instructions section
                Text(
                    AppLocalizations.of(context)!.details,
                    style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),

                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: AppLocalizations.of(context)!.columnD1),
                      TextSpan(text: '\n${AppLocalizations.of(context)!.columnD2}'),
                      TextSpan(text: '\n${AppLocalizations.of(context)!.columnD3}'),
                      TextSpan(text: '\n${AppLocalizations.of(context)!.columnD4}'),
                      TextSpan(text: '\n${AppLocalizations.of(context)!.columnD5}'),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(DSizes.spaceBtwItems),
          child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: sendSetColumnCommand,
              tittleText: Text(AppLocalizations.of(context)!.save)),
        ),
      ),
    );
  }

  Widget buildInputRow(String label, TextEditingController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width / 2.3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(label, style: const TextStyle(fontSize: 15)),
          ),
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width / 3.1,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: false),
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.gap1mm,
              border: OutlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            inputFormatters: [
              TextInputFormatter.withFunction((oldValue, newValue) {
                // Attempt to parse the new value as an integer
                int? newValueInt = int.tryParse(newValue.text);

                // If the new value is valid and less than -2, reject the input
                if (newValueInt != null && newValueInt < -2) {
                  return oldValue; // Revert to old value if new value is less than -2
                }
                return newValue; // Accept new value if it's >= -2
              }),
            ],
          ),
        ),
      ],
    );
  }
}