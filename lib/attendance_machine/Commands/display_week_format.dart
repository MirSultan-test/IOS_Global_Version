import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';

class WeekFormatPage extends StatefulWidget {
  const WeekFormatPage({super.key});

  @override
  _WeekFormatPageState createState() => _WeekFormatPageState();
}

class _WeekFormatPageState extends State<WeekFormatPage> {
  int selectedFormat = 0;

  Map<int, Map<String, String>> weekFormats = {};

  @override
  void initState() {
    super.initState();
    _readWeekFormat();
  }

  @override
  Widget build(BuildContext context) {
    weekFormats = {
      0: {
        'name': AppLocalizations.of(context)!.chinaFormat,
        'display': '1~6,8',
        'description': 'Mon-Sat, Mon'
      },
      1: {'name': AppLocalizations.of(context)!.standardFormat, 'display': '1~7', 'description': 'Mon-Sun'},
      2: {'name': AppLocalizations.of(context)!.uSAFormat, 'display': '2~7,1', 'description': 'Tue-Sun, Mon'},
      3: {
        'name': AppLocalizations.of(context)!.muslimFormat,
        'display': '6~7,1~5',
        'description': 'Sat-Sun, Mon-Fri'
      },
    };
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.displayWeekFormat),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.selectWeekFormat,
                  style: Theme.of(context).textTheme.titleSmall),
              SizedBox(
                height: 250.h,
                child: ListView.builder(
                  itemCount: weekFormats.length,
                  itemBuilder: (context, index) {
                    final formatInfo = weekFormats[index]!;
                    return RadioListTile<int>(
                      title: Text(formatInfo['name']!),
                      value: index,
                      groupValue: selectedFormat,
                      onChanged: (val) {
                        setState(() {
                          selectedFormat = val!;
                        });
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: "${AppLocalizations.of(context)!.displayWeekD1}\n"),
                    TextSpan(text: "${AppLocalizations.of(context)!.displayWeekD2}\n"),
                    TextSpan(text: "${AppLocalizations.of(context)!.displayWeekD3}\n"),
                    TextSpan(text: "${AppLocalizations.of(context)!.displayWeekD4}\n"),
                    TextSpan(text: "${AppLocalizations.of(context)!.displayWeekD5}\n"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: PrimaryButton(
          height: DSizes.buttonHeight,
          onPressed: _setWeekFormat,
          tittleText: Text(
            AppLocalizations.of(context)!.set,
          ),
        ),
      ),
    );
  }

  // --- Commands & Parser (merged into same class) ---
  List<int> _createSetupWeekFormatCommand(int format) {
    return [0x1B, 0x0A, 0x02, 0x0E, 0x53, 0x01, format, 0x01, 0x06];
  }

  List<int> _createQueryWeekFormatCommand() {
    return [0x1B, 0x0A, 0x02, 0x0E, 0x41, 0x57, 0x46, 0x53, 0x45];
  }

  Map<String, int>? _parseReplyWeekFormat(List<int> data) {
    if (data.length >= 9 &&
        data[0] == 0x1B &&
        data[1] == 0x0A &&
        data[2] == 0x02 &&
        data[3] == 0x0E &&
        data[4] == 0x52) {
      return {'weekDay': data[5], 'format': data[6], 'start': data[7], 'end': data[8]};
    }
    return null;
  }

  Future<void> _readWeekFormat() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> queryCommand = _createQueryWeekFormatCommand();
      await characteristic.write(queryCommand);
      await Future.delayed(const Duration(milliseconds: 500));
      List<int> response = await BluetoothConstants.characteristicForRead!.read();

      final parsed = _parseReplyWeekFormat(response);
      setState(() {
        selectedFormat = parsed!['format']!;
      });
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToRead);
    }
  }

  Future<void> _setWeekFormat() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> command = _createSetupWeekFormatCommand(selectedFormat);
      await characteristic.write(command);

      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      Navigator.pop(context);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
    }
  }
}
