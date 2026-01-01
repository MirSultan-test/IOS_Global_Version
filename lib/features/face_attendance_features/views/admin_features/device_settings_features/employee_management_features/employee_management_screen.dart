import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/custom_rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/rules_management_features/face_rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/userdatabase.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/attendance_model.dart';
import '../../../../models/device_model.dart';
import '../../../../models/employee.dart';
import '../../../../models/employeeConfigRules.dart';
import '../../../../models/overtimeemployee.dart';
import '../../../../models/payperiod.dart';
import '../../../../models/rules.dart';
import '../../../../models/workType.dart';
import '../../../../provider/daily_attendance_provider.dart';
import '../../../../provider/device_management_provider.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../services/employee_api_service.dart';
import '../rules_management_features/cutom_pay_period.dart';

class EmployeeManagementScreen extends StatefulWidget {
  List<Employee>? selectedEmployees;

  EmployeeManagementScreen({this.selectedEmployees, Key? key})
      : super(key: key);

  @override
  _EmployeeManagementScreenState createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeManagementScreen> {
  final employeeApiService = EmployeeApiService();
  final userDatabase = UserDatabase();
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
  EmployeeConfigRules? employeeConfigRules;
  String? selectedMacAddress;
  String _payPeriodType = 'Select';
  bool payperiodTouch = false;
  bool salaryRulesTouch = false;

  // Track expanded states
  final Map<String, bool> _expandedState = {
    'workType': false,
    'attendanceMethod': false,
    'offline': false,
    'visibleInfo': false,
    'haveOvertime': false,
    'move': false,
    'payPeriod_salaryRules': false,
  };

  // Selected values
  String selectedVisibleOptions = "";
  WorkType? _selectedWorkType;
  String? _selectedAttendanceMethod;
  String? _selectedOfflineMode;
  bool? _hasOvertime;
  // int nextEmpId = 0;
  TimeOfDay _fselectedTime = TimeOfDay.now();
  TimeOfDay _sselectedTime = TimeOfDay.now();
  final _overtimeTitleController = TextEditingController();

  final Map<String, bool> _selectedVisibleInfo = {
    'Absent': false,
    // 'Late in': false,
    'Leaves': false,
    'Overtime': false,
    'Weekly activities': false,
  };

  void fullScreenBlurLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  void saveOptions() {
    selectedVisibleOptions = _selectedVisibleInfo.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .join(',');

    if (_selectedWorkType == null &&
        _selectedAttendanceMethod == null &&_selectedOfflineMode==null&&
        selectedVisibleOptions.isEmpty &&
        _hasOvertime == null &&
        selectedMacAddress == null&&!payperiodTouch&&!salaryRulesTouch) {
      print('select mac : ${selectedMacAddress}');
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.pleaseSelectAnyFields}.");
      return;
    }

    List<String>? selectedEmployeeIds =
    widget.selectedEmployees?.map((e) => e.employeeId!).toList();

    bool _isLoading = false; // Add a new state variable for loading

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return WillPopScope(
              onWillPop: () async => !_isLoading,
              child: AlertDialog(
                title: Text(
                  AppLocalizations.of(context)!.selectedOptions,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: DColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('${AppLocalizations.of(context)!.selectedEmployeeID}:',
                        selectedEmployeeIds.toString()),
                    _buildInfoRow(
                        '${AppLocalizations.of(context)!.workType}:', getWorkTypeLabel(_selectedWorkType)),
                    _buildInfoRow('${AppLocalizations.of(context)!.offlinePunch} :',
                        _selectedOfflineMode ?? "${AppLocalizations.of(context)!.na}"),
                    _buildInfoRow('${AppLocalizations.of(context)!.attendanceMethod}:',
                        _selectedAttendanceMethod ?? "${AppLocalizations.of(context)!.nA}"),
                    _buildInfoRow(
                      '${AppLocalizations.of(context)!.visibleInfo}:',
                      selectedVisibleOptions.isEmpty
                          ? "${AppLocalizations.of(context)!.nA}"
                          : selectedVisibleOptions,
                    ),
                    _buildInfoRow(
                      '${AppLocalizations.of(context)!.overtime}:',
                      _hasOvertime == null
                          ? "${AppLocalizations.of(context)!.nA}"
                          : (_hasOvertime! ? "${AppLocalizations.of(context)!.yes}" : "${AppLocalizations.of(context)!.no}"),
                    ),
                    _buildInfoRow(
                      '${AppLocalizations.of(context)!.needMove}:',
                      selectedMacAddress == null ? "${AppLocalizations.of(context)!.nA}" : selectedMacAddress!,
                    ),
                    if (_hasOvertime == true) ...[
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.overtimeTitle}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: DColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _overtimeTitleController,
                            decoration: InputDecoration(
                              hintText: '${AppLocalizations.of(context)!.overtimeTitle}',
                              hintStyle: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey,
                                fontWeight: FontWeight.w400,
                              ),
                              filled: true,
                              fillColor: DColors.primary.withOpacity(0.15),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                            style: TextStyle(
                                fontSize: 12.sp,
                                color: DColors.primary,
                                fontWeight: FontWeight.w400),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppLocalizations.of(context)!.startTime}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: DColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildTimeField(
                                      context,
                                      _fselectedTime,
                                          (pickedTime) {
                                        setDialogState(() {
                                          _fselectedTime = pickedTime;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppLocalizations.of(context)!.endTime}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: DColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildTimeField(
                                      context,
                                      _sselectedTime,
                                          (pickedTime) {
                                        setDialogState(() {
                                          _sselectedTime = pickedTime;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],

                    _buildInfoRow(AppLocalizations.of(context)!.payPeriod,
                        payperiodTouch?AppLocalizations.of(context)!.tr:AppLocalizations.of(context)!.fl),
                    _buildInfoRow(AppLocalizations.of(context)!.salaryRules,
                        salaryRulesTouch?AppLocalizations.of(context)!.tr:AppLocalizations.of(context)!.fl),
                    // Add the loading indicator here
                    if (_isLoading)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: DColors.primary, // Customize color if needed
                          ),
                        ),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    // Disable button when loading to prevent multiple taps
                    onPressed: _isLoading
                        ? null
                        : () async {
                      setDialogState(() {
                        _isLoading = true; // Set loading to true
                      });
                      try {
                        final provider = Provider.of<EmployeeProvider>(
                            context,
                            listen: false);
                        await EmployeeUpdate(provider);
                      } catch (e) {
                        // Handle error (DSnackBar is already in EmployeeUpdate)
                        debugPrint('Error during update: $e');
                      } finally {
                        setDialogState(() {
                          _isLoading =
                          false; // Set loading to false regardless of success/failure
                        });
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<List<Employee>?> loadSelectedEmployeesDataFromServer(List<Employee>? selectedEmployees) async {
    if(selectedEmployees==null)
    {
      return null;
    }
    List<Employee> fromServerEmployees = [];
    if(!hasInternet)
    {
      throw Exception('no internet');
    }

    for(final tempEmployee in selectedEmployees) {
      String macId = tempEmployee.macAddress??"";
      String empId = tempEmployee.employeeId;

      Employee? currentEmployee =await employeeApiService.fetchEmployeeById(deviceMac: macId,employeeId: empId);
      if(currentEmployee!=null)
      {
        fromServerEmployees.add(currentEmployee);
        final payPeriodString = currentEmployee.payPeriod;
        final employeeConfigRules = currentEmployee.salaryRules;
        await userDatabase.insertOrUpdateUserWithoutSync(currentEmployee.toMap());
        if (payPeriodString != null && payPeriodString != "999") {
          // print('Before decodedPayperiod: $userPayPeriod');

          final decodedPayPeriod = jsonDecode(payPeriodString);
          // print('decodedPayperiod: $decodedPayPeriod');
          await databaseHelper.deleteEmployee(int.parse(currentEmployee.employeeId), macId: macId);

          await databaseHelper.insertOrUpdateEmployee(decodedPayPeriod,macId: macId);


        }

        if (employeeConfigRules != null &&
            employeeConfigRules != "999") {
          await syncEmployeeConfigRulesToLocal(employeeConfigRules,fromAdminNavigation: true,macId: macId);
        }

      }
    }
    return fromServerEmployees;
  }

  Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
    final decoded = jsonDecode(jsonResponse);
    // print('decoded: $decoded');
    // print('function: ${decoded['rules']}');
    final _databaseHelper = faceDatabaseHelper();

    int empId = decoded['empId'];
    // print('currentIdinrules: $empId');
    final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
    // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');

    await _databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
    for (var ruleJson in rulesJson) {
      // print('rulejson type for loop ${ruleJson.runtimeType}');
      // print("ruleJson get from server: $ruleJson");
      // // Assuming ruleJson is a Map<String, dynamic>
      // ruleJson.forEach((key, value) {
      //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
      // });

      RulesModel rulesModel = RulesModel.fromMap(ruleJson);
      await _databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);

    }

    // print('before : ${decoded['holidays']}');
    final holidays = jsonDecode(decoded['holidays']??"[]");
    final generalDays = jsonDecode(decoded['generalDays']??"[]");
    final  replaceDays = jsonDecode(decoded['replaceDays']??"[]");
    final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
    final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
    final timeTables = jsonDecode(decoded['timeTables']??"[]");
    final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
    final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
    final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
    final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
    final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
    final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
    final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
    final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
    final others_leaves = jsonDecode(decoded['o_leaves']??"[]");


    // print('holidays : ${holidays.runtimeType}');

    // Insert holidays
    if (holidays != null) {
      await _databaseHelper.deleteHolidays(empId,macId: macId);
      for (var date in holidays) {
        // print("for loop ${date.runtimeType}");

        await _databaseHelper.insertHoliday(empId, date,macId:macId);


      }
    }

    // Insert general days
    if (generalDays != null) {

      await _databaseHelper.deleteGeneralDay(empId, macId: macId);
      for (var date in generalDays) {

        await _databaseHelper.insertGeneralDay(empId, date,macId: macId);

      }
    }

    // Insert replace days
    // print('replaceDays : $replaceDays');
    if (replaceDays != null) {
      // print('notNull');
      for (var temp in replaceDays) {
        // print('temp: $temp type :${temp.runtimeType}');
        Map<String,dynamic> now={};
        if (temp.length <=25) {
          try {
            now['date'] = DateTime.parse(temp).toIso8601String();
          } catch (e) {
            continue;
          }
        } else {
          now = jsonDecode(temp);
        }

        // print('now in: $now } ');
        // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
        // print('rdate type: ${now['rdate']}');
        // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
        // // Check if 'rdate' is a string or DateTime

        int tempId = int.tryParse(now['empId'].toString()) ?? empId;

        await _databaseHelper.insertReplaceDay(
          tempId,
          now['date'],
          rdate: now['rdate'] ?? "",
          macId: macId,

        );

      }
    }

    // print('punchDocuments prev : $punchDocuments');

    if(punchDocuments!=null)
    {
      for(var data in punchDocuments)
      {
        // print('rawData : $data');
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');
        await _databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
            nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);

      }
    }

    // print("latePunchDocuments : $latePunchDocuments");
    if(latePunchDocuments!=null)
    {
      for(var data in latePunchDocuments)
      {
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');
        await _databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);

      }
    }

    if(timeTables!=null)
    {
      await _databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
      for(var data in timeTables)
      {
        Map<String,dynamic> nowData = jsonDecode(data);
        // print('nowPunchDocument: $nowData');

        await _databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);

      }
    }

    // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}

    if(maternity_leaves!=null)
    {
      for(var data in maternity_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(marriage_leaves!=null)
    {
      for(var data in marriage_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(paternity_leaves!=null)
    {
      for(var data in paternity_leaves)
      {
        Map<String,dynamic> now = jsonDecode(data);


        await _databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);

      }
    }

    if(sick_leaves!=null)
    {

      for(var data in sick_leaves)
      {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing sick leave data for empId: $empId');

        try {
          // Step 1: Decode the data
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Step 1: Decoded data successfully');
          print('  Raw data: $now');
          print('  Type: ${now.runtimeType}');

          // Step 2: Extract date field
          dynamic dateMap = now['date'];
          print('\n✓ Step 2: Extracted date field');
          print('  Initial dateMap: $dateMap');
          print('  Initial type: ${dateMap.runtimeType}');
          print('  Is null? ${dateMap == null}');

          // Step 3: Handle if dateMap is a string (needs to be decoded)
          if (dateMap != null && dateMap is! Map && dateMap is String) {
            print('\n✓ Step 3: dateMap is a String,$dateMap attempting to decode...');
            try {
              dateMap = jsonDecode(dateMap);
              print('  Decoded successfully: $dateMap');
              print('  New type: ${dateMap.runtimeType}');
            } catch (decodeError) {
              print('  ✗ Failed to decode dateMap string: $decodeError');
              print('  Original string: "$dateMap"');
              print('####');

              // throw Exception('Failed to decode date string: $decodeError');
            }
          }

          // Step 4: Convert Map to string map and then to JSON string
          if (dateMap is Map) {
            print('\n✓ Step 4: dateMap is a Map, converting to string map...');

            final stringMap = dateMap.map((key, value) {
              String keyStr = key.toString();
              String valueStr = value.toString();
              print('    Mapping: "$key" (${key.runtimeType}) => "$keyStr" | "$value" (${value.runtimeType}) => "$valueStr"');
              return MapEntry(keyStr, valueStr);
            });

            print('  String map created: $stringMap');

            // Convert to JSON encoded string
            dateMap = jsonEncode(stringMap);
            print('  JSON encoded: $dateMap');
            print('  Final dateMap type: ${dateMap.runtimeType}');
          } else if (dateMap == null) {
            print('\n✗ Step 4: WARNING - dateMap is null!');
            dateMap = jsonEncode({});  // Set to empty JSON object
            print('  Set to empty JSON: $dateMap');
          } else {
            print('\n✗ Step 4: WARNING - dateMap is neither Map nor null!');
            print('  Unexpected type: ${dateMap.runtimeType}');
            print('  Value: $dateMap');
          }

          // Step 5: Extract and convert deductDay and deductMoney
          print('\n✓ Step 5: Extracting deductDay and deductMoney...');
          print('  Raw deductDay: ${now['deductDay']} (${now['deductDay'].runtimeType})');
          print('  Raw deductMoney: ${now['deductMoney']} (${now['deductMoney'].runtimeType})');

          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";

          print('  Converted deductDay: "$deductDay" (${deductDay.runtimeType})');
          print('  Converted deductMoney: "$deductMoney" (${deductMoney.runtimeType})');

          // Step 6: Call database function
          print('\n✓ Step 6: Calling createOrUpdateSickLeaveDay...');
          print('  Parameters:');
          print('    empId: $empId');
          print('    dateMap: $dateMap');
          print('    deductDay: $deductDay');
          print('    deductMoney: $deductMoney');
          print('    macId: $macId');

          await _databaseHelper.createOrUpdateSickLeaveDay(
              empId, dateMap, deductDay, deductMoney,
              macId: macId);

          print('✓✓✓ SUCCESS for empId: $empId');

        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in sickLeave processing for empId: $empId');
          print('Error: $e');
          print('Stack trace: $stackTrace');
          print('Raw data that caused error: $data');
          print('####');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
      // for(var data in sick_leaves)
      // {
      //   Map<String,dynamic> now = jsonDecode(data);
      //
      //   print('sick $empId now : $now ${now.runtimeType} ${now['date']} ${now['date'].runtimeType}');
      //   try {
      //     dynamic dateMap = now['date'];
      //
      //     if (dateMap is! Map && dateMap is String) {
      //       dateMap = jsonDecode(dateMap);
      //     }
      //     if (dateMap is Map) {
      //       final stringMap = dateMap.map((key, value) {
      //         return MapEntry(key.toString(), value.toString());
      //       });
      //
      //       // Debug print
      //       stringMap.forEach((key, value) {
      //         print('  Key   : $key | type = ${key.runtimeType}');
      //         print('  Value : $value | type = ${value.runtimeType}');
      //       });
      //       dateMap = stringMap;
      //     }
      //
      //
      //     await _databaseHelper.createOrUpdateSickLeaveDay(
      //         empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
      //         macId: macId);
      //     print("success sick: $empId now : $now ${now.runtimeType}");
      //   } catch (e) {
      //     print('sickLeave: $e');
      //   }
      // }
    }

    // ==================== CASUAL LEAVES ====================
    if(casual_leaves != null) {
      for(var data in casual_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing CASUAL leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateCasualLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Casual leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in casual leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== EARNED LEAVES ====================
    if(earn_leaves != null) {
      for(var data in earn_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing EARNED leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateEarnedLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Earned leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in earned leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== WITHOUT PAY LEAVES ====================
    if(without_leaves != null) {
      for(var data in without_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing WITHOUT PAY leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateWithoutPayLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Without pay leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in without pay leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== REST LEAVES ====================
    if(rest_leaves != null) {
      for(var data in rest_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing REST leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateRestLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Rest leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in rest leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

// ==================== OTHER LEAVES ====================
    if(others_leaves != null) {
      for(var data in others_leaves) {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('Processing OTHER leave for empId: $empId');

        try {
          Map<String,dynamic> now = jsonDecode(data);
          print('✓ Decoded data: $now');

          // Process date field
          dynamic dateMap = now['date'];
          print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

          if (dateMap != null && dateMap is! Map && dateMap is String) {
            dateMap = jsonDecode(dateMap);
            print('  Decoded string to map: $dateMap');
          }

          if (dateMap is Map) {
            final stringMap = dateMap.map((key, value) {
              return MapEntry(key.toString(), value.toString());
            });
            dateMap = jsonEncode(stringMap);
            print('  Converted to JSON string: $dateMap');
          } else if (dateMap == null) {
            dateMap = jsonEncode({});
            print('  WARNING: dateMap was null, set to empty JSON');
          }

          // Convert to strings
          String deductDay = now['deductDay']?.toString() ?? "0";
          String deductMoney = now['deductMoney']?.toString() ?? "0";
          print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

          await _databaseHelper.createOrUpdateOtherLeaveDay(
              empId, dateMap, deductDay, deductMoney, macId: macId);

          print('✓✓✓ SUCCESS - Other leave saved');
        } catch (e, stackTrace) {
          print('✗✗✗ ERROR in other leave: $e');
          print('Stack trace: $stackTrace');
          print('Raw data: $data');
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
      }
    }

    // if(casual_leaves!=null)
    // {
    //   for(var data in casual_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay']??"0", now['deductMoney']??"0",
    //           macId: macId);
    //
    //   }
    // }
    //
    // if(earn_leaves!=null)
    // {
    //   for(var data in earn_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    //
    // // print("withoutLeaves  : $without_leaves");
    // if(without_leaves!=null)
    // {
    //   for(var data in without_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //       await _databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    // // print("rest leaves  : $rest_leaves");
    //
    //
    // if(rest_leaves!=null)
    // {
    //   for(var data in rest_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    //
    // if(others_leaves!=null)
    // {
    //   for(var data in others_leaves)
    //   {
    //     Map<String,dynamic> now = jsonDecode(data);
    //
    //
    //       await _databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
    //
    //   }
    // }
    // print('complete punch works;00');
  }

  // Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
  //   final decoded = jsonDecode(jsonResponse);
  //   // print('decoded: $decoded');
  //   // print('function: ${decoded['rules']}');
  //
  //   int empId = decoded['empId'];
  //   // print('currentIdinrules: $empId');
  //   final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
  //   // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');
  //
  //   await databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
  //   for (var ruleJson in rulesJson) {
  //     // print('rulejson type for loop ${ruleJson.runtimeType}');
  //     // print("ruleJson get from server: $ruleJson");
  //     // // Assuming ruleJson is a Map<String, dynamic>
  //     // ruleJson.forEach((key, value) {
  //     //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
  //     // });
  //
  //     RulesModel rulesModel = RulesModel.fromMap(ruleJson);
  //     await databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);
  //
  //   }
  //
  //   // print('before : ${decoded['holidays']}');
  //   final holidays = jsonDecode(decoded['holidays']??"[]");
  //   final generalDays = jsonDecode(decoded['generalDays']??"[]");
  //   final  replaceDays = jsonDecode(decoded['replaceDays']??"[]");
  //   final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
  //   final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
  //   final timeTables = jsonDecode(decoded['timeTables']??"[]");
  //   final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
  //   final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
  //   final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
  //   final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
  //   final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
  //   final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
  //   final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
  //   final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
  //   final others_leaves = jsonDecode(decoded['o_leaves']??"[]");
  //
  //
  //   // print('holidays : ${holidays.runtimeType}');
  //
  //   // Insert holidays
  //   if (holidays != null) {
  //     await databaseHelper.deleteHolidays(empId,macId: macId);
  //     for (var date in holidays) {
  //       // print("for loop ${date.runtimeType}");
  //
  //       await databaseHelper.insertHoliday(empId, date,macId:macId);
  //
  //
  //     }
  //   }
  //
  //   // Insert general days
  //   if (generalDays != null) {
  //
  //     await databaseHelper.deleteGeneralDay(empId, macId: macId);
  //     for (var date in generalDays) {
  //
  //       await databaseHelper.insertGeneralDay(empId, date,macId: macId);
  //
  //     }
  //   }
  //
  //   // Insert replace days
  //   // print('replaceDays : $replaceDays');
  //   if (replaceDays != null) {
  //     // print('notNull');
  //     for (var temp in replaceDays) {
  //       // print('temp: $temp type :${temp.runtimeType}');
  //       Map<String,dynamic> now={};
  //       if (temp.length <=25) {
  //         try {
  //           now['date'] = DateTime.parse(temp).toIso8601String();
  //         } catch (e) {
  //           continue;
  //         }
  //       } else {
  //         now = jsonDecode(temp);
  //       }
  //
  //       // print('now in: $now } ');
  //       // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
  //       // print('rdate type: ${now['rdate']}');
  //       // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
  //       // // Check if 'rdate' is a string or DateTime
  //
  //       int tempId = int.tryParse(now['empId'].toString()) ?? empId;
  //
  //       await databaseHelper.insertReplaceDay(
  //         tempId,
  //         now['date'],
  //         rdate: now['rdate'] ?? "",
  //         macId: macId,
  //
  //       );
  //
  //     }
  //   }
  //
  //   // print('punchDocuments prev : $punchDocuments');
  //
  //   if(punchDocuments!=null)
  //   {
  //     for(var data in punchDocuments)
  //     {
  //       // print('rawData : $data');
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //       await databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
  //           nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);
  //
  //     }
  //   }
  //
  //   // print("latePunchDocuments : $latePunchDocuments");
  //   if(latePunchDocuments!=null)
  //   {
  //     for(var data in latePunchDocuments)
  //     {
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //       await databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);
  //
  //     }
  //   }
  //
  //   if(timeTables!=null)
  //   {
  //     await databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
  //     for(var data in timeTables)
  //     {
  //       Map<String,dynamic> nowData = jsonDecode(data);
  //       // print('nowPunchDocument: $nowData');
  //
  //       await databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);
  //
  //     }
  //   }
  //
  //   // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}
  //
  //   if(maternity_leaves!=null)
  //   {
  //     for(var data in maternity_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(marriage_leaves!=null)
  //   {
  //     for(var data in marriage_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(paternity_leaves!=null)
  //   {
  //     for(var data in paternity_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);
  //
  //     }
  //   }
  //
  //   if(sick_leaves!=null)
  //   {
  //     for(var data in sick_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateSickLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   if(casual_leaves!=null)
  //   {
  //     for(var data in casual_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //       try {
  //         await databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay']??"0", now['deductMoney']??"0",
  //             macId: macId);
  //       } catch (e) {
  //         print("inserting casual leave error : $e");
  //       }
  //     }
  //   }
  //
  //   if(earn_leaves!=null)
  //   {
  //     for(var data in earn_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   // print("withoutLeaves  : $without_leaves");
  //   if(without_leaves!=null)
  //   {
  //     for(var data in without_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //       await databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //   // print("rest leaves  : $rest_leaves");
  //
  //
  //   if(rest_leaves!=null)
  //   {
  //     for(var data in rest_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //
  //   if(others_leaves!=null)
  //   {
  //     for(var data in others_leaves)
  //     {
  //       Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //     }
  //   }
  //   // print('complete punch works;00');
  // }

  String getWorkTypeLabel(WorkType? workType) {
    switch (workType) {
      case WorkType.home:
        return "${AppLocalizations.of(context)!.home}";
      case WorkType.onsite:
        return "${AppLocalizations.of(context)!.onsite}";
      case WorkType.both:
        return "${AppLocalizations.of(context)!.home} , ${AppLocalizations.of(context)!.onsite}";
      default:
        return "${AppLocalizations.of(context)!.nA}";
    }
  }

  Widget _buildTimeField(
      BuildContext context, TimeOfDay time, Function(TimeOfDay) onTimeChanged) {
    final formattedTime = time.format(context); // e.g., 2:30 PM

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFD6E6F0)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ListTile(
        leading: const Icon(Icons.access_time, color: Colors.grey),
        title: Text(
          formattedTime,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        onTap: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (picked != null) {
            onTimeChanged(picked);
          }
        },
        dense: true,
      ),
    );
  }

  Widget _buildInfoRow(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$title ',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: DColors.primary,
              ),
            ),
            TextSpan(
              text: description,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.normal,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> haveInternetConnect() async {
    final List<InternetAddress> result;
    try {
      result = await InternetAddress.lookup('www.google.com');
    } catch (e) {
      // _showNoInternetToast();
      return false;
    }
    return true;
  }

  Future<bool> checkInternet({Duration cacheDuration = const Duration(minutes: 30)}) async {
    bool hasConnection = await haveInternetConnect();
    if (!hasConnection) {
      print('No base internet connection.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final lastCheckMillis = prefs.getInt('last_successful_api_check_em');

    final now = DateTime.now();
    if (lastCheckMillis != null) {
      final lastCheckTime = DateTime.fromMillisecondsSinceEpoch(lastCheckMillis);
      final elapsed = now.difference(lastCheckTime);

      if (elapsed < cacheDuration) {
        print('Using cached success. Last checked: $lastCheckTime');
        return true;
      }
    }

    // Make the real server call
    final url = Uri.parse('${FaceLocalData.apiBase}/payPeriod/all');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        print('API success. Data: ${response.body}');
        await prefs.setInt('last_successful_api_check_em', now.millisecondsSinceEpoch);
        return true;
      } else {
        print('API failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('API error: $e');
      return false;
    }
  }

  Future<void> EmployeeUpdate(EmployeeProvider empProvider) async {
    try {
      final dailyAtProvider =
      Provider.of<DailyAttendanceProvider>(context, listen: false);

      if (_selectedWorkType == null &&_selectedOfflineMode == null &&
          _selectedAttendanceMethod == null &&
          selectedVisibleOptions.isEmpty &&
          _hasOvertime == null &&
          selectedMacAddress == null&&!salaryRulesTouch&&!payperiodTouch) {
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.pleaseSelectAnyFields}.");
        return;
      }
      if(selectedMacAddress!=null)
      {
        bool hasInternet  =await checkInternet();
        if(!hasInternet)
        {
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.youMustNeedInternetConnection}');
          return;
        }
      }
      // widget.selectedEmployees = await loadSelectedEmployeesDataFromServer(widget.selectedEmployees);
      print('before for loop 2');

      if (_hasOvertime != null &&
          _hasOvertime! &&
          _overtimeTitleController.text.isEmpty) {
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.pleaseProvideAnOvertimeTitle}.");
        return;
      }
      print('before for loop 3');

      List<String> ListOfEmployeeIds =
      widget.selectedEmployees!.map((e) => e.employeeId).toList();
      print('before for loop 3');

      // if (selectedMacAddress != null) await getEmpId();


      //  Loop through selected employees and update
      print('before for loop');
      for (var emp in widget.selectedEmployees!) {
        bool shouldUpdate = emp.allowedAttendanceModes != _selectedWorkType ||
            emp.allowedAttendanceActions != _selectedAttendanceMethod ||
            emp.visibleDataTypes != selectedVisibleOptions||payperiodTouch||salaryRulesTouch||_selectedOfflineMode!=null;
        if(payperiodTouch)
        {
          Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(
              int.parse(emp.employeeId),macId: FaceLocalData.adminMacId);

          PayPeriodModel payPeriodModel = PayPeriodModel.fromMap(payData!);
          String payPeriodString = jsonEncode(payPeriodModel?.toMap());
          emp.payPeriod = payPeriodString;
        }
        if(salaryRulesTouch)
        {
          print('setting this employee salary Rules : ${emp.employeeId} ${emp.name}');

          int empIdToUse = int.parse(emp.employeeId);
          // Fetch rules
          List<Map<String, dynamic>>? ruleMaps =
          await databaseHelper.getRule(empIdToUse,macId: FaceLocalData.adminMacId);


          if (ruleMaps != null) {
            final rules = ruleMaps
                .where((r) => r['ruleStatus'] == 1)
                .map((r) => RulesModel.fromMap(r))
                .toList();

            // Fetch holidays
            final List<Map<String, dynamic>> holidayMaps =
            await databaseHelper.getHolidays(empIdToUse,macId: FaceLocalData.adminMacId);
            final holidays = holidayMaps.map((h) => h['date'].toString()).toSet().toList();

            // Fetch general days
            final List<Map<String, dynamic>> generalDayMaps =
            await databaseHelper.getGeneralDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final generalDays =
            generalDayMaps.map((g) => g['date'].toString()).toSet().toList();

            // Fetch replace days
            final List<Map<String, dynamic>> replaceDayMaps =
            await databaseHelper.getReplaceDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final replaceDays =
            replaceDayMaps.map((r) => r['date'].toString()).toList();

            // Fetch punch document days
            final List<Map<String, dynamic>> punchDocumetMaps =
            await databaseHelper.getPunchDocumentsByEmpId(empIdToUse,macId: FaceLocalData.adminMacId);
            final punchDocuments =
            punchDocumetMaps.map((r) => jsonEncode(r)).toList();

            // Fetch late punch document days
            final List<Map<String, dynamic>> latePunchDocumetMaps =
            await databaseHelper.getLatePunchDocumentsByEmpId(empIdToUse,macId: FaceLocalData.adminMacId);
            final latePunchDocuments =
            latePunchDocumetMaps.map((r) => jsonEncode(r)).toList();




            //fetch time table
            final List<Map<String,dynamic>> timeTableMaps = await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(),macId: FaceLocalData.adminMacId);
            final timeTableList = timeTableMaps.map((t)=>jsonEncode(t)).toList();


            //m leave table
            final List<Map<String,dynamic>> m_leaveMaps = await databaseHelper.getMaternalLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final m_leaveList = m_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //ma leaves table
            final List<Map<String,dynamic>> mar_leaveMaps = await databaseHelper.getMarriageLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final mar_leaveList = mar_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //p leaves table
            final List<Map<String,dynamic>> p_leaveMaps = await databaseHelper.getPaternalLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final p_leaveList = p_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //s leaves table
            final List<Map<String,dynamic>> s_leaveMaps = await databaseHelper.getSickLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final s_leaveList = s_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //c leaves table
            final List<Map<String,dynamic>> c_leaveMaps = await databaseHelper.getCasualLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final c_leaveList = c_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //e leaves table
            final List<Map<String,dynamic>> e_leaveMaps = await databaseHelper.getEarnedLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final e_leaveList = e_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //w leaves table
            final List<Map<String,dynamic>> w_leaveMaps = await databaseHelper.getWithoutPayLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final w_leaveList = w_leaveMaps.map((t)=>jsonEncode(t)).toList();

            //r leaves table
            final List<Map<String,dynamic>> r_leaveMaps = await databaseHelper.getRestLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final r_leaveList = r_leaveMaps.map((t)=>jsonEncode(t)).toList();
            //o leaves table
            final List<Map<String,dynamic>> o_leaveMaps = await databaseHelper.getOtherLeaveDay(empIdToUse,macId: FaceLocalData.adminMacId);
            final o_leaveList = o_leaveMaps.map((t)=>jsonEncode(t)).toList();

            // Store in global
            EmployeeConfigRules currentRules = EmployeeConfigRules(
              empId: empIdToUse,
              rules: rules,
              holidays: holidays,
              generalDays: generalDays,
              replaceDays: replaceDays,
              timeTables: timeTableList,
              c_leaves: c_leaveList,
              e_leaves: e_leaveList,
              latePunchDocuments: latePunchDocuments,
              punchDocuments: punchDocuments,
              m_leaves: m_leaveList,
              mar_leaves: mar_leaveList,
              o_leaves: o_leaveList,
              p_leaves: p_leaveList,
              r_leaves: r_leaveList,
              s_leaves: s_leaveList,
              w_leaves: w_leaveList,
            );
            String employeerulesconfig = jsonEncode(currentRules?.toMap());
            emp.salaryRules = employeerulesconfig;
          }
        }

        final updatedEmployee = Employee(
            id: emp.id,
            name: emp.name?.split("<").first,
            employeeId: emp.employeeId,
            designation: emp.designation,
            address: emp.address,
            contactEmail: emp.contactEmail,
            contactNumber: emp.contactNumber,
            deviceName: emp.deviceName,
            salary: emp.salary,
            overtimeRate: emp.overtimeRate,
            startDate: emp.startDate,
            startTime: emp.startTime,
            embedding: emp.embedding,
            imageFile: emp.imageFile,
            macAddress: emp.macAddress,
            employeeType: emp.employeeType,
            allowedAttendanceModes: emp.allowedAttendanceModes,
            allowedAttendanceActions: emp.allowedAttendanceActions,
            visibleDataTypes: emp.visibleDataTypes,
            addedBy: emp.addedBy,
            department: emp.department,
            isLeader: emp.isLeader,
            salaryRules: emp.salaryRules,
            payPeriod: emp.payPeriod,
            listOfDevices: emp.listOfDevices,
            asAdmin: emp.asAdmin);
        print('inside for loop 1');


        if (_selectedWorkType != null) {
          updatedEmployee.allowedAttendanceModes =
              getWorkTypeLabel(_selectedWorkType);
        }
        print('inside for loop 2');
        if(_selectedOfflineMode!=null)
        {
          Map<String,String> address  = parseAddress(emp.address);
          address['offline'] = _selectedOfflineMode??"No";
          updatedEmployee.address = jsonEncode(address);
        }

        if (_selectedAttendanceMethod != null) {
          updatedEmployee.allowedAttendanceActions = _selectedAttendanceMethod;
        }
        print('inside for loop 3');

        if (selectedVisibleOptions.isNotEmpty) {
          updatedEmployee.visibleDataTypes = selectedVisibleOptions;
        }
        print('inside for loop 4');

        if (shouldUpdate&&selectedMacAddress==null&&_hasOvertime==null) {

          await empProvider.updateEmployeeFromManagement(updatedEmployee);
        }
        print('inside for loop 5');

        if (selectedMacAddress != null) {
          await DeleteAndMoveToAnotherDevice(empProvider, updatedEmployee,context);
        }
        print('inside for loop 6 :${emp.name}');

        //  Add to overtime list if applicable
        if (_hasOvertime != null && _hasOvertime!) {
          final OvertimeEmployee overtimeEmployee = OvertimeEmployee(
            name: emp.name?.split("<").first ?? 'Unknown',
            employee_id: emp.employeeId,
            department: emp.designation ?? 'Unknown',
            start_time: formatTimeOfDay(_fselectedTime),
            end_time: formatTimeOfDay(_sselectedTime),
            date: DateTime.now().toIso8601String(),
            deviceMAC: emp.macAddress ?? 'Unknown',
            approved_by: LocalData.userName,
            status: 'working',
            reason: _overtimeTitleController.toString().isEmpty
                ? 'No reason provided'
                : _overtimeTitleController.text,
          );

          await SendOvertimeInfoToAPi(overtimeEmployee);
          dailyAtProvider.resetOvertimeLoaded();

        }
      }
      _hasOvertime = null;
      print('inside for loop 7');

      if(selectedMacAddress==null&&_hasOvertime!=null&&_hasOvertime!) {
        await SendNotificationForOvertime(
          message:
          "${_overtimeTitleController.text.toString()}\n${AppLocalizations.of(context)!.startTime}: ${formatTimeOfDay(_fselectedTime)}\n${AppLocalizations.of(context)!.endTime}: ${formatTimeOfDay(_sselectedTime)}",
          empIdList: ListOfEmployeeIds,
        );
      }

      //  Navigation with small delay
      await Future.delayed(const Duration(milliseconds: 50));
      Navigator.pop(context);
      await Future.delayed(const Duration(milliseconds: 50));
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Employee update failed: $e');
      DSnackBar.errorSnackBar(
          title: "${AppLocalizations.of(context)!.failedToUpdateEmployees}.");
    }
  }

  String formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    return DateFormat('HH:mm a').format(dateTime); // 12-hour with AM/PM
  }

  bool loading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    resetFull();
  }




  Future<void> onlyDuplicate999ToThisEmployee(int id) async {
    final Map<String, dynamic>? payData =
    await databaseHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.employeeManagement}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
      ),
      body: Consumer<DeviceManagementProvider>(
        builder: (BuildContext context, deviceProvider, Widget? child) {
          return SingleChildScrollView(
            child:loading?Center(
              child: Column(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                  ),
                  CircularProgressIndicator(color: DColors.primary),
                ],
              ),
            )
                : Container(
              child: Padding(
                padding: EdgeInsets.only(left: 16.0, right: 16, bottom: 16),
                child: Column(
                  children: [
                    // Work Type Section
                    CollapsibleSection(
                      title: '${AppLocalizations.of(context)!.chooseEmployeeWorkType}',
                      isExpanded: _expandedState['workType'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['workType'] =
                          !(_expandedState['workType'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        children: [
                          _buildRadioOption2(WorkType.home, _selectedWorkType,
                                  (value) {
                                setState(() {
                                  _selectedWorkType = value!;
                                });
                              }),
                          _buildRadioOption2(WorkType.onsite, _selectedWorkType,
                                  (value) {
                                setState(() {
                                  _selectedWorkType = value!;
                                });
                              }),
                          _buildRadioOption2(WorkType.both, _selectedWorkType,
                                  (value) {
                                setState(() {
                                  _selectedWorkType = value!;
                                });
                              }),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),
                    // Choose offline Section
                    CollapsibleSection(
                      title: '${AppLocalizations.of(context)!.chooseOfflinePunch}',
                      isExpanded: _expandedState['offline'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['offline'] =
                          !(_expandedState['offline'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        children: [
                          _buildRadioOption(
                              'Yes', _selectedOfflineMode,
                                  (value) {
                                setState(() {
                                  _selectedOfflineMode = value;
                                });
                              }),
                          _buildRadioOption(
                              'No', _selectedOfflineMode,
                                  (value) {
                                setState(() {
                                  _selectedOfflineMode = value;
                                });
                              }),

                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),


                    // Attendance Method Section
                    CollapsibleSection(
                      title: AppLocalizations.of(context)!.chooseAttendanceMethod,
                      isExpanded: _expandedState['attendanceMethod'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['attendanceMethod'] =
                          !(_expandedState['attendanceMethod'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        children: [
                          _buildRadioOption(
                              '${AppLocalizations.of(context)!.checkOutButton}', _selectedAttendanceMethod,
                                  (value) {
                                setState(() {
                                  _selectedAttendanceMethod = value;
                                });
                              }),
                          _buildRadioOption(
                              '${AppLocalizations.of(context)!.faceAttendance}', _selectedAttendanceMethod,
                                  (value) {
                                setState(() {
                                  _selectedAttendanceMethod = value;
                                });
                              }),
                          _buildRadioOption('${AppLocalizations.of(context)!.both}', _selectedAttendanceMethod,
                                  (value) {
                                setState(() {
                                  _selectedAttendanceMethod = value;
                                });
                              }),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),

                    // Visible Information Section
                    CollapsibleSection(
                      title: '${AppLocalizations.of(context)!.chooseWhichInformationEmployeeCanSee}',
                      isExpanded: _expandedState['visibleInfo'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['visibleInfo'] =
                          !(_expandedState['visibleInfo'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _selectedVisibleInfo.values
                                      .every((value) => value),
                                  onChanged: (value) {
                                    setState(() {
                                      for (var key
                                      in _selectedVisibleInfo.keys) {
                                        _selectedVisibleInfo[key] = value!;
                                      }
                                    });
                                  },
                                ),
                                Text('${AppLocalizations.of(context)!.selectAll}',
                                    style: TextStyle(color: Colors.grey,fontSize: 12.sp)),
                              ],
                            ),
                          ),
                          ..._selectedVisibleInfo.keys.map((option) {
                            return _buildCheckboxOption(
                                option, _selectedVisibleInfo[option]!, (value) {
                              setState(() {
                                _selectedVisibleInfo[option] = value!;
                              });
                            });
                          }).toList(),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),

                    // Have Overtime Option Section
                    CollapsibleSection(
                      title: AppLocalizations.of(context)!.chooseOvertimeStatus,
                      isExpanded: _expandedState['haveOvertime'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['haveOvertime'] =
                          !(_expandedState['haveOvertime'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Radio<bool>(
                                value: true,
                                groupValue: _hasOvertime,
                                onChanged: (value) {
                                  setState(() {
                                    _hasOvertime = value!;
                                  });
                                },
                              ),
                              Text(
                                '${AppLocalizations.of(context)!.yes}',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              SizedBox(width: 20),
                              Radio<bool>(
                                value: false,
                                groupValue: _hasOvertime,
                                onChanged: (value) {
                                  setState(() {
                                    _hasOvertime = value!;
                                  });
                                },
                              ),
                              Text(
                                '${AppLocalizations.of(context)!.no}',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),

                    // Move employee section
                    CollapsibleSection(
                      title: '${AppLocalizations.of(context)!.moveEmployeeToAnotherDevice}',
                      isExpanded: _expandedState['move'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['move'] =
                          !(_expandedState['move'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20.h),
                          _buildDeviceSelection(context, deviceProvider),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),


                    // Pay Period And Salary Rules
                    CollapsibleSection(
                      title: '${AppLocalizations.of(context)!.payPeriodAndSalaryRules}',
                      isExpanded: _expandedState['payPeriod_salaryRules'] ?? false,
                      onTap: () {
                        setState(() {
                          _expandedState['payPeriod_salaryRules'] =
                          !(_expandedState['payPeriod_salaryRules'] ?? false);
                        });
                      },
                      expandedContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPayPeriodAndSalarySelection(context, deviceProvider),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1.h,
                      color: DColors.primary.withOpacity(0.1),
                    ),

                    const SizedBox(height: 32),

                    // Save Button
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar:loading?SizedBox(): Padding(
        padding: EdgeInsets.all(20.h),
        child: SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed: saveOptions,
            label: Text('${AppLocalizations.of(context)!.save}',
                style: TextStyle(fontSize: 16.sp, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: DColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.w),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String getLocalizedWorkMode(BuildContext context, String modeKeyword) {

    final apLn = AppLocalizations.of(context)!;

    final normalizedKeyword = modeKeyword.toLowerCase();

    switch (normalizedKeyword) {
      case 'home':
        return apLn.home;
      case 'onsite':
        return apLn.onsite;
      case 'both':
        return apLn.both;
      default:

        return modeKeyword;
    }
  }

  Widget _buildRadioOption2(
      WorkType value, WorkType? groupValue, ValueChanged<WorkType?> onChanged) {
    return Row(
      children: [
        Radio<WorkType>(
          value: value,
          groupValue: groupValue,
          onChanged: onChanged,
          activeColor: const Color(0xFF004D74),
        ),
        Text(getLocalizedWorkMode(context,value.name), style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
        // or customize label here
      ],
    );
  }

  Widget _buildRadioOption(
      String label, String? selectedValue, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Radio<String>(
            value: label,
            groupValue: selectedValue,
            onChanged: onChanged,
            activeColor: const Color(0xFF004D74),
          ),
          Text(getLocalizedYesNo(context,label), style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
        ],
      ),
    );
  }

  String getLocalizedActivityStatus(BuildContext context, String keyword) {
    final apLn = AppLocalizations.of(context)!;

    final normalizedKeyword = keyword.toLowerCase();

    switch (normalizedKeyword) {
      case 'absent':
        return apLn.absent;
      case 'leaves':
        return apLn.leaves;
      case 'overtime':
        return apLn.overtime;
      case 'weekly activities':
        return apLn.weeklyActivities;
      default:

        return keyword;
    }
  }

  String getLocalizedYesNo(BuildContext context, String keyword) {
    final apLn = AppLocalizations.of(context)!;

    final normalizedKeyword = keyword.toLowerCase();

    switch (normalizedKeyword) {
      case 'yes':
        return apLn.yes;
      case 'no':
        return apLn.no;
      default:
        return keyword;
    }
  }

  Widget _buildCheckboxOption(
      String label, bool value, Function(bool?) onChanged) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF004D74),
          ),
          Text(getLocalizedActivityStatus(context,label), style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
        ],
      ),
    );
  }

  Future<void> SendNotificationForOvertime(
      {required String message, required List<String> empIdList}) async {
    final adminApiService = AdminLoginService();
    print('empIdList: $empIdList');
    await adminApiService.notifyLateEmployees(
      employeeIds: empIdList,
      deviceMAC: FaceLocalData.adminMacId,
      title: "Overtime Notification",
      messageBody: message,
    );
  }

  Future<void> SendOvertimeInfoToAPi(OvertimeEmployee overtimeEmployee) async {
    print('sendCount: SendOvertimeInfoToAPi');
    final adminApiService = AdminLoginService();
    try {
      await adminApiService.sendOvertimeInfo(overtimeEmployee);
      DSnackBar.successSnackBar(
          title: "${AppLocalizations.of(context)!.overtimeInformationSentSuccessfully}.");
    } catch (e) {
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.failedToSendOvertimeInformation}.");
      debugPrint('Error sending overtime info: $e');
    }
  }

  Widget _buildDeviceSelection(
      BuildContext context, DeviceManagementProvider provider) {
    final List<DeviceModel> deviceModels = provider.deviceList
        .where((device) => device.macAddress != FaceLocalData.adminMacId)
        .toList();

    // If no devices available, show a disabled dropdown with a message
    if (deviceModels.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: DropdownButton<String>(
          value: null,
          isExpanded: true,
          underline: Container(),
          items: [
            DropdownMenuItem<String>(
              value: null,
              child: Text(
                '${AppLocalizations.of(context)!.noDevicesAvailable}',
                style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 12.sp,
                    color: Colors.grey),
              ),
            ),
          ],
          onChanged: null,
        ),
      );
    }

    // selectedMacAddress = deviceModels[0].macAddress!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButton<String>(
        value: selectedMacAddress,
        isExpanded: true,
        underline: Container(),
        items: deviceModels.map((device) {
          return DropdownMenuItem<String>(
            value: device.macAddress,
            child: Text(device.deviceName!,
                style:
                TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal)),
          );
        }).toList(),
        onChanged: (value) {
          if (value == null) {
            return;
          }
          setState(() {
            selectedMacAddress = value!;
          });
          print('selectedMacAddress: $selectedMacAddress');
        },
      ),
    );
  }

  Widget _buildPayPeriodAndSalarySelection(
      BuildContext context, DeviceManagementProvider provider) {

    return Column(
      children: [
        ListTile(
          leading: Image.asset(
            DIcons.payPeriodAddEmployee,
            width: 25.sp,
            height: 25.sp,
            color: DColors.fBlack,
          ),
          contentPadding:
          EdgeInsets.symmetric(vertical: 10.h),
          title: Text(
              AppLocalizations.of(context)!.payPeriod,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(
                  color: DColors.fBlack,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500)),
          trailing: SizedBox(
            width: MediaQuery.of(context).size.width / 2.5,
            child: Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(capitalizeFirstLetter(getPayPeriodLabel(context,_payPeriodType)),
                    style: TextStyle(fontSize: 12.sp)),
                Spacer(),
                Icon(Icons.arrow_forward_ios,
                    color: Colors.black, size: 12.sp),
                SizedBox(
                  width: 5.w,
                ),
              ],
            ),
          ),
          onTap: () async {
            payperiodTouch = true;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => customPayPeriod(
                  empIDs: widget.selectedEmployees!.map((e)=>int.parse(e.employeeId)).toList(),
                  onChanged: (int? selectedValue) {
                    setState(() {
                      getLocalizedPayPeriodName(context,selectedValue);
                    });
                  },
                ),
              ),
            );

          },
        ),
        ListTile(
          leading: Image.asset(
            DIcons.salaryRulesAddEmployee,
            width: 25.sp,
            height: 25.sp,
            color: DColors.fBlack,
          ),
          contentPadding:
          EdgeInsets.symmetric(vertical: 10.h),
          title: Text(
              AppLocalizations.of(context)!.salaryRules,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(
                  color: DColors.fBlack,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500)),
          trailing: SizedBox(
            width: MediaQuery.of(context).size.width / 2.5,
            child: Row(
              children: [
                Text(AppLocalizations.of(context)!.list,
                    style: TextStyle(fontSize: 12.sp)),
                Spacer(),
                Icon(Icons.arrow_forward_ios,
                    color: Colors.black, size: 12.sp),
                SizedBox(
                  width: 5.w,
                ),
              ],
            ),
          ),
          onTap: () async {


            salaryRulesTouch = true;
            List<int> empIds = widget.selectedEmployees!.map((e)=>int.parse(e.employeeId)).toList();
            if(empIds.length==1)
            {
              // if no value then copy with device rules
              List<Map<String, dynamic>>? ruleMaps =
              await databaseHelper.getRule(empIds[0],macId: FaceLocalData.adminMacId);

              if(ruleMaps==null)
              {
                await _autoSaveRule(empIds[0]);

              }


              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FaceRules(
                    empID: empIds[0],
                  ),
                ),
              );
            }else
            {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CustomRules(
                    empIDs: widget.selectedEmployees!.map((e)=>int.parse(e.employeeId)).toList(),
                  ),
                ),
              );
            }




            // Navigator.pushNamed(context, '/rules_list',
            //     arguments: int.parse(idController.text));
          },
        ),
      ],
    );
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

  String getPayPeriodLabel(BuildContext context, String? payPeriod) {
    print("payPeriod $payPeriod");
    final loc = AppLocalizations.of(context)!;


    switch (payPeriod?.toLowerCase()) {
      case 'normalmonthly':
        return loc.normalMonthly;
      case 'monthly':
        return loc.monthly;
      case 'semimonthly':
        return loc.semiMonthly;
      case 'biweekly':
        return loc.biWeekly;
      case 'weekly':
        return loc.weekly;
      case 'hourly':
        return loc.hourly;
      default:
        return loc.select; // or loc.unknown if you have one
    }
  }

  String getLocalizedPayPeriodName(BuildContext context, int? selectedValue) {
    final apLn = AppLocalizations.of(context)!;


    switch (selectedValue) {
      case 0:
        return apLn.normalMonthly;
      case 1:
        return apLn.monthly;
      case 2:
        return apLn.semiMonthly;
      case 3:
        return apLn.biWeekly;
      case 4:
        return apLn.weekly;
      case 5:
        return apLn.hourly;
      default:
        return apLn.select;
    }
  }

  // void getPayPeriodName(int? selectedValue) {
  //   switch (selectedValue) {
  //     case 0:
  //       _payPeriodType = 'normalMonthly';
  //       break;
  //     case 1:
  //       _payPeriodType = 'monthly';
  //       break;
  //     case 2:
  //       _payPeriodType = 'semiMonthly';
  //       break;
  //     case 3:
  //       _payPeriodType = 'biWeekly';
  //       break;
  //     case 4:
  //       _payPeriodType = 'weekly';
  //       break;
  //     case 5:
  //       _payPeriodType = 'hourly';
  //       break;
  //     default:
  //       _payPeriodType = "select";
  //   }
  //   setState(() {});
  // }

  String capitalizeFirstLetter(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1).toLowerCase();
  }

  Future<void> DeleteAndMoveToAnotherDevice(
      EmployeeProvider empProvider, Employee employee,context) async {
    final deviceProvider = Provider.of<DeviceManagementProvider>(context,listen: false);
    await deviceProvider.loadDevices(FaceLocalData.adminMacId);
    //first move to another device
    employee.macAddress = selectedMacAddress;
    // [["a2_89_8a_43_6c_b0","iF01-A2898A(BLE)"],["7d_8f_63_47_8d_16","iF01-7D8F63(BLE)"],["76_ba_7d_3b_d1_4d","iF01-76BA7D(BLE)"]]
    final nowModel= deviceProvider.deviceList.where((d)=>d.macAddress==selectedMacAddress);
    employee.listOfDevices = jsonEncode([[nowModel.first.macAddress,nowModel.first.deviceName]]);
    try {

      print('emp: newly create : ${employee.employeeId} and ${employee.name}');

      await employeeApiService.createEmployee(employee);
      //moving punchData

      String newlycreated = employee.employeeId;
      employee.macAddress = FaceLocalData.adminMacId;
      await moveAttendanceData(employee,newlycreated);
      employee.macAddress = selectedMacAddress;

      // await userDatabase.deleteUser(
      //     employee.employeeId, FaceLocalData.adminMacId!);
      empProvider.deleteEmployee(
          employee.employeeId, FaceLocalData.adminMacId!);


      await databaseHelper.deleteEmployee(int.parse(employee.employeeId),macId: FaceLocalData.adminMacId);

    } catch (e) {
      print('Not Possible to move : $e');
    }
  }

  Future<void> moveAttendanceData(Employee employee,String empID) async {
    final dailyAttendanceProvider =
    Provider.of<DailyAttendanceProvider>(context, listen: false);
    List<AttendanceModel> tempAttData = dailyAttendanceProvider
        .allEmployeeAttendances
        .where((at) =>
    at.macId == employee.macAddress && at.empId == employee.employeeId)
        .toList();
    print('tempData: $tempAttData');
    for (var atModel in tempAttData) {
      await employeeApiService.punchAttendancetoAPI(
        empId: empID,
        macId: selectedMacAddress!,
        date: atModel.date.toIso8601String().split('T').first,
        checkIn: atModel.checkIn,
        lunchTimeCheckIn: null,
        lunchTimeCheckOut: null,
        status: "synced",
      );
    }
  }

  int generateUniqueEmployeeId(String input) {
    final sixDigit = generate6DigitFromHex(input);
    final fourDigit = generateFourDigitNumber();
    return int.parse('$sixDigit$fourDigit');
  }

  int generate6DigitFromHex(String input) {
    final hex = input.replaceAll('_', '');
    final value = int.parse(hex, radix: 16);
    return value % 1000000; // Keep last 6 digits
  }

  int generateFourDigitNumber() {
    final random = Random();
    return 1000 +
        random.nextInt(9000); // Generates a number between 1000 and 9999
  }

  int getstartEmployeeId(List<Employee> listofEmployee) {
    int startid = 0;
    for (Employee employee in listofEmployee) {
      String nowEmployeeId = employee.employeeId.toString().substring(0, 6);
      if (nowEmployeeId != generate6DigitFromHex(selectedMacAddress!).toString()) {
        continue;
      }
      startid = max(int.parse(employee.employeeId), startid);
    }
    if (startid == 0) {
      return generateUniqueEmployeeId(selectedMacAddress!);
    }

    return startid + 1;
  }

  Map<String, String> parseAddress(dynamic value) {
    if (value == null) return {"des": ""};;

    try {

      if (value is Map<String, dynamic>) {
        return value.map((k, v) => MapEntry(k.toString(), v.toString()));
      }

      if (value is String && value.trim().startsWith('{')) {
        final decoded = jsonDecode(value);
        return (decoded as Map<String, dynamic>)
            .map((k, v) => MapEntry(k.toString(), v.toString()));
      }

      if (value is String) {
        return {"des": value};
      }
    } catch (e) {
      print("Error parsing address: $e");
    }

    return {"des": ""};
  }

  Future<void> resetFull() async {

    try{
      widget.selectedEmployees = await loadSelectedEmployeesDataFromServer(widget.selectedEmployees);
      loading = false;
    }
    catch(e)
    {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
      Navigator.pop(context);
      loading = false;
    }
    finally{
      if(!mounted)
        return;
      setState(() {
        loading = false;
      });
    }
  }


}

class CollapsibleSection extends StatelessWidget {
  final String title;
  final bool isExpanded;
  final VoidCallback onTap;
  final Widget expandedContent;

  const CollapsibleSection({
    Key? key,
    required this.title,
    required this.isExpanded,
    required this.onTap,
    required this.expandedContent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_right,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
            child: expandedContent,
          ),
      ],
    );
  }
}
