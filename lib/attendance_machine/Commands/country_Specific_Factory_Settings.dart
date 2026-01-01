import 'dart:async';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../utils/blu_constant.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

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
    });
  }

  void setAllCommand() async {
    try {
      CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
      final now = tz.TZDateTime.now(_location);
      int hour = now.hour;
      int minute = now.minute;
      int second = now.second;
      int year = now.year - 2000;
      int month = now.month;
      int day = now.day;
      int dateFormat = 0x00;

      DateTime firstMonday = getFirstMonday(now);

      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      // --- Time Command ---
      List<int> timeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x53,
        convertIntToHexStringInt(hour),
        convertIntToHexStringInt(minute),
        convertIntToHexStringInt(second),
        0x08
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(timeCommand);

      // --- Date Command ---
      List<int> dateCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0D,
        0x53,
        convertIntToHexStringInt(year),
        convertIntToHexStringInt(month),
        convertIntToHexStringInt(day),
        dateFormat
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(dateCommand);

      // --- Paper Check Command ---
      List<int> paperCheckCommand = [0x1B, 0x0A, 0x02, 0x03, 0x53, 0x01];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(paperCheckCommand);

      // --- Print Type Command ---
      List<int> printTypeCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x01, 0x01];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(printTypeCommand);

      // --- Password Command ---
      List<int> passwordBytes = [0, 0, 0, 0, 0, 0];
      List<int> passwordCommand = [0x1B, 0x0A, 0x02, 0x04, 0x53, ...passwordBytes];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(passwordCommand);

      if (selectCountry == 'United States (USA)') {
        // --- Time Format ---
        List<int> timeFormatCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x60, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(timeFormatCommand);

        // --- Pay Period ---
        List<int> payPeriodCommand = [
          0x1B,
          0x0A,
          0x02,
          0x0B,
          0x53,
          convertIntToHexStringInt(year % 100),
          convertIntToHexStringInt(month),
          convertIntToHexStringInt(firstMonday.day),
          0x04
        ];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(payPeriodCommand);

        // --- Shift ---
        List<int> shiftCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x53, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(shiftCommand);

        // --- Print Time Format ---
        List<int> printTimeFormatCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x02, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(printTimeFormatCommand);

        // --- DST & UTC ---
        /*final nyLocation = tz.getLocation("America/New_York");
        final nyDateTime = tz.TZDateTime(nyLocation, now.year, now.month, now.day, hour, minute, second);
        final isDst = await checkDSTStatus(nyDateTime, "Eastern Time Zone");
        int dstByte = isDst ? 0x01 : 0x00;
        List<int> dstCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x62, dstByte];
        print('dstCommand (USA): $dstCommand');
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(dstCommand);*/
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, 0x20];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(utcCommand);
        List<int> utcFormatCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x04, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(utcFormatCommand);

        List<int> colorTypeCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x03, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(colorTypeCommand);

        List<int> dstCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x63, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(dstCommand);

        List<int> displayWeekFormat = [0x1B, 0x0A, 0x02, 0x0E, 0x53, 0x01, 0x02, 0x01, 0x06];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(displayWeekFormat);
      } else {
        // --- Non-USA Time Format ---
        List<int> timeFormatCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x60, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(timeFormatCommand);

        // --- Pay Period ---
        List<int> payPeriodCommand = [
          0x1B,
          0x0A,
          0x02,
          0x0B,
          0x53,
          convertIntToHexStringInt(year % 100),
          convertIntToHexStringInt(month),
          0x01,
          0x00
        ];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(payPeriodCommand);

        // --- Shift ---
        List<int> shiftCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x53, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(shiftCommand);

        // --- Shift Time ---
        List<int> shiftTimeCommand = [
          0x1B,
          0x0A,
          0x02,
          0x10,
          0x53,
          convertIntToHexStringInt(8),
          convertIntToHexStringInt(0),
        ];

        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(shiftTimeCommand);
        List<int> shiftTimeCommand2 = [
          0x1B,
          0x0A,
          0x02,
          0x13,
          0x53,
          convertIntToHexStringInt(16),
          convertIntToHexStringInt(30),
        ];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(shiftTimeCommand2);

        // --- Print Time Format ---
        List<int> printTimeFormatCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x02, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(printTimeFormatCommand);

        // --- DST & UTC ---
        /*List<int> dstCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x62, 0x00];
        print('dstCommand (Non-USA): $dstCommand');
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(dstCommand);*/

        List<int> utcFormatCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x04, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(utcFormatCommand);

        List<int> colorTypeCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x03, 0x00];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(colorTypeCommand);

        List<int> dstCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x63, 0x01];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(dstCommand);

        List<int> displayWeekFormat = [0x1B, 0x0A, 0x02, 0x0E, 0x53, 0x01, 0x01, 0x01, 0x06];
        await Future.delayed(Duration(milliseconds: 20));
        await characteristic.write(displayWeekFormat);
      }

      Navigator.pop(context);
      Navigator.pop(context);
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      Navigator.pop(context);
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  DateTime getFirstMonday(DateTime now) {
    DateTime firstDayOfMonth = DateTime(now.year, now.month, 1);
    int addDays = (DateTime.monday - firstDayOfMonth.weekday) % 7;
    return firstDayOfMonth.add(Duration(days: addDays));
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
                  TextSpan(
                    text: AppLocalizations.of(context)!.factoryD1,
                  ),
                  const TextSpan(text: '\n\n• '),
                  TextSpan(
                    text: AppLocalizations.of(context)!.factoryD2,
                  ),
                  const TextSpan(text: '\n\n• '),
                  TextSpan(
                    text: AppLocalizations.of(context)!.factoryD3,
                  ),
                  const TextSpan(text: '\n\n• '),
                  TextSpan(
                    text: AppLocalizations.of(context)!.factoryD4,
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
