import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_bi_weekly_pay.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_hourly_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_monthly_pay.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_normal_monthly_pay.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_semi_month_pay.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_weekly_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_monthly_pay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../widgets/user_guide_page.dart';
import 'face_bi_weekly_pay.dart';
import 'face_hourly_page.dart';
import 'face_normal_monthly_pay.dart';
import 'face_semi_month_pay.dart';
import 'face_weekly_page.dart';

class customPayPeriod extends StatefulWidget {
  static const routeName = '/payPeriod';
  final List<int> empIDs;

  final void Function(int?)? onChanged;

  const customPayPeriod(
      {required this.empIDs, required this.onChanged, Key? key})
      : super(key: key);

  @override
  State<customPayPeriod> createState() => _customPayPeriodState();
}

class _customPayPeriodState extends State<customPayPeriod> {
  int selectedRadioIndex2 = -1;
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  void _handleRadioValueChange(int? value) {
    setState(() {
      selectedRadioIndex2 = value!;

      widget.onChanged?.call(value); // Call the onChanged callback if provided
    });
  }

  Future<void> _loadEmployeeData() async {
    for (var empId in widget.empIDs) {
      Map<String, dynamic>? payData =
          await databaseHelper.getEmployeeById(empId,macId: FaceLocalData.adminMacId);
      if (payData == null) {
        await _autoSavePayPeriod(empId);

        // payData = await databaseHelper.getEmployeeById(empId);
      }
    }
    if(widget.empIDs.length==1)
      {
        _loadEmployeeDataForOne(widget.empIDs[0]);
      }
  }

  Future<void> _loadEmployeeDataForOne(int empID) async {
    Map<String, dynamic>? employeeData =
    await databaseHelper.getEmployeeById(empID,macId: FaceLocalData.adminMacId);

    if (employeeData != null) {
      setState(() {
        String payPeriod = employeeData['payPeriod'] ?? '';
        switch (payPeriod) {
          case 'normalMonthly':
            selectedRadioIndex2 = 0;
            break;
          case 'monthly':
            selectedRadioIndex2 = 1;
            break;
          case 'semiMonthly':
            selectedRadioIndex2 = 2;
            break;
          case 'biWeekly':
            selectedRadioIndex2 = 3;
            break;
          case 'weekly':
            selectedRadioIndex2 = 4;
            break;
          case 'hourly':
            selectedRadioIndex2 = 5;
            break;
          default:
            selectedRadioIndex2 = 0;
        }
        widget.onChanged?.call(selectedRadioIndex2);
      });
    }
  }

  Future<bool> _autoSavePayPeriod(int id) async {
    // Retrieve rules for employee with employeeId = 999
    final Map<String, dynamic>? payDatawithId =
        await databaseHelper.getEmployeeById(id,macId: FaceLocalData.adminMacId);
    if (payDatawithId != null) {
      return true;
    }

    final Map<String, dynamic>? payData =
        await databaseHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);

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

      await databaseHelper.insertOrUpdateEmployee( payPeriod,macId: FaceLocalData.adminMacId);
    }
    return true;
  }


  Widget _buildRadioListTile({
    required int value,
    required String title,
    Widget? targetPage,
  }) {
    bool isSelected = selectedRadioIndex2 == value;
    return Row(
      children: [
        Radio(
          value: value,
          groupValue: selectedRadioIndex2,
          onChanged: _handleRadioValueChange,
        ),
        Expanded(
          child: IgnorePointer(
            ignoring: !isSelected && selectedRadioIndex2 != -1,
            child: Opacity(
              opacity: isSelected || selectedRadioIndex2 == -1 ? 1.0 : 0.4,
              child: ListTile(
                title: Text(
                  title,
                  style: TextStyle(fontSize: 14.sp),
                ),
                trailing: Icon(Icons.arrow_right_outlined),
                onTap: () {
                  if (targetPage == null) return;
                  if (isSelected || selectedRadioIndex2 == -1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => targetPage,
                      ),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.payPeriod}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: [
          IconButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>UserGuidePage()));
          }, icon: Icon(Icons.help_outline,size: 20.h,)),
          SizedBox(width: 10.w,),
        ],
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Padding(
            padding: REdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRadioListTile(
                    value: 0,
                    title: AppLocalizations.of(context)!.normalMonth,
                    // Pass empID if needed
                    targetPage: CustomNormalMonthlyPay(empIDs: widget.empIDs)),
                _buildRadioListTile(
                  value: 1,
                  title: AppLocalizations.of(context)!.monthly,
                  targetPage: CustomMonthlyPay(
                      empIDs: widget.empIDs), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 2,
                  title: AppLocalizations.of(context)!.semiMonthly,
                  targetPage: CustomSemiMonthlyPay(
                      empIDs: widget.empIDs), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 3,
                  title: AppLocalizations.of(context)!.biWeekly,
                  targetPage: CustomBiWeeklyPay(
                      empIDs: widget.empIDs), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 4,
                  title: AppLocalizations.of(context)!.weekly,
                  targetPage: CustomWeeklyPay(
                      empIDs: widget.empIDs), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 5,
                  title: AppLocalizations.of(context)!.hourly,
                  targetPage: CustomHourlyPay(
                      empIDs: widget.empIDs), // Pass empID if needed
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
