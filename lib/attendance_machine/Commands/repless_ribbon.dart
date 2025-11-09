import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../default/app_bar.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ReplaceRibbon extends StatefulWidget {
  const ReplaceRibbon({super.key});

  @override
  State<ReplaceRibbon> createState() => _ReplaceRibbonState();
}

class _ReplaceRibbonState extends State<ReplaceRibbon> {
  // Function to send the Replace Ribbon command
  Future<void> _replaceRibbon() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x01, 0x0A, 0xFF, 0xFF]; // Command to move the head to the middle

      // Send command to the printer
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.replaceRibbon),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),
              Center(
                child: ElevatedButton(
                  onPressed: _replaceRibbon,
                  child: Text(AppLocalizations.of(context)!.movePosition),
                ),
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${AppLocalizations.of(context)!.ribonD1}\n'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.ribonD2}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
