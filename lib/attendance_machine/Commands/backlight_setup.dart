import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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

      Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: appBar2(AppLocalizations.of(context)!.backlightSetup, context),
        body: Padding(
          padding: EdgeInsets.all(width * 0.06), // Dynamic padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.setBacklightTimeB,
                style: TextStyle(
                  fontSize: width * 0.06,  // Dynamic font size
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb004368),
                ),
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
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
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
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
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
              Text(
                AppLocalizations.of(context)!.setBacklightTime,
                style: TextStyle(
                  fontSize: width * 0.06,  // Dynamic font size
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb004368),
                ),
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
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
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context)!.details,
                    style: TextStyle(
                      fontSize: width * 0.05, // Dynamic font size
                      fontWeight: FontWeight.bold,
                      color: Color(0xffb004368),
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
              Text.rich(
                TextSpan(
                  text: '\n${AppLocalizations.of(context)!.backlightD1}',
                  children: [
                    TextSpan(
                      text: '\n${AppLocalizations.of(context)!.backlightD2}',
                    ),
                    TextSpan(
                      text: '\n${AppLocalizations.of(context)!.backlightD3}',
                    ),
                    TextSpan(
                      text: '\n${AppLocalizations.of(context)!.backlightD4}',
                    ),
                    TextSpan(
                      text: '\n${AppLocalizations.of(context)!.backlightD5}',
                    ),
                  ],
                ),
              ),
              SizedBox(height: height * 0.02), // Dynamic spacing
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.1,  // Dynamic button padding
                        vertical: height * 0.02,  // Dynamic button padding
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: _openLight,
                    child: Text(AppLocalizations.of(context)!.set),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}
