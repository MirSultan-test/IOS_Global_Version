import 'dart:convert';

import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/employee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/employeeConfigRules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/isolate_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/normal_monthly_guide_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/userdatabase.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/rules.dart';
import '../../../../services/employee_api_service.dart';

class FaceNormalMonthlyPay extends StatefulWidget {
  static const routeName = '/monthlyPay';
  final int empID;
  final String macId;
  const FaceNormalMonthlyPay({required this.empID, required this.macId, super.key});

  @override
  State<FaceNormalMonthlyPay> createState() => _FaceNormalMonthlyPayState();
}

class _FaceNormalMonthlyPayState extends State<FaceNormalMonthlyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isBasicSelected = false;
  bool isOthersSelected = false;
  bool isSelectedFixedHourlyRate = false;
  bool isSelectedTotalHour = false;
  bool isOvertimeSalarySelected = false;

  int month = DateTime.now().month;
  DateTime selectDate = DateTime.now();

  List<String> monthName = [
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
  int startDay = 1;

  final TextEditingController basicSalary = TextEditingController();
  // final TextEditingController othersSalary = TextEditingController();

  final TextEditingController byFixedHourlyRate = TextEditingController();
  final TextEditingController totalHourController = TextEditingController();

  final TextEditingController enterPerDaySalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();

  List<Map<String, dynamic>> customSalaries = [];
  TextEditingController totalOthersController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEmployeeData();
    // monthName = [
    //   AppLocalizations.of(context)!.january,
    //   AppLocalizations.of(context)!.february,
    //   AppLocalizations.of(context)!.march,
    //   AppLocalizations.of(context)!.april,
    //   AppLocalizations.of(context)!.may,
    //   AppLocalizations.of(context)!.june,
    //   AppLocalizations.of(context)!.july,
    //   AppLocalizations.of(context)!.august,
    //   AppLocalizations.of(context)!.september,
    //   AppLocalizations.of(context)!.october,
    //   AppLocalizations.of(context)!.november,
    //   AppLocalizations.of(context)!.december,
    // ];
  }

  Future<void> _fetchEmployeeData() async {
    totalOthersController.text = "0";
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empID, macId: FaceLocalData.adminMacId);
    if (employeeData != null) {
      print('coming data: $employeeData');
      setState(() {
        basicSalary.text = employeeData['salary'] ?? '';
        customSalaries.clear();

        if (employeeData['otherSalary'] != null) {
          isOthersSelected = true;
          try {
            List<dynamic> decoded = jsonDecode(employeeData['otherSalary']);
            // print('decoded otherSalary: $decoded');
            for (var item in decoded) {
              // print('item: $item ${item["type"]} ${item["amount"]}');
              customSalaries.add({
                "isChecked": bool.tryParse(item['isChecked'] ?? "false") ?? false,
                "type": TextEditingController(text: item["type"] ?? ""),
                "amount": TextEditingController(text: item["amount"] ?? ""),
              });
              // print('isOthersSelectedload: $isOthersSelected');
            }
            print('decoded : $customSalaries');
          } catch (e) {
            print("Error decoding otherSalary: $e");
          }
        } else {
          isOthersSelected = false;
        }
        byFixedHourlyRate.text = employeeData['hourlyRate'] ?? '';
        enterPerDaySalary.text = employeeData['overtimeSalary'] ?? '';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        totalHourController.text = employeeData['name'];
        if (totalHourController.text.isEmpty) {
          totalHourController.text = '8';
        }
        selectedOvertimeOption = employeeData['selectedOvertimeOption'] != null &&
            employeeData['selectedOvertimeOption'].toString().isNotEmpty
            ? int.parse(employeeData['selectedOvertimeOption'].toString())
            : 0;
        isSelectedFixedHourlyRate = byFixedHourlyRate.text.isNotEmpty;
        isBasicSelected = basicSalary.text.isNotEmpty;

        //overtime salary selection
        double automaticCalculatedOvertime =
            ((double.tryParse(basicSalary.text) ?? 0) + (double.tryParse(totalOthersController.text) ?? 0)) /
                (double.tryParse(byFixedHourlyRate.text) ?? 30);
        enterPerDaySalary.text = automaticCalculatedOvertime.toStringAsFixed(2);
      });
    } else {
      totalHourController.text = '8';
      print('employeeData is null');
    }
    calculateOthersTotal();
  }

  @override
  void dispose() {
    basicSalary.dispose();
    // othersSalary.dispose();
    byFixedHourlyRate.dispose();
    enterPerDaySalary.dispose();
    enterOvertime.dispose();
    super.dispose();
  }

  void handleRadioValueChanged(int? value) {
    setState(() {
      selectedOvertimeOption = value;
      countDaySalary();
    });
  }

  void calculateOthersTotal() {
    double total = 0.0;
    for (var entry in customSalaries) {
      double amount = double.tryParse(entry["amount"].text) ?? 0.0;
      total += amount;
    }
    print('totalOthers: $total');
    totalOthersController.text = total.toStringAsFixed(2);
    countDaySalary();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.normalMonthly}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => NormalMonthlyGuidePage()));
              },
              icon: Icon(
                Icons.help_outline,
                size: 20.h,
              )),
          SizedBox(
            width: 10.w,
          ),
        ],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12.h,
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.1,
                  child: Row(
                    children: [
                      Checkbox(
                        value: isBasicSelected,
                        onChanged: (bool? value) {
                          setState(() {
                            isBasicSelected = value!;
                            countDaySalary();
                          });
                        },
                      ),
                      Text(
                        AppLocalizations.of(context)!.basicSalary,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.3,
                  child: TextFormField(
                    controller: basicSalary,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        countDaySalary();
                      }
                    },
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.enterBasicSalary,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 8.h,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row with total and add button
                Row(
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: isOthersSelected,
                          onChanged: (bool? value) {
                            print('isOthersSelected: $value');
                            setState(() {
                              isOthersSelected = value!;
                            });
                          },
                        ),
                        Text(
                          "${AppLocalizations.of(context)!.othersSalary}",
                          style: TextStyle(
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),

                    // Total (read-only field)
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.35,
                      child: TextFormField(
                        controller: totalOthersController,
                        readOnly: true,
                        textAlign: TextAlign.start,
                        style: TextStyle(fontSize: 14.sp),
                        decoration: InputDecoration(
                          labelText: "${AppLocalizations.of(context)!.total}",
                          border: const OutlineInputBorder(),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelStyle: TextStyle(fontSize: 14.sp),
                          contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                        ),
                        // decoration: InputDecoration(
                        //   labelText: "Total",
                        //   labelStyle: TextStyle(color:DColors.primary,fontSize: 14.sp, fontWeight: FontWeight.w600),
                        //
                        //   contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                        // ),
                      ),
                    ),

                    // Add button
                    IconButton(
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: DColors.primary,
                        size: 20.h,
                      ),
                      onPressed: () {
                        setState(() {
                          customSalaries.add(
                              {"isChecked": false, "type": TextEditingController(), "amount": TextEditingController()});
                        });
                      },
                    ),
                    SizedBox(width: 20.w),
                  ],
                ),

                if (isOthersSelected) ...[
                  SizedBox(height: 12.h),

                  // Custom salary fields list
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: customSalaries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              // Checkbox
                              Checkbox(
                                value: entry["isChecked"] as bool,
                                onChanged: (bool? value) {
                                  setState(() {
                                    entry["isChecked"] = value ?? false;
                                    countDaySalary();
                                  });
                                },
                              ),

                              SizedBox(width: 8),

                              // Type field
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: entry["type"] as TextEditingController,
                                  style: TextStyle(fontSize: 14.sp),
                                  decoration: InputDecoration(
                                    labelText: "${AppLocalizations.of(context)!.type}",
                                    border: const OutlineInputBorder(),
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                    labelStyle: TextStyle(fontSize: 14.sp),
                                    contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                                  ),
                                ),
                              ),

                              SizedBox(width: 8),

                              // Amount field
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: entry["amount"] as TextEditingController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (val) => calculateOthersTotal(),
                                  style: TextStyle(fontSize: 14.sp),
                                  decoration: InputDecoration(
                                    labelText: "${AppLocalizations.of(context)!.amount}",
                                    border: const OutlineInputBorder(),
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                    labelStyle: TextStyle(fontSize: 14.sp),
                                    contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                                  ),
                                ),
                              ),

                              SizedBox(width: 8),

                              // Delete button
                              IconButton(
                                icon: Icon(Icons.delete, color: DColors.primary),
                                onPressed: () {
                                  setState(() {
                                    customSalaries.remove(entry);
                                    calculateOthersTotal();
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),

            // Row(
            //   children: [
            //     SizedBox(
            //       width: MediaQuery.of(context).size.width / 2.1,
            //       child: Row(
            //         children: [
            //           Checkbox(
            //             value: isOthersSelected,
            //             onChanged: (bool? value) {
            //               setState(() {
            //                 isOthersSelected = value!;
            //                 if (othersSalary.text.isNotEmpty) {
            //                   countDaySalary();
            //                 }
            //               });
            //             },
            //           ),
            //           Text(
            //             AppLocalizations.of(context)!.othersSalary,
            //             style: TextStyle(fontSize: 14.sp),
            //           ),
            //         ],
            //       ),
            //     ),
            //     SizedBox(
            //       width: MediaQuery.of(context).size.width / 2.3,
            //       child: TextFormField(
            //         style: TextStyle(fontSize: 14.sp),
            //         controller: othersSalary,
            //         keyboardType:
            //             TextInputType.numberWithOptions(decimal: true),
            //         onChanged: (value) {
            //           countDaySalary();
            //         },
            //         decoration: InputDecoration(
            //           labelText:
            //               AppLocalizations.of(context)!.enterOthersSalary,
            //           border: const OutlineInputBorder(),
            //           floatingLabelBehavior: FloatingLabelBehavior.never,
            //           labelStyle: TextStyle(fontSize: 14.sp),
            //           contentPadding: EdgeInsets.symmetric(
            //               vertical: 10.h, horizontal: 10.w),
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 30,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                AppLocalizations.of(context)!.writeWorkingDay,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.1,
                  child: Row(
                    children: [
                      Checkbox(
                        value: isSelectedFixedHourlyRate,
                        onChanged: (bool? value) {
                          setState(() {
                            print("isSelectedFixedHourlyRate: $value");
                            isSelectedFixedHourlyRate = value!;
                            countDaySalary();
                          });
                        },
                      ),
                      Text(
                        AppLocalizations.of(context)!.workingDay,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.3,
                  child: TextFormField(
                    controller: byFixedHourlyRate,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      countDaySalary();
                    },
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.totalWorkingDay,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 30,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                "${AppLocalizations.of(context)!.workingHours}",
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.1,
                  child: Row(
                    children: [
                      // Checkbox(
                      //   value: isSelectedTotalHour,
                      //   onChanged: (bool? value) {
                      //     setState(() {
                      //       print("isSelectedTotalHour: $value");
                      //       isSelectedTotalHour = value!;
                      //       countTotalHour();
                      //     });
                      //   },
                      // ),

                      SizedBox(
                        width: 45.w,
                      ),
                      Text(
                        "${AppLocalizations.of(context)!.hours}",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.3,
                  child: TextFormField(
                    controller: totalHourController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      totalHourController.text = value;
                    },
                    decoration: InputDecoration(
                      labelText: "${AppLocalizations.of(context)!.dailyWorkingHours}",
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 30,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                AppLocalizations.of(context)!.selectOvertimeRate,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                //height: MediaQuery.of(context).size.height/6,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width / 2.1,
                            child: Row(
                              children: [
                                Radio<int>(
                                  value: 0,
                                  groupValue: selectedOvertimeOption,
                                  onChanged: handleRadioValueChanged,
                                ),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context)!.perDaySalary,
                                    style: TextStyle(fontSize: 14.sp),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                SizedBox(
                                  width: MediaQuery.of(context).size.width / 2.5,
                                  child: TextField(
                                    controller: enterPerDaySalary,
                                    style: TextStyle(fontSize: 14.sp),
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!.enterSalary,
                                      border: const OutlineInputBorder(),
                                      labelStyle: TextStyle(fontSize: 14.sp),
                                      floatingLabelBehavior: FloatingLabelBehavior.never,
                                      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                                    ),
                                    enabled: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width / 2.1,
                            child: Row(
                              children: [
                                Radio<int>(
                                  value: 1,
                                  groupValue: selectedOvertimeOption,
                                  onChanged: handleRadioValueChanged,
                                ),
                                Flexible(
                                  child: Text(
                                    "${AppLocalizations.of(context)!.fixedInputHourlyRate}",
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 14.sp),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                SizedBox(
                                  width: MediaQuery.of(context).size.width / 2.5,
                                  child: TextField(
                                    controller: enterOvertime,
                                    style: TextStyle(fontSize: 14.sp),
                                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!.enterOvertime,
                                      border: const OutlineInputBorder(),
                                      labelStyle: TextStyle(fontSize: 14.sp),
                                      floatingLabelBehavior: FloatingLabelBehavior.never,
                                      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                                    ),
                                    enabled: selectedOvertimeOption == 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                AppLocalizations.of(context)!.details,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                AppLocalizations.of(context)!.normalMonthlyDetails,
                style: TextStyle(
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: _saveEmployee,
            tittleText: Text(AppLocalizations.of(context)!.save)),
      ),
    );
  }

  Future<void> _saveEmployee() async {
    if (basicSalary.text.isEmpty) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseFillBasicSalary);
      return;
    }

    Map<String, dynamic> newEmployee = {};

    if (selectedOvertimeOption == 1) {
      if (enterOvertime.text.isNotEmpty) {
        newEmployee = {
          'employeeId': widget.empID,
          'startDay': "1",
          'name': totalHourController.text ?? "8",
          'payPeriod': 'normalMonthly',
          'salary': basicSalary.text,
          'otherSalary': isOthersSelected
              ? jsonEncode(
            customSalaries
                .map((e) => {
              "isChecked": e['isChecked'].toString(),
              "type": e["type"].text,
              "amount": e["amount"].text,
            })
                .toList(),
          )
              : null,
          'hourlyRate': byFixedHourlyRate.text,
          'overtimeSalary': enterPerDaySalary.text,
          'overtimeFixed': enterOvertime.text,
          'selectedOvertimeOption': 1,
          'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
          'shift': "Morning"
        };
      } else {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectOvertime);
        return;
      }
    } else {
      if (enterPerDaySalary.text.isNotEmpty) {
        newEmployee = {
          'employeeId': widget.empID,
          'name': totalHourController.text ?? "8",
          'startDay': "1",
          'payPeriod': 'normalMonthly',
          'salary': basicSalary.text,
          'otherSalary': isOthersSelected
              ? jsonEncode(
            customSalaries
                .map((e) => {
              "isChecked": e['isChecked'].toString(),
              "type": e["type"].text,
              "amount": e["amount"].text,
            })
                .toList(),
          )
              : null,
          'hourlyRate': byFixedHourlyRate.text,
          'overtimeSalary': enterPerDaySalary.text,
          'overtimeFixed': enterOvertime.text,
          'selectedOvertimeOption': 0,
          'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
          'shift': "Morning"
        };
      } else {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectOvertime);
        return;
      }
    }
    print("payperiod : $newEmployee");

    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final AdminLoginService adminLoginService = AdminLoginService();
    if (!hasInternet) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
      return;
    }
    //await databaseHelper.insertOrUpdateEmployee(newEmployee, macId: FaceLocalData.adminMacId);
    if (widget.empID == 999) {
      // final Map<String, dynamic>? now =
      //     await databaseHelper.getEmployeeById(widget.empID, macId: FaceLocalData.adminMacId);

      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const Center(child: CircularProgressIndicator());
          },
        );
        bool success = await adminLoginService.SendPayPeriodToApi(newEmployee);
        if(success)
        {
          await databaseHelper.insertOrUpdateEmployee(newEmployee, macId: FaceLocalData.adminMacId);
          DSnackBar.successSnackBar(
              title: "${AppLocalizations.of(context)!.payPeriod} ${AppLocalizations.of(context)!.addedSuccessfully}");
        }
      } catch (e) {
        DSnackBar.errorSnackBar(title: e.toString());
      } finally {
        Navigator.of(context).pop();
      }
    } else {
      try {

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const Center(child: CircularProgressIndicator());
          },
        );

        final currentEmployeeMap =
        await userDataBase.getEmployeeByEmpIdAndMacId(empId: widget.empID.toString(), macId: widget.macId);


        final currentEmployee = Employee.fromMap(currentEmployeeMap!);
        currentEmployee.payPeriod = jsonEncode(newEmployee);

        bool success = await employeeApiService.updateEmployee(currentEmployee);
        if(success)
        {
          await databaseHelper.insertOrUpdateEmployee(newEmployee, macId: FaceLocalData.adminMacId);
          await userDataBase.insertOrUpdateUserWithoutSync(currentEmployee.toMap());
          DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.addedSuccessfully);
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        }
        else
        {
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSaveData);
          Navigator.of(context).pop();
        }

      } catch (e) {
        Navigator.of(context).pop();

        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSaveData);
      }

      return;
    }


    Navigator.pop(context);
    Navigator.pop(context);
  }

  void countDaySalary() {
    print('countDaySalary');

    double basic = double.tryParse(basicSalary.text) ?? 0.0;

    double checkedTotal = customSalaries
        .where((entry) => entry["isChecked"] == true)
        .fold(0.0, (sum, entry) => sum + (double.tryParse((entry["amount"] as TextEditingController).text) ?? 0.0));

    double countSalary = 0.0;
    // print('isBasicSelected: $isBasicSelected');
    // print('isOthersSelected: $isOthersSelected');
    if (isBasicSelected && isOthersSelected) {
      countSalary = basic + checkedTotal;
    } else if (isBasicSelected) {
      countSalary = basic;
    }

    double daySalary = 0.0;
    double hourlyRate = double.tryParse(byFixedHourlyRate.text) ?? 1.0;
    if (countSalary > 0) {
      daySalary = countSalary / hourlyRate;
      print('countSalary: $countSalary');
      enterPerDaySalary.text = daySalary.toStringAsFixed(2);
    } else {
      enterPerDaySalary.text = "0";
    }
    setState(() {});
  }

  Widget showMonthYearPicker(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: selectDate,
        minimumYear: 2000,
        maximumYear: 2100,
        onDateTimeChanged: (DateTime newDateTime) {
          setState(() {
            selectDate = DateTime(newDateTime.year, newDateTime.month);
            month = newDateTime.month;
          });
        },
      ),
    );
  }
}

Future<Employee> createEmployeeFromLocalPayPeriodAndSalaryRules(
    {required String empId, required String macId, required Employee previousEmployee}) async {

  PayPeriodModel? payPeriodModel;
  EmployeeConfigRules? employeeConfigRules;
  final databaseHelper = faceDatabaseHelper();

  Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(int.parse(empId), macId: macId);
  String payPeriodString = '999';
  if (payData != null) {
    payPeriodModel = PayPeriodModel.fromMap(payData!);
    payPeriodString = jsonEncode(payPeriodModel?.toMap());
  } else {
    await copyPayPeriodToEmpId(empId: empId, macId: macId);
    payData = await databaseHelper.getEmployeeById(int.parse(empId), macId: macId);
    payPeriodModel = PayPeriodModel.fromMap(payData!);
    payPeriodString = jsonEncode(payPeriodModel?.toMap());
  }

  //  employee config rules data
  String employeerulesconfig = "999";
  int empIdToUse = int.parse(empId);
  // Fetch rules
  final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(empIdToUse, macId: macId);
  if (ruleMaps != null) {
    final rules = ruleMaps.where((r) => r['ruleStatus'] == 1).map((r) => RulesModel.fromMap(r)).toList();

    // Fetch holidays
    final List<Map<String, dynamic>> holidayMaps = await databaseHelper.getHolidays(empIdToUse, macId: macId);
    final holidays = holidayMaps.map((h) => h['date'].toString()).toSet().toList();

    // Fetch general days
    final List<Map<String, dynamic>> generalDayMaps = await databaseHelper.getGeneralDay(empIdToUse, macId: macId);
    final generalDays = generalDayMaps.map((g) => g['date'].toString()).toSet().toList();

    // Fetch replace days
    final List<Map<String, dynamic>> replaceDayMaps = await databaseHelper.getReplaceDay(empIdToUse, macId: macId);
    final List<String> replaceDays = replaceDayMaps.map((r) => jsonEncode(r)).toList();

    // Fetch punch document days
    final List<Map<String, dynamic>> punchDocumetMaps =
    await databaseHelper.getPunchDocumentsByEmpId(empIdToUse, macId: macId);
    final punchDocuments = punchDocumetMaps.map((r) => jsonEncode(r)).toList();

    // Fetch late punch document days
    final List<Map<String, dynamic>> latePunchDocumetMaps =
    await databaseHelper.getLatePunchDocumentsByEmpId(empIdToUse, macId: macId);
    final latePunchDocuments = latePunchDocumetMaps.map((r) => jsonEncode(r)).toList();

    //fetch time table
    final List<Map<String, dynamic>> timeTableMaps =
    await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(), macId: macId);
    final timeTableList = timeTableMaps.map((t) => jsonEncode(t)).toList();

    //m leave table
    final List<Map<String, dynamic>> m_leaveMaps = await databaseHelper.getMaternalLeaveDay(empIdToUse, macId: macId);
    final m_leaveList = m_leaveMaps.map((t) => jsonEncode(t)).toList();

    //ma leaves table
    final List<Map<String, dynamic>> mar_leaveMaps = await databaseHelper.getMarriageLeaveDay(empIdToUse, macId: macId);
    final mar_leaveList = mar_leaveMaps.map((t) => jsonEncode(t)).toList();

    //p leaves table
    final List<Map<String, dynamic>> p_leaveMaps = await databaseHelper.getPaternalLeaveDay(empIdToUse, macId: macId);
    final p_leaveList = p_leaveMaps.map((t) => jsonEncode(t)).toList();

    //s leaves table
    final List<Map<String, dynamic>> s_leaveMaps = await databaseHelper.getSickLeaveDay(empIdToUse, macId: macId);
    final s_leaveList = s_leaveMaps.map((t) => jsonEncode(t)).toList();

    //c leaves table
    final List<Map<String, dynamic>> c_leaveMaps = await databaseHelper.getCasualLeaveDay(empIdToUse, macId: macId);
    final c_leaveList = c_leaveMaps.map((t) => jsonEncode(t)).toList();

    //e leaves table
    final List<Map<String, dynamic>> e_leaveMaps = await databaseHelper.getEarnedLeaveDay(empIdToUse, macId: macId);
    final e_leaveList = e_leaveMaps.map((t) => jsonEncode(t)).toList();

    //w leaves table
    final List<Map<String, dynamic>> w_leaveMaps = await databaseHelper.getWithoutPayLeaveDay(empIdToUse, macId: macId);
    final w_leaveList = w_leaveMaps.map((t) => jsonEncode(t)).toList();

    //r leaves table
    final List<Map<String, dynamic>> r_leaveMaps = await databaseHelper.getRestLeaveDay(empIdToUse, macId: macId);
    final r_leaveList = r_leaveMaps.map((t) => jsonEncode(t)).toList();
    //o leaves table
    final List<Map<String, dynamic>> o_leaveMaps = await databaseHelper.getOtherLeaveDay(empIdToUse, macId: macId);
    final o_leaveList = o_leaveMaps.map((t) => jsonEncode(t)).toList();

    // Store in global
    employeeConfigRules = EmployeeConfigRules(
        empId: empIdToUse,
        rules: rules,
        holidays: holidays,
        generalDays: generalDays,
        replaceDays: replaceDays,
        punchDocuments: punchDocuments,
        latePunchDocuments: latePunchDocuments,
        timeTables: timeTableList,
        m_leaves: m_leaveList,
        mar_leaves: mar_leaveList,
        p_leaves: p_leaveList,
        s_leaves: s_leaveList,
        c_leaves: c_leaveList,
        e_leaves: e_leaveList,
        o_leaves: o_leaveList,
        w_leaves: w_leaveList,
        r_leaves: r_leaveList);
    employeerulesconfig = jsonEncode(employeeConfigRules?.toMap());
  }

  final updatedEmployee = Employee(
    id: previousEmployee.id,
    name: previousEmployee.name,
    employeeId: previousEmployee.employeeId,
    designation: previousEmployee.designation,
    address: previousEmployee.address,
    contactEmail: previousEmployee.contactEmail,
    contactNumber: previousEmployee.contactNumber,
    deviceName: previousEmployee.deviceName,
    salary: 0.0,
    startDate: previousEmployee.startDate,
    startTime: previousEmployee.startTime,
    overtimeRate: 0.0,
    embedding: previousEmployee.embedding,
    imageFile: previousEmployee.imageFile,
    macAddress: previousEmployee.macAddress,
    employeeType: previousEmployee.employeeType,
    allowedAttendanceModes: previousEmployee.allowedAttendanceModes,
    allowedAttendanceActions: previousEmployee.allowedAttendanceActions,
    visibleDataTypes: previousEmployee.visibleDataTypes,
    addedBy: previousEmployee.addedBy,
    payPeriod: payPeriodString,
    salaryRules: employeerulesconfig,
    department: previousEmployee.department,
    isLeader: previousEmployee.isLeader,
    listOfDevices: previousEmployee.listOfDevices,
    asAdmin: previousEmployee.asAdmin,
  );

  return updatedEmployee;
}

Future<void> copyPayPeriodToEmpId({required String empId, required String macId}) async {
  final databaseHelper = faceDatabaseHelper();
  final Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
  if (payData != null && payData.isNotEmpty) {
    final payPeriod = {
      'employeeId': int.parse(empId),
      'name': payData['name'],
      'payPeriod': payData['payPeriod'] ?? '',
      'salary': payData['salary'] ?? '',
      'otherSalary': payData['otherSalary'] ?? '',
      'leave': payData['leave'] ?? '',
      'hourlyRate': payData['hourlyRate'] ?? '',
      'overtimeSalary': payData['overtimeSalary'] ?? '',
      'overtimeFixed': payData['overtimeFixed'] ?? '',
      'selectedOvertimeOption': payData['selectedOvertimeOption'] ?? '',
      'isSelectedFixedHourlyRate': payData['isSelectedFixedHourlyRate'] ?? '',
    };

    await databaseHelper.insertOrUpdateEmployee(payPeriod, macId: FaceLocalData.adminMacId);
  }
}
