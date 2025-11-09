import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PrintFormat extends StatefulWidget {
  const PrintFormat({super.key});

  @override
  _PrintFormatState createState() => _PrintFormatState();
}

class _PrintFormatState extends State<PrintFormat> {
  int dayFormat = 0;
  int timeFormat = 0;
  int utcFormat = 0;
  int colorFormat = 0;
  @override
  void initState() {
    super.initState();
    _readPrintModes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.printFormat),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingLg),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRadioGroup(
                title: AppLocalizations.of(context)!.datePrintFormat,
                groupValue: dayFormat,
                options: {
                  0x00: AppLocalizations.of(context)!.normal,
                  0x01: AppLocalizations.of(context)!.ninetyDegree
                },
                onChanged: (val) => setState(() => dayFormat = val),
              ),
              _buildRadioGroup(
                title: AppLocalizations.of(context)!.timeFormat,
                groupValue: timeFormat,
                options: {0x00: "24", 0x01: "12"},
                onChanged: (val) => setState(() => timeFormat = val),
              ),
              _buildRadioGroup(
                title: AppLocalizations.of(context)!.uTCFormat,
                groupValue: utcFormat,
                options: {0x00: AppLocalizations.of(context)!.normal, 0x01: "USA"},
                onChanged: (val) => setState(() => utcFormat = val),
              ),
              _buildRadioGroup(
                title: AppLocalizations.of(context)!.colorFormat,
                groupValue: colorFormat,
                options: {
                  0x00: AppLocalizations.of(context)!.auto,
                  0x01: AppLocalizations.of(context)!.black,
                  0x02: AppLocalizations.of(context)!.red
                },
                onChanged: (val) => setState(() => colorFormat = val),
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "${AppLocalizations.of(context)!.printFormatD1}\n\n",
                    ),
                    TextSpan(
                      text: "${AppLocalizations.of(context)!.printFormatD2}\n\n",
                    ),
                    TextSpan(
                      text: "${AppLocalizations.of(context)!.printFormatD3}\n\n",
                    ),
                    TextSpan(
                      text: "${AppLocalizations.of(context)!.printFormatD4}\n\n",
                    ),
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
          onPressed: _setPrintModes,
          tittleText: Text(AppLocalizations.of(context)!.set),
        ),
      ),
    );
  }

  Widget _buildRadioGroup({
    required String title,
    required int groupValue,
    required Map<int, String> options,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DSizes.spaceBtwItems),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall!.copyWith(color: DColors.primary)),
          const SizedBox(height: 6),
          Row(
            children: options.entries.map((entry) {
              return Expanded(
                child: InkWell(
                  onTap: () => onChanged(entry.key),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<int>(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        value: entry.key,
                        groupValue: groupValue,
                        onChanged: (val) => onChanged(val!),
                      ),
                      Flexible(child: Text(entry.value)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _setPrintModes() async {
    try {
      final characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      await _writeMode(characteristic, 0x01, dayFormat);
      await _writeMode(characteristic, 0x02, timeFormat);
      await _writeMode(characteristic, 0x03, colorFormat);
      await _writeMode(characteristic, 0x04, utcFormat);

      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      Navigator.pop(context);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _readPrintModes() async {
    try {
      final characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      dayFormat = await _readMode(characteristic, 0x01);
      timeFormat = await _readMode(
        characteristic,
        0x02,
      );
      colorFormat = await _readMode(
        characteristic,
        0x03,
      );
      utcFormat = await _readMode(
        characteristic,
        0x04,
      );

      setState(() {});
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _writeMode(characteristic, int modeId, int value) async {
    final command = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, modeId, value];
    await characteristic.write(command);
  }

  Future<int> _readMode(characteristic, int modeId) async {
    final command = [0x1B, 0x0A, 0x02, 0x30, 0x41, 0x50, 0x52, 0x54, modeId];
    await characteristic.write(command);

    final response = await BluetoothConstants.characteristicForRead!.read();

    return response.isNotEmpty ? response.last : 0;
  }
}
