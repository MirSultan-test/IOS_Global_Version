import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/faceRuleSelectionGuidePage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../common_function/style/dialog/dialog.dart';
import '../../../../../../default/app_bar.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import 'face_rule_details.dart';

class FaceRules extends StatefulWidget {
  static const routeName = '/rules_list';
  final int empID;
  const FaceRules({required this.empID, Key? key}) : super(key: key);

  @override
  State<FaceRules> createState() => _FaceRulesState();
}

class _FaceRulesState extends State<FaceRules> {
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
  late List<bool> isChecked;

  String payPeriod = '';

  @override
  void initState() {
    super.initState();
    isChecked = List<bool>.filled(25, false);
    _loadRuleStatuses();
  }

  Future<void> _loadRuleStatuses() async {
    final result = await databaseHelper.getRule(widget.empID,macId: FaceLocalData.adminMacId);

    if (result != null) {
      setState(() {
        for (var rule in result) {
          int ruleId = int.parse(rule['ruleId']);
          isChecked[ruleId] = rule['ruleStatus'] == 1;
        }
      });
    }

    final emp = await databaseHelper.getEmployeeById(widget.empID,macId: FaceLocalData.adminMacId);
    setState(() {
      payPeriod = emp?['payPeriod'] ?? '';
    });
  }

  Future<void> _saveRule(int ruleId, bool isChecked) async {
    final rule = {
      'empId': widget.empID,
      'ruleId': ruleId.toString(),
      'ruleStatus': isChecked ? 1 : 0,
    };

    await databaseHelper.insertOrUpdateRule(rule,macId: FaceLocalData.adminMacId);
  }

  void _handleCheckboxChange(int index, bool? value) {
    bool canChange = true;
    String? message;

    // List of indexes for checkboxes 17-21
    List<int> checkboxes17to21 = [15,17, 18, 19, 20, 21];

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
    // Ensure checkbox 7 must select for 8 and 9
    if ((index == 8 || index ==9) && !isChecked[7]) {
      canChange = false;
      message = "${AppLocalizations.of(context)!
          .mustSelectRule8}";
    }

    // Condition: Only one of checkboxes 17-21 can be selected at a time
    if (checkboxes17to21.contains(index) && value == true) {
      for (int i in checkboxes17to21) {
        if (i != index && isChecked[i]) {
          canChange = false;
          message = AppLocalizations.of(context)!
              .onlyOneRules161819; // Only one checkbox from 18-22 can be selected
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

      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.rule,
          style: TextStyle(
            color: Colors.black.withOpacity(0.6),
            fontSize: 20.sp,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: Colors.black,
              size: 20.h,
            ),
            onPressed: () async {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>FaceRuleSelectionGuidePage()));
            },
          ),
          SizedBox(width: 10,),
        ],
        centerTitle: true,
      ),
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
                      _handleCheckboxChange(index, value);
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
                          builder: (context) => FaceRuleDetail(
                              rule: rules[index],
                              ruleId: index,
                              empId: widget.empID),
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
