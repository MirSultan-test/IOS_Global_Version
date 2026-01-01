import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/pay_period.dart';
import 'package:com.grozziie.printer/attendance_machine/ruleslist.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../common_function/style/button/primary_button.dart';
import '../default/app_bar.dart';
import '../utility/default_sizes/sizes.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import '../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'database/attendance_db.dart';
import 'emp_list.dart';

class AddEmp extends StatefulWidget {
  static const routeName = '/addEmp';
  const AddEmp({super.key});

  @override
  State<AddEmp> createState() => _AddEmpState();
}

class _AddEmpState extends State<AddEmp> {
  File? selectedImageFile;
  String selectedShift = 'Morning';
  final ValueNotifier<String?> selectedShiftValueChange =
      ValueNotifier<String?>(null);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController hourlyRateController = TextEditingController();
  final TextEditingController salaryController = TextEditingController();
  final TextEditingController overtimeController = TextEditingController();
  final TextEditingController maxOvertimeController = TextEditingController();

  final DatabaseHelper databaseHelper = DatabaseHelper();

  int? id;
  bool basic = true;
  bool basic2 = true;

  Future<void> _autoSaveRule() async {
    // Retrieve rules for employee with employeeId = 999
    final List<Map<String, dynamic>>? rules = await databaseHelper.getRule(999);

    // Insert rules for the new employee only if ruleStatus is 1
    if (rules != null && rules.isNotEmpty) {
      for (var rule in rules) {
        if (rule['ruleStatus'] == 1) {
          final newRule = {
            'empId': id,
            'ruleId': rule['ruleId'],
            'ruleStatus': rule['ruleStatus'],
            'param1': rule['param1'],
            'param2': rule['param2'],
            'param3': rule['param3'],
            'param4': rule['param4'],
            'param5': rule['param5'],
            'param6': rule['param6'],
          };

          await databaseHelper.insertOrUpdateRule(newRule);
        }
      }
    }

    // Retrieve and insert holidays for employee with employeeId = 999
    final List<Map<String, dynamic>> holidays =
        await databaseHelper.getHolidays(999);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await databaseHelper.insertHoliday(id!, holiday['date']);
      }
    }

    // Retrieve and insert general days for employee with employeeId = 999
    final List<Map<String, dynamic>> generalDays =
        await databaseHelper.getGeneralDay(999);
    if (generalDays.isNotEmpty) {
      for (var generalDay in generalDays) {
        await databaseHelper.insertGeneralDay(id!, generalDay['date']);
      }
    }

    // Retrieve and insert replace days for employee with employeeId = 999
    final List<Map<String, dynamic>> replaceDays =
        await databaseHelper.getReplaceDay(999);
    if (replaceDays.isNotEmpty) {
      for (var replaceDay in replaceDays) {
        await databaseHelper.insertReplaceDay(id!, replaceDay['date']);
      }
    }
  }

  Future<void> _autoSavePayPeriod() async {
    // Retrieve rules for employee with employeeId = 999
    final Map<String, dynamic>? payData =
        await databaseHelper.getEmployeeById(999);

    // Insert rules for the new employee only if ruleStatus is 1
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': id,
        'name': '',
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

      await databaseHelper.insertOrUpdateEmployee(context, payPeriod);
    }
  }

  Future<void> _saveEmployee() async {
    if (nameController.text.isEmpty) {
      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.enterYourNameOnCard);
      return;
    }

    final Map<String, dynamic> newEmployee = {
      'name': nameController.text.trim(),
      'employeeId': idController.text.trim(),
      //'status': _selectedStatus,
      'shift': selectedShift,
    };

    try {
      if (basic) {
        await _autoSaveRule();
      }
      if (basic2) {
        await _autoSavePayPeriod();
      }
      List<String> timeList = await databaseHelper.getParamsForId0(id!);

      if (timeList.isEmpty) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.notice),
              content: Text(AppLocalizations.of(context)!.pleasSelectWorkTime),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  child: Text(
                    AppLocalizations.of(context)!.oK,
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                ),
              ],
            );
          },
        );
        return;
      }
      bool exists = await databaseHelper
          .doesContainerNameExist(nameController.text.trim());
      if (exists) {
        if (!context.mounted) return;
        DSnackBar.informationSnackBar(
            title: AppLocalizations.of(context)!.sameNameAlreadyExists);
        return;
      }

      await databaseHelper.insertOrUpdateEmployee(context, newEmployee,
          name: nameController.text.trim());
      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.employeeDataAddedSuccessfully);
      Navigator.pop(context);
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => EmpList()));
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    hourlyRateController.dispose();
    salaryController.dispose();
    overtimeController.dispose();
    maxOvertimeController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _getNextId();
    selectedShiftValueChange.value = 'Morning';
  }

  Future<void> _getNextId() async {
    id = await databaseHelper.getNextEmployeeId();
    idController.text = id.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          DAppBar.appBar(context, AppLocalizations.of(context)!.addEmployee),
      body: Padding(
        padding: REdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                backgroundImage: AssetImage('assets/images/profile.png'),
                radius: 55,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: idController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.employeeID,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  prefixIcon: Padding(
                    padding:
                        REdgeInsets.all(8.0), // Adjust the padding as needed
                    child: Image.asset(
                      'assets/icons/emp22.png', // Replace with your image path
                      width: 22.0, // Adjust the width as needed
                      height: 22.0, // Adjust the height as needed
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.employeeName,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      border: InputBorder.none,
                      prefixIcon: Padding(
                          padding: const EdgeInsets.all(
                              8.0), // Adjust the padding as needed
                          child: Image.asset('assets/icons/Vector-2.png',
                              width: 22.0, height: 22.0)))),
              const SizedBox(height: 15),
              ListTile(
                leading: Image.asset('assets/icons/att_new.png',
                    width: 24.0, height: 24.0),
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.payPeriod,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Colors.black87, fontWeight: FontWeight.bold)),
                trailing: SizedBox(
                  width: MediaQuery.of(context).size.width / 3.6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(context)!.select,
                          style: Theme.of(context).textTheme.bodyLarge),
                      const Icon(Icons.arrow_forward_ios,
                          color: Colors.black, size: 15),
                    ],
                  ),
                ),
                onTap: () async {
                  if (basic2) {
                    await _autoSavePayPeriod();
                  }
                  basic2 = false;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PayPeriod(
                        empID: int.parse(idController.text),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              Divider(color: Colors.grey.shade200, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/icons/emp1.png',
                        width: 24.0,
                        height: 24.0,
                      ),
                      const SizedBox(width: 15),
                      Text(AppLocalizations.of(context)!.shift,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 3,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<String>(
                        onChanged: (newValue) {
                          setState(() {
                            selectedShift = newValue!;
                            selectedShiftValueChange.value = newValue;
                          });
                        },
                        valueListenable: selectedShiftValueChange,
                        items: <String>['Morning', 'Night']
                            .map<DropdownItem<String>>(
                          (String value) {
                            final localizedValue = value == 'Morning'
                                ? AppLocalizations.of(context)!.morning
                                : AppLocalizations.of(context)!.night;
                            return DropdownItem<String>(
                              value: value, // Raw value
                              child: Row(
                                children: [
                                  Text(localizedValue,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge),
                                ],
                              ),
                            );
                          },
                        ).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Divider(color: Colors.grey.shade200, thickness: 1),
              ListTile(
                leading: Image.asset('assets/icons/att_new.png',
                    width: 24.0, height: 24.0),
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.salaryRules,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Colors.black87, fontWeight: FontWeight.bold)),
                trailing: SizedBox(
                  width: MediaQuery.of(context).size.width / 3.6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.list,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                        size: 18,
                      ),
                    ],
                  ),
                ),
                onTap: () async {
                  if (basic) {
                    await _autoSaveRule();
                  }
                  basic = false;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Rules(
                        empID: int.parse(idController.text),
                      ),
                    ),
                  );

                  // Navigator.pushNamed(context, '/rules_list',
                  //     arguments: int.parse(idController.text));
                },
              ),
              // PrimaryButton(
              //     height: DSizes.buttonHeight,
              //     onPressed: _saveEmployee,
              //     tittleText: Text(AppLocalizations.of(context)!.save))
              SizedBox(height:40),
              PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: _saveEmployee,
                  tittleText: Text(AppLocalizations.of(context)!.save)),
            ],
          ),
        ),
      ),
      // floatingActionButton: Padding(
      //   padding: EdgeInsets.only(
      //       left: 30,
      //       bottom: DSizes.spaceBtwItems +
      //           MediaQuery.of(context).viewPadding.bottom),
      //   child: PrimaryButton(
      //       height: DSizes.buttonHeight,
      //       onPressed: _saveEmployee,
      //       tittleText: Text(AppLocalizations.of(context)!.save)),
      // ),
    );
  }
}
