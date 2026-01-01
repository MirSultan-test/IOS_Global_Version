import 'dart:convert';

import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/bi_weekly_user_guide_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/userdatabase.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../services/employee_api_service.dart';
import '../../../../services/isolate_service.dart';
import '../../navigation_features/admin_navigation_page.dart';
import 'face_normal_monthly_pay.dart';

class FaceBiWeeklyPay extends StatefulWidget {
  static const routeName = '/weeklyPay';
  final int empID;
  final String macId;
  const FaceBiWeeklyPay({required this.empID, super.key, required this.macId});

  @override
  State<FaceBiWeeklyPay> createState() => _FaceBiWeeklyPayState();
}

class _FaceBiWeeklyPayState extends State<FaceBiWeeklyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isOvertimeSalarySelected = false;
  bool isOthersSelected = false;


  final ValueNotifier<int?> _weeklyStartDayValueChange =
  ValueNotifier<int?>(null);
  int? _biweeklyStartDay;
  List<int>? _biweeklyDates;
  int? _selectedBiweeklyDate;

  final TextEditingController inputWeek = TextEditingController();
  final TextEditingController basicSalary = TextEditingController();
  final TextEditingController totalHourController = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  final TextEditingController enterPerDaySalary = TextEditingController();
  List<Map<String, dynamic>> customSalaries = [];
  TextEditingController totalOthersController = TextEditingController();

  String selectedWeekdayEnglish = 'Sunday';
  String? selectedWeekdayLocalized;

  @override
  void initState() {
    _fetchEmployeeData();
    super.initState();
  }

  @override
  void dispose() {
    inputWeek.dispose();
    basicSalary.dispose();
    enterOvertime.dispose();
    enterPerDaySalary.dispose();
    super.dispose();
  }

  Future<void> _fetchEmployeeData() async {
    totalOthersController.text = "0";
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empID,macId: FaceLocalData.adminMacId);
    if (employeeData != null) {
      setState(() {

        _biweeklyStartDay = employeeData['startDay']!=null?int.parse(employeeData['startDay'])%7:null;
        _calculateBiweeklyDates();
        _selectedBiweeklyDate = employeeData['startWeek']!=null?int.parse(employeeData['startWeek']):null;
        if (_biweeklyDates != null && _biweeklyDates!.isNotEmpty) {
          if (!_biweeklyDates!.contains(_selectedBiweeklyDate)) {
            _selectedBiweeklyDate = _biweeklyDates!.first;
          }
        }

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
        inputWeek.text = employeeData['hourlyRate'] ?? '';
        enterPerDaySalary.text = employeeData['overtimeSalary'] ?? '';
        totalHourController.text = employeeData['name'] ?? '8';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        selectedWeekdayEnglish =
        (employeeData['leave'] ?? '').isNotEmpty
            ? employeeData['leave']
            : AppLocalizations.of(context)!.sunday;
        selectedWeekdayLocalized = _getLocalizedWeekday(selectedWeekdayEnglish);

        selectedOvertimeOption =
        employeeData['isSelectedFixedHourlyRate'] == 'true' ? 1 : 0;
        isEnterPerDaySalarySelected = selectedOvertimeOption == 0;
        isOvertimeSalarySelected = selectedOvertimeOption == 1;

        _calculateBiweeklyDates();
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

  String _getLocalizedWeekday(String englishDay) {
    final localizations = AppLocalizations.of(context)!;
    switch (englishDay) {
      case 'Monday':
        return localizations.monday;
      case 'Tuesday':
        return localizations.tuesday;
      case 'Wednesday':
        return localizations.wednesday;
      case 'Thursday':
        return localizations.thursday;
      case 'Friday':
        return localizations.friday;
      case 'Saturday':
        return localizations.saturday;
      case 'Sunday':
        return localizations.sunday;
      default:
        return localizations.sunday;
    }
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

  final ValueNotifier<String?> selectedWeekdayLocalized1 =
  ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;


    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.biWeekly}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: [
          IconButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>BiWeeklyGuidePage()));
          }, icon: Icon(Icons.help_outline,size: 20.h,)),
          SizedBox(width: 10.w,),
        ],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "${localizations.biWeekly} ${AppLocalizations.of(context)!.startDay}",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb004368),
                ),
              ),
            ),
            SizedBox(height: 10.h),

            // Define consistent widths
            Builder(
              builder: (context) {
                final double leftColumnWidth = MediaQuery.of(context).size.width * 0.42;
                final double rightColumnWidth = MediaQuery.of(context).size.width * 0.46;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Start Day Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: [
                          SizedBox(width: 10.w),
                          SizedBox(
                            width: leftColumnWidth*0.98,
                            child: Text(
                              "${AppLocalizations.of(context)!.startDay}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                          SizedBox(
                            width: rightColumnWidth,
                            child: InkWell(
                              onTap: _showBiweeklyDialog,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10.h,
                                  horizontal: 10.w,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: DColors.grey.withOpacity(0.8)),
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                ),
                                child: Text(
                                  _biweeklyStartDay != null
                                      ? _getLocalizedDayName(_biweeklyStartDay, localizations) +
                                      (_selectedBiweeklyDate != null
                                          ? ' ($_selectedBiweeklyDate)'
                                          : '')
                                      : "${AppLocalizations.of(context)!.selectStartDay}",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: DColors.primary,
                                    fontWeight: _biweeklyStartDay != null
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),

                    SizedBox(height: MediaQuery.of(context).size.height / 30),

                    // Input Week Row
                    Row(
                      children: [
                        SizedBox(width: 10.w),
                        SizedBox(
                          width: leftColumnWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              localizations.inputWeek,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: rightColumnWidth,
                          child: TextField(
                            controller: inputWeek,
                            style: TextStyle(fontSize: 14.sp),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: localizations.enterWeek,
                              border: const OutlineInputBorder(),
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 10.h,
                                horizontal: 10.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8.h),

                    // Basic Salary Row
                    Row(
                      children: [
                        SizedBox(width: 10.w),
                        SizedBox(
                          width: leftColumnWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              localizations.basicSalary,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: rightColumnWidth,
                          child: TextField(
                            controller: basicSalary,
                            style: TextStyle(fontSize: 14.sp),
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: localizations.enterBasicSalary,
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              border: const OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 10.h,
                                horizontal: 10.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),

                    // Others Salary Section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: leftColumnWidth,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(width: 10.w),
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
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.h,),
                            SizedBox(
                              width: rightColumnWidth*0.85,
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
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 10.h,
                                    horizontal: 10.w,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add_circle_outline,
                                color: DColors.primary,
                                size: 20.h,
                              ),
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
                          ],
                        ),

                        if (isOthersSelected) ...[
                          SizedBox(height: 12.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              children: customSalaries.map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: entry["type"] as TextEditingController,
                                          decoration: InputDecoration(
                                            labelText: "${AppLocalizations.of(context)!.type}",
                                            border: const OutlineInputBorder(),
                                            floatingLabelBehavior: FloatingLabelBehavior.never,
                                            labelStyle: TextStyle(fontSize: 14.sp),
                                            contentPadding: EdgeInsets.symmetric(
                                              vertical: 10.h,
                                              horizontal: 10.w,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: entry["amount"] as TextEditingController,
                                          keyboardType: TextInputType.number,
                                          onChanged: (val) => calculateOthersTotal(),
                                          decoration: InputDecoration(
                                            labelText: "${AppLocalizations.of(context)!.amount}",
                                            border: const OutlineInputBorder(),
                                            floatingLabelBehavior: FloatingLabelBehavior.never,
                                            labelStyle: TextStyle(fontSize: 14.sp),
                                            contentPadding: EdgeInsets.symmetric(
                                              vertical: 10.h,
                                              horizontal: 10.w,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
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

                    SizedBox(height: MediaQuery.of(context).size.height / 30),

                    // Working Hours Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        "${AppLocalizations.of(context)!.workingHours}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffb004368),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Row(
                      children: [
                        SizedBox(
                          width: leftColumnWidth,
                          child: Row(
                            children: [
                              SizedBox(width: 16.w),
                              Text(
                                "${AppLocalizations.of(context)!.hours}",
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width:16.h),
                        SizedBox(
                          width: rightColumnWidth,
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
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 10.h,
                                horizontal: 10.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: MediaQuery.of(context).size.height / 30),

                    // Overtime Rate Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        localizations.selectOvertimeRate,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffb004368),
                        ),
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
                                    width: leftColumnWidth,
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
                                            style: TextStyle(fontSize: 14.sp),
                                            overflow: TextOverflow.ellipsis,
                                            softWrap: true,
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
                                    width: leftColumnWidth,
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
                                        )
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: enterOvertime,
                                      style: TextStyle(fontSize: 14.sp),
                                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                                      decoration: InputDecoration(
                                        labelText: localizations.enterOvertimeRate,
                                        labelStyle: TextStyle(fontSize: 14.sp),
                                        border: OutlineInputBorder(),
                                        floatingLabelBehavior: FloatingLabelBehavior.never,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 10.h,
                                          horizontal: 10.w,
                                        ),
                                      ),
                                      enabled: isOvertimeSalarySelected,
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

                    // Details Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        localizations.details,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffb004368),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      child: Text.rich(
                        TextSpan(text: AppLocalizations.of(context)!.biWeeklyDetails
                        ),
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ],
                );
              },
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
    if (basicSalary.text.isEmpty ||selectedOvertimeOption==null) {
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.fillInAllField);
      return;
    }

    final Map<String, dynamic> newEmployee = {
      'employeeId': widget.empID,
      'name': totalHourController.text.isEmpty ? '8' : totalHourController.text,
      'startDay':_biweeklyStartDay.toString(),
      'startWeek' : _selectedBiweeklyDate.toString(),
      'payPeriod': 'biWeekly',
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
      'leave': selectedWeekdayEnglish,
      'hourlyRate': inputWeek.text,
      'overtimeSalary': '',
      'overtimeFixed': selectedOvertimeOption == 1 ? enterOvertime.text : '',
      'selectedOvertimeOption': selectedOvertimeOption,
      'isSelectedFixedHourlyRate':
      selectedOvertimeOption == 1 ? 'true' : 'false',
      'shift': "Morning"
    };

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
                    _weeklyStartDayValueChange.value = value;
                    _calculateBiweeklyDates();
                    _selectedBiweeklyDate = _biweeklyDates!.first;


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
                      });
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    l10n.noAvailableDateForSelectedDay,
                    style: const TextStyle(color: DColors.warning, fontSize: 14),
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
