import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_monthly_pay.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/user_guide_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import 'face_bi_weekly_pay.dart';
import 'face_hourly_page.dart';
import 'face_normal_monthly_pay.dart';
import 'face_semi_month_pay.dart';
import 'face_weekly_page.dart';

class facePayPeriod extends StatefulWidget {
  static const routeName = '/payPeriod';
  final int empID;
  final String macId;
  final void Function(int?)? onChanged;

  const facePayPeriod({required this.empID, required this.macId, required this.onChanged, Key? key}) : super(key: key);

  @override
  State<facePayPeriod> createState() => _facePayPeriodState();
}

class _facePayPeriodState extends State<facePayPeriod> {
  int selectedRadioIndex2 = -1;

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
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    Map<String, dynamic>? employeeData =
    await databaseHelper.getEmployeeById(widget.empID, macId: FaceLocalData.adminMacId);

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
          IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => UserGuidePage()));
              },
              icon: Icon(
                Icons.help_outline,
                size: 20.h,
              )),
          SizedBox(
            width: 10.w,
          ),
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
                    title: AppLocalizations.of(context)!.normalMonth, // Pass empID if needed
                    targetPage: FaceNormalMonthlyPay(
                      empID: widget.empID,
                      macId: widget.macId,
                    )),
                _buildRadioListTile(
                  value: 1,
                  title: AppLocalizations.of(context)!.monthly,
                  targetPage: FaceMonthlyPay(
                    empID: widget.empID,
                    macId: widget.macId,
                  ), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 2,
                  title: AppLocalizations.of(context)!.semiMonthly,
                  targetPage: FaceSemiMonthlyPay(empID: widget.empID, macId: widget.macId),
                ),
                _buildRadioListTile(
                  value: 3,
                  title: AppLocalizations.of(context)!.biWeekly,
                  targetPage: FaceBiWeeklyPay(empID: widget.empID, macId: widget.macId), // Pass empID if needed
                ),
                _buildRadioListTile(
                  value: 4,
                  title: AppLocalizations.of(context)!.weekly,
                  targetPage: FaceWeeklyPay(empID: widget.empID, macId: widget.macId),
                ),
                _buildRadioListTile(
                  value: 5,
                  title: AppLocalizations.of(context)!.hourly,
                  targetPage: FaceHourlyPay(empID: widget.empID, macId: widget.macId,), // Pass empID if needed
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
