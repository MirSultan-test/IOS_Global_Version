import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../default/app_bar.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../utils/blu_constant.dart';

class WorkingMode extends StatefulWidget {
  const WorkingMode({super.key});

  @override
  State<WorkingMode> createState() => _WorkingModeState();
}

class _WorkingModeState extends State<WorkingMode> {
  String? _selectedOption;
  String softwere = '';
  String hardwere = '';

  final List<Map<String, dynamic>> workingModes = [
    {
      'name': 'normal',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x00, 0x00, 0x00]
    },
    {
      'name': 'selfTest',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x00, 0x01]
    },
    {
      'name': 'agingTest',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x02, 0x01]
    },
    {
      'name': 'passwordClearWithMusic',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x08, 0x00, 0x01]
    },
    {
      'name': 'stopPasswordClear',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x08, 0x00, 0x00]
    },
    {
      'name': 'displayTest',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x05, 0x01]
    },
    {
      'name': 'musicTest',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x06, 0x01]
    },
    {
      'name': 'clockChipTest',
      'command': [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x07, 0x01]
    },
  ];

  Future<void> readVersion() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x01, 0x01, 0x41, 0x59, 0x4D, 0x44];

      BluetoothConstants.characteristicForWrite!.write(command);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      if (value.length >= 4) {
        int year = 2000 + convertGetValueToint(value[6]);
        int month = convertGetValueToint(value[7]);
        int day = convertGetValueToint(value[8]);
        int hour = convertGetValueToint(value[9]);
        int minute = convertGetValueToint(value[10]);

        String formattedMonth = month.toString().padLeft(2, '0');
        String formattedDay = day.toString().padLeft(2, '0');
        String formattedHour = hour.toString().padLeft(2, '0');
        String formattedMinute = minute.toString().padLeft(2, '0');

        softwere =
            '${AppLocalizations.of(context)!.softwareVersionDate} $year- $formattedMonth- $formattedDay ($formattedHour:$formattedMinute)';
      }
      // Command to query hardware version date
      List<int> command2 = [0x1B, 0x0A, 0x01, 0x02, 0x41, 0x59, 0x4D, 0x44];

      Future.delayed(Duration(milliseconds: 20));

      BluetoothConstants.characteristicForWrite!.write(command2);

      List<int> value2 = await BluetoothConstants.characteristicForRead!.read();

      if (value2.length >= 4) {
        int year = 2000 + convertGetValueToint(value2[6]); // Example: 0x18 = 24, year = 2024
        int month = convertGetValueToint(value2[7]);
        int day = convertGetValueToint(value2[8]);

        String formattedMonth = month.toString().padLeft(2, '0');
        String formattedDay = day.toString().padLeft(2, '0');

        hardwere =
            '${AppLocalizations.of(context)!.hardwareVersionDate} $year- $formattedMonth- $formattedDay';

        setState(() {});
      }
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  void initState() {
    readVersion();
    readWorkingMode();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.aboutMachine),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.machineDisplaySetup,
                  style: Theme.of(context).textTheme.titleSmall),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: workingModes.length,
                itemBuilder: (context, index) {
                  final item = workingModes[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Radio<String>(
                      value: item['name'],
                      groupValue: _selectedOption,
                      activeColor: Theme.of(context).primaryColor,
                      onChanged: (String? value) {
                        setState(() {
                          _selectedOption = value;
                        });
                      },
                    ),
                    title: Text(_getLocalizedModeName(item['name'])),
                  );
                },
              ),
              SizedBox(height: 10.h),
              Text(
                softwere
              ),
              SizedBox(height: 10.h),
              Text(
                hardwere
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: "${AppLocalizations.of(context)!.moodD1}\n"),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD2}\n'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD3}\n'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD4}\n'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD5}\n'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD6}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD7}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD8}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD9}'),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () async {
              if (_selectedOption != null) {
                final selectedMode = workingModes.firstWhere((mode) => mode['name'] == _selectedOption);
                if (_selectedOption == 'normal') {
                  await stopMusic();
                }
                setWorkingMode(BluetoothConstants.connectedDevice!, selectedMode['command']);
              }
            },
            tittleText: Text(AppLocalizations.of(context)!.set)),
      ),
    );
  }

  String _getLocalizedModeName(String modeName) {
    switch (modeName) {
      case 'normal':
        return AppLocalizations.of(context)!.normal;
      case 'selfTest':
        return AppLocalizations.of(context)!.selfTest;
      case 'agingTest':
        return AppLocalizations.of(context)!.agingTest;
      case 'passwordClearWithMusic':
        return AppLocalizations.of(context)!.passwordClearWithMusic;
      case 'stopPasswordClear':
        return AppLocalizations.of(context)!.passwordClearNoMusic;
      case 'displayTest':
        return AppLocalizations.of(context)!.displayTest;
      case 'musicTest':
        return AppLocalizations.of(context)!.musicTest;
      case 'clockChipTest':
        return AppLocalizations.of(context)!.clockChipTest;
      default:
        return modeName;
    }
  }

  Future<void> setWorkingMode(BluetoothDevice device, List<int> command) async {
    try {
      var characteristic = await getWriteCharacteristic(device);
      await characteristic.write(command);
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> stopMusic() async {
    try {
      //List<int> stopCommand = [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x06, 0x00];
      List<int> stopCommand = [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x08, 0x00, 0x00];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(stopCommand);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  void decodeMode(List<int> value) {
    if (value.isNotEmpty) {
      int modeByte = value[5];
      int subMode = value.length > 6 ? value[6] : 0;
      String mode = workingModes.firstWhere(
          (m) => m['command'][5] == modeByte && (m['command'][6] == subMode || m['command'][6] == 0x00),
          orElse: () => {'name': 'Unknown'})['name'];
      _selectedOption = mode;
      setState(() {});
    }
  }

  void readWorkingMode() async {
    try {
      // Command to read the current mode
      List<int> askCommandBytes = [0x1B, 0x0A, 0x01, 0x06, 0x41, 0x4D, 0x50, 0x53];

      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      characteristic.write(askCommandBytes);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      decodeMode(value);

      setState(() {});
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }
}
