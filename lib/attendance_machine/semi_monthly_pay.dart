import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../default/app_bar.dart';
import '../default/toaster.dart';
import 'database/attendance_db.dart';

class SemiMonthlyPay extends StatefulWidget {
  static const routeName = '/semiMonthlyPay';
  final int empID;
  const SemiMonthlyPay({required this.empID, super.key});

  @override
  State<SemiMonthlyPay> createState() => _SemiMonthlyPayState();
}

class _SemiMonthlyPayState extends State<SemiMonthlyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isOvertimeSalarySelected = false;

  final TextEditingController basicSalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  final TextEditingController enterPerDaySalary = TextEditingController();
  final TextEditingController countTime = TextEditingController();

  String? selectedStartDayRange1;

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
    final DatabaseHelper databaseHelper = DatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empID);
    if (employeeData != null) {
      setState(() {
        basicSalary.text = employeeData['salary'] ?? '';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        selectedStartDayRange1 = employeeData['hourlyRate'] ?? '';

        selectedOvertimeOption = employeeData['isSelectedFixedHourlyRate'] == 'true' ? 1 : 0;
        isEnterPerDaySalarySelected = selectedOvertimeOption == 0;
        isOvertimeSalarySelected = selectedOvertimeOption == 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: appBar2(localizations.semiMonthlyPay, context),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 30,
              ),
              Row(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2.3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        localizations.basicSalary,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: TextField(
                      controller: basicSalary,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: localizations.enterBasicSalary,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 8.h,
              ),
              Row(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2.3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        AppLocalizations.of(context)!.selectDays,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: DropdownButton2<String>(
                      value: selectedStartDayRange1,
                      onChanged: (value) {
                        setState(() {
                          selectedStartDayRange1 = value;
                        });
                      },
                      items: List.generate(
                        17,
                        (index) => DropdownMenuItem<String>(
                          value: (index + 1).toString(),
                          child: Center(
                            // Center the text inside the dropdown items
                            child: Text((index + 1).toString()),
                          ),
                        ),
                      ).toList(),
                      dropdownDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey),
                      ),
                      buttonDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey), // Adding border to match OutlineInputBorder
                      ),
                      buttonPadding: const EdgeInsets.symmetric(horizontal: 20),
                      buttonWidth: MediaQuery.of(context).size.width / 2,
                      dropdownWidth: MediaQuery.of(context).size.width / 2, // Match the width
                      dropdownMaxHeight: 200.h, // Limit the dropdown height
                      scrollbarAlwaysShow: true,
                      selectedItemHighlightColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      underline: SizedBox.shrink(), // Remove the underline
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height / 30,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  localizations.selectOvertimeRate,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
                ),
              ),
              SizedBox(
                height: 10.h,
              ),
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
                                  Text(localizations.perDaySalary),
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
                                  Text(localizations.overtimeDay),
                                ],
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: enterOvertime,
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: localizations.enterOvertimeRate,
                                  border: const OutlineInputBorder(),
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
              SizedBox(
                height: 10.h,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  localizations.details,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text.rich(
                  TextSpan(text: '\n• ${localizations.fromHere3}'),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _saveEmployee,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
                  ),
                  child: Text(
                    localizations.save,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveEmployee() async {
    if (basicSalary.text.isEmpty || selectedStartDayRange1 == null) {
      Toaster.error(AppLocalizations.of(context)!.fillInAllField);
      return;
    }

    final Map<String, dynamic> newEmployee = {
      'employeeId': widget.empID,
      'payPeriod': 'semiMonthly',
      'salary': basicSalary.text,
      'otherSalary': '0',
      'leave': '',
      'hourlyRate': selectedStartDayRange1,
      'overtimeSalary': '',
      'overtimeFixed': selectedOvertimeOption == 1 ? enterOvertime.text : '',
      'selectedOvertimeOption': selectedOvertimeOption,
      'isSelectedFixedHourlyRate': selectedOvertimeOption == 1 ? 'true' : 'false',
    };

    final DatabaseHelper databaseHelper = DatabaseHelper();
    await databaseHelper.insertOrUpdateEmployee(context, newEmployee);

    Toaster.success(AppLocalizations.of(context)!.employeeDataAddedSuccessfully);

    Navigator.pop(context); // First pop
    Navigator.pop(context); // Second pop
  }
}
