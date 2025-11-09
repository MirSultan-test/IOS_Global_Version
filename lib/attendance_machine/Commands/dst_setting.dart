import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DstSetting extends StatefulWidget {
  const DstSetting({super.key});

  @override
  _DstSettingState createState() => _DstSettingState();
}

class _DstSettingState extends State<DstSetting> {
  bool usaDstAutoChange = true;

  @override
  void initState() {
    super.initState();
    _readDSTSetting();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: DAppBar.appBar(
          context,
          AppLocalizations.of(context)!.dSTSetting,
        ),
        body: Padding(
          padding: const EdgeInsets.all(DSizes.paddingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DST Section - Fixed
              Text(AppLocalizations.of(context)!.daylightSavingTime,
                  style: Theme.of(context).textTheme.titleSmall),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      title: Text(
                        AppLocalizations.of(context)!.autoDST,
                        maxLines: 1,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                      ),
                      value: true,
                      groupValue: usaDstAutoChange,
                      onChanged: (val) {
                        setState(() {
                          usaDstAutoChange = val!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      title: Text(AppLocalizations.of(context)!.manual),
                      value: false,
                      groupValue: usaDstAutoChange,
                      onChanged: (val) {
                        setState(() {
                          usaDstAutoChange = val!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwSections),
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: "${AppLocalizations.of(context)!.dstD1}\n\n"),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: setUSADSTMode,
              tittleText: Text(AppLocalizations.of(context)!.set)),
        ));
  }

  Future<void> setUSADSTMode() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> dstCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x63, usaDstAutoChange ? 0x00 : 0x01];
      await characteristic.write(dstCommand);
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      Navigator.pop(context);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
    }
  }

  Future<void> _readDSTSetting() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> queryCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x63];
      await characteristic.write(queryCommand);

      List<int> response = await BluetoothConstants.characteristicForRead!.read();

      bool dstEnabled = response.last == 0x00;
      setState(() {
        usaDstAutoChange = dstEnabled;
      });
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToRead);
    }
  }
}
