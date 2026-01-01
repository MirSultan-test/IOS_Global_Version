import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../common_function/style/button/primary_button.dart';
import '../default/app_bar.dart';
import '../utility/default_sizes/sizes.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import '../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'database/attendance_db.dart';

class WeeklyPay extends StatefulWidget {
  static const routeName = '/weeklyPay';
  final int empID;
  const WeeklyPay({required this.empID, super.key});

  @override
  State<WeeklyPay> createState() => _WeeklyPayState();
}

class _WeeklyPayState extends State<WeeklyPay> {
  int? selectedOvertimeOption;
  bool isEnterPerDaySalarySelected = false;
  bool isOvertimeSalarySelected = false;

  final TextEditingController inputWeek = TextEditingController();
  final TextEditingController basicSalary = TextEditingController();
  final TextEditingController enterOvertime = TextEditingController();
  final TextEditingController enterPerDaySalary = TextEditingController();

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
    final DatabaseHelper databaseHelper = DatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empID);
    if (employeeData != null) {
      setState(() {
        basicSalary.text = employeeData['salary'] ?? '';
        inputWeek.text = employeeData['hourlyRate'] ?? '';
        enterPerDaySalary.text = employeeData['overtimeSalary'] ?? '';
        enterOvertime.text = employeeData['overtimeFixed'] ?? '';
        selectedWeekdayEnglish = employeeData['leave'] != ''
            ? employeeData['leave']
            : AppLocalizations.of(context)!.sunday;
        selectedWeekdayLocalized = _getLocalizedWeekday(selectedWeekdayEnglish);

        selectedOvertimeOption =
            employeeData['isSelectedFixedHourlyRate'] == 'true' ? 1 : 0;
        isEnterPerDaySalarySelected = selectedOvertimeOption == 0;
        isOvertimeSalarySelected = selectedOvertimeOption == 1;
      });
    }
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

  String _getEnglishWeekday(String localizedDay) {
    final localizations = AppLocalizations.of(context)!;

    // Create a Map for localized day names to English day names
    final Map<String, String> localizedToEnglish = {
      localizations.monday: 'Monday',
      localizations.tuesday: 'Tuesday',
      localizations.wednesday: 'Wednesday',
      localizations.thursday: 'Thursday',
      localizations.friday: 'Friday',
      localizations.saturday: 'Saturday',
      localizations.sunday: 'Sunday',
    };

    // Lookup the English day name using the Map
    return localizedToEnglish[localizedDay] ??
        AppLocalizations.of(context)!.sunday;
  }

  void _handleWeekdayChange(String? newValue) {
    if (newValue != null) {
      setState(() {
        selectedWeekdayLocalized = newValue;
        selectedWeekdayLocalized1.value = newValue;
        selectedWeekdayEnglish = _getEnglishWeekday(selectedWeekdayLocalized!);
      });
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
    final weekdayNames = [
      localizations.monday,
      localizations.tuesday,
      localizations.wednesday,
      localizations.thursday,
      localizations.friday,
      localizations.saturday,
      localizations.sunday,
    ];

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: DAppBar.appBar(context, localizations.weeklyPay),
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
                        localizations.inputWeek,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: TextField(
                      controller: inputWeek,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: localizations.enterWeek,
                        border: const OutlineInputBorder(),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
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
                        floatingLabelBehavior: FloatingLabelBehavior.never,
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
                        localizations.selectWeekStartDay,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: DropdownButton2<String>(
                      items: weekdayNames
                          .map((day) => DropdownItem<String>(
                                value: day,
                                child: Text(day,
                                    style: Theme.of(context).textTheme.bodyLarge),
                              ))
                          .toList(),
                      onChanged: _handleWeekdayChange,
                      valueListenable: selectedWeekdayLocalized1,
                      hint: Text(
                          selectedWeekdayLocalized ??
                              AppLocalizations.of(context)!.sunday,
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
              SizedBox(
                height: MediaQuery.of(context).size.height / 30,
              ),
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
              SizedBox(
                height: 10.h,
              ),
              Padding(
                padding: REdgeInsets.all(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F6F7),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Padding(
                    padding: REdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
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
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: true,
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
                            Expanded(
                              flex: 2,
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
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: enterOvertime,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: InputDecoration(
                                  labelText: localizations.enterOvertimeRate,
                                  labelStyle: TextStyle(fontSize: 12.sp),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.never,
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
              SizedBox(
                height: 10.h,
              ),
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
    if (basicSalary.text.isEmpty && inputWeek.text.isEmpty) {
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.fillInAllField);
      return;
    }

    final Map<String, dynamic> newEmployee = {
      'employeeId': widget.empID,
      'payPeriod': 'weekly',
      'salary': basicSalary.text,
      'otherSalary': '0',
      'leave': selectedWeekdayEnglish,
      'hourlyRate': inputWeek.text,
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

    Navigator.of(context).pop(true);
    Navigator.of(context).pop(true);
  }
}
