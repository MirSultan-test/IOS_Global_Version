import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/local_storage/local_data.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../utils/dstsupport.dart';

class TimeDateSetup extends StatefulWidget {
  const TimeDateSetup({super.key});

  @override
  State<TimeDateSetup> createState() => _TimeDateSetupState();
}

class _TimeDateSetupState extends State<TimeDateSetup> {
  TimeOfDay? _selectedTime;
  DateTime? _selectedDate;
  int? selectedYMDRadioValue = 0;

  int selectedTimeFormat = 24;
  String? selectedTimeZone;

  final List<String> timeZones = [
    "Eastern Time Zone",
    "Central Time Zone",
    "Mountain Time Zone",
    "Pacific Time Zone",
    "Alaska Time Zone",
    "Hawaii Standard Time Zone",
  ];

  /*List<String> getTimeZones(BuildContext context) {
    return [
      AppLocalizations.of(context)!.easternTimeZone,
      AppLocalizations.of(context)!.centralTimeZone,
      AppLocalizations.of(context)!.mountainTimeZone,
      AppLocalizations.of(context)!.pacificTimeZone,
      AppLocalizations.of(context)!.alaskaTimeZone,
      AppLocalizations.of(context)!.hawaiiTimeZone,
    ];
  }*/

  Map<String, String> utcToFriendly = {
    "UTC-05:00": "Eastern Time Zone",
    "UTC-06:00": "Central Time Zone",
    "UTC-07:00": "Mountain Time Zone",
    "UTC-08:00": "Pacific Time Zone",
    "UTC-09:00": "Alaska Time Zone",
    "UTC-10:00": "Hawaii Standard Time Zone",
  };
  ValueNotifier<String?> selectedTimeZoneNotifier = ValueNotifier<String?>(null);
  @override
  void initState() {
    super.initState();
    _readTimeDate();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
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
                    return DColors.primary; // ✅ selected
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
      initialDate: _selectedDate ?? DateTime.now(),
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
    if (_selectedTime != null) {
      if (selectedTimeFormat == 24) {
        return '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
      } else {
        final hour = _selectedTime!.hourOfPeriod == 0 ? 12 : _selectedTime!.hourOfPeriod;
        final period = _selectedTime!.period == DayPeriod.am ? 'AM' : 'PM';
        return '${hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')} $period';
      }
    }
    return AppLocalizations.of(context)!.selectTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.setTimeDate),
      body: Padding(
        padding: REdgeInsets.all(DSizes.paddingMd),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (LocalData.usaModel)
                Text(AppLocalizations.of(context)!.selectTimeZone,
                    style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: 8),
              if (LocalData.usaModel)
                SizedBox(
                  width: double.infinity,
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
                    /*items: getTimeZones(context).map((zone) {
                      bool isSelected = zone == selectedTimeZone;
                      return DropdownItem<String>(
                        value: zone,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            zone,
                            style: context.bodySmall.copyWith(
                              color: isSelected ? DColors.primary : Colors.black54,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300,
                            ),
                          ),
                        ),
                      );
                    }).toList(),*/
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
                      title: Text(AppLocalizations.of(context)!.twentyFourHours),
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
                      title: Text(AppLocalizations.of(context)!.twelveHours),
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
                            style:
                                TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedDate == null
                            ? AppLocalizations.of(context)!.selectDate
                            : DateFormat.yMMMMd(AppLocalizations.of(context)!.localeName)
                                .format(_selectedDate!),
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
                            style:
                                TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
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
              Text(AppLocalizations.of(context)!.selectDateFormat, style: context.titleSmall),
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
              const SizedBox(height: DSizes.spaceBtwItems),

              // Details Section
              Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: DSizes.spaceBtwItems),
              Text.rich(
                TextSpan(
                  children: [
                    if (LocalData.usaModel) TextSpan(text: '${AppLocalizations.of(context)!.timeD1}\n\n'),
                    TextSpan(text: '${AppLocalizations.of(context)!.timeD2}\n\n'),
                    TextSpan(text: '${AppLocalizations.of(context)!.timeD3}\n\n'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () => _setTimeDate(),
            tittleText: Text(AppLocalizations.of(context)!.set)),
      ),
    );
  }

  Future<void> _setTimeDate() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      tz.initializeTimeZones();
      int hour = _selectedTime!.hour;
      int minute = _selectedTime!.minute;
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

      int year = _selectedDate!.year - 2000;
      int month = _selectedDate!.month;
      int day = _selectedDate!.day;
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
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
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
      } else {
        int utcByte = friendlyToUTCByte[selectedTimeZone] ?? 0x00;
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, utcByte];
        await characteristic.write(utcCommand);
      }

      if (selectedYMDRadioValue != 0) {
        setDateFormat();
      }
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
      Navigator.pop(context);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _readTimeDate() async {
    try {
      List<int> readTimeCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x46];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(readTimeCommand);
      List<int> timeValue = await BluetoothConstants.characteristicForRead!.read();

      int hour = convertGetValueToint(timeValue[5]);
      int minute = convertGetValueToint(timeValue[6]);
      int second = convertGetValueToint(timeValue[7]);
      List<int> readTimeFormatCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x60];
      await characteristic.write(readTimeFormatCommand);
      List<int> timeFormatValue = await BluetoothConstants.characteristicForRead!.read();
      print(timeFormatValue);
      int formatByte = (timeFormatValue[8]);

      _selectedTime = TimeOfDay(hour: hour, minute: minute);

      List<int> readDateCommand = [0x1B, 0x0A, 0x02, 0x0D, 0x41, 0x59, 0x4D, 0x44, 0x46];
      await BluetoothConstants.characteristicForWrite!.write(readDateCommand);
      List<int> dateValue = await BluetoothConstants.characteristicForRead!.read();

      int year = convertGetValueToint(dateValue[5]) + 2000;
      int month = convertGetValueToint(dateValue[6]);
      int day = convertGetValueToint(dateValue[7]);

      selectedTimeFormat = formatByte != 0x00 ? 12 : 24;
      final command = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x41,
        0x48,
        0x4D,
        0x53,
        0x62,
      ];
      await characteristic.write(command);

      final response = await BluetoothConstants.characteristicForRead!.read();

      final bool isDstZone = response.last == 1;

      List<int> readUTCCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x61];
      await characteristic.write(readUTCCommand);
      List<int> utcValue = await BluetoothConstants.characteristicForRead!.read();

      int utcIndex = utcValue[8];
      String friendlyZone = isDstZone ? friendlyFromUTCByteDst(utcIndex) : friendlyFromUTCByte(utcIndex);

      selectedTimeZone = friendlyZone;
      selectedTimeZoneNotifier.value = friendlyZone;
      _selectedDate = DateTime(year, month, day);

      int dateFormat = dateValue[8];

      setState(() {
        switch (dateFormat) {
          case 0x00:
            selectedYMDRadioValue = 1; // Year/Month/Day
            break;
          case 0x01:
            selectedYMDRadioValue = 2; // Month/Day/Year
            break;
          case 0x02:
            selectedYMDRadioValue = 3; // Day/Month/Year
            break;
          default:
            selectedYMDRadioValue = 0; // Default (none selected)
        }
      });
    } catch (e) {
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
          format = 0x00; // Default to YMD
      }

      int year = _selectedDate!.year - 2000; // Send year as 2-digit
      int month = _selectedDate!.month;
      int day = _selectedDate!.day;
      int dateFormat = format; // 00 for YMD format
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
