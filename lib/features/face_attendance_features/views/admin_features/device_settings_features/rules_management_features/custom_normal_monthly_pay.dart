import 'dart:convert';

import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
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
import '../../../../localData/face_localdata.dart';
import '../../../../widgets/normal_monthly_guide_page.dart';

class CustomNormalMonthlyPay extends StatefulWidget {
  static const routeName = '/monthlyPay';
  final List<int> empIDs;
  const CustomNormalMonthlyPay({required this.empIDs, super.key});

  @override
  State<CustomNormalMonthlyPay> createState() => _CustomNormalMonthlyPayState();
}

class _CustomNormalMonthlyPayState extends State<CustomNormalMonthlyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isBasicSelected = false;
  bool isOthersSelected = false;
  bool isSelectedFixedHourlyRate = false;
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

  final TextEditingController enterPerDaySalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  List<Map<String, dynamic>> customSalaries = [];
  TextEditingController totalOthersController = TextEditingController
    ();
  final TextEditingController totalHourController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEmployeeData();
    // monthName = [
    //    AppLocalizations.of(context)!.january,
    //    AppLocalizations.of(context)!.february,
    //    AppLocalizations.of(context)!.march,
    //    AppLocalizations.of(context)!.april,
    //    AppLocalizations.of(context)!.may,
    //    AppLocalizations.of(context)!.june,
    //    AppLocalizations.of(context)!.july,
    //    AppLocalizations.of(context)!.august,
    //    AppLocalizations.of(context)!.september,
    //    AppLocalizations.of(context)!.october,
    //    AppLocalizations.of(context)!.november,
    //    AppLocalizations.of(context)!.december,
    //  ];

  }

  Future<void> _fetchEmployeeData() async {
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empIDs[0],macId: FaceLocalData.adminMacId);
    if (employeeData != null) {
      print('coming data: $employeeData');
      setState(() {
        basicSalary.text = employeeData['salary'] ?? '';
        if (employeeData['otherSalary'] != null) {
          isOthersSelected = true;
          try {
            List<dynamic> decoded = jsonDecode(employeeData['otherSalary']);
            print('decoded otherSalary: $decoded');
            for (var item in decoded) {
              print('item: $item ${item["type"]} ${item["amount"]}');
              customSalaries.add({
                "isChecked": bool.tryParse(item['isChecked']??"false")??false,
                "type": TextEditingController(text: item["type"] ?? ""),
                "amount": TextEditingController(text: item["amount"] ?? ""),
              });
              print('isOthersSelectedload: $isOthersSelected');
            }


          } catch (e) {
            print("Error decoding otherSalary: $e");
          }
        } else {
          isOthersSelected = false;
        }
        byFixedHourlyRate.text = employeeData['hourlyRate'] ?? '';
        enterPerDaySalary.text = employeeData['overtimeSalary'] ?? '';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        totalHourController.text = employeeData['name'] ;
        if(totalHourController.text.isEmpty){
          totalHourController.text = '8';
        }
        selectedOvertimeOption =
        employeeData['selectedOvertimeOption'] != null &&
            employeeData['selectedOvertimeOption'].toString().isNotEmpty
            ? int.parse(employeeData['selectedOvertimeOption'].toString())
            : 0;
        isSelectedFixedHourlyRate = byFixedHourlyRate.text.isNotEmpty;
        isBasicSelected = basicSalary.text.isNotEmpty;
        // isOthersSelected = othersSalary.text.isNotEmpty;

        //overtime salary selection
        if(enterPerDaySalary.text.isEmpty) {
          double  automaticCalculatedOvertime = ((double.tryParse(basicSalary.text) ?? 0) +
              (double.tryParse(totalOthersController.text) ?? 0))/(double.tryParse(byFixedHourlyRate.text)??1);
          enterPerDaySalary.text = automaticCalculatedOvertime.toStringAsFixed(2);
        }
      });
    }
    else
    {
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
          IconButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>NormalMonthlyGuidePage()));
          }, icon: Icon(Icons.help_outline,size: 20.h,)),
          SizedBox(width: 10.w,),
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
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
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
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 10.w),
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
                          style: TextStyle(fontSize: 14.sp, ),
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
                        style: TextStyle(fontSize: 14.sp ),
                        decoration:  InputDecoration(
                          labelText:
                          "${AppLocalizations.of(context)!.total}",
                          border: const OutlineInputBorder(),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelStyle: TextStyle(fontSize: 14.sp),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10.h, horizontal: 10.w),
                        ),
                        // decoration: InputDecoration(
                        //   labelText: "Total",
                        //   labelStyle: TextStyle(color:DColors.primary,fontSize: 14.sp, fontWeight: FontWeight.w600),
                        //
                        //   contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                        // ),
                      ),
                    ),

                    // SizedBox(width: 8.w),

                    // Add button
                    IconButton(
                      icon: Icon(Icons.add_circle_outline, color: DColors.primary,size: 20.h,),
                      onPressed: () {
                        setState(() {
                          customSalaries.add({
                            "isChecked":false,
                            "type": TextEditingController(),
                            "amount": TextEditingController()
                          });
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
                                    labelText: "Type",
                                    border: const OutlineInputBorder(),
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                    labelStyle: TextStyle(fontSize: 14.sp),
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 10.h, horizontal: 10.w),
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
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 10.h, horizontal: 10.w),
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
            SizedBox(
              height: MediaQuery.of(context).size.height / 30,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text(
                AppLocalizations.of(context)!.writeWorkingDay,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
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
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      countDaySalary();
                    },
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.totalWorkingDay,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 10.w),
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
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
              ),
            ),
            SizedBox(
              height: 10.h,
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
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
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
                                  width:
                                  MediaQuery.of(context).size.width / 2.5,
                                  child: TextField(
                                    controller: enterPerDaySalary,
                                    style: TextStyle(fontSize: 14.sp),
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!
                                          .enterSalary,
                                      border: const OutlineInputBorder(),
                                      labelStyle: TextStyle(fontSize: 14.sp),
                                      floatingLabelBehavior:
                                      FloatingLabelBehavior.never,
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 10.w),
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
                                  width:
                                  MediaQuery.of(context).size.width / 2.5,
                                  child: TextField(
                                    controller: enterOvertime,
                                    style: TextStyle(fontSize: 14.sp),
                                    keyboardType:
                                    TextInputType.numberWithOptions(
                                        decimal: true),
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!
                                          .enterOvertime,
                                      border: const OutlineInputBorder(),
                                      labelStyle: TextStyle(fontSize: 14.sp),
                                      floatingLabelBehavior:
                                      FloatingLabelBehavior.never,
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 10.w),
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
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              child: Text.rich(
                TextSpan(
                    text: AppLocalizations.of(context)!.normalMonthlyDetails),
                style: TextStyle(fontSize: 14.sp),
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
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.pleaseFillBasicSalary);
      return;
    }
    List<Map<String,dynamic>> allNewEmployee = [];
    // Map<String, dynamic> newEmployee = {};

    if (selectedOvertimeOption == 1) {
      if (enterOvertime.text.isNotEmpty) {

        // newEmployee = {
        //   'employeeId': widget.empID,
        //   'startDay': "1",
        //   'payPeriod': 'normalMonthly',
        //   'salary': basicSalary.text,
        //   'otherSalary': othersSalary.text,
        //   'hourlyRate': byFixedHourlyRate.text,
        //   'overtimeSalary': enterPerDaySalary.text,
        //   'overtimeFixed': enterOvertime.text,
        //   'selectedOvertimeOption': 1,
        //   'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
        //   'shift': "Morning"
        // };
        //
        for(var empId in widget.empIDs)
        {
          Map<String,dynamic> currentEmployee = {
            'employeeId': empId,
            'startDay': "1",
            'name': totalHourController.text??"8",
            'payPeriod': 'normalMonthly',
            'salary': basicSalary.text,
            'otherSalary': isOthersSelected
                ? jsonEncode(
              customSalaries.map((e) => {
                "isChecked": e['isChecked'].toString(),
                "type": e["type"].text,
                "amount": e["amount"].text,
              }).toList(),
            )
                : null,
            'hourlyRate': byFixedHourlyRate.text,
            'overtimeSalary': enterPerDaySalary.text,
            'overtimeFixed': enterOvertime.text,
            'selectedOvertimeOption': 1,
            'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
            'shift': "Morning"
          };
          allNewEmployee.add(currentEmployee);

        }
      } else {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.selectOvertime);
        return;
      }
    } else {
      if (enterPerDaySalary.text.isNotEmpty) {
        // newEmployee = {
        //   'employeeId': widget.empID,
        //   'name': '',
        //   'startDay': "1",
        //   'payPeriod': 'normalMonthly',
        //   'salary': basicSalary.text,
        //   'otherSalary': othersSalary.text,
        //   'hourlyRate': byFixedHourlyRate.text,
        //   'overtimeSalary': enterPerDaySalary.text,
        //   'overtimeFixed': enterOvertime.text,
        //   'selectedOvertimeOption': 0,
        //   'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
        //   'shift': "Morning"
        // };

        for(var empId in widget.empIDs)
        {
          Map<String,dynamic> currentEmployee =  {
            'employeeId': empId,
            'name': totalHourController.text??"8",
            'startDay': "1",
            'payPeriod': 'normalMonthly',
            'salary': basicSalary.text,
            'otherSalary': isOthersSelected
                ? jsonEncode(
              customSalaries.map((e) => {
                "isChecked" :e['isChecked'].toString(),
                "type": e["type"].text,
                "amount": e["amount"].text,
              }).toList(),
            )
                : null,
            'hourlyRate': byFixedHourlyRate.text,
            'overtimeSalary': enterPerDaySalary.text,
            'overtimeFixed': enterOvertime.text,
            'selectedOvertimeOption': 0,
            'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate.toString(),
            'shift': "Morning"
          };
          allNewEmployee.add(currentEmployee);

        }
      } else {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.selectOvertime);
        return;
      }
    }

    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final AdminLoginService adminLoginService = AdminLoginService();
    // await databaseHelper.insertOrUpdateEmployee(context, newEmployee);

    for(var empfull in allNewEmployee)
    {
      await databaseHelper.insertOrUpdateEmployee( empfull,macId: FaceLocalData.adminMacId);
    }


    Navigator.pop(context); // First pop

  }

  void countDaySalary() {
    print('countDaySalary');

    double basic = double.tryParse(basicSalary.text) ?? 0.0;

    double checkedTotal = customSalaries
        .where((entry) => entry["isChecked"] == true)
        .fold(0.0, (sum, entry) => sum + (double.tryParse((entry["amount"] as TextEditingController).text) ?? 0.0));

    double countSalary = 0.0;
    print('isBasicSelected: $isBasicSelected');
    print('isOthersSelected: $isOthersSelected');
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
    setState(() {
    });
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
