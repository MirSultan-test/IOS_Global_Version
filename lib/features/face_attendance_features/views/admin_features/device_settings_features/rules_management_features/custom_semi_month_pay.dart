import 'dart:convert';

import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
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
import '../../../../services/admin_login_service.dart';
import '../../../../widgets/semi_monthly_guide_page.dart';

class CustomSemiMonthlyPay extends StatefulWidget {
  static const routeName = '/semiMonthlyPay';
  final List<int> empIDs;

  const CustomSemiMonthlyPay({required this.empIDs, super.key});

  @override
  State<CustomSemiMonthlyPay> createState() => _CustomSemiMonthlyPayState();
}

class _CustomSemiMonthlyPayState extends State<CustomSemiMonthlyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isOvertimeSalarySelected = false;

  final TextEditingController totalHourController = TextEditingController();
  final TextEditingController basicSalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  final TextEditingController enterPerDaySalary = TextEditingController();
  final TextEditingController countTime = TextEditingController();
  bool isOthersSelected = false;
  String? selectedEndDay='15';
  List<Map<String, dynamic>> customSalaries = [];
  TextEditingController totalOthersController = TextEditingController();

  @override
  void dispose() {
    basicSalary.dispose();
    enterOvertime.dispose();
    enterPerDaySalary.dispose();
    countTime.dispose();
    super.dispose();
  }

  void handleRadioValueChanged(int? value) {
    setState(() {
      selectedOvertimeOption = value;
      if (value == 0) {
        enterOvertime.text = '';
        isEnterPerDaySalarySelected = true;
        isOvertimeSalarySelected = false;
      } else if (value == 1) {
        enterPerDaySalary.text = '';
        isEnterPerDaySalarySelected = false;
        isOvertimeSalarySelected = true;
      }
    });
  }

  @override
  void initState() {
    _fetchEmployeeData();
    super.initState();
  }

  Future<void> _fetchEmployeeData() async {
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empIDs[0],macId: FaceLocalData.adminMacId);
    if (employeeData != null) {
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
        totalHourController.text  = employeeData['name'] ?? '8';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        String? fetchedValue = employeeData['startDay'];
        selectedEndDay =
        List.generate(17, (index) => (index + 1).toString())
            .contains(fetchedValue)
            ? fetchedValue
            : null;

        selectedOvertimeOption =
        employeeData['isSelectedFixedHourlyRate'] == 'true' ? 1 : 0;
        isEnterPerDaySalarySelected = selectedOvertimeOption == 0;
        isOvertimeSalarySelected = selectedOvertimeOption == 1;
      });
    }
    calculateOthersTotal();
  }
  void calculateOthersTotal() {
    double total = 0.0;
    for (var entry in customSalaries) {
      double amount = double.tryParse(entry["amount"].text) ?? 0.0;
      total += amount;
    }
    print('totalOthers: $total');
    totalOthersController.text = total.toStringAsFixed(2);
    setState(() {});
  }


  final ValueNotifier<String?> selectedStartDayRange =
  ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.semiMonthly}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: [
          IconButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>SemiMonthlyGuidePage()));
          }, icon: Icon(Icons.help_outline,size: 20.h,)),
          SizedBox(width: 10.w,),
        ],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).size.height / 30),
            Row(
              children: [
                SizedBox(width:14.w ,),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.27,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      localizations.basicSalary,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.35,
                  child: TextField(
                    controller: basicSalary,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: localizations.enterBasicSalary,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      labelStyle: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                ),
                SizedBox(width:20.w ,),
              ],
            ),
            SizedBox(height: 8.h),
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
                              // Type field
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: entry["type"] as TextEditingController,
                                  style: TextStyle(fontSize: 14.sp),
                                  decoration:  InputDecoration(
                                    labelText:
                                    "${AppLocalizations.of(context)!.type}",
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
                                  decoration:  InputDecoration(
                                    labelText:
                                    "${AppLocalizations.of(context)!.amount}",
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
            SizedBox(height: 20.h,),
            Row(
              children: [
                SizedBox(width:7.w ,),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.27,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.sp),
                    child: Text(
                      "${AppLocalizations.of(context)!.endDate}",
                      style: TextStyle(fontSize: 14.sp),

                    ),
                  ),
                ),
                SizedBox(width:7.w ,),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2.35,
                  child: DropdownButton2<String>(
                    items: List.generate(
                      17,
                          (index) => DropdownItem<String>(
                        value: (index + 1).toString(),
                        child: Center(
                          child: Text(
                            (index + 1).toString(),
                            style:
                            TextStyle(fontSize: 14.sp, color: Colors.black,fontWeight: FontWeight.normal),
                          ),
                        ),
                      ),
                    ).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStartDayRange.value = value;
                        selectedEndDay = value;
                      });
                    },
                    valueListenable: selectedStartDayRange,
                    hint: Text(selectedEndDay ?? "${AppLocalizations.of(context)!.selectEndDay}",
                        style: Theme.of(context).textTheme.bodyLarge),
                    underline: SizedBox(),
                    buttonStyleData: ButtonStyleData(
                      height: 50.h,
                      width: MediaQuery.of(context).size.width / 2,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                    ),
                    iconStyleData: const IconStyleData(
                      icon: Icon(Icons.arrow_drop_down),
                      iconSize: 20,
                      iconEnabledColor: Colors.black,
                      iconDisabledColor: Colors.grey,
                    ),
                    dropdownStyleData: DropdownStyleData(
                      width: MediaQuery.of(context).size.width / 2,
                      maxHeight: 200, // Limit dropdown height
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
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
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      selectedMenuItemBuilder: null,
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

                      SizedBox(width: 22.w,),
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
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      totalHourController.text  = value;
                    },
                    decoration: InputDecoration(
                      labelText: "${AppLocalizations.of(context)!.dailyWorkingHours}",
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
            SizedBox(height: MediaQuery.of(context).size.height / 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                localizations.selectOvertimeRate,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: REdgeInsets.all(12.0),
              child: Container(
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
                            width: MediaQuery.of(context).size.width / 2.4,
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
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Expanded(
                            child: SizedBox(
                              height: 55.h,
                              child: TextField(
                                controller: enterOvertime,
                                keyboardType: TextInputType.numberWithOptions(
                                    decimal: true),
                                decoration: InputDecoration(
                                  labelText: localizations.enterOvertimeRate,
                                  border: const OutlineInputBorder(),
                                  floatingLabelBehavior:
                                  FloatingLabelBehavior.never,
                                  labelStyle: TextStyle(fontSize: 14.sp),
                                ),
                                enabled: isOvertimeSalarySelected,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                localizations.details,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffb004368)),
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text.rich(
                TextSpan(text: AppLocalizations.of(context)!.semiMonthlyDetails),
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
    if (basicSalary.text.isEmpty || selectedEndDay == null) {
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.fillInAllField);
      return;
    }
    List<Map<String,dynamic>> allNewEmployee = [];

    for(var empId in widget.empIDs)
      {
        final Map<String, dynamic> newEmployee = {
          'employeeId': empId,
          'name': totalHourController.text.isEmpty?'8': totalHourController.text,
          'payPeriod': 'semiMonthly',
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
          'leave': '',
          'startDay': selectedEndDay,
          'overtimeSalary': '',
          'overtimeFixed': selectedOvertimeOption == 1 ? enterOvertime.text : '',
          'selectedOvertimeOption': selectedOvertimeOption,
          'isSelectedFixedHourlyRate':
          selectedOvertimeOption == 1 ? 'true' : 'false',
          'shift': "Morning"
        };
        allNewEmployee.add(newEmployee);

      }

    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final AdminLoginService adminLoginService = AdminLoginService();
    for(var empFull in allNewEmployee)
      {
    await databaseHelper.insertOrUpdateEmployee( empFull,macId: FaceLocalData.adminMacId);
      }

    Navigator.pop(context); // Second pop
  }
}
