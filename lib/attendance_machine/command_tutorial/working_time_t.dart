import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../common_function/style/dialog/dialog.dart';
import '../../default/app_bar.dart';
import '../../utility/app_style.dart';
import '../../utility/constants/colors.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../att_bt_main.dart';
import '../database/attendance_db.dart';
import '../utils/blu_constant.dart';

class WorkingTimeT extends StatefulWidget {
  const WorkingTimeT({super.key});

  @override
  State<WorkingTimeT> createState() => _WorkingTimeTState();
}

class _WorkingTimeTState extends State<WorkingTimeT> {
  TimeOfDay selectedManualStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedAMStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedAMEndTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedPMStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedPMEndTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedOverStartTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay selectedOverEndTime = const TimeOfDay(hour: 0, minute: 0);

  final Map<int, String> teamMap = {
    0: '0',
    1: '1',
    2: '2',
    3: '3',
  };

  final DatabaseHelper databaseHelper = DatabaseHelper();

  int team = 3;
  ValueNotifier<int> selectedTeam = ValueNotifier<int>(3);

  Future<void> _saveRule({String p1 = '', String p2 = '', String p3 = '', String p4 = '', String p5 = '', String p6 = ""}) async {
    final insertRule = {
      'empId': 999,
      'ruleId': '0',
      'ruleStatus': 1,
      'param1': p1,
      'param2': p2,
      'param3': p3,
      'param4': p4,
      'param5': p5,
      'param6': p6
    };

    await databaseHelper.insertOrUpdateRule(insertRule);
  }

  Future<void> setWorkingTime(int group, TimeOfDay start, TimeOfDay end) async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      List<int> setupCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x53, team];
      await characteristic.write(setupCommand);
      List<int> command = [0x1B, 0x0A, 0x02];
      switch (group) {
        case 0: // Manual
          command.addAll([0x25, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          // command = [
          //   0x1B,
          //   0x0A,
          //   0x02,
          //   0x13,
          //   0x53,
          //   convertIntToHexStringInt(end.hour),
          //   convertIntToHexStringInt(end.minute)
          // ];
          // characteristic.write(command);
          // await _saveRule(p7: '${start.hour}:${start.minute}');
          break;
        case 1: // AM
          command.addAll([0x10, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [0x1B, 0x0A, 0x02, 0x13, 0x53, convertIntToHexStringInt(end.hour), convertIntToHexStringInt(end.minute)];
          characteristic.write(command);
          // await _saveRule(
          //     p1: '${start.hour}:${start.minute}',
          //     p2: '${end.hour}:${end.minute}');
          break;

        case 2: // PM
          command.addAll([0x18, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [0x1B, 0x0A, 0x02, 0x1B, 0x53, convertIntToHexStringInt(end.hour), convertIntToHexStringInt(end.minute)];
          characteristic.write(command);
          // await _saveRule(
          //     p3: '${start.hour}:${start.minute}',
          //     p4: '${end.hour}:${end.minute}');
          break;

        case 3: // Over
          command.addAll([0x20, 0x53, convertIntToHexStringInt(start.hour), convertIntToHexStringInt(start.minute)]);
          characteristic.write(command);

          command = [0x1B, 0x0A, 0x02, 0x23, 0x53, convertIntToHexStringInt(end.hour), convertIntToHexStringInt(end.minute)];
          characteristic.write(command);
          // await _saveRule(
          //     p5: '${start.hour}:${start.minute}',
          //     p6: '${end.hour}:${end.minute}');
          break;
      }
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _showTimePicker(BuildContext context, TimeOfDay initialTime, Function(TimeOfDay) onTimeSelected) async {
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
        [0x1B, 0x0A, 0x02, 0x25, 0x41, 0x48, 0x4D],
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

      setState(() {
        selectedManualStartTime = readTimes[0] ?? const TimeOfDay(hour: 0, minute: 0);

        selectedAMStartTime = readTimes[1] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedAMEndTime = readTimes[2] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedPMStartTime = readTimes[3] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedPMEndTime = readTimes[4] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedOverStartTime = readTimes[5] ?? const TimeOfDay(hour: 0, minute: 0);
        selectedOverEndTime = readTimes[6] ?? const TimeOfDay(hour: 0, minute: 0);
      });
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  bool isLoading = true;

  @override
  void initState() {
    // TODO: implement
    call();
    super.initState();
  }

  void call() async {
    await sendAskTeamCommand();
    selectedTeam.value = team;
    await readWorkingTime();
    setState(() {
      isLoading = false;
    });
  }

  Future<void> sendAskTeamCommand() async {
    try {
      List<int> askCommand = [0x1B, 0x0A, 0x02, 0x0F, 0x41, 0x54];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(askCommand);
      List<int> response = await BluetoothConstants.characteristicForRead!.read();
      team = response[5];
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.setWorkingTime),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.selectTeam, style: bodySmall.copyWith(color: DColors.primary)),
                    //SizedBox(height: DSizes.spaceBtwItems),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(AppLocalizations.of(context)!.selectTeam,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
                      trailing: Container(
                          width: 100,
                          height: 42,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black), // Change color as needed
                            borderRadius: BorderRadius.circular(4), // Optional: Rounded corners
                          ),
                          child: DropdownButton2<int>(
                            value: team,
                            onChanged: (int? newValue) async {
                              selectedTeam.value = newValue!;
                              team = newValue;
                              setState(() {});
                            },
                            items: teamMap.entries.map((entry) {
                              return DropdownMenuItem<int>(
                                value: entry.key,
                                child: Center(
                                  child: Text(
                                    entry.value,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              );
                            }).toList(),
                            underline: const SizedBox(),
                          )),
                    ),
                    SizedBox(height: DSizes.spaceBtwItems),
                    Text(AppLocalizations.of(context)!.selectWorkingTime, style: bodySmall.copyWith(color: DColors.primary)),
                    SizedBox(height: DSizes.spaceBtwItems),
                    if (team == 0) ...[
                      _buildTimePickerSingle(
                        AppLocalizations.of(context)!.manualTeam,
                        selectedManualStartTime,
                        selectedManualStartTime,
                        (start) => setState(() => selectedManualStartTime = start),
                        (end) => setState(() => selectedManualStartTime = end),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems),
                    ],
                    if (team >= 1) ...[
                      _buildTimePicker(
                        AppLocalizations.of(context)!.oneTeam,
                        selectedAMStartTime,
                        selectedAMEndTime,
                        (start) => setState(() => selectedAMStartTime = start),
                        (end) => setState(() => selectedAMEndTime = end),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems),
                    ],
                    if (team >= 2) ...[
                      _buildTimePicker(
                        AppLocalizations.of(context)!.twoTeam,
                        selectedPMStartTime,
                        selectedPMEndTime,
                        (start) => setState(() => selectedPMStartTime = start),
                        (end) => setState(() => selectedPMEndTime = end),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems),
                    ],
                    if (team >= 3) ...[
                      _buildTimePicker(
                        AppLocalizations.of(context)!.threeTeam,
                        selectedOverStartTime,
                        selectedOverEndTime,
                        (start) => setState(() => selectedOverStartTime = start),
                        (end) => setState(() => selectedOverEndTime = end),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems),
                    ],
                    SizedBox(height: DSizes.spaceBtwItems),
                    Text(
                      AppLocalizations.of(context)!.details,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    SizedBox(height: DSizes.spaceBtwItems),
                    Text.rich(
                      TextSpan(
                        text: '${AppLocalizations.of(context)!.timeFromTheStart}\n'
                            '\n${AppLocalizations.of(context)!.fromAfterTeaBreak}\n'
                            '\n ${AppLocalizations.of(context)!.overtimeFromTheEndOfOffice}',
                      ),
                    ),
                    const SizedBox(height: DSizes.spaceBtwItems),
                  ],
                ),
              ),
            ),
      floatingActionButton: isLoading
          ? SizedBox.shrink()
          : Padding(
              padding: REdgeInsets.only(left: 32, right: 12, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PrimaryButton(
                      width: 114.w,
                      height: DSizes.buttonHeight,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      tittleText: Text(AppLocalizations.of(context)!.back)),
                  PrimaryButton(
                      width: 114.w,
                      height: DSizes.buttonHeight,
                      onPressed: () async {
                        if (team == 0) {
                          await setWorkingTime(0, selectedManualStartTime, selectedManualStartTime);
                          // DSnackBar.successSnackBar(
                          //     title: AppLocalizations.of(context)!.setSuccessfully);
                          PrimaryDialog.basicDialog(
                              context: context,
                              imageIcon: 'assets/home/congratulate.svg',
                              tittle: AppLocalizations.of(context)!.congratulations,
                              message: AppLocalizations.of(context)!.congratulationsDialog,
                              buttonTittle: AppLocalizations.of(context)!.complete,
                              onPressedDiscard: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );
                              });
                          return;
                        }
                        await _saveRule(
                          p1: team >= 1
                              ? '${selectedAMStartTime.hour.toString().padLeft(2, '0')}:${selectedAMStartTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                          p2: team >= 1
                              ? '${selectedAMEndTime.hour.toString().padLeft(2, '0')}:${selectedAMEndTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                          p3: team >= 2
                              ? '${selectedPMStartTime.hour.toString().padLeft(2, '0')}:${selectedPMStartTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                          p4: team >= 2
                              ? '${selectedPMEndTime.hour.toString().padLeft(2, '0')}:${selectedPMEndTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                          p5: team >= 3
                              ? '${selectedOverStartTime.hour.toString().padLeft(2, '0')}:${selectedOverStartTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                          p6: team >= 3
                              ? '${selectedOverEndTime.hour.toString().padLeft(2, '0')}:${selectedOverEndTime.minute.toString().padLeft(2, '0')}'
                              : '00:00',
                        );

                        if (team == 1) {
                          await setWorkingTime(1, selectedAMStartTime, selectedAMEndTime);
                          PrimaryDialog.basicDialog(
                              context: context,
                              imageIcon: 'assets/home/congratulate.svg',
                              tittle: AppLocalizations.of(context)!.congratulations,
                              message: AppLocalizations.of(context)!.congratulationsDialog,
                              buttonTittle: AppLocalizations.of(context)!.complete,
                              onPressedDiscard: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );
                              });
                          return;
                        }
                        if (team == 2) {
                          await setWorkingTime(1, selectedAMStartTime, selectedAMEndTime);
                          await setWorkingTime(2, selectedPMStartTime, selectedPMEndTime);
                          PrimaryDialog.basicDialog(
                              context: context,
                              imageIcon: 'assets/home/congratulate.svg',
                              tittle: AppLocalizations.of(context)!.congratulations,
                              message: AppLocalizations.of(context)!.congratulationsDialog,
                              buttonTittle: AppLocalizations.of(context)!.complete,
                              onPressedDiscard: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );
                              });
                          return;
                        }
                        if (team == 3) {
                          await setWorkingTime(1, selectedAMStartTime, selectedAMEndTime);
                          await setWorkingTime(2, selectedPMStartTime, selectedPMEndTime);
                          await setWorkingTime(3, selectedOverStartTime, selectedOverEndTime);
                          PrimaryDialog.basicDialog(
                              context: context,
                              imageIcon: 'assets/home/congratulate.svg',
                              tittle: AppLocalizations.of(context)!.congratulations,
                              message: AppLocalizations.of(context)!.congratulationsDialog,
                              buttonTittle: AppLocalizations.of(context)!.complete,
                              onPressedDiscard: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );
                              });
                          return;
                        }
                      },
                      tittleText: Text(AppLocalizations.of(context)!.next))
                ],
              ),
            ),
    );
  }

  Widget _buildTimePickerSingle(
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
            Icon(Icons.access_time, color: Theme.of(context).primaryColor),
            SizedBox(width: 4),
            Text(title,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('', style: Theme.of(context).textTheme.bodyLarge),
            InkWell(
              onTap: () => _showTimePicker(context, startTime, onStartSelected),
              child: Container(
                  width: 100,
                  height: 42,
                  decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.all(Radius.circular(4))),
                  child: Center(child: Text(_formatTimeOfDay(startTime), style: Theme.of(context).textTheme.bodyLarge))),
            ),
          ],
        ),
      ],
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
            Icon(Icons.access_time, color: Theme.of(context).primaryColor),
            SizedBox(width: 4),
            Text(title,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.setInTime, style: Theme.of(context).textTheme.bodyLarge),
            InkWell(
              onTap: () => _showTimePicker(context, startTime, onStartSelected),
              child: Container(
                  width: 100,
                  height: 42,
                  decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.all(Radius.circular(4))),
                  child: Center(child: Text(_formatTimeOfDay(startTime), style: Theme.of(context).textTheme.bodyLarge))),
            ),
          ],
        ),
        SizedBox(height: DSizes.spaceBtwItems),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.setOutTime, style: Theme.of(context).textTheme.bodyLarge),
            InkWell(
              onTap: () => _showTimePicker(context, endTime, onEndSelected),
              child: Container(
                  width: 100,
                  height: 42,
                  decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.all(Radius.circular(4))),
                  child: Center(child: Text(_formatTimeOfDay(endTime), style: Theme.of(context).textTheme.bodyLarge))),
            ),
          ],
        )
      ],
    );
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
