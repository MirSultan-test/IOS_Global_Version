import 'package:com.grozziie.printer/attendance_machine/att_bt_main.dart';
import 'package:com.grozziie.printer/attendance_machine/command_tutorial/time_and_date_t.dart';
import 'package:com.grozziie.printer/attendance_machine/command_tutorial/working_time_t.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../utility/constants/colors.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';

class SetupPeriodT extends StatefulWidget {
  const SetupPeriodT({super.key});

  @override
  State<SetupPeriodT> createState() => _SetupPeriodTState();
}

class _SetupPeriodTState extends State<SetupPeriodT> {
  int? _selectedRadio;
  int? _monthlyStartDay;
  int? _biweeklyStartDay;
  List<int>? _biweeklyDates;
  int? _selectedBiweeklyDate;
  int? _weeklyStartDay;
  DateTime? _lastPointDate;
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  int _day = DateTime.now().day;
  late Map<int, List<int>> periodCommands = {};
  final ValueNotifier<int?> _weeklyStartDayValueChange =
  ValueNotifier<int?>(null);
  bool _isFlexibleSchedule = false;

  @override
  void initState() {
    super.initState();
    call();
  }

  void call() async {
    await readSetupPeriod();
    _calculateBiweeklyDates();
    _initializePeriodCommands();
  }

  @override
  void dispose() {
    _selectedRadio = null;
    _monthlyStartDay = null;
    _biweeklyStartDay = null;
    _biweeklyDates = null;
    _selectedBiweeklyDate = null;
    _weeklyStartDay = null;
    _lastPointDate = null;
    periodCommands.clear();
    super.dispose();
  }

  void _initializePeriodCommands() {
    periodCommands = {
      1: [
        0x1B,
        0x0A,
        0x02,
        0x0B,
        0x53,
        convertIntToHexStringInt(_year % 100),
        convertIntToHexStringInt(_month),
        convertIntToHexStringInt(_day),
        0x00
      ],
      2: [
        0x1B,
        0x0A,
        0x02,
        0x0B,
        0x53,
        convertIntToHexStringInt(_year % 100),
        convertIntToHexStringInt(_month),
        convertIntToHexStringInt(_monthlyStartDay ?? 1),
        0x01
      ],
      3: [
        0x1B,
        0x0A,
        0x02,
        0x0B,
        0x53,
        convertIntToHexStringInt(_year % 100),
        convertIntToHexStringInt(_month),
        convertIntToHexStringInt(_day),
        0x02
      ],
      4: [
        0x1B,
        0x0A,
        0x02,
        0x0B,
        0x53,
        convertIntToHexStringInt(_year % 100),
        convertIntToHexStringInt(_month),
        convertIntToHexStringInt(_selectedBiweeklyDate ?? 1),
        0x03
      ],
      5: [
        0x1B,
        0x0A,
        0x02,
        0x0B,
        0x53,
        convertIntToHexStringInt(_year % 100),
        convertIntToHexStringInt(_month),
        convertIntToHexStringInt(_lastPointDate?.day ?? 1),
        0x04
      ],
      6: [
        // 0x1B,
        // 0x0A,
        // 0x02,
        // 0x0B,
        // 0x53,
        // convertIntToHexStringInt(_year % 100),
        // convertIntToHexStringInt(_month),
        // convertIntToHexStringInt(_lastPointDate?.day ?? 1),
        // 0x04
        0x1B, 0x0A, 0x02, 0x0F, 0x53, 0x00
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.payPeriod),
      body: Padding(
        padding: EdgeInsets.all(10.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodRadioTile(1, l10n.normalMonth, null),
            _buildPeriodRadioTile(2, l10n.monthly, _showMonthlyDialog),
            _buildPeriodRadioTile(3, l10n.semiMonthly, null),
            _buildPeriodRadioTile(4, l10n.biWeekly, _showBiweeklyDialog),
            _buildPeriodRadioTile(5, l10n.weekly, _showWeeklyDialog),
            _buildPeriodRadioTile(6, l10n.flexibleWorkSchedule, null),
            // Existing details and description widgets...
            SizedBox(height: 20.h),
            Padding(
              padding: REdgeInsets.symmetric(horizontal: 15),
              child: Text(
                AppLocalizations.of(context)!.details,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: REdgeInsets.symmetric(horizontal: 15),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: '\n• '),
                    TextSpan(
                      text: AppLocalizations.of(context)!.periodD1,
                    ),
                    const TextSpan(text: '\n\n• '),
                    TextSpan(
                      text: AppLocalizations.of(context)!.periodD2,
                    ),
                    const TextSpan(text: '\n\n• '),
                    TextSpan(
                      text: AppLocalizations.of(context)!.periodD3,
                    ),
                  ],
                ),
              ),
            ),
            ],
          ),
        ),

      floatingActionButton: Padding(
        padding: REdgeInsets.only(left: 32, right: 12, bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PrimaryButton(
                width: 114.w,
                height: DSizes.buttonHeight,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TimeDateSetupT(),
                    ),
                  );
                },
                tittleText: Text(AppLocalizations.of(context)!.back)),
            PrimaryButton(
                width: 114.w,
                height: DSizes.buttonHeight,
                onPressed: () =>
                    setSetupPeriod(periodCommands[_selectedRadio!]!),
                tittleText: Text(AppLocalizations.of(context)!.next))
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodRadioTile(int value, String title, VoidCallback? onDialogTrigger) {
    String? periodInfo;
    final l10n = AppLocalizations.of(context)!;

    // Special handling for flexible schedule
    if (value == 6) {
      return ListTile(
        title: Text(title),
        leading: Radio<int>(
          value: value,
          groupValue: _selectedRadio,
          activeColor: Theme.of(context).primaryColor,
          onChanged: (selectedValue) async {
            if (selectedValue == 6) {
              await _handleFlexibleSchedule(true);
            } else {
              await _handleFlexibleSchedule(false);
            }
          },
        ),
      );
    }

    if (_selectedRadio == value) {
      if (title == l10n.monthly) {
        periodInfo = _monthlyStartDay.toString();
      } else if (title == l10n.biWeekly) {
        periodInfo = _getLocalizedDayName(_biweeklyStartDay, l10n) +
            (_selectedBiweeklyDate != null ? ' ($_selectedBiweeklyDate)' : '');
      } else if (title == l10n.weekly) {
        periodInfo = _getLocalizedDayName(_weeklyStartDay, l10n);
        _weeklyStartDayValueChange.value = _weeklyStartDay;
      }
    }

    return GestureDetector(
      onTap: () {
        if (_isFlexibleSchedule) {
          _handleFlexibleSchedule(false);
        }
        if (onDialogTrigger != null) onDialogTrigger();
      },
      child: ListTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            if (periodInfo != null)
              Text(
                periodInfo,
                style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold),
              ),
          ],
        ),
        leading: Radio<int>(
          value: value,
          groupValue: _selectedRadio,
          activeColor: Theme.of(context).primaryColor,
          onChanged: (selectedValue) async {
            if (_isFlexibleSchedule) {
              await _handleFlexibleSchedule(false);
            }
            setState(() {
              _selectedRadio = selectedValue;
              _initializePeriodCommands();
              if (onDialogTrigger != null) {
                onDialogTrigger();
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _handleFlexibleSchedule(bool isSelected) async {
    final prefs = await SharedPreferences.getInstance();

    if (isSelected) {
      // Save to preferences when flexible schedule is selected
      await prefs.setBool('isFlexibleSchedule', true);

      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x0F, 0x53, 0x00];

      var characteristic =
      await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(commandBytes);

      setState(() {
        _isFlexibleSchedule = true;
        _selectedRadio = 6;
      });
    } else {
      // Remove from preferences when unchecked
      await prefs.remove('isFlexibleSchedule');
      setState(() {
        _isFlexibleSchedule = false;
        //_selectedRadio = null;
      });
      // Read machine data after removing flexible schedule
      await readSetupPeriod();
    }
  }

  void _showMonthlyDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          l10n.monthlyStartDay,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).primaryColor),
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(5),
                child: Text(
                  l10n.selectStartDayOfMonth,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ),
              SizedBox(
                width: 300.w,
                height: 364.h,
                child: TableCalendar(
                  firstDay:
                  DateTime(DateTime.now().year, DateTime.now().month, 1),
                  lastDay: DateTime(
                      DateTime.now().year, DateTime.now().month + 1, 0),
                  daysOfWeekVisible: false,
                  headerVisible: false,
                  pageJumpingEnabled: false,
                  focusedDay: DateTime.now(),
                  selectedDayPredicate: (day) => day.day == _monthlyStartDay,
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _monthlyStartDay = selectedDay.day;
                      _initializePeriodCommands();
                    });
                  },
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: DColors.primary
                          .withOpacity(0.8), // Change to your preferred color
                      shape: BoxShape.circle, // Circular highlight
                    ),
                    selectedTextStyle: TextStyle(
                      color: Colors.white, // Text color for selected day
                      fontWeight: FontWeight.bold,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.grey.shade300, // Today's background color
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: TextStyle(
                      color: Colors.black, // Text color for today's date
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  calendarBuilders: CalendarBuilders(
                    todayBuilder: (context, date, _) {
                      return Center(
                        child: Text(
                          '${date.day}',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Flexible(
                  child: CancelButton(
                    height: DSizes.buttonHeight,
                    tittle: l10n.cancel,
                  )),
              SizedBox(
                width: DSizes.spaceBtwItems,
              ),

              //SizedBox(DSizes.spaceBtwItems),
              Flexible(
                child: PrimaryButton(
                    height: DSizes.buttonHeight,
                    onPressed: () {
                      _selectedRadio = 2;
                      Navigator.of(context).pop();
                      setState(() {});
                    },
                    tittleText: Text(l10n.oK)),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _showBiweeklyDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Center(
          child: Text(l10n.biweeklySetup,
              style: Theme.of(context).textTheme.titleSmall),
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Text(l10n.selectStartDayOfWeek,
                      style: Theme.of(context).textTheme.bodyLarge)),
              DropdownButton<int>(
                hint: Text(l10n.selectDays,
                    style: Theme.of(context).textTheme.bodyLarge),
                isExpanded: true,
                value: _biweeklyStartDay, // Bind the selected value here
                items: _getLocalizedDaysList(l10n)
                    .asMap()
                    .entries
                    .map((entry) => DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value,
                      style: Theme.of(context).textTheme.bodyLarge),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _biweeklyStartDay = value;
                    _calculateBiweeklyDates();
                    _selectedBiweeklyDate = _biweeklyDates!.first;
                    _selectedRadio = 4;
                  });
                },
              ),
              if (_biweeklyDates != null && _biweeklyDates!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: DropdownButton<int>(
                    hint: Text(_selectedBiweeklyDate.toString(),
                        style: Theme.of(context).textTheme.bodyLarge),
                    isExpanded: true,
                    value:
                    _selectedBiweeklyDate, // Bind the selected value here
                    items: _biweeklyDates!
                        .map((date) => DropdownMenuItem<int>(
                      value: date,
                      child: Text('$date',
                          style: Theme.of(context).textTheme.bodyLarge),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBiweeklyDate = value;
                        _initializePeriodCommands();
                      });
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    l10n.noAvailableDateForSelectedDay,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Flexible(
                  child: CancelButton(
                    height: DSizes.buttonHeight,
                    tittle: l10n.cancel,
                  )),
              SizedBox(
                width: DSizes.spaceBtwItems,
              ),
              Flexible(
                child: PrimaryButton(
                    height: DSizes.buttonHeight,
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() {
                        _selectedRadio = 4;
                      });
                    },
                    tittleText: Text(l10n.oK)),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _showWeeklyDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          l10n.weeklyStartDay,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text(
                  l10n.selectStartDayOfWeek,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ),
              DropdownButton2<int>(
                value: _weeklyStartDay,
                hint: Text(l10n.selectDays),
                isExpanded: true,

                style: const TextStyle(fontSize: 16),
                items: _getLocalizedDaysList(l10n)
                    .asMap()
                    .entries
                    .map((entry) => DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    style: const TextStyle(color: Colors.black),
                  ),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _weeklyStartDay = value;
                    _weeklyStartDayValueChange.value = value;
                    _selectedRadio = 5;
                    _calculateLastPointDate();
                    _initializePeriodCommands();
                  });
                },
                //valueListenable: _weeklyStartDayValueChange,
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Flexible(
                  child: CancelButton(
                    height: DSizes.buttonHeight,
                    tittle: l10n.cancel,
                  )),
              SizedBox(
                width: DSizes.spaceBtwItems,
              ),
              Flexible(
                child: PrimaryButton(
                    height: DSizes.buttonHeight,
                    onPressed: () {
                      _selectedRadio = 5;
                      Navigator.of(context).pop();
                      setState(() {});
                    },
                    tittleText: Text(l10n.oK)),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _calculateBiweeklyDates() {
    if (_biweeklyStartDay == null) return;

    DateTime now = DateTime.now();
    List<int> biweeklyDates = [];

    int targetDayOfWeek = _biweeklyStartDay! + 1;

    DateTime lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      DateTime checkDate = DateTime(now.year, now.month, day);
      if (checkDate.weekday == targetDayOfWeek) {
        biweeklyDates.add(day);
      }
    }

    setState(() {
      _biweeklyDates = biweeklyDates;
    });
  }

  void _calculateLastPointDate() {
    DateTime now = DateTime.now();
    DateTime lastPointDate;

    if (now.weekday > (_weeklyStartDay! + 1)) {
      lastPointDate =
          now.subtract(Duration(days: now.weekday - (_weeklyStartDay! + 1)));
    } else {
      lastPointDate = now
          .subtract(Duration(days: 7 + now.weekday - (_weeklyStartDay! + 1)));
    }

    setState(() {
      _lastPointDate = lastPointDate;
    });
  }

  void setSetupPeriod(List<int> commandBytes) async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedRadio == 6) {
      await _handleFlexibleSchedule(true);
      DSnackBar.successSnackBar(title: l10n.setSuccessfully);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const WorkingTimeT(),
        ),
      );
      return;
    }
    try {
      var characteristic =
      await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(commandBytes);
      DSnackBar.successSnackBar(title: l10n.setSuccessfully);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const WorkingTimeT(),
        ),
      );
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
    }
  }

  Future<void> readSetupPeriod() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x02, 0x0B, 0x41, 0x59, 0x4D, 0x44, 0x50];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      int year = 2000 + convertGetValueToint(value[5]);
      int month = convertGetValueToint(value[6]);
      int day = convertGetValueToint(value[7]);
      int period = value[8];

      _monthlyStartDay = day;
      _selectedBiweeklyDate = day;

      DateTime date = DateTime(year, month, day);
      int weekDay = date.weekday;

      _biweeklyStartDay = (weekDay == 7) ? 6 : weekDay - 1;
      _weeklyStartDay = (weekDay == 7) ? 6 : weekDay - 1;

      print('period $period');

      switch (period) {
        case 0:
          _selectedRadio = 1;
          break;
        case 1:
          _selectedRadio = 2;
          break;
        case 2:
          _selectedRadio = 3;
          break;
        case 3:
          _selectedRadio = 4;
          break;
        case 4:
          _selectedRadio = 5;
          break;
        default:
          _selectedRadio = 6;
          break;
      }

      setState(() {});
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  // Helper method to get localized day names
  List<String> _getLocalizedDaysList(AppLocalizations l10n) {
    return [
      l10n.monday,
      l10n.tuesday,
      l10n.wednesday,
      l10n.thursday,
      l10n.friday,
      l10n.saturday,
      l10n.sunday,
    ];
  }

  String _getLocalizedDayName(int? dayIndex, AppLocalizations l10n) {
    if (dayIndex == null) return '';
    final days = _getLocalizedDaysList(l10n);
    return days[dayIndex];
  }
}
