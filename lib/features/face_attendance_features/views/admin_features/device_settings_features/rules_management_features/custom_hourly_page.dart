import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../widgets/hourly_guide_page.dart';

class CustomHourlyPay extends StatefulWidget {
  static const routeName = '/hourlyPay';
  final List<int> empIDs;

  const CustomHourlyPay({required this.empIDs, super.key});

  @override
  State<CustomHourlyPay> createState() => _CustomHourlyPayState();
}

class _CustomHourlyPayState extends State<CustomHourlyPay> {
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
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final employeeData = await databaseHelper.getEmployeeById(widget.empIDs[0],macId: FaceLocalData.adminMacId);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.hourlyPay,
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: [
          IconButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>HourlyGuidePage()));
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

            // Define consistent widths
            Builder(
              builder: (context) {
                final double leftColumnWidth = MediaQuery.of(context).size.width * 0.42;
                final double rightColumnWidth = MediaQuery.of(context).size.width * 0.46;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Based Hour Row
                    Row(
                      children: [
                        SizedBox(
                          width: leftColumnWidth,
                          child: Padding(
                            padding: REdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              AppLocalizations.of(context)!.basedHour,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: rightColumnWidth,
                          child: TextField(
                            controller: inputHour,
                            enabled: false,
                            style: TextStyle(fontSize: 14.sp),
                            decoration: InputDecoration(
                              labelText: '1',
                              border: OutlineInputBorder(),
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

                    SizedBox(height: 8.h),

                    // Hourly Salary Row
                    Row(
                      children: [
                        SizedBox(
                          width: leftColumnWidth,
                          child: Padding(
                            padding: REdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              AppLocalizations.of(context)!.hourlySalary,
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
                              labelText: AppLocalizations.of(context)!.enterBasicSalary,
                              border: OutlineInputBorder(),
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

                    SizedBox(height: 8.h),

                    // Counted Until Row
                    Row(
                      children: [
                        SizedBox(
                          width: leftColumnWidth,
                          child: Padding(
                            padding: REdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              AppLocalizations.of(context)!.countedUntil,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: rightColumnWidth,
                          child: TextField(
                            controller: countTime,
                            style: TextStyle(fontSize: 14.sp),
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.countedUntil,
                              labelStyle: TextStyle(fontSize: 14.sp),
                              border: OutlineInputBorder(),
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

                    SizedBox(height: MediaQuery.of(context).size.height / 30),

                    // Details Section
                    Padding(
                      padding: REdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        AppLocalizations.of(context)!.details,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffb004368),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: REdgeInsets.symmetric(horizontal: 15),
                      child: Text.rich(
                        TextSpan(text:AppLocalizations.of(context)!.hourlyDetails),
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),

                    SizedBox(height: DSizes.spaceBtwItems),

                  ],
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar:  Padding(
        padding: REdgeInsets.symmetric(horizontal: 15,vertical: 15),
        child: PrimaryButton(
          height: DSizes.buttonHeight,
          onPressed: _saveEmployee,
          tittleText: Text(AppLocalizations.of(context)!.save),
        ),
      ),
    );
  }

  Future<void> _saveEmployee() async {
    if (basicSalary.text.isEmpty && inputHour.text.isEmpty) {
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.fillInAllField);
      return;
    }

    // final Map<String, dynamic> newEmployee = {
    //   'employeeId': widget.empID,
    //   'name': '',
    //   'payPeriod': 'hourly',
    //   'salary': basicSalary.text,
    //   'otherSalary': '0',
    //   'hourlyRate': countTime.text.isEmpty?"60":countTime.text,
    //   'overtimeSalary': '',
    //   'overtimeFixed': '',
    //   'selectedOvertimeOption': '',
    //   'isSelectedFixedHourlyRate': '',
    //   'shift': "Morning"
    // };
    List<Map<String,dynamic>> allNewEmployee = [];
    for(var empId in widget.empIDs)
      {
        final Map<String, dynamic> newEmployee = {
          'employeeId': empId,
          'name': '8',
          'payPeriod': 'hourly',
          'salary': basicSalary.text,
          'otherSalary': null,
          'hourlyRate': countTime.text.isEmpty?"60":countTime.text,
          'overtimeSalary': '',
          'overtimeFixed': '',
          'selectedOvertimeOption': '',
          'isSelectedFixedHourlyRate': '',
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
