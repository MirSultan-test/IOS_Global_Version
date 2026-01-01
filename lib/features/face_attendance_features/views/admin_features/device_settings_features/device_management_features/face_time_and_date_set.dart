import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../provider/device_management_provider.dart';

class FaceTimeAndDateSet extends StatefulWidget {
  final BluetoothDevice bDevice;
  const FaceTimeAndDateSet({super.key,required this.bDevice});

  @override
  State<FaceTimeAndDateSet> createState() => _FaceTimeAndDateSetState();
}

class _FaceTimeAndDateSetState extends State<FaceTimeAndDateSet> {
  TimeOfDay? _selectedTime;
  DateTime? _selectedDate;
  int? selectedYMDRadioValue = 1;
  StreamSubscription? _scanSubscription;
  final List<ScanResult> _scanResults = [];
  static const int SCAN_TIMEOUT_SECONDS = 6;
  static const String DEVICE_SEARCH_KEY = "";
  final targetDeviceName = FaceLocalData.adminMacId;
  final passwordController = TextEditingController();
  bool btnLoading = false;
  List<int> ReadValue = [];
  var tryConnectTimes = 0;

  @override
  void initState() {
    super.initState();
    _selectedTime = TimeOfDay.now();
    _selectedDate = DateTime.now();
  }


  Future<void> _compareTimeAndShowDialog(BuildContext context) async {
    // Replace with your Bluetooth read time command
    List<int> readTimeCommand = [
      0x1B,
      0x0A,
      0x02,
      0x0C,
      0x41,
      0x48,
      0x4D,
      0x53,
      0x46
    ];
    await BluetoothConstants.characteristicForWrite!.write(readTimeCommand);
    List<int> timeValue =
        await BluetoothConstants.characteristicForRead!.read();

    // Parse machine time (assuming received values are [hour, minute, second])
    int machineHour = convertGetValueToint(timeValue[5]);
    int machineMinute = convertGetValueToint(timeValue[6]);
    int machineSecond =
        convertGetValueToint(timeValue[7]); // Assuming second value exists

    DateTime machineDateTime = DateTime.now().copyWith(
      hour: machineHour,
      minute: machineMinute,
      second: machineSecond,
    );

    setState(() {
      _selectedTime =
          TimeOfDay(hour: machineDateTime.hour, minute: machineDateTime.minute);
    });

    DateTime systemDateTime = DateTime.now();

    // Calculate the absolute difference in seconds
    int differenceInSeconds =
        machineDateTime.difference(systemDateTime).inSeconds.abs();

    if (differenceInSeconds > 10) {

      Future.delayed(Duration.zero, () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.timeMismatch),
              content: Text(AppLocalizations.of(context)!
                  .doYouWantToAdjustYourMachineTime),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.no),
                ),
                TextButton(
                  onPressed: () async {
                    await _setCurrentSystemTime();
                    if (Navigator.canPop(context)) Navigator.pop(context);
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.yes),
                ),
              ],
            );
          },
        );
      });
    }

    return;
  }

  Future<void> _setCurrentSystemTime() async {
    TimeOfDay now = TimeOfDay.now();
    List<int> timeCommand = [
      0x1B, 0x0A, 0x02, 0x0C, 0x53, // constant values
      convertIntToHexStringInt(now.hour), convertIntToHexStringInt(now.minute),
      convertIntToHexStringInt(DateTime.now().second),
      0x02
    ];
    await BluetoothConstants.characteristicForWrite!.write(timeCommand);
    DSnackBar.successSnackBar(
        title: AppLocalizations.of(context)!.setSuccessfully);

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


  String getFormattedTime() {
    if (_selectedTime != null) {
      return '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
    }
    return AppLocalizations.of(context)!.selectTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar:
          DAppBar.appBar(context, AppLocalizations.of(context)!.setTimeDate),
      body:  Padding(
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
                            // Time Selector
                            GestureDetector(
                              onTap: () => _selectTime(context),
                              child: Container(
                                padding: REdgeInsets.symmetric(
                                    vertical: 12, horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .primaryColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.access_time,
                                            color:
                                                Theme.of(context).primaryColor),
                                        SizedBox(width: 10.w),
                                        Text(
                                          AppLocalizations.of(context)!
                                              .selectTime,
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              fontWeight: FontWeight.w500),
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

                            const SizedBox(height: 20),

                            // Details Section
                            Text(
                              AppLocalizations.of(context)!.details,
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor),
                            ),
                            SizedBox(height: 10.h),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                      text:
                                          '\n${AppLocalizations.of(context)!.timeD1}\n'),
                                  TextSpan(
                                      text:
                                          '${AppLocalizations.of(context)!.timeD2}\n'),
                                  TextSpan(
                                      text:
                                          '${AppLocalizations.of(context)!.timeD3}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD4}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD5}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD6}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD7}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD8}\n'),
                                  // TextSpan(
                                  //     text:
                                  //         '${AppLocalizations.of(context)!.timeD9}\n'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Buttons Row at the Bottom
                  ],
                ),
              ),
            ),
      floatingActionButton: Padding(
              padding: REdgeInsets.only(
                  left: 32,
                  right: 12,
                  bottom: 12 + MediaQuery.of(context).viewPadding.bottom),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: PrimaryButton(
                        width: 114.w,
                        height: DSizes.buttonHeight,
                        onPressed: () {
                           _setTimeDate();
                        },
                        tittleText: Text("${AppLocalizations.of(context)!.setTime}")),
                  ),
                ],
              ),
            ),
    );
  }

  // Method to send time and date setting command via Bluetooth
  Future<void> _setTimeDate() async {
    try {
      var characteristic =
          await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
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

      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.setSuccessfully);
      await setSpecificDeviceTime();
      Navigator.pop(context);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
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
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> setSpecificDeviceTime() async {
    final provider =
        Provider.of<DeviceManagementProvider>(context, listen: false);
    provider.setTime(FaceLocalData.adminMacId, _selectedTime.toString());
  }
}
