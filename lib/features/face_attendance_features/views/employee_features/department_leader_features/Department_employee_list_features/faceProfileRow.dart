import 'dart:async';
import 'dart:typed_data';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_rule_details.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/leaves_features/leave_application_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../models/employee.dart';
import 'dept_face_rule_details.dart';

class FaceProfileRow extends StatefulWidget {
  final Employee employee;
  final int index;
  final Map<String,dynamic> permissions;

  FaceProfileRow({required this.employee,required this.permissions, required this.index});

  @override
  State<FaceProfileRow> createState() => _FaceProfileRowState();
}

class _FaceProfileRowState extends State<FaceProfileRow> {
  final GlobalKey _key = GlobalKey();
  final dbHelper = faceDatabaseHelper();

  Future<bool> isValidImage(Uint8List data) async {
    try {
      await decodeImageFromList(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      margin: EdgeInsets.symmetric(vertical: 6,horizontal: 20),
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Color(0x1A004368)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20.h,
            backgroundImage: MemoryImage(widget.employee.imageFile!),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Text(
              "${widget.employee.name!.split("<").first}(${widget.employee.contactEmail.length>1?widget.employee.contactEmail.split("|").last:""})",
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: DColors.primary),
            ),
          ),
          GestureDetector(
            key: _key,
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if(widget.permissions['apply']!='1'&&widget.permissions['shift_time']!='1') {
                DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.youDontHavePermission} ");
                return;
              }
              // print(widget.permissions['apply']);
              _showPopupMenu(context, _key);
              },
            child: SvgPicture.asset(
              DIcons.row_icon,
              height: 24.h,
            ),
          ),
        ],
      ),
    );
  }

  void _showPopupMenu(BuildContext context, GlobalKey key) async {
    final RenderBox renderBox =
    key.currentContext?.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(
      Offset.zero,
    ); // Get the position of the widget
    final size = renderBox.size; // Get the size of the widget
    print("${size.height},${size.width}");
    final selection = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        (MediaQuery.of(context).size.width / 2), // X position, centered
        offset.dy - 10 + 2 * size.height, // Y position, just below the widget
        (MediaQuery.of(context).size.width / 2),
        offset.dy + size.height + 100,
      ),
      items: [
       if(widget.permissions['apply']=='1') PopupMenuItem(
          value: 'apply',
          child: ListTile(
            leading: Icon(Icons.assignment_outlined,
                // weight: 15,
                color: DColors.primary,
                size: 20.sp),
            minLeadingWidth: 20,
            dense: true,
            title: Text(
              '${AppLocalizations.of(context)?.applyForLeave}',
              style: TextStyle(fontSize: 12.sp),
            ),
            titleTextStyle: TextStyle(
              fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ),

        if(widget.permissions['shift_time']=='1') PopupMenuItem(
          value: 'set_shift_time',
          child: ListTile(
            leading: Icon(Icons.lock_clock,
                // weight: 15,
                color: DColors.primary,
                size: 20.sp),
            minLeadingWidth: 20,
            dense: true,
            title: Text(
              '${AppLocalizations.of(context)?.setShiftTime}',
              style: TextStyle(fontSize: 12.sp),
            ),
            titleTextStyle: TextStyle(
              fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ),
        // if(widget.permissions['set_holiday']=='0')
        //   PopupMenuItem(
        //   value: 'set_holiday',
        //   child: ListTile(
        //     leading: Icon(Icons.event_available,
        //         // weight: 15,
        //         color: DColors.primary,
        //         size: 20.sp),
        //     minLeadingWidth: 20,
        //     dense: true,
        //     title: Text(
        //       'Set Holiday',
        //       style: TextStyle(fontSize: 12.sp),
        //     ),
        //     titleTextStyle: TextStyle(
        //       fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
        //       fontWeight: FontWeight.w500,
        //       color: DColors.primary,
        //     ),
        //   ),
        // ),


      ],
      elevation: 8.0,
    );

    if (selection == 'apply') {
      Navigator.push(context, MaterialPageRoute(builder: (context)=>LeaveApplicationForm(employee: widget.employee,)));
    }
    else if(selection=='set_shift_time'){

      _saveRule(0, true);
      if (widget.employee.payPeriod == '999') {
        await copyPayPeriodToEmpId();
      }
      if (widget.employee.salaryRules == '999') {
        await _autoSaveRule();
      }
      Navigator.push(context, MaterialPageRoute(builder: (context)=>DeptfaceRuleDetail(rule: AppLocalizations.of(context)!.selectWorkShiftTime, empId: int.parse(widget.employee.employeeId), ruleId: 0,employee: widget.employee,)));
    }
    else if(selection =='set_holiday')
      {
        _saveRule(0, true);
        if (widget.employee.payPeriod == '999') {
          await copyPayPeriodToEmpId();
        }
        if (widget.employee.salaryRules == '999') {
          await _autoSaveRule();
        }
        Navigator.push(context, MaterialPageRoute(builder: (context)=>DeptfaceRuleDetail(rule: AppLocalizations.of(context)!.selectHoliday, empId: int.parse(widget.employee.employeeId), ruleId: 1,employee: widget.employee,)));
      }
  }

  Future<void> _saveRule(int ruleId, bool isChecked) async {
    final rule = {
      'empId': widget.employee.employeeId,
      'ruleId': ruleId.toString(),
      'ruleStatus': isChecked ? 1 : 0,
    };

    await dbHelper.insertOrUpdateRule(rule,macId: FaceLocalData.employeeMacId);
  }

  Future<void> copyPayPeriodToEmpId() async {
    Map<String, dynamic>? payData =
    await dbHelper.getEmployeeById(int.parse(widget.employee.employeeId),macId: FaceLocalData.employeeMacId);
    if(payData==null)
    {
      payData = await dbHelper.getEmployeeById(999,macId: FaceLocalData.employeeMacId);
      if (payData != null && payData.isNotEmpty) {
        final payPeriod = {
          'employeeId': int.parse(widget.employee.employeeId),
          'name': payData['name'],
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

        await dbHelper.insertOrUpdateEmployee( payPeriod,macId: FaceLocalData.employeeMacId);
      }
    }


  }

  Future<bool> _autoSaveRule() async {
    int id = int.parse(widget.employee.employeeId);

    final List<Map<String, dynamic>>? rulewithid =
    await dbHelper.getRule(id,macId: FaceLocalData.employeeMacId);
    if (rulewithid != null) return true;

    // Retrieve rules for employee with employeeId = 999
    final List<Map<String, dynamic>>? rules = await dbHelper.getRule(999,macId: FaceLocalData.employeeMacId);

    // if this employee id not on the payperiod table then other code break because of table relation:

    if (rulewithid == null) {
      await copyPayPeriodToEmpId();
    }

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

          await dbHelper.insertOrUpdateRule(newRule,macId: FaceLocalData.employeeMacId);
        }
      }
    }

    // Retrieve and insert holidays for employee with employeeId = 999
    final List<Map<String, dynamic>> holidays =
    await dbHelper.getHolidays(999,macId: FaceLocalData.employeeMacId);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await dbHelper.insertHoliday(id, holiday['date'],macId: FaceLocalData.employeeMacId);
      }
    }
    return true;
  }
}
