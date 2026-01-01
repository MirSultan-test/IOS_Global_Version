import 'package:com.grozziie.printer/attendance_machine/salary_details/print_preview.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../database/attendance_db.dart';
import 'modify_pay_data.dart';

class SalaryDetailsList extends StatefulWidget {
  static const routeName = '/payslip';

  const SalaryDetailsList({Key? key}) : super(key: key);

  @override
  State<SalaryDetailsList> createState() => _SalaryDetailsListState();
}

class _SalaryDetailsListState extends State<SalaryDetailsList> {
  List<bool> isChecked = [];
  List<Map<String, dynamic>> employees = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    List<Map<String, dynamic>> allEmployees =
        await databaseHelper.getEmployees();

    // Filter out employees with employeeId 999
    employees = allEmployees
        .where((employee) => employee['employeeId'] != 999)
        .toList();

    // Initialize isChecked list with the correct length
    isChecked = List<bool>.filled(employees.length, false);

    print(employees.length);

    setState(() {});
  }

  bool anyCheckboxSelected() {
    return isChecked.contains(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          DAppBar.appBar(context, AppLocalizations.of(context)!.salaryDetails),
      body: ListView.builder(
        itemCount: employees.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Checkbox(
              value: isChecked[index],
              onChanged: (bool? value) {
                setState(() {
                  isChecked[index] = value ?? false;
                });
              },
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        TextSpan(
                          text: employees[index]['name'] ??
                              AppLocalizations.of(context)!
                                  .nA, // Display employee's name
                          style: const TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            onTap: () {
              if (!isChecked[index]) {
                // Navigate to ModifyPayData with single selected employee
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ModifyPayData(
                        employeeIndex: employees[index]['employeeId']),
                  ),
                );
              }
            },
          );
        },
      ),
      bottomNavigationBar: employees.isNotEmpty
          ? Padding(
              padding: DPaddingTheme.bottomNavigationBarPadding(context),
              child: PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: () {
                    if (anyCheckboxSelected()) {
                      List<int> selectedEmployeeIds = [];
                      for (int i = 0; i < isChecked.length; i++) {
                        if (isChecked[i]) {
                          selectedEmployeeIds.add(employees[i]['employeeId']);
                        }
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PrintPreview(
                              selectedEmployeeIds: selectedEmployeeIds),
                        ),
                      );
                    } else {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text(AppLocalizations.of(context)!.employee),
                            content: Text(AppLocalizations.of(context)!
                                .pleaseCheckInputData),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(AppLocalizations.of(context)!.oK),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                  tittleText: Text(AppLocalizations.of(context)!.print)),
            )
          : Container(),
    );
  }
}
