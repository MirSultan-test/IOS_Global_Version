import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../default/app_bar.dart';
import '../../default/toaster.dart';
import '../utils/blu_constant.dart';

class WorkingMode extends StatefulWidget {
  const WorkingMode({super.key});

  @override
  State<WorkingMode> createState() => _WorkingModeState();
}

class _WorkingModeState extends State<WorkingMode> {
  String? _selectedOption;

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
      'name': 'passwordClearNoMusic',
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

  @override
  void initState() {
    readWorkingMode();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.aboutMachine, context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.machineDisplaySetup,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb004368),
                ),
              ),
              SizedBox(
                height: 350.h, // Adjust the height if needed
                child: ListView.builder(
                  itemCount: workingModes.length,
                  physics: const NeverScrollableScrollPhysics(),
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
              ),
              SizedBox(height: 20.h),
              Text(
                AppLocalizations.of(context)!.details,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb004368),
                ),
              ),
              SizedBox(height: 10.h),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD1}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD2}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD3}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD4}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD5}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.moodD6}'),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () async {
                    if (_selectedOption != null) {
                      final selectedMode = workingModes.firstWhere((mode) => mode['name'] == _selectedOption);
                      if (_selectedOption == 'musicTest') {
                        await stopMusic();
                      }
                      setWorkingMode(BluetoothConstants.connectedDevice!, selectedMode['command']);
                    }
                  },
                  child: Text(
                    AppLocalizations.of(context)!.set,
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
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
      case 'passwordClearNoMusic':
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
      Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> stopMusic() async {
    try {
      // Command to stop music
      List<int> stopCommand = [0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x06, 0x00];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(stopCommand);
    } catch (e) {
      reconnect();
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }
}
