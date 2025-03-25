import 'package:com.grozziie.printer/attendance_machine/att_main.dart';
import 'package:com.grozziie.printer/attendance_machine/scan_function/manual_scan.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'database/attendance_db.dart';

class AddTimeCard extends StatefulWidget {
  static const String routeName = '/addTimeCard';
  const AddTimeCard({super.key});

  @override
  State<AddTimeCard> createState() => _AddTimeCardState();
}

class _AddTimeCardState extends State<AddTimeCard> {
  List<Map<String, dynamic>> employees = [];
  int month = DateTime.now().month;
  DateTime selectDate = DateTime.now();

  final List<String> monthNamesEnglish = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    List<Map<String, dynamic>> allEmployees = await databaseHelper.getEmployees();

    employees = allEmployees.where((employee) => employee['employeeId'] != 999).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AttMain(),
              ),
            );
          },
        ),
        title: Text(
          AppLocalizations.of(context)!.addTimeCard,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
      ),
      body: employees.isEmpty
          ? Center(
              child: Text(
                appLocalizations.addEmployeeFirst,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 2), // changes position of shadow
                      ),
                    ],
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      _showDialogGetStart(context, employee['employeeId']);
                    },
                    child: ListTile(
                      title: Text(
                        '${employee['name']}',
                        style: TextStyle(color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }


  void _showDialogGetStart(BuildContext context, int employeeIndex) async {
    final appLocalizations = AppLocalizations.of(context)!;

    // Get last scanned month for this employee, or default to current month
    int lastScanMonth = await DatabaseHelper().getLastScanMonth(employeeIndex);
    setState(() {
      month = lastScanMonth; // Update the month with last scan month or current
      selectDate = DateTime(DateTime.now().year, lastScanMonth, 1); // Set the selectDate to this month
    });

    final monthNamesLocalized = [
      appLocalizations.january,
      appLocalizations.february,
      appLocalizations.march,
      appLocalizations.april,
      appLocalizations.may,
      appLocalizations.june,
      appLocalizations.july,
      appLocalizations.august,
      appLocalizations.september,
      appLocalizations.october,
      appLocalizations.november,
      appLocalizations.december,
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                appLocalizations.addTimeCard,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              content: SizedBox(
                height: MediaQuery.of(context).size.height * 0.22,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Container(
                        height: MediaQuery.of(context).size.height * 0.04,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F6F7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            SizedBox(
                              width: 25,
                              height: 25,
                              child: Image.asset('assets/home/month.png'),
                            ),
                            Text(
                              appLocalizations.selectMonth,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            GestureDetector(
                              onTap: () async {
                                await _showMonthYearPickerDialog(context, setState);
                              },
                              child: Row(
                                children: [
                                  Text(
                                    monthNamesLocalized[month - 1],
                                    style: const TextStyle(fontSize: 16, color: Colors.black),
                                  ),
                                  const Icon(Icons.keyboard_arrow_right_outlined),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // InkWell(
                          //   onTap: () => Navigator.push(
                          //     context,
                          //     MaterialPageRoute(
                          //       builder: (context) =>
                          //           ObjectDetectorView(empID: employeeIndex, date: monthNamesEnglish[month - 1]),
                          //     ),
                          //   ),
                          //   child: Container(
                          //     width: MediaQuery.of(context).size.height * 0.11,
                          //     height: MediaQuery.of(context).size.height * 0.11,
                          //     decoration: BoxDecoration(
                          //       color: Colors.white,
                          //       boxShadow: [
                          //         BoxShadow(
                          //           color: Colors.black.withOpacity(0.1),
                          //           spreadRadius: 2,
                          //           blurRadius: 2,
                          //         ),
                          //       ],
                          //       borderRadius: BorderRadius.circular(5),
                          //     ),
                          //     child: Padding(
                          //       padding: const EdgeInsets.all(8.0),
                          //       child: Column(
                          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //         children: [
                          //           Image.asset(
                          //             'assets/home/scan.png',
                          //             fit: BoxFit.cover,
                          //           ),
                          //           Text(
                          //             appLocalizations.scanCard,
                          //             style: TextStyle(
                          //               fontSize: 14.0,
                          //               color: Theme.of(context).primaryColor,
                          //               overflow: TextOverflow.ellipsis,
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CameraPage(empID: employeeIndex, date: monthNamesEnglish[month - 1]),
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Image.asset(
                                      'assets/home/input.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      appLocalizations.inputManually,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        overflow: TextOverflow.ellipsis,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget showMonthYearPicker(BuildContext context, StateSetter setState) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: selectDate,
        minimumYear: 2000,
        maximumYear: 2100,
        onDateTimeChanged: (DateTime newDateTime) {
          setState(() {
            selectDate = DateTime(newDateTime.year, newDateTime.month, 1);
          });
        },
        dateOrder: DatePickerDateOrder.mdy,
      ),
    );
  }

  Future<void> _showMonthYearPickerDialog(BuildContext context, StateSetter setState) async {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10.0), topRight: Radius.circular(10.0)),
      ),
      context: context,
      builder: (BuildContext context) {
        final appLocalizations = AppLocalizations.of(context)!;
        final monthNamesLocalized = [
          appLocalizations.january,
          appLocalizations.february,
          appLocalizations.march,
          appLocalizations.april,
          appLocalizations.may,
          appLocalizations.june,
          appLocalizations.july,
          appLocalizations.august,
          appLocalizations.september,
          appLocalizations.october,
          appLocalizations.november,
          appLocalizations.december,
        ];

        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close, size: 20),
                    ),
                    Text(
                      appLocalizations.selectMonth,
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          month = selectDate.month;
                        });
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.done, size: 20),
                    ),
                  ],
                ),
              ),
              Expanded(child: showMonthYearPicker(context, setState)),
            ],
          ),
        );
      },
    );
  }
}
