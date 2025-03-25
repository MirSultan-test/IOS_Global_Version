import 'package:com.grozziie.printer/attendance_machine/command_tutorial/working_time_t.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../default/app_bar.dart';
import '../../default/toaster.dart';
import '../connect_device.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TimeDateSetupT extends StatefulWidget {
  const TimeDateSetupT({super.key});

  @override
  State<TimeDateSetupT> createState() => _TimeDateSetupTState();
}

class _TimeDateSetupTState extends State<TimeDateSetupT> {
  TimeOfDay? _selectedTime;
  DateTime? _selectedDate;
  int? selectedYMDRadioValue = 2;

  @override
  void initState() {
    super.initState();
    _selectedTime = TimeOfDay.now();
    _selectedDate = DateTime.now();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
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
      return '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'; // 24-hour format
    }
    return AppLocalizations.of(context)!.selectTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.setTimeDate, context),
      body: Padding(
        padding: REdgeInsets.all(12.0),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _selectedDate == null
                                    ? AppLocalizations.of(context)!.selectDate
                                    : DateFormat('dd MMMM yy').format(_selectedDate!),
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
                                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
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
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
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

                      const SizedBox(height: 20),

                      // Details Section
                      Text(
                        AppLocalizations.of(context)!.details,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                      ),
                      SizedBox(height: 10.h),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '\n${AppLocalizations.of(context)!.timeD1}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD2}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD3}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD4}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD5}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD6}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD7}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD8}\n'),
                            TextSpan(text: '${AppLocalizations.of(context)!.timeD9}\n'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Buttons Row at the Bottom
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ConnectDevice(),
                        ),
                      );
                    },
                    child: Text(AppLocalizations.of(context)!.back),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _setTimeDate();
                    },
                    child: Text(AppLocalizations.of(context)!.set),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method to send time and date setting command via Bluetooth
  Future<void> _setTimeDate() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      if (_selectedTime != null) {
        // Convert selected time to command format
        int hour = _selectedTime!.hour;
        int minute = _selectedTime!.minute;
        int format = 0x02; // assuming format is constant

        // Prepare the time command
        List<int> timeCommand = [
          0x1B, 0x0A, 0x02, 0x0C, 0x53, // header or constant values
          convertIntToHexStringInt(hour),
          convertIntToHexStringInt(minute),
          convertIntToHexStringInt(DateTime.now().second),
          format
        ];
        await characteristic.write(timeCommand);
      }

      if (_selectedDate != null) {
        // Handle the date
        int year = _selectedDate!.year - 2000; // Send year as 2-digit
        int month = _selectedDate!.month;
        int day = _selectedDate!.day;
        int dateFormat = 0x00; // 00 for YMD format

        List<int> dateCommand = [
          0x1B, 0x0A, 0x02, 0x0D, 0x53, // header or constant values
          convertIntToHexStringInt(year),
          convertIntToHexStringInt(month),
          convertIntToHexStringInt(day),
          dateFormat
        ];
        await characteristic.write(dateCommand);
      }

      if (selectedYMDRadioValue != 0) {
        setDateFormat();
      }

      Toaster.success(AppLocalizations.of(context)!.setSuccessfully);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const WorkingTimeT(),
        ),
      );
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  // Method to read time and date via Bluetooth
  Future<void> _readTimeDate() async {
    try {
// Read time and date from Bluetooth and update state
      List<int> readTimeCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x46];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(readTimeCommand);
      List<int> timeValue = await BluetoothConstants.characteristicForRead!.read();

      int hour = convertGetValueToint(timeValue[5]);
      int minute = convertGetValueToint(timeValue[6]);

      setState(() {
        _selectedTime = TimeOfDay(hour: hour, minute: minute);
      });

      List<int> readDateCommand = [0x1B, 0x0A, 0x02, 0x0D, 0x41, 0x59, 0x4D, 0x44, 0x46];
      await BluetoothConstants.characteristicForWrite!.write(readDateCommand);
      List<int> dateValue = await BluetoothConstants.characteristicForRead!.read();

      int year = convertGetValueToint(dateValue[5]) + 2000;
      int month = convertGetValueToint(dateValue[6]);
      int day = convertGetValueToint(dateValue[7]);

      setState(() {
        _selectedDate = DateTime(year, month, day);
      });

      int dateFormat = dateValue[8];

      setState(() {
        // Automatically set radio button value based on received date format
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
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
      int dateFormat = 0x00; // 00 for YMD format
      List<int> command = [
        0x1B,
        0x0A,
        0x02,
        0x0D,
        0x53,
        convertIntToHexStringInt(year),
        convertIntToHexStringInt(month),
        convertIntToHexStringInt(day),
        format
      ];
      BluetoothConstants.characteristicForWrite!.write(command);
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }
}
