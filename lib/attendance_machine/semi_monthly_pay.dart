import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../common_function/style/button/primary_button.dart';
import '../default/app_bar.dart';
import '../utility/default_sizes/sizes.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import '../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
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
        String? fetchedValue = employeeData['hourlyRate'];
        selectedStartDayRange1 =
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
  }

  final ValueNotifier<String?> selectedStartDayRange =
      ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.semiMonthlyPay),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height / 30),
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
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: localizations.enterBasicSalary,
                        border: const OutlineInputBorder(),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2.3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        AppLocalizations.of(context)!.selectDays,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: DropdownButton2<String>(
                      items: List.generate(
                        17,
                        (index) => DropdownItem<String>(
                          value: (index + 1).toString(),
                          child: Center(
                            child: Text(
                              (index + 1).toString(),
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black),
                            ),
                          ),
                        ),
                      ).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStartDayRange.value = value;
                          selectedStartDayRange1 = value;
                        });
                      },
                      valueListenable: selectedStartDayRange,
                      hint: Text(selectedStartDayRange1 ?? "1",
                          style: Theme.of(context).textTheme.bodyLarge),
                      underline: SizedBox(),
                      buttonStyleData: ButtonStyleData(
                        height: 50,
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
              SizedBox(height: MediaQuery.of(context).size.height / 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  localizations.selectOvertimeRate,
                  style: const TextStyle(
                      fontSize: 18,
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
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Padding(
                    padding: REdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 160.w, // Instead of hard MediaQuery
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: 0,
                                    groupValue: selectedOvertimeOption,
                                    onChanged: handleRadioValueChanged,
                                  ),
                                  Expanded(
                                    child: Text(
                                      localizations.perDaySalary,
                                      style: TextStyle(fontSize: 14.sp),
                                      softWrap: true,
                                      maxLines: 2,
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
                              width: 160.w,
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: 1,
                                    groupValue: selectedOvertimeOption,
                                    onChanged: handleRadioValueChanged,
                                  ),
                                  Expanded(
                                    child: Text(
                                      localizations.overtimeDay,
                                      style: TextStyle(fontSize: 14.sp),
                                      softWrap: true,
                                      maxLines: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: TextField(
                                controller: enterOvertime,
                                keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: localizations.enterOvertimeRate,
                                  labelStyle: TextStyle(fontSize: 12.sp),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  floatingLabelBehavior: FloatingLabelBehavior.never,
                                ),
                                style: TextStyle(fontSize: 14.sp),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  localizations.details,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xffb004368)),
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text.rich(
                  TextSpan(text: '\n• ${localizations.fromHere3}'),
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
      ),
    );
  }

  Future<void> _saveEmployee() async {
    if (basicSalary.text.isEmpty || selectedStartDayRange1 == null) {
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.fillInAllField);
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
      'isSelectedFixedHourlyRate':
          selectedOvertimeOption == 1 ? 'true' : 'false',
    };

    final DatabaseHelper databaseHelper = DatabaseHelper();
    await databaseHelper.insertOrUpdateEmployee(context, newEmployee);

    DSnackBar.successSnackBar(
        title: AppLocalizations.of(context)!.employeeDataAddedSuccessfully);

    Navigator.pop(context); // First pop
    Navigator.pop(context); // Second pop
  }
}
