import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../default/app_bar.dart';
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
      Toaster.error(AppLocalizations.of(context)!.failedToSet);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.replaceRibbon, context),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _replaceRibbon,
                  child: Text(AppLocalizations.of(context)!.movePosition),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  Text(
                    AppLocalizations.of(context)!.details,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xffb004368),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
             Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                      text:
                          '\n${AppLocalizations.of(context)!.ribonD1}'),
                  TextSpan(
                      text:
                          '\n${AppLocalizations.of(context)!.ribonD2}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
