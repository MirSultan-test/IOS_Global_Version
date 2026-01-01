import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_rule_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/dialog/dialog.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import 'face_rule_details.dart';

class CustomRules extends StatefulWidget {
  static const routeName = '/rules_list';
  final List<int> empIDs;
  const CustomRules({required this.empIDs, Key? key}) : super(key: key);

  @override
  State<CustomRules> createState() => _CustomRulesState();
}

class _CustomRulesState extends State<CustomRules> {
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
  late List<bool> isChecked;

  String payPeriod = '';

  @override
  void initState() {
    super.initState();
    isChecked = List<bool>.filled(25, false);
    _loadRuleStatuses();
  }
  Future<void> _loadRuleStatuses()async{
    for(var empId in widget.empIDs)
      {
        List<Map<String, dynamic>>? ruleMaps =
        await databaseHelper.getRule(empId,macId: FaceLocalData.adminMacId);

        if(ruleMaps==null)
        {
          await _autoSaveRule(empId);
          // ruleMaps =
          // await databaseHelper.getRule(empId);
        }
      }
    if(widget.empIDs.length==1)
      {
        final result = await databaseHelper.getRule(widget.empIDs[0],macId: FaceLocalData.adminMacId);

        if (result != null) {
          setState(() {
            for (var rule in result) {
              int ruleId = int.parse(rule['ruleId']);
              isChecked[ruleId] = rule['ruleStatus'] == 1;
            }
          });
        }
      }

}

  Future<bool> _autoSaveRule(int id) async {

    final List<Map<String, dynamic>>? rulewithid =
    await databaseHelper.getRule(id,macId: FaceLocalData.adminMacId);
    if (rulewithid != null) return true;

    // Retrieve rules for employee with employeeId = 999
    final List<Map<String, dynamic>>? rules = await databaseHelper.getRule(999,macId: FaceLocalData.adminMacId);




    if (rulewithid == null) {
      await onlyDuplicate999ToThisEmployee(id);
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

          await databaseHelper.insertOrUpdateRule(newRule,macId: FaceLocalData.adminMacId);
        }
      }
    }




    // Retrieve and insert holidays for employee with employeeId = 999
    final List<Map<String, dynamic>> holidays =
    await databaseHelper.getHolidays(999,macId: FaceLocalData.adminMacId);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await databaseHelper.insertHoliday(id, holiday['date'],macId: FaceLocalData.adminMacId);
      }
    }

    return true;
  }

  Future<void> onlyDuplicate999ToThisEmployee(int id) async {
    final Map<String, dynamic>? payData =
    await databaseHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': id,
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

      await databaseHelper.insertOrUpdateEmployee( payPeriod,macId: FaceLocalData.adminMacId);
    }
  }

  // Future<void> _loadRuleStatuses() async {
  //   final result = await databaseHelper.getRule(widget.empID);
  //
  //   if (result != null) {
  //     setState(() {
  //       for (var rule in result) {
  //         int ruleId = int.parse(rule['ruleId']);
  //         isChecked[ruleId] = rule['ruleStatus'] == 1;
  //       }
  //     });
  //   }
  //
  //   final emp = await databaseHelper.getEmployeeById(widget.empID);
  //   setState(() {
  //     payPeriod = emp?['payPeriod'] ?? '';
  //   });
  // }

  Future<void> _saveRule(int ruleId, bool isChecked) async {
    // final  rule = {
    //   'empId': widget.empID,
    //   'ruleId': ruleId.toString(),
    //   'ruleStatus': isChecked ? 1 : 0,
    // };

    for(var empId in widget.empIDs)
      {
        final  rule = {
          'empId': empId,
          'ruleId': ruleId.toString(),
          'ruleStatus': isChecked ? 1 : 0,
        };
        await databaseHelper.insertOrUpdateRule(rule,macId: FaceLocalData.adminMacId);
      }


  }

  void _handleCheckboxChangeOneEmployee(int index, bool? value) {
    bool canChange = true;
    String? message;

    // List of indexes for checkboxes 17-21
    List<int> checkboxes17to21 = [17, 18, 19, 20, 21];

    List<int> checkboxes6to10 = [6, 7, 8, 9];

    // Condition: Disable checkboxes 7 to 10 if checkbox 24 is not selected
    if (checkboxes6to10.contains(index) && !isChecked[23]) {
      canChange = false;
      message = AppLocalizations.of(context)!
          .message4; // Checkbox 23 must be selected before checkboxes 7-10
    }

    // Ensure isChecked[0] is active for all checkboxes
    if (index != 0 && !isChecked[0]) {
      canChange = false;
      message = AppLocalizations.of(context)!
          .message1; // Checkbox 1 must be selected for all others
    }

    // Ensure checkbox 22 is selected before checkbox 11
    if (index == 11 && !isChecked[22]) {
      canChange = false;
      message = AppLocalizations.of(context)!
          .message3; // Checkbox 23 must be selected before checkbox 12
    }

    // Condition: Only one of checkboxes 17-21 can be selected at a time
    if (checkboxes17to21.contains(index) && value == true) {
      for (int i in checkboxes17to21) {
        if (i != index && isChecked[i]) {
          canChange = false;
          message = AppLocalizations.of(context)!
              .message2; // Only one checkbox from 18-22 can be selected
          break;
        }
      }
    }

    if (canChange) {
      setState(() {
        isChecked[index] = value ?? false;
      });
      _saveRule(index, isChecked[index]);
    } else {
      PrimaryDialog.basicDialog(
          context: context,
          tittle: AppLocalizations.of(context)!.notice,
          message: message!,
          buttonTittle: AppLocalizations.of(context)!.oK,
          onPressedDiscard: () async {
            Navigator.of(context).pop();
          });

      // showDialog(
      //   context: context,
      //   barrierDismissible: false,
      //   builder: (BuildContext context) {
      //     return AlertDialog(
      //       title: Text(AppLocalizations.of(context)!.notice),
      //       content: Text(message!),
      //       actions: <Widget>[
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();
      //           },
      //           child: Text(
      //             AppLocalizations.of(context)!.oK,
      //             style: TextStyle(color: Theme.of(context).primaryColor),
      //           ),
      //         ),
      //       ],
      //     );
      //   },
      // );
    }
  }

  void _handleCheckboxChange(int index, bool? value) {
    bool canChange = true;
    String? message;

    // List of indexes for checkboxes 17-21
    List<int> checkboxes17to21 = [17, 18, 19, 20, 21];

    List<int> checkboxes6to10 = [6, 7, 8, 9];

    // Condition: Disable checkboxes 7 to 10 if checkbox 24 is not selected
    if (checkboxes6to10.contains(index) && !isChecked[23]) {
      canChange = false;
      message = AppLocalizations.of(context)!
          .message4; // Checkbox 23 must be selected before checkboxes 7-10
    }

    // Ensure isChecked[0] is active for all checkboxes
    // if (index != 0 && !isChecked[0]) {
    //   canChange = false;
    //   message = AppLocalizations.of(context)!
    //       .message1; // Checkbox 1 must be selected for all others
    // }

    // Ensure checkbox 22 is selected before checkbox 11
    if (index == 11 && !isChecked[22]) {
      canChange = false;
      message = AppLocalizations.of(context)!
          .message3; // Checkbox 23 must be selected before checkbox 12
    }

    // Condition: Only one of checkboxes 17-21 can be selected at a time
    if (checkboxes17to21.contains(index) && value == true) {
      for (int i in checkboxes17to21) {
        if (i != index && isChecked[i]) {
          canChange = false;
          message = AppLocalizations.of(context)!
              .message2; // Only one checkbox from 18-22 can be selected
          break;
        }
      }
    }

    if (canChange) {
      setState(() {
        isChecked[index] = value ?? false;
      });
      _saveRule(index, isChecked[index]);
    } else {
      PrimaryDialog.basicDialog(
          context: context,
          tittle: AppLocalizations.of(context)!.notice,
          message: message!,
          buttonTittle: AppLocalizations.of(context)!.oK,
          onPressedDiscard: () async {
            Navigator.of(context).pop();
          });

      // showDialog(
      //   context: context,
      //   barrierDismissible: false,
      //   builder: (BuildContext context) {
      //     return AlertDialog(
      //       title: Text(AppLocalizations.of(context)!.notice),
      //       content: Text(message!),
      //       actions: <Widget>[
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();
      //           },
      //           child: Text(
      //             AppLocalizations.of(context)!.oK,
      //             style: TextStyle(color: Theme.of(context).primaryColor),
      //           ),
      //         ),
      //       ],
      //     );
      //   },
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize the rules list within the build method
    final localization = AppLocalizations.of(context)!;
    final rules = [
      localization.selectWorkShiftTime,
      localization.selectHoliday,
      localization.selectWeekend,
      localization.workOnHolidaysInsteadOfOtherDays,
      localization.latenessWarningSystem,
      localization.lateComeGoLater,
      localization.lateComeCostOverTime,
      localization.overtimeDoesNotCount,
      localization.weekendOvertime,
      localization.holidayOvertime,
      localization.askForLeave,
      AppLocalizations.of(context)!.specialTimeDocuments,
      localization.replacementDay,
      localization.basicSalaryWithLeaveDeduction,
      localization.pieceRatePayWithLeaveImpact,
      localization.lateAttendancePenalty,
      localization.earlyDepartureDeduction,
      localization.halfOrFullDayDeduction,
      localization.hourlyRateForLateness,
      localization.noTolerancePolicy,
      localization.incrementalLatenessPenalty,
      localization.shiftSpecificLatenessDeductions,
      localization.missedPunch,
      //localization.missedFullDay,
      localization.selectOvertime,
      AppLocalizations.of(context)!.setTotalLeaveDays,
    ];

    return Scaffold(
      appBar: DAppBar.appBar(context,AppLocalizations.of(context)!.rule,),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: payPeriod.toLowerCase() == 'hourly' ? 1 : rules.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Checkbox(
                    value: isChecked[index],
                    onChanged: (bool? value) {
                      if(widget.empIDs.length==1)
                        {
                          _handleCheckboxChangeOneEmployee(index, value);
                        }else
                          {
                            _handleCheckboxChange(index, value);

                          }
                    },
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${index + 1}.  ', // Serial number
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight
                                        .w500), // Bold font for serial number
                              ),
                              TextSpan(
                                  text: rules[index],
                                  style:
                                  TextStyle(fontSize: 14.sp) // Rule title
                              ),
                            ],
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 20.sp),
                    ],
                  ),
                  onTap: () {
                    if (isChecked[index]) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomRuleDetail(
                              rule: rules[index],
                              ruleId: index,
                              empIds: widget.empIDs,
                          ),
                        ),
                      );
                    } else {
                      PrimaryDialog.basicDialog(
                          context: context,
                          tittle: AppLocalizations.of(context)!.notice,
                          message: AppLocalizations.of(context)!
                              .selectRuleToSeeDetails,
                          buttonTittle: AppLocalizations.of(context)!.oK,
                          onPressedDiscard: () async {
                            Navigator.of(context).pop();
                          });
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
