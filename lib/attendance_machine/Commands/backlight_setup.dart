import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';

class BacklightSetup extends StatefulWidget {
  const BacklightSetup({super.key});

  @override
  State<BacklightSetup> createState() => _BacklightSetupState();
}

class _BacklightSetupState extends State<BacklightSetup> {
  final TextEditingController _lightOffController = TextEditingController();
  final TextEditingController _lightOffController2 = TextEditingController();
  final TextEditingController _machineOffController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _readLight(); // Initial read to populate controller values
  }

  @override
  void dispose() {
    _lightOffController.dispose();
    _lightOffController2.dispose();
    _machineOffController.dispose();
    super.dispose();
  }

  Future<void> _openLight() async {
    try {
      int lightOffTime = int.tryParse(_lightOffController.text) ?? 0x00;
      int lightOffTime2 = int.tryParse(_lightOffController2.text) ?? 0x00;
      int machineOffTime = int.tryParse(_machineOffController.text) ?? 0x00;

      List<int> command = [0x1B, 0x0A, 0x02, 0x01, 0x53, lightOffTime2, lightOffTime, machineOffTime];

      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);

      Navigator.pop(context);

      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _readLight() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x02, 0x01, 0x41, 0x4D, 0x4D, 0x4D];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      if (value.length >= 2) {
        int lightOffTime2 = value[5];
        int lightOffTime = value[6];
        int machineOffTime = value[7];
        setState(() {
          _lightOffController2.text = lightOffTime2.toString();
          _lightOffController.text = lightOffTime.toString();
          _machineOffController.text = machineOffTime.toString();
        });
      }
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.backlightSetup),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(DSizes.paddingMd), // Dynamic padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.setBacklightTimeB, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(AppLocalizations.of(context)!.enterLightOffTime),
                    ),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _lightOffController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DSizes.spaceBtwItems),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(AppLocalizations.of(context)!.enterMachineOffTime),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          FocusScope.of(context).unfocus();
                        },
                        child: TextField(
                          controller: _machineOffController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DSizes.spaceBtwItems),
                Text(AppLocalizations.of(context)!.setBacklightTime, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(AppLocalizations.of(context)!.enterLightOffTime),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _lightOffController2,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DSizes.spaceBtwItems),
                Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Text.rich(
                  TextSpan(
                    text: '${AppLocalizations.of(context)!.backlightD1}\n',
                    children: [
                      TextSpan(
                        text: '\n${AppLocalizations.of(context)!.backlightD2}\n',
                      ),
                      TextSpan(
                        text: '\n${AppLocalizations.of(context)!.backlightD3}\n',
                      ),
                      TextSpan(
                        text: '\n${AppLocalizations.of(context)!.backlightD4}\n',
                      ),
                      TextSpan(
                        text: '\n${AppLocalizations.of(context)!.backlightD5}',
                      ),
                      TextSpan(
                        text: '\n\n${AppLocalizations.of(context)!.backlightD6}',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: DSizes.spaceBtwItems),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(DSizes.spaceBtwItems),
          child: PrimaryButton(
              height: DSizes.buttonHeight, onPressed: _openLight, tittleText: Text(AppLocalizations.of(context)!.set)),
        ),
      ),
    );
  }
}
