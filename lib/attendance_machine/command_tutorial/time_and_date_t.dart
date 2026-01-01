import 'package:com.grozziie.printer/attendance_machine/command_tutorial/setup_period_t.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/constants/colors.dart';
import '../../utility/constants/global_variable.dart';
import '../../utility/local_storage/local_data.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../connect_device.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../utils/dstsupport.dart';

class TimeDateSetupT extends StatefulWidget {
  const TimeDateSetupT({super.key});

  @override
  State<TimeDateSetupT> createState() => _TimeDateSetupTState();
}

class _TimeDateSetupTState extends State<TimeDateSetupT> {
  TimeOfDay _selectedTime = TimeOfDay.now();
  DateTime _selectedDate = DateTime.now();
  int? selectedYMDRadioValue = 1;

  int selectedTimeFormat = 24;
  String? selectedTimeZone;
  List<String> timeZones = [];
  ValueNotifier<String?> selectedTimeZoneNotifier = ValueNotifier<String?>(null);

  bool isSubmitting = false;
  @override
  void initState() {
    super.initState();
    _loadTimeZones();
  }

  Future<void> _loadTimeZones() async {
    timeZones = timeZoneMapping.keys.toList();

    // Check 24h format
    selectedTimeFormat = await nativePlatform.invokeMethod('is24HourFormat') ? 24 : 12;

    final now = DateTime.now();
    final String deviceTz = now.timeZoneName;
    print(deviceTz);

    final Map<String, String> tzAbbrMapping = {
      "HST": "Hawaii Standard Time Zone",
      "AKST": "Alaska Time Zone",
      "AKDT": "Alaska Time Zone",
      "PST": "Pacific Time Zone",
      "PDT": "Pacific Time Zone",
      "MST": "Mountain Time Zone",
      "MDT": "Mountain Time Zone",
      "CST": "Central Time Zone",
      "CDT": "Central Time Zone",
      "EST": "Eastern Time Zone",
      "EDT": "Eastern Time Zone",
    };

    // Match the device timezone
    selectedTimeZone = tzAbbrMapping.containsKey(deviceTz) ? tzAbbrMapping[deviceTz]! : timeZones.first;

    selectedTimeZoneNotifier.value = selectedTimeZone;
    setState(() {});
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: selectedTimeFormat == 24,
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              timePickerTheme: TimePickerThemeData(
                dayPeriodColor: MaterialStateColor.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return DColors.primary;
                  }
                  return Colors.transparent; // unselected
                }),
                dayPeriodTextColor: MaterialStateColor.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return Colors.white; // ✅ text on selected
                  }
                  return Colors.black; // unselected text
                }),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  String getFormattedTime() {
    if (selectedTimeFormat == 24) {
      return '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    } else {
      final hour = _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
      final period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
      return '${hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} $period';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushNamed(context, RouteNames.mainScreen);
        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.setTimeDate, onPress: () {
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }),
        body: Padding(
          padding: EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (LocalData.usaModel)
                      Text(AppLocalizations.of(context)!.selectTimeZone,
                          style: Theme.of(context).textTheme.titleSmall),
                    SizedBox(height: 8),
                    if (LocalData.usaModel)
                      SizedBox(
                        width: double.infinity, // Adjust width as needed
                        height: 42,
                        child: DropdownButton2<String>(
                          valueListenable: selectedTimeZoneNotifier,
                          onChanged: (String? newValue) {
                            selectedTimeZoneNotifier.value = newValue;
                            setState(() {
                              selectedTimeZone = newValue;
                            });
                          },
                          items: timeZones.map((zone) {
                            bool isSelected = zone == selectedTimeZone;
                            return DropdownItem<String>(
                              value: zone,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  zone,
                                  style: context.bodySmall.copyWith(
                                      color: isSelected ? DColors.primary : Colors.black54,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300),
                                ),
                              ),
                            );
                          }).toList(),
                          underline: const SizedBox(),
                          buttonStyleData: ButtonStyleData(
                            height: 42,
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          iconStyleData: const IconStyleData(
                            icon: Icon(Icons.arrow_drop_down),
                            iconSize: 20,
                            iconEnabledColor: Colors.black,
                            iconDisabledColor: Colors.grey,
                          ),
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 250,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey),
                              color: Colors.white,
                            ),
                            scrollbarTheme: ScrollbarThemeData(
                              radius: const Radius.circular(40),
                              thickness: MaterialStateProperty.all<double>(6),
                              thumbVisibility: MaterialStateProperty.all<bool>(true),
                            ),
                          ),
                          menuItemStyleData: const MenuItemStyleData(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),

                    SizedBox(height: 20),

                    Text(AppLocalizations.of(context)!.selectTimeFormat,
                        style: Theme.of(context).textTheme.titleSmall),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<int>(
                            title: Text(
                              AppLocalizations.of(context)!.twentyFourHours,
                            ),
                            value: 24,
                            groupValue: selectedTimeFormat,
                            onChanged: (val) {
                              setState(() {
                                selectedTimeFormat = val!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<int>(
                            title: Text(
                              AppLocalizations.of(context)!.twelveHours,
                            ),
                            value: 12,
                            groupValue: selectedTimeFormat,
                            onChanged: (val) {
                              setState(() {
                                selectedTimeFormat = val!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Date Selector
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: REdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                                SizedBox(width: 10.w),
                                Text(
                                  AppLocalizations.of(context)!.selectDate,
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _selectedDate == null
                                  ? AppLocalizations.of(context)!.selectDate
                                  : DateFormat.yMMMMd(AppLocalizations.of(context)!.localeName)
                                      .format(_selectedDate),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Time Selector
                    GestureDetector(
                      onTap: () => _selectTime(context),
                      child: Container(
                        padding: REdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.access_time, color: Theme.of(context).primaryColor),
                                SizedBox(width: 10.w),
                                Text(
                                  AppLocalizations.of(context)!.selectTime,
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            Text(
                              getFormattedTime(),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Date Format Radio Buttons
                    Text(
                      AppLocalizations.of(context)!.selectDateFormat,
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<int>(
                            title: Text(
                              AppLocalizations.of(context)!.yMD,
                              style: TextStyle(fontSize: 9.sp),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                            value: 1,
                            activeColor: Theme.of(context).primaryColor,
                            groupValue: selectedYMDRadioValue,
                            onChanged: (int? value) {
                              setState(() {
                                selectedYMDRadioValue = value;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<int>(
                            title: Text(
                              AppLocalizations.of(context)!.mDY,
                              style: TextStyle(fontSize: 9.sp),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                            value: 2,
                            activeColor: Theme.of(context).primaryColor,
                            groupValue: selectedYMDRadioValue,
                            onChanged: (int? value) {
                              setState(() {
                                selectedYMDRadioValue = value;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<int>(
                            title: Text(
                              AppLocalizations.of(context)!.dMY,
                              style: TextStyle(fontSize: 9.sp),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                            value: 3,
                            groupValue: selectedYMDRadioValue,
                            activeColor: Theme.of(context).primaryColor,
                            onChanged: (int? value) {
                              setState(() {
                                selectedYMDRadioValue = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: DSizes.spaceBtwItems),

                    // Details Section
                    Text(
                      AppLocalizations.of(context)!.details,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                    ),
                    SizedBox(height: DSizes.spaceBtwItems),
                    Padding(
                      padding: REdgeInsets.symmetric(horizontal: 15),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (LocalData.usaModel)
                              TextSpan(text: '${AppLocalizations.of(context)!.timeD1}\n\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD2}\n\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD3}\n\n'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                  ],
                ),

                // Buttons Row at the Bottom
              ],
            ),
          ),
        ),
        floatingActionButton: Padding(
          padding:
              REdgeInsets.only(left: 32, right: 12, bottom: 12 + MediaQuery.of(context).viewPadding.bottom),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PrimaryButton(
                  width: 114.w,
                  height: DSizes.buttonHeight,
                  onPressed: () {
                    Navigator.pushNamed(context, RouteNames.mainScreen);
                  },
                  tittleText: Text(AppLocalizations.of(context)!.back)),
              PrimaryButton(
                  width: 114.w,
                  height: DSizes.buttonHeight,
                  onPressed: () {
                    _setTimeDate();
                  },
                  tittleText: Text(AppLocalizations.of(context)!.next)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _setTimeDate() async {
    try {
      if (isSubmitting) return;
      isSubmitting = true;
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      tz.initializeTimeZones();
      int hour = _selectedTime.hour;
      int minute = _selectedTime.minute;
      int second = DateTime.now().second;

      int formatByte = (selectedTimeFormat == 12) ? 0x01 : 0x00;
      List<int> timeFormatCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x60, formatByte];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(timeFormatCommand);

      List<int> timeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x53,
        convertIntToHexStringInt(hour),
        convertIntToHexStringInt(minute),
        convertIntToHexStringInt(second),
        0x8
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(timeCommand);

      int year = _selectedDate.year - 2000;
      int month = _selectedDate.month;
      int day = _selectedDate.day;
      int dateFormat = 0x00;

      List<int> dateCommand = [
        0x1B, 0x0A, 0x02, 0x0D, 0x53, // header or constant values
        convertIntToHexStringInt(year),
        convertIntToHexStringInt(month),
        convertIntToHexStringInt(day),
        dateFormat
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(dateCommand);

      final location = tz.getLocation(timeZoneMapping[selectedTimeZone!]!);

      final selectedTZDateTime = tz.TZDateTime(
        location,
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
        DateTime.now().second,
      );
      final isDst = await checkDSTStatus(selectedTZDateTime, selectedTimeZone!);
      print(isDst.toString());
      int dstByte = isDst ? 0x01 : 0x00;

      List<int> isDstCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x53,
        0x24,
        0x60,
        0x62,
        dstByte & 0xFF,
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(isDstCommand);

      if (isDst) {
        int utcByte = friendlyToUTCByteDst[selectedTimeZone] ?? 0x00;
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, utcByte];
        await characteristic.write(utcCommand);
        print("✅ Sent UTC command: $utcCommand");
      } else {
        int utcByte = friendlyToUTCByte[selectedTimeZone] ?? 0x00;
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, utcByte];
        await characteristic.write(utcCommand);
        print("✅ Sent UTC command: $utcCommand");
      }

      print("🕒 Setting Dst:");
      print(isDstCommand.toString());

      List<int> printTypeCommand = [0x1B, 0x0A, 0x02, 0x30, 0x53, 0x50, 0x52, 0x54, 0x01, 0x01];
      print('printTypeCommand- $printTypeCommand');
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(printTypeCommand);

      List<int> formatTypeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x30,
        0x53,
        0x50,
        0x52,
        0x54,
        0x02,
        selectedTimeFormat == 12 ? 0x01 : 0x00
      ];
      print('formatTypeCommand- $formatTypeCommand');
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(formatTypeCommand);

      List<int> colorTypeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x30,
        0x53,
        0x50,
        0x52,
        0x54,
        0x03,
        LocalData.usaModel ? 0x01 : 0x00
      ];
      print('colorTypeCommand- $colorTypeCommand');
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(colorTypeCommand);

      List<int> utcTypeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x30,
        0x53,
        0x50,
        0x52,
        0x54,
        0x01,
        0x04,
        LocalData.usaModel ? 0x01 : 0x00
      ];
      print('utcTypeCommand- $utcTypeCommand');
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(utcTypeCommand);

      if (selectedYMDRadioValue != 0) {
        setDateFormat();
      }
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      isSubmitting = false;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SetupPeriodT(),
        ),
      );
    } catch (e) {
      isSubmitting = false;
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> setDateFormat() async {
    try {
      int format;
      switch (selectedYMDRadioValue) {
        case 1:
          format = 0x00; // YMD
          break;
        case 2:
          format = 0x01; // MDY
          break;
        case 3:
          format = 0x02; // DMY
          break;
        default:
          format = 0x00;
      }

      int year = _selectedDate.year - 2000;
      int month = _selectedDate.month;
      int day = _selectedDate.day;
      int dateFormat = format;
      List<int> command = [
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
      BluetoothConstants.characteristicForWrite!.write(command);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }
}
