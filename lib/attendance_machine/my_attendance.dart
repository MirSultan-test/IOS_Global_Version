import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/scan_function/result.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:jiffy/jiffy.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import '../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'add_time_card.dart';
import 'calculation/attendance_display_page.dart';
import 'database/attendance_db.dart';

class MyAttendance extends StatefulWidget {
  static const String routeName = '/myAttendance';

  final List<Uint8List> imageBytes;

  //final String rawData;
  final String month;
  final int empID;

  const MyAttendance(
      {super.key,
      required this.imageBytes,
      required this.month,
      required this.empID});

  @override
  State<MyAttendance> createState() => _MyAttendanceState();
}

class _MyAttendanceState extends State<MyAttendance> {
  static const platformAndroid =
      MethodChannel('com.github.Arifuljava:GrozziieBlutoothSDk:v1.0.1');
  static const platformIos =
      MethodChannel('com.fluttertonative/navigateToCameraSDK');

  String greeting = '';
  List<Uint8List> bitmaps = [];
  String payPeriod = 'monthly';
  final DatabaseHelper databaseHelper = DatabaseHelper();
  List<Uint8List>? bitmapImage;
  bool isLoading = false;

  Jiffy currentMonth = Jiffy.now();
  late DateTime startDate;
  late DateTime endDate;
  List<List<String>> valuesList = [];
  Map<String, dynamic>? employeeData;
  int nextWeekID = 0;
  int nextSemiID = 0;
  double fixedWorkingWeek = 1;
  String weekStartDay = 'Sunday';

  Map<String, int> confidenceMap = {};

  final ValueNotifier<List<List<String>>> valuesNotifier =
      ValueNotifier<List<List<String>>>([]);

  @override
  void initState() {
    super.initState();

    int initialMonthNumber = _convertMonthNameToNumber(widget.month);
    currentMonth = Jiffy.parseFromDateTime(
        DateTime(DateTime.now().year, initialMonthNumber, 1));
    startDate = DateTime(currentMonth.year, currentMonth.month, 1);
    endDate = DateTime(currentMonth.year, currentMonth.month, 31);
    callFunction();
  }

  Future<void> callFunction() async {
    await scanTextResult(widget.imageBytes);
    await _loadAttendanceData();
    await _loadEmployees();

    setState(() {});
  }

  Future<void> scanTextResult(List<Uint8List> images) async {
    try {
      List<String> timeList =
          await databaseHelper.getParamsForId0(widget.empID);

      // Fill trailing '00:00' values based on the last valid time
      int lastValidIndex = timeList.lastIndexWhere((t) => t != '00:00');

      if (lastValidIndex != -1 && lastValidIndex < timeList.length - 1) {
        DateTime baseTime = DateFormat.Hm().parse(timeList[lastValidIndex]);
        for (int i = lastValidIndex + 1; i < timeList.length; i++) {
          baseTime = baseTime.add(const Duration(hours: 2));
          timeList[i] = DateFormat.Hm().format(baseTime);
        }
      }

      print(timeList.toString());

      var platform = Platform.isAndroid ? platformAndroid : platformIos;

      final response =
          await platform.invokeMethod('attendencemachineAndroidSDK', {
        'images': images,
        'timeList': timeList,
      });

      if (response is List<dynamic>) {
        greeting = response.join(', ');
        greetingAgain += greeting;
        if (greeting.isEmpty) {}
      }
    } on PlatformException catch (e) {
      greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;

      print('Failed to invoke method: ${e.message}');
    } catch (e) {
      greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;

      print('Error in scanTextResult: $e');
    }
  }

  Future<void> _loadAttendanceData() async {
    valuesList = _parseRawData(greetingAgain);

    startDate = DateTime(currentMonth.year, currentMonth.month, 1);
    endDate = DateTime(currentMonth.year, currentMonth.month, 31);

    _updateValuesListForMonth(currentMonth.year, currentMonth.month);
    greetingAgain = '';
  }

  Future<void> _saveAttendanceData() async {
    final DatabaseHelper dbHelper = DatabaseHelper();
    final year = currentMonth.year;

    // Get the existing attendance data for the current month and year
    List<Map<String, dynamic>> existingAttendanceData = await dbHelper
        .getAttendanceByMonth(widget.empID, year, currentMonth.month);

    DateTime? startDate;
    DateTime? endDate;

    if (payPeriod == 'weekly') {
      // Determine the start of the first week in the current month
      DateTime firstDayOfMonth = DateTime(year, currentMonth.month, 1);
      DateTime currentWeekStart =
          _getWeekStartDate(firstDayOfMonth, weekStartDay);

      bool foundValidDate = false;

      while (currentWeekStart.month == currentMonth.month) {
        // Calculate the end of the current week
        DateTime currentWeekEnd = currentWeekStart.add(const Duration(days: 6));

        // Ensure we don't go past the last day of the current month
        if (currentWeekEnd.month != currentMonth.month) {
          currentWeekEnd = DateTime(
              year, currentMonth.month + 1, 0); // Last day of the current month
        }

        // Iterate over each row in the valuesList to find any valid data within this week
        for (var row in valuesList) {
          String dateStr = row[0];
          DateTime currentDate =
              DateTime(year, currentMonth.month, int.parse(dateStr));

          // Check if the current date is within the current week
          if (currentDate.isAfter(
                  currentWeekStart.subtract(const Duration(days: 1))) &&
              currentDate
                  .isBefore(currentWeekEnd.add(const Duration(days: 1)))) {
            bool isValid = row.sublist(1).any((time) => time != '00:00');

            if (isValid) {
              // If valid data is found, use this week's start date
              startDate = currentWeekStart;
              print('Valid date found in week starting from: $startDate');
              foundValidDate = true;
              break; // Exit the loop once a valid week is found
            }
          }
        }

        if (foundValidDate) {
          break; // Exit the outer loop if a valid week is found
        }

        // Move to the next week
        currentWeekStart = currentWeekStart.add(Duration(days: 7));
      }

      // If no valid data is found, handle it accordingly (optional)
      if (!foundValidDate) {
        return;
      }

      // Calculate the end date based on the found valid week's start date and fixedWorkingWeek
      endDate =
          startDate!.add(Duration(days: (fixedWorkingWeek * 7).toInt() - 1));

      // Adjust end date if it crosses into the next month
      if (endDate.month != currentMonth.month) {
        // End date crosses into the next month
        int daysInNextMonth =
            (endDate.day - DateTime(year, currentMonth.month + 1, 0).day).abs();
        endDate = DateTime(year, currentMonth.month + 1, daysInNextMonth);
      }
    } else if (payPeriod == 'semiMonthly') {
      // Initial start date and end date for the first half of the month
      startDate = DateTime(year, currentMonth.month, 1);
      endDate = DateTime(year, currentMonth.month, fixedWorkingWeek.toInt());

      for (var row in valuesList) {
        bool hasValidTime = row.sublist(1).any((time) => time != '00:00');

        if (hasValidTime) {
          int day = int.parse(row[0]); // Extract the day from the row

          if (day > fixedWorkingWeek) {
            startDate = DateTime(
                year, currentMonth.month, fixedWorkingWeek.toInt() + 1);
            endDate = (currentMonth.month == 12)
                ? DateTime(
                    year + 1, 1, 0) // For December, move to the next year
                : DateTime(year, currentMonth.month + 1,
                    0); // Last day of the current month
          }
          break;
        }
      }
    } else {
      startDate = DateTime(year, currentMonth.month, 1);
      endDate = (currentMonth.month == 12)
          ? DateTime(year + 1, 1, 0) // For December, move to the next year
          : DateTime(
              year, currentMonth.month + 1, 0); // Last day of the current month
    }

    // Create a set to store the existing dates
    Set<String> existingDates =
        existingAttendanceData.map((row) => row['date'] as String).toSet();

    // Function to generate the attendance data map
    Map<String, dynamic> generateAttendanceData(
        String date, List<String> times, String? weekID, String? semiID) {
      return {
        'empId': widget.empID,
        'date': date,
        'in1': times[0],
        'out1': times[1],
        'in2': times[2],
        'out2': times[3],
        'in3': times[4],
        'out3': times[5],
        if (weekID != null) 'weekID': weekID,
        if (semiID != null) 'week': semiID,
      };
    }

    // Process attendance data from the earliest valid date
    for (var row in valuesList) {
      String dateStr =
          '$year-${currentMonth.month.toString().padLeft(2, '0')}-${row[0]}';
      DateTime currentDate = DateTime.parse(dateStr);

      if (currentDate.isBefore(startDate!) || currentDate.isAfter(endDate!)) {
        continue;
      }

      List<String> times = row.sublist(1).map((time) {
        String cleanedTime = time.replaceAll(RegExp(r'[^\d:]'), '');
        return _isValidTime(cleanedTime) ? cleanedTime : '00:00';
      }).toList();

      while (times.length < 6) {
        times.add('00:00');
      }

      if (existingDates.contains(dateStr)) {
        // Update the existing attendance data
        await dbHelper.updateAttendance(widget.empID, dateStr, times);
      } else {
        Map<String, dynamic> attendanceData = generateAttendanceData(
            dateStr,
            times,
            payPeriod == 'weekly' ? nextWeekID.toString() : null,
            payPeriod == 'semiMonthly' ? nextSemiID.toString() : null);
        await dbHelper.insertAttendance(attendanceData);
      }
    }
  }

  bool _isValidTime(String time) {
    // Regular expression to match a valid time in 24-hour format (tggHgH:MM)
    final timeRegex = RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');
    return timeRegex.hasMatch(time);
  }

  List<List<String>> _parseRawData(String rawData) {
    rawData =
        rawData.replaceAll(RegExp(r'[\[\]]'), ''); // Remove brackets if present
    List<String> entries = rawData.split(', ');

    Map<String, List<String>> groupedByDate = {};

    for (String entry in entries) {
      final confidenceMatch = RegExp(r'\((\d+)%\)').firstMatch(entry);
      final confidence =
          confidenceMatch != null ? int.parse(confidenceMatch.group(1)!) : 50;

      // Extract date and time
      String date = entry.substring(0, 2);
      String time = entry.substring(2, 7);

      // Add confidence to map
      confidenceMap['$date$time'] = confidence;

      // Group entries by date
      if (!groupedByDate.containsKey(date)) {
        groupedByDate[date] = [];
      }
      groupedByDate[date]!.add(time);
    }

    return _generateValuesList(groupedByDate);
  }

  void _updateValuesListForMonth(int year, int month) {
    int daysInMonth = DateTime(year, month + 1, 0).day;

    if (valuesList.length > daysInMonth) {
      valuesList = valuesList.sublist(0, daysInMonth);
    } else {
      for (int i = valuesList.length + 1; i <= daysInMonth; i++) {
        valuesList.add([
          i.toString().padLeft(2, '0'),
          '00:00',
          '00:00',
          '00:00',
          '00:00',
          '00:00',
          '00:00'
        ]);
      }
    }

    valuesNotifier.value = valuesList;
  }

  List<List<String>> _generateValuesList(
      Map<String, List<String>> groupedByDate) {
    List<List<String>> tempList = [];
    for (int i = 1; i <= 31; i++) {
      String date = i.toString().padLeft(2, '0');
      List<String> times = List.from(groupedByDate[date] ?? []);

      // Replace all instances of '9999(' with '00:00'
      for (int j = 0; j < times.length; j++) {
        if (times[j].contains('9999(') || times[j].contains('8888(')) {
          times[j] = '00:00';
        }
      }

      while (times.length < 6) {
        times.add('00:00');
      }
      times = times.sublist(0, 6); // Ensure exactly 6 time entries
      tempList.add([date, ...times]);
    }
    return tempList;
  }

  Future<String> getLastWeekID(int empId) async {
    final List<String> weekIDs = await databaseHelper.getDistinctWeekIDs(empId);
    if (weekIDs.isEmpty) return '0';
    return weekIDs.last;
  }

  Future<String> getLastSemiID(int empId) async {
    final List<String> semiIDs = await databaseHelper.getDistinctSemiIDs(empId);
    if (semiIDs.isEmpty) return '0';
    return semiIDs.last;
  }

  Future<void> _loadEmployees() async {
    employeeData = await databaseHelper.getEmployeeById(widget.empID);

    String lastWeekID = await getLastWeekID(widget.empID);
    nextWeekID = int.tryParse(lastWeekID) ?? 0;
    nextWeekID++;

    // Get the last week ID and calculate the next week ID
    String lastSemiID = await getLastSemiID(widget.empID);
    nextSemiID = int.tryParse(lastSemiID) ?? 0;
    nextSemiID++;

    if (employeeData != null) {
      payPeriod = employeeData!['payPeriod'] ?? 'monthly';
      fixedWorkingWeek =
          double.tryParse(employeeData!['hourlyRate'] ?? '') ?? 1;
      weekStartDay = employeeData!['leave'] ?? 'Sunday';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AddTimeCard(),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.myAttendance),
        body: valuesList.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildRow(
                        title:
                            '${AppLocalizations.of(context)!.employeeName} : ',
                        value: '${employeeData!['name']}',
                        titleStyle: TextStyle(
                            fontSize: 22,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2),
                        valueStyle: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2),
                      ),
                      const SizedBox(height: 10),
                      _buildRow(
                        title: '${AppLocalizations.of(context)!.employeeID} : ',
                        value: '${employeeData!['employeeId']}',
                        titleStyle: TextStyle(
                            fontSize: 22,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2),
                        valueStyle: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(Icons.calendar_today),
                          const SizedBox(width: 10),
                          Text(
                            "${DateFormat('dd MMM yy', Localizations.localeOf(context).toString()).format(startDate)} - ${DateFormat('dd MMM yy', Localizations.localeOf(context).toString()).format(endDate)}",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor),
                          )
                        ],
                      ),
                      SizedBox(height: 10.h),
                      // Conditional Navigation
                      employeeData!['payPeriod'] == 'weekly'
                          ? Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.05),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildNavButton(
                                      Icons.arrow_back_ios_new, () {}),
                                  Expanded(
                                    child: ListTile(
                                      title: Center(
                                        child: Text(
                                          "${AppLocalizations.of(context)!.group}${nextWeekID.toString()}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .primaryColor),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _buildNavButton(
                                      Icons.arrow_forward_ios, () {}),
                                ],
                              ),
                            )
                          : employeeData!['payPeriod'] == 'semiMonthly'
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildNavButton(
                                          Icons.arrow_back_ios_new, () {}),
                                      Expanded(
                                        child: ListTile(
                                          title: Center(
                                            child: Text(
                                              "${AppLocalizations.of(context)!.group}${nextSemiID.toString()}",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Theme.of(context)
                                                      .primaryColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                      _buildNavButton(
                                          Icons.arrow_forward_ios, () {}),
                                    ],
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildNavButton(Icons.arrow_back_ios_new,
                                          () {
                                        // setState(() {
                                        //   currentMonth = currentMonth.subtract(months: 1);
                                        //   startDate = DateTime(currentMonth.year, currentMonth.month, 1);
                                        //   endDate = DateTime(currentMonth.year, currentMonth.month + 1)
                                        //       .subtract(const Duration(days: 1));
                                        //   _updateValuesListForMonth(currentMonth.year, currentMonth.month);
                                        // });
                                      }),
                                      Expanded(
                                        child: ListTile(
                                          title: Center(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children:
                                                  List.generate(3, (index) {
                                                int monthIndex =
                                                    currentMonth.month -
                                                        1 +
                                                        index;
                                                DateTime monthDate = DateTime(
                                                    currentMonth.year,
                                                    monthIndex + 1,
                                                    1);
                                                String monthName = DateFormat(
                                                        'MMMM',
                                                        Localizations.localeOf(
                                                                context)
                                                            .toString())
                                                    .format(monthDate);
                                                return Text(
                                                  monthName,
                                                  style: TextStyle(
                                                    fontWeight: monthName ==
                                                            DateFormat(
                                                                    'MMMM',
                                                                    Localizations.localeOf(
                                                                            context)
                                                                        .toString())
                                                                .format(
                                                                    currentMonth
                                                                        .dateTime)
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                        ),
                                      ),
                                      _buildNavButton(Icons.arrow_forward_ios,
                                          () {
                                        // setState(() {
                                        //   currentMonth = currentMonth.add(months: 1);
                                        //   startDate = DateTime(currentMonth.year, currentMonth.month, 1);
                                        //   endDate = DateTime(currentMonth.year, currentMonth.month + 1)
                                        //       .subtract(const Duration(days: 1));
                                        //   _updateValuesListForMonth(currentMonth.year, currentMonth.month);
                                        // });
                                      }),
                                    ],
                                  ),
                                ),

                      SizedBox(height: 10.h),
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const Text(
                            '          ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.inTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.outTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.inTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.outTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.inTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                          Text(
                            AppLocalizations.of(context)!.outTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            softWrap: true,
                          ),
                        ],
                      ),

                      SizedBox(
                        height: MediaQuery.of(context).size.height / 1.8,
                        child: ValueListenableBuilder<List<List<String>>>(
                          valueListenable: valuesNotifier,
                          builder: (context, valuesList, child) {
                            return ListView.builder(
                              itemCount: valuesList.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  horizontalTitleGap: 0.0,
                                  dense: true,
                                  title: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: Colors.grey,
                                        width: 0.4.w,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: List.generate(
                                        valuesList[index].length * 2 - 1,
                                        (i) {
                                          if (i.isEven) {
                                            final colIndex = i ~/ 2;
                                            if (i == 0) {
                                              return Expanded(
                                                flex: 4, // Adjust flex here
                                                child: Container(
                                                  padding: EdgeInsets.all(5.sp),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                    borderRadius:
                                                        BorderRadius.only(
                                                      bottomLeft:
                                                          Radius.circular(8.r),
                                                      topLeft:
                                                          Radius.circular(8.r),
                                                    ),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      payPeriod == 'weekly' ||
                                                              payPeriod ==
                                                                  'semiMonthly'
                                                          ? Text(
                                                              DateFormat(
                                                                      'dd/M',
                                                                      Localizations.localeOf(
                                                                              context)
                                                                          .toString())
                                                                  .format(
                                                                DateTime(
                                                                  currentMonth
                                                                      .year,
                                                                  currentMonth
                                                                      .month,
                                                                  int.parse(valuesList[
                                                                          index]
                                                                      [
                                                                      colIndex]),
                                                                ),
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 14.sp,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            )
                                                          : Text(
                                                              DateFormat(
                                                                      'dd',
                                                                      Localizations.localeOf(
                                                                              context)
                                                                          .toString())
                                                                  .format(
                                                                DateTime(
                                                                  currentMonth
                                                                      .year,
                                                                  currentMonth
                                                                      .month,
                                                                  int.parse(valuesList[
                                                                          index]
                                                                      [
                                                                      colIndex]),
                                                                ),
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 14.sp,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                      Text(
                                                        DateFormat(
                                                                'EEE',
                                                                Localizations
                                                                        .localeOf(
                                                                            context)
                                                                    .toString())
                                                            .format(
                                                          DateTime(
                                                            currentMonth.year,
                                                            currentMonth.month,
                                                            int.parse(
                                                                valuesList[
                                                                        index]
                                                                    [colIndex]),
                                                          ),
                                                        ),
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            } else {
                                              final time =
                                                  valuesList[index][colIndex];
                                              final date = valuesList[index][0];
                                              final confidence =
                                                  confidenceMap['$date$time'] ??
                                                      100;
                                              return Expanded(
                                                flex: 3, // Adjust flex here
                                                child: GestureDetector(
                                                  onTap: () async {
                                                    await _showTimePickerDialog(
                                                        index, colIndex);
                                                  },
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        time,
                                                        style: TextStyle(
                                                          fontSize: 11.sp,
                                                          color:
                                                              Theme.of(context)
                                                                  .primaryColor,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      if (confidence == 80)
                                                        Icon(
                                                          Icons.error,
                                                          color: Colors.red,
                                                          size: 12.sp,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }
                                          } else {
                                            return Text(
                                              "|",
                                              style: TextStyle(
                                                fontSize: 20.sp,
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.3),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
          child: ElevatedButton(
            onPressed: () async {
              await _saveAttendanceData();
              DSnackBar.successSnackBar(
                  title: AppLocalizations.of(context)!.dataSavedSuccessfully);

              Navigator.pop(context);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => AttendanceDisplayPage(
                    empID: widget.empID,
                    month: widget.month,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
            ),
            child: Text(
              AppLocalizations.of(context)!.saveData,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showTimePickerDialog(int rowIndex, int colIndex) async {
    TimeOfDay initialTime = TimeOfDay.now();
    String currentTime = valuesNotifier.value[rowIndex][colIndex];

    if (currentTime.isNotEmpty) {
      List<String> parts = currentTime.split(':');
      try {
        initialTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      } catch (e) {
        // If parsing fails, set initial time to 12:00
        initialTime = const TimeOfDay(hour: 12, minute: 0);
      }
    }

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? Container(),
        );
      },
    );

    if (picked != null) {
      final formattedTime = _formatTimeOfDay(picked);
      valuesList[rowIndex][colIndex] = formattedTime;
      confidenceMap['${valuesList[rowIndex][0]}$formattedTime'] =
          100; // Update confidence
      valuesNotifier.value = List.from(valuesNotifier.value)
        ..[rowIndex] = List.from(valuesNotifier.value[rowIndex])
        ..[rowIndex][colIndex] = formattedTime;
    }
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildRow({
    required String title,
    required String value,
    required TextStyle titleStyle,
    required TextStyle valueStyle,
  }) {
    return Row(
      children: [
        Text(title, style: titleStyle),
        const SizedBox(width: 10),
        Text(value, style: valueStyle),
      ],
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  DateTime _getWeekStartDate(DateTime date, String weekStartDay) {
    Map<String, int> dayMap = {
      'Monday': DateTime.monday,
      'Tuesday': DateTime.tuesday,
      'Wednesday': DateTime.wednesday,
      'Thursday': DateTime.thursday,
      'Friday': DateTime.friday,
      'Saturday': DateTime.saturday,
      'Sunday': DateTime.sunday,
    };

    int targetDay = dayMap[weekStartDay] ?? DateTime.monday;
    int daysToAdd = (targetDay - date.weekday + 7) % 7;

    return date.add(Duration(days: daysToAdd));
  }

  // Function to convert month name to number
  int _convertMonthNameToNumber(String monthName) {
    switch (monthName.toLowerCase()) {
      case 'january':
        return 1;
      case 'february':
        return 2;
      case 'march':
        return 3;
      case 'april':
        return 4;
      case 'may':
        return 5;
      case 'june':
        return 6;
      case 'july':
        return 7;
      case 'august':
        return 8;
      case 'september':
        return 9;
      case 'october':
        return 10;
      case 'november':
        return 11;
      case 'december':
        return 12;
      default:
        throw ArgumentError(
            '${AppLocalizations.of(context)!.invalidMonthName} $monthName');
    }
  }
}
