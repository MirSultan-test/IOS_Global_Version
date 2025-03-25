import 'package:com.grozziie.printer/attendance_machine/command_tutorial/setup_period_t.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../default/app_bar.dart';
import '../../default/toaster.dart';
import '../database/attendance_db.dart';
import '../utils/blu_constant.dart';

class WorkingTimeT extends StatefulWidget {
  const WorkingTimeT({super.key});

  @override
  State<WorkingTimeT> createState() => _WorkingTimeTState();
}

class _WorkingTimeTState extends State<WorkingTimeT> {
  TimeOfDay selectedAMStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedAMEndTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedPMStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedPMEndTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedOverStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedOverEndTime = const TimeOfDay(hour: 0, minute: 0);
  bool value = true;

  final DatabaseHelper databaseHelper = DatabaseHelper();

  Future<void> _saveRule(
      {String p1 = '', String p2 = '', String p3 = '', String p4 = '', String p5 = '', String p6 = ""}) async {
    final insertRule = {
      'empId': 999,
      'ruleId': '0',
      'ruleStatus': 1,
      'param1': p1,
      'param2': p2,
      'param3': p3,
      'param4': p4,
      'param5': p5,
      'param6': p6,
    };

    await databaseHelper.insertOrUpdateRule(insertRule);
  }

  Future<void> setWorkingTime(int group, TimeOfDay start, TimeOfDay end) async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> command = [0x1B, 0x0A, 0x02];
      switch (group) {
        case 1: // AM
          command.addAll([0x10, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [
            0x1B,
            0x0A,
            0x02,
            0x13,
            0x53,
            convertIntToHexStringInt(end.hour),
            convertIntToHexStringInt(end.minute)
          ];
          characteristic.write(command);
          await _saveRule(p1: '${start.hour}:${start.minute}', p2: '${end.hour}:${end.minute}');
          break;

        case 2: // PM
          command.addAll([0x18, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [
            0x1B,
            0x0A,
            0x02,
            0x1B,
            0x53,
            convertIntToHexStringInt(end.hour),
            convertIntToHexStringInt(end.minute)
          ];
          characteristic.write(command);
          await _saveRule(p3: '${start.hour}:${start.minute}', p4: '${end.hour}:${end.minute}');
          break;

        case 3: // Over
          command.addAll([0x20, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [
            0x1B,
            0x0A,
            0x02,
            0x23,
            0x53,
            convertIntToHexStringInt(end.hour),
            convertIntToHexStringInt(end.minute)
          ];
          characteristic.write(command);
          await _saveRule(p5: '${start.hour}:${start.minute}', p6: '${end.hour}:${end.minute}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SetupPeriodT(),
            ),
          );
          break;
      }
      print(command);
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _showTimePicker(BuildContext context, TimeOfDay initialTime, Function(TimeOfDay) onTimeSelected) async {
    value = true;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) onTimeSelected(picked);
  }

  Future<void> readWorkingTime() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      final commands = [
        [0x1B, 0x0A, 0x02, 0x10, 0x41, 0x48, 0x4D],
        [0x1B, 0x0A, 0x02, 0x13, 0x41, 0x48, 0x4D],
        [0x1B, 0x0A, 0x02, 0x18, 0x41, 0x48, 0x4D],
        [0x1B, 0x0A, 0x02, 0x1B, 0x41, 0x48, 0x4D],
        [0x1B, 0x0A, 0x02, 0x20, 0x41, 0x48, 0x4D],
        [0x1B, 0x0A, 0x02, 0x23, 0x41, 0x48, 0x4D],
      ];

      List<TimeOfDay?> readTimes = [];

      for (var command in commands) {
        characteristic.write(command);
        List<int> value = await BluetoothConstants.characteristicForRead!.read();

        // Ensure the length is valid and process hex to decimal conversion
        if (value.length >= 6) {
          int hour = convertGetValueToint(value[5]); // Assuming hour is in hex at index 5
          int minute = convertGetValueToint(value[6]); // Assuming minute is in hex at index 6

          if (hour == 0 && minute == 0) {
            readTimes.add(TimeOfDay(hour: 0, minute: 0));
          } else {
            readTimes.add(TimeOfDay(hour: hour, minute: minute));
          }
        } else {
          readTimes.add(TimeOfDay(hour: 0, minute: 0));
        }
      }

      // Update the UI with the processed times
      setState(() {
        selectedAMStartTime = readTimes[0] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedAMEndTime = readTimes[1] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedPMStartTime = readTimes[2] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedPMEndTime = readTimes[3] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedOverStartTime = readTimes[4] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedOverEndTime = readTimes[5] ?? const TimeOfDay(hour: 0, minute: 0);
      });
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    readWorkingTime();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.setWorkingTime, context),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.selectWorkingTime,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            SizedBox(height: 10.h),
            _buildTimePicker(
              AppLocalizations.of(context)!.firstShift,
              selectedAMStartTime,
              selectedAMEndTime,
              (start) => setState(() => selectedAMStartTime = start),
              (end) => setState(() => selectedAMEndTime = end),
            ),
            const SizedBox(height: 20),
            _buildTimePicker(
              AppLocalizations.of(context)!.secondShift,
              selectedPMStartTime,
              selectedPMEndTime,
              (start) => setState(() => selectedPMStartTime = start),
              (end) => setState(() => selectedPMEndTime = end),
            ),
            const SizedBox(height: 20),
            _buildTimePicker(
              AppLocalizations.of(context)!.overtime,
              selectedOverStartTime,
              selectedOverEndTime,
              (start) => setState(() => selectedOverStartTime = start),
              (end) => setState(() => selectedOverEndTime = end),
            ),
            SizedBox(height: 10.h),
            Text(
              AppLocalizations.of(context)!.details,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
            ),
            SizedBox(height: 10.h),
            Text.rich(
              TextSpan(
                text: '\n• ${AppLocalizations.of(context)!.timeFromTheStart}'
                    '\n• ${AppLocalizations.of(context)!.fromAfterTeaBreak}'
                    '\n ${AppLocalizations.of(context)!.overtimeFromTheEndOfOffice}',
              ),
            ),
            SizedBox(height: 40.h),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(AppLocalizations.of(context)!.back),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (value) {
                      await _saveRule(
                        p1: '${selectedAMStartTime.hour.toString().padLeft(2, '0')}:${selectedAMStartTime.minute.toString().padLeft(2, '0')}',
                        p2: '${selectedAMEndTime.hour.toString().padLeft(2, '0')}:${selectedAMEndTime.minute.toString().padLeft(2, '0')}',
                        p3: '${selectedPMStartTime.hour.toString().padLeft(2, '0')}:${selectedPMStartTime.minute.toString().padLeft(2, '0')}',
                        p4: '${selectedPMEndTime.hour.toString().padLeft(2, '0')}:${selectedPMEndTime.minute.toString().padLeft(2, '0')}',
                        p5: '${selectedOverStartTime.hour.toString().padLeft(2, '0')}:${selectedOverStartTime.minute.toString().padLeft(2, '0')}',
                        p6: '${selectedOverEndTime.hour.toString().padLeft(2, '0')}:${selectedOverEndTime.minute.toString().padLeft(2, '0')}',
                      );
                      await setWorkingTime(1, selectedAMStartTime, selectedAMEndTime);
                      await setWorkingTime(2, selectedPMStartTime, selectedPMEndTime);
                      await setWorkingTime(3, selectedOverStartTime, selectedOverEndTime);
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.set),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker(
    String title,
    TimeOfDay startTime,
    TimeOfDay endTime,
    Function(TimeOfDay) onStartSelected,
    Function(TimeOfDay) onEndSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.access_time,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(
              width: 10.w,
            ),
            Text(title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                )),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(AppLocalizations.of(context)!.setInTime),
            OutlinedButton(
              onPressed: () => _showTimePicker(context, startTime, onStartSelected),
              child: Text(
                _formatTimeOfDay(startTime),
                style: TextStyle(fontSize: 16, color: Theme.of(context).primaryColor),
              ),
            ),
            Text(AppLocalizations.of(context)!.setOutTime),
            OutlinedButton(
              onPressed: () => _showTimePicker(context, endTime, onEndSelected),
              child: Text(
                _formatTimeOfDay(endTime),
                style: TextStyle(fontSize: 16, color: Theme.of(context).primaryColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
