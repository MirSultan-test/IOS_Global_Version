import 'dart:convert';

import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/hourly_guide_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/userdatabase.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../services/employee_api_service.dart';
import '../../../../services/isolate_service.dart';
import '../../navigation_features/admin_navigation_page.dart';
import 'face_normal_monthly_pay.dart';

class FaceHourlyPay extends StatefulWidget {
  static const routeName = '/hourlyPay';
  final int empID;
  final String macId;

  const FaceHourlyPay({required this.empID, super.key, required this.macId});

  @override
  State<FaceHourlyPay> createState() => _FaceHourlyPayState();
}

class _FaceHourlyPayState extends State<FaceHourlyPay> {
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
    final employeeData = await databaseHelper.getEmployeeById(widget.empID,macId: FaceLocalData.adminMacId);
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
                        TextSpan(text: AppLocalizations.of(context)!.hourlyDetails),
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),

                    SizedBox(height: DSizes.spaceBtwItems),

                    // Save Button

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

    final Map<String, dynamic> newEmployee = {
      'employeeId': widget.empID,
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
}
