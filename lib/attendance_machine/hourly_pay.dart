import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../default/app_bar.dart';
import '../default/toaster.dart';
import 'database/attendance_db.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HourlyPay extends StatefulWidget {
  static const routeName = '/hourlyPay';
  final int empID;
  const HourlyPay({required this.empID, super.key});

  @override
  State<HourlyPay> createState() => _HourlyPayState();
}

class _HourlyPayState extends State<HourlyPay> {
  int? selectedOvertimeOption;

  bool isEnterPerDaySalarySelected = false;
  bool isOvertimeSalarySelected = false;

  final TextEditingController inputHour = TextEditingController();
  final TextEditingController basicSalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  final TextEditingController enterPerDaySalary = TextEditingController();
  final TextEditingController countTime = TextEditingController();

  @override
  void dispose() {
    inputHour.dispose();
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
      } else if (value == 1) {
        enterPerDaySalary.text = '';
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
        countTime.text = employeeData['hourlyRate'] ?? '';

        selectedOvertimeOption =
            employeeData['isSelectedFixedHourlyRate'] == 'true' ? 1 : 0;
        isEnterPerDaySalarySelected = selectedOvertimeOption == 0;
        isOvertimeSalarySelected = selectedOvertimeOption == 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: appBar2(AppLocalizations.of(context)!.hourlyPay, context),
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
                      padding: REdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.basedHour,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: TextField(
                      controller: inputHour,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: '1',
                        border: OutlineInputBorder(),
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
                      padding: REdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.hourlySalary,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: TextField(
                      controller: basicSalary,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.enterBasicSalary,
                        border: OutlineInputBorder(),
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
                      padding: REdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.countedUntil,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: TextField(
                      controller: countTime,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.countedUntil,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height / 30,
              ),
              Padding(
                padding: REdgeInsets.symmetric(
                  horizontal: 15,
                ),
                child: Text(
                  AppLocalizations.of(context)!.details,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xffb004368)),
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: REdgeInsets.symmetric(
                  horizontal: 15,
                ),
                child: Text.rich(
                  TextSpan(text: '\n• ${AppLocalizations.of(context)!.fromHere}'),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _saveEmployee,
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.save,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveEmployee() async {
    if (basicSalary.text.isEmpty && inputHour.text.isEmpty) {
      Toaster.error(AppLocalizations.of(context)!.fillInAllField);
      return;
    }

    final Map<String, dynamic> newEmployee = {
      'employeeId': widget.empID,
      'payPeriod': 'hourly',
      'salary': basicSalary.text,
      'otherSalary': '0',
      'hourlyRate': countTime.text,
      'overtimeSalary': '',
      'overtimeFixed': '',
      'selectedOvertimeOption': '',
      'isSelectedFixedHourlyRate': '',
    };

    final DatabaseHelper databaseHelper = DatabaseHelper();
    await databaseHelper.insertOrUpdateEmployee(context, newEmployee);

    Toaster.success(
        AppLocalizations.of(context)!.employeeDataAddedSuccessfully);

    Navigator.pop(context); // First pop
    Navigator.pop(context); // Second pop
  }
}
