import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';

class CountrySpecificFactorySettings extends StatefulWidget {
  const CountrySpecificFactorySettings({super.key});

  @override
  State<CountrySpecificFactorySettings> createState() => _CountrySpecificFactorySettingsState();
}

class _CountrySpecificFactorySettingsState extends State<CountrySpecificFactorySettings> {
  String selectCountry = '';
  late tz.Location _location;
  String _formattedTime = "";
  late Timer _timer;
  DateTime selectedTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
    selectCountry = 'China';
    _updateTimeForCountry(selectCountry);

    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      _updateTimeForCountry(selectCountry, updateLocation: false);
    });

  }

  @override
  void dispose() {
    _timer.cancel();
    disconnectAllBluetoothDevices();
    super.dispose();
  }

  void _updateTimeForCountry(String country, {bool updateLocation = true}) {
    if (updateLocation) {
      Map<String, String> countryTimeZones = {
        "China": "Asia/Shanghai",
        "Philippines": "Asia/Manila",
        "Indonesia": "Asia/Jakarta",
        "Malaysia": "Asia/Kuala_Lumpur",
        "Singapore": "Asia/Singapore",
        "Thailand": "Asia/Bangkok",
        "Vietnam": "Asia/Ho_Chi_Minh",
        "Japan": "Asia/Tokyo",
        "United States (USA)": "America/New_York",
      };

      final tzName = countryTimeZones[country] ?? "Asia/Shanghai";
      _location = tz.getLocation(tzName);
    }

    final now = tz.TZDateTime.now(_location);
    final formatter = (country == "United States (USA)")
        ? DateFormat("hh:mm a, dd-MM-yyyy")
        : DateFormat("HH:mm, dd-MM-yyyy");

    setState(() {
      _formattedTime = formatter.format(now);
      selectedTime = now;
      // print('tz : ${now.toIso8601String()}');
      // print('tz : ${selectedTime}');
    });
  }
  // Method to send time and date setting command via Bluetooth
  Future<void> _setTimeDate() async {
    if (selectedTime == null) {
      throw Exception('selectedTime cannot be null');
    }

    print('selected Time : ${selectedTime!.toIso8601String()}');

    // Ensure connection
    try {
      await reconnect();
    } catch (e) {
      print("Reconnection failed: $e");
      throw Exception('Cannot proceed without connection: $e');
    }

    try {
      final characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      final readCharacteristic = await getReadCharacteristic(BluetoothConstants.connectedDevice!);


      List<int> nowPassword = [0, 0, 0, 0, 0, 0];
      List<int> emailBytes = utf8.encode(LocalData.userEmail);

      // Create command bytes
      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x04, 0x53,
        ...nowPassword,
        ...emailBytes, // Add email bytes here
        0x0A
      ];
      print('setUp commands : $commandBytes');

      await characteristic!.write(commandBytes);
      await Future.delayed(Duration(milliseconds: 100));

      // Prepare time command
      final hour = selectedTime!.hour;
      final minute = selectedTime!.minute;
      final second = DateTime.now().second;
      const format = 0x02;

      final timeCommand = [
        0x1B, 0x0A, 0x02, 0x0C, 0x53, // Command header
        convertIntToHexStringInt(hour),
        convertIntToHexStringInt(minute),
        convertIntToHexStringInt(second),
        format
      ];

      print('timeCommand : $timeCommand');
      await characteristic.write(timeCommand);

      // Small delay between commands (adjust as needed)
      await Future.delayed(Duration(milliseconds: 100));

      // Prepare reset command
      final resetCommandBytes = [
        0x1B, 0x0A, 0x02, 0x04, 0x53,
        ...nowPassword,
        ...emailBytes,
        0x0B
      ];

      print('reset command : $resetCommandBytes');
      try{
        await characteristic.write(resetCommandBytes);
      }catch(e)
    {
      print('reset error : $e');

    }

      // Read response
      final readValue = await readCharacteristic.read();
      print('readValue : $readValue');

      if (readValue.isEmpty) {
        throw Exception('Empty response from device');
      }

      if (readValue.last == 0) {
        print('reset: Success');
      } else {
        print('reset: Failed with code: ${readValue.last}');
        throw Exception('Reset failed with error code: ${readValue.last}');
      }

    } catch (e) {
      throw Exception('Failed to send time and date setting command: $e');
    }
  }

  void setAllCommand() async {
    try {
      CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
      // final now = tz.TZDateTime.now(_location);
      // DateTime dateTime = now.toLocal();
      await _setTimeDate();

      Navigator.pop(context);
      Navigator.pop(context);
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      disconnectAllBluetoothDevices();
    } catch (e) {
      Navigator.pop(context);
      disconnectAllBluetoothDevices();
      // reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> countryMap = [
      'China',
      'Philippines',
      'Indonesia',
      'Malaysia',
      'Singapore',
      'Thailand',
      'Vietnam',
      'Japan',
      'United States (USA)',
    ];

    if (!countryMap.contains(selectCountry)) {
      selectCountry = countryMap[0];
      _updateTimeForCountry(selectCountry);
    }

    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.factoryReset),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: height * 0.02),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.selectCountry, style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: DSizes.spaceBtwItems),
            Container(
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 1.0),
                  borderRadius: BorderRadius.circular(4.0)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<String>(
                  hint: Text(
                    selectCountry,
                    overflow: TextOverflow.ellipsis,
                    style: context.bodySmall.copyWith(color: DColors.primary, fontWeight: FontWeight.w600),
                  ),
                  onChanged: (newValue) {
                    setState(() {
                      selectCountry = newValue!;
                    });
                    _updateTimeForCountry(selectCountry);
                  },
                  items: countryMap.map<DropdownItem<String>>((String value) {
                    bool isSelected = value == selectCountry;
                    return DropdownItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: context.bodySmall.copyWith(
                            color: isSelected ? DColors.primary : Colors.black54,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300),
                      ),
                    );
                  }).toList(),
                  isExpanded: true,
                ),
              ),
            ),
            SizedBox(height: DSizes.spaceBtwSections),
            SizedBox(height: DSizes.spaceBtwSections),
            Center(
                child: Text(AppLocalizations.of(context)!.timeAndDate,
                    style: Theme.of(context).textTheme.titleSmall)),
            SizedBox(height: DSizes.spaceBtwItems),

            ///in here i need to show current time and date for selected country from dropdown  16:04, 19-09-2025
            Center(
              child: Text(
                _formattedTime,
                style: Theme.of(context).textTheme.headlineLarge!.copyWith(color: DColors.primary),
              ),
            ),

            SizedBox(height: DSizes.spaceBtwItems),
            Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: DSizes.spaceBtwItems),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '• '),

                  TextSpan(
                    text: AppLocalizations.of(context)!.setTimeToDevice,
                  ),
                  const TextSpan(text: '\n\n• '),
                  TextSpan(
                    text: AppLocalizations.of(context)!.resetDevice,
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () {
              setAllCommand();
            },
            tittleText: Text(AppLocalizations.of(context)!.set)),
      ),
    );
  }

}
