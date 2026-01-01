import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/companyholiday.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/marriageleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/maternalleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/overtimeemployee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paternalleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/replaceday.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/sickleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/addemployeeprovider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/employeeAttendanceScreen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/resigned_section.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/myshiftwidget.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../attendance_machine/calculation/calculation_function_provider.dart';
import '../../../../../attendance_machine/pay_period.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee.dart';
import '../../../models/employeeConfigRules.dart';
import '../../../models/generalday.dart';
import '../../../models/holidays.dart';
import '../../../models/payPeriodModel.dart';
import '../../../models/payperiod.dart';
import '../../../models/rules.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/employee_payperiod_and_rule_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../widgets/employee_details_shimmer.dart';
import '../../../widgets/scrollhintWidget.dart';
import '../add_employee_features/add_employee.dart';
import '../device_settings_features/rules_management_features/face_pay_period.dart';
import '../device_settings_features/rules_management_features/face_rules.dart';
import 'employee_qr_page.dart';

class EmployeeDetails extends StatefulWidget {
  final Employee employee;

  // final int index;
  EmployeeDetails({
    super.key,
    required this.employee,
    // required this.index,
  });

  @override
  State<EmployeeDetails> createState() => _EmployeeDetailsState();
}

class _EmployeeDetailsState extends State<EmployeeDetails> {
  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectedGeneralDays = [];
  double normalOvertimeRate = 0.0;
  bool overtimePayOrNot = false;
  final dbHelper = faceDatabaseHelper();
  final List<bool> daysChecked = List<bool>.filled(7, false);
  //  List<String> weekdays = [
  //   'Monday',
  //   'Tuesday',
  //   'Wednesday',
  //   'Thursday',
  //   'Friday',
  //   'Saturday',
  //   'Sunday',
  // ];
  // bool _updateClick = false;
  final databaseHelper = faceDatabaseHelper();
  final employeeApiService = EmployeeApiService();
  final userDatabase = UserDatabase();
  File? selectedImageFile;
  bool isEditing = false;
  String _payPeriodType = 'Select';
  PayPeriodModel? payPeriodModel;
  EmployeeConfigRules? employeeConfigRules;
  Map<String,dynamic>? currentPayPeriodMap;

  TextEditingController nameController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController employeeNameController = TextEditingController();
  TextEditingController monthlySalaryController = TextEditingController();
  TextEditingController otherSalaryController = TextEditingController();
  TextEditingController overtimeController = TextEditingController();
  TextEditingController maxOvertimeHourController = TextEditingController();

  TextEditingController shiftController = TextEditingController();
  TextEditingController activeStatusController = TextEditingController();

  bool normal_loading = true;
  Map<String, dynamic>? payPeriodMap;
  String addressText = "";

  Future<List<String>> getWeekdays(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;

    return [
      loc.monday,
      loc.tuesday,
      loc.wednesday,
      loc.thursday,
      loc.friday,
      loc.saturday,
      loc.sunday,
    ];
  }

  @override
  void initState() {
    super.initState();



    WidgetsBinding.instance.addPostFrameCallback((_){
      setBasicValue();
      loadEmployeePayPeriod();
    });
  }

  Future<void> loadEmployeePayPeriod() async {
    try {
      String macId = widget.employee.macAddress ?? "";
      String empId = widget.employee.employeeId;
      print('start getData: ${DateTime.now()}');

      Employee? currentEmployee = await employeeApiService.fetchEmployeeById(deviceMac: macId, employeeId: empId);

      if (currentEmployee != null) {
        final payPeriodString = currentEmployee.payPeriod;
        final employeeConfigRules = currentEmployee.salaryRules;
        await userDatabase.insertOrUpdateUserWithoutSync(currentEmployee.toMap());
        if (payPeriodString != null && payPeriodString != "999") {
          // print('Before decodedPayperiod: $userPayPeriod');

          final decodedPayPeriod = jsonDecode(payPeriodString);
          // print('decodedPayperiod: $decodedPayPeriod');
          await databaseHelper.deleteEmployee(int.parse(currentEmployee.employeeId), macId: macId);

          await databaseHelper.insertOrUpdateEmployee(decodedPayPeriod, macId: macId);
          currentPayPeriodMap = await databaseHelper.getEmployeeById(int.parse(empId), macId: macId);
        }

        if (employeeConfigRules != null && employeeConfigRules != "999") {
          await syncEmployeeConfigRulesToLocal(employeeConfigRules, fromAdminNavigation: true, macId: macId);
        }
      }
      print('End getData: ${DateTime.now()}');

      if (widget.employee?.payPeriod == "999") {
        payPeriodMap = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
      } else {
        payPeriodMap = await databaseHelper.getEmployeeById(int.parse(widget.employee.employeeId),
            macId: FaceLocalData.adminMacId);
      }

      if (payPeriodMap != null && payPeriodMap!.isNotEmpty) {
        payPeriodModel = PayPeriodModel.fromMap(payPeriodMap!);
        _payPeriodType =
            payPeriodModel!.payPeriod!.substring(0, 1).toUpperCase() + payPeriodModel!.payPeriod!.substring(1);
        // print('elseTest: ${payPeriodModel?.payPeriod}');
        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      print("wrong: $e");
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        makeCurrentEmployeeReplaceDay();
        setState(() {
          normal_loading = false;
        });
      });
    }
  }

  Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
    final decoded = jsonDecode(jsonResponse);
    final _databaseHelper = faceDatabaseHelper();
    // print('decoded: $decoded');
    // print('function: ${decoded['rules']}');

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

  Future<void> setPayPeriod() async {
    final provider =
    Provider.of<EmployeePayperiodAndRuleProvider>(context, listen: false);

    // print('check : ${provider.empPayPeriodMap}');
    payPeriodMap = provider.empPayPeriodMap;
  }

  Future<void> setBasicValue() async {
    List<String> weekdays = await getWeekdays(context);


    final result;
    if (widget.employee.salaryRules == '999') {
      result = await dbHelper.getRule(999,macId: FaceLocalData.adminMacId);
    } else {
      result = await dbHelper.getRule(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    }

    if (result != null) {
      for (var rule in result) {
        int ruleId = int.parse(rule['ruleId']);
        switch (ruleId) {
          case 2:
            String savedDays = rule['param1'] ?? '';
            List<String> savedDaysList = savedDays.split(',');

            List<int> weekendDayIndices = [];
            for (String day in savedDaysList) {
              int dayIndex = weekdays.indexOf(day) +
                  1; // +1 because DateTime's Monday is 1
              if (dayIndex > 0) {
                weekendDayIndices.add(dayIndex);
              }
            }

            // Update daysChecked array
            for (int i = 0; i < weekdays.length; i++) {
              daysChecked[i] = savedDaysList.contains(weekdays[i]);
            }

            break;
          case 23:
            overtimePayOrNot = bool.tryParse(rule['param1'] ?? '') ?? false;
            normalOvertimeRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;
        }
      }
    }


    final generalDay;
    if (widget.employee.salaryRules == '999') {
      generalDay = await dbHelper.getGeneralDay(999,macId: FaceLocalData.adminMacId);
    } else {
      generalDay =
      await dbHelper.getGeneralDay(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    }
    print('generalDay :${generalDay.toString()}');

    generalDay
        .map((item) =>
    'Date: ${item['date']}, Type: ${item['date'].runtimeType}')
        .forEach(print);
    print('generalDay 1');

    _selectedGeneralDays = generalDay
        .map<DateTime>((item) => DateTime.parse(item['date']))
        .toList();

    print('generalDay 2');

    final holidays;
    if (widget.employee.salaryRules == '999') {
      holidays = await dbHelper.getHolidays(999,macId: FaceLocalData.adminMacId);
    } else {
      holidays =
      await dbHelper.getHolidays(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    }

    _selectedHolidays = holidays
        .map<DateTime>((holiday) => DateTime.parse(holiday['date']))
        .toList();

    await LoadEmployeeMonthAttendance();

    // await makeCurrentEmployeeReplaceDay();

  }

  Future<void> makeCurrentEmployeeReplaceDay() async {
    final int empId = int.parse(widget.employee.employeeId);  // Save employee ID once
    List<Map<String, dynamic>> prev = await dbHelper.getReplaceDay(empId,macId: FaceLocalData.adminMacId);  // Get previous replace days
    List<ReplaceDay> allPrev = prev.map((r) => ReplaceDay.fromMap(r)).toList();  // Convert to ReplaceDay objects

    // Delete previous replace days for this employee (because we will re-insert them)
    await dbHelper.deleteReplaceDay(empId,macId: FaceLocalData.adminMacId);

    if(!mounted||!context.mounted)
    {
      return;
    }
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);

    if (empProvider.current_employee.isNotEmpty) {
      for (var attendance in empProvider.current_employee) {
        DateTime date = attendance.date;
        // print('date : $date overtimePayorNot : $overtimePayOrNot && ${_isHoliday(date)} && ${_isWeekend(date)} && ${!_isGeneralDay(date)}');

        ReplaceDay? existingReplaceDay = allPrev.firstWhere(
              (prevDay) => prevDay.date == date.toIso8601String() && prevDay.rdate != null,
          orElse: () => ReplaceDay(date: date.toIso8601String(),empId: int.parse(attendance.empId)),
        );
        // print('now : ${existingReplaceDay.toString()}');

        if (existingReplaceDay.rdate != null) {
          // If rdate exists, just insert the full replace day without additional checks
          // print('Existing rdate found for $date, inserting full replace day ${existingReplaceDay.rdate}');
          await dbHelper.insertReplaceDay(empId, date.toIso8601String(),
              rdate: existingReplaceDay.rdate, macId: FaceLocalData.adminMacId);
        } else {
          if ((_isHoliday(date) || _isWeekend(date)) && !_isGeneralDay(date)) {
            print('Inserting replace day for date: $date');
            try {
              await dbHelper.insertReplaceDay(empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
              print('insert: replaceDayToDatabase');
            } catch (e) {
              print('Insert Replace day problem');
            }
          }
        }
      }
    }
  }


  bool _isHoliday(DateTime date) {
    return _selectedHolidays.any((holiday) => isSameDay(date, holiday));
  }

  bool _isWeekend(DateTime date) {
    return daysChecked[date.weekday - 1];
  }

  bool _isGeneralDay(DateTime date) {
    return _selectedGeneralDays
        .any((generalDay) => isSameDay(date, generalDay));
  }


  Future<void> LoadEmployeeMonthAttendance() async {
    await Provider.of<EmployeeProvider>(context, listen: false)
        .loadAttendanceforOneEmployee(
        macId: widget.employee.macAddress!,
        empId: widget.employee.employeeId);
  }

  Future<bool> isValidImage(Uint8List data) async {
    try {
      await decodeImageFromList(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  String getDay(String s) {
    // print('getDay: ${s}');

    try {
      DateTime date = DateTime.parse(s);
      return date.day.toString();
    } catch (e) {
      // Return today's day if parsing fails
      DateTime today = DateTime.now();
      return today.day.toString();
    }
  }

  String getMonth(BuildContext context, String s) {
    final loc = AppLocalizations.of(context)!;

    try {
      DateTime date = DateTime.parse(s);
      int month = date.month;

      return [
        loc.january,
        loc.february,
        loc.march,
        loc.april,
        loc.may,
        loc.june,
        loc.july,
        loc.august,
        loc.september,
        loc.october,
        loc.november,
        loc.december,
      ][month - 1];

    } catch (e) {
      // fallback month
      DateTime today = DateTime.now();
      int month = today.month;

      return [
        loc.january,
        loc.february,
        loc.march,
        loc.april,
        loc.may,
        loc.june,
        loc.july,
        loc.august,
        loc.september,
        loc.october,
        loc.november,
        loc.december,
      ][month - 1];
    }
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
      builder: (context, empProvider, Widget? child) {
        Employee currentEmployee = empProvider.profiles
            .firstWhere((e) => e.employeeId == widget.employee.employeeId);

        try {
          // Try to decode JSON if possible
          final decoded = jsonDecode(currentEmployee.address ?? "{}");
          addressText = decoded["des"] ?? "";
        } catch (e) {
          // If it's not valid JSON, use raw value
          addressText = currentEmployee.address ?? "";
        }

        // print('EmpDetailsConsumer2');
        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.employee,
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: normal_loading
              ? EmployeeDetailsShimmer()
              : RefreshIndicator(
            onRefresh: () async {
              await empProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
            },
            child: Container(
              margin: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            // Stack(
                            //   children: [
                            //     FutureBuilder<bool>(
                            //       future: isValidImage(widget.employee.imageFile!),
                            //       builder: (context, snapshot) {
                            //         Widget avatar;
                            //         if (snapshot.connectionState == ConnectionState.waiting ||
                            //             !snapshot.hasData ||
                            //             snapshot.data == false) {
                            //           avatar = CircleAvatar(
                            //             radius: 50.h,
                            //             backgroundImage: AssetImage(DIcons.profile_image),
                            //           );
                            //         } else {
                            //           avatar = Hero(
                            //             tag: 'employeeImage_${widget.employee.employeeId}',
                            //             child: CircleAvatar(
                            //               radius: 50.h,
                            //               backgroundImage: MemoryImage(
                            //                   widget.employee.imageFile!),
                            //             ),
                            //           );
                            //         }
                            //         return GestureDetector(
                            //           onTap: () {
                            //             if (snapshot.hasData && snapshot.data == true) {
                            //               Navigator.push(
                            //                 context,
                            //                 MaterialPageRoute(
                            //                   builder: (_) => Scaffold(
                            //                     backgroundColor: Colors.transparent,
                            //                     body: Center(
                            //                       child: Hero(
                            //                         tag: 'employeeImage_${widget.employee.employeeId}',
                            //                         child: Image.memory(
                            //                           widget.employee.imageFile!,
                            //                           fit: BoxFit.contain,
                            //                         ),
                            //                       ),
                            //                     ),
                            //                   ),
                            //                 ),
                            //               );
                            //             }
                            //           },
                            //           child: avatar,
                            //         );
                            //       },
                            //     ),
                            //
                            //   ],
                            // ),

                            Stack(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (currentEmployee.imageFile !=
                                        null &&
                                        currentEmployee.imageFile!
                                            .isNotEmpty) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => Scaffold(
                                            backgroundColor: Colors.black.withOpacity(0.9), // nice dark background
                                            body: Stack(
                                              children: [
                                                // --- Full screen image ---
                                                Center(
                                                  child: Hero(
                                                    tag: 'employeeImage_${currentEmployee.employeeId}',
                                                    child: Image.memory(
                                                      currentEmployee.imageFile!,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                ),

                                                // --- Top right close button ---
                                                Positioned(
                                                  top: 40, // adjust padding from top
                                                  right: 20, // adjust padding from right
                                                  child: GestureDetector(
                                                    onTap: () => Navigator.pop(context),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.black54, // semi-transparent background
                                                        shape: BoxShape.circle,
                                                      ),
                                                      padding: EdgeInsets.all(8),
                                                      child: Icon(
                                                        Icons.close,
                                                        color: Colors.white,
                                                        size: 28,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Hero(
                                    tag:
                                    'employeeImage_${currentEmployee.employeeId}',
                                    child: CircleAvatar(
                                      radius: 50.h,
                                      backgroundImage: (currentEmployee
                                          .imageFile !=
                                          null &&
                                          currentEmployee.imageFile!
                                              .isNotEmpty)
                                          ? MemoryImage(currentEmployee.imageFile!)
                                      as ImageProvider
                                          : AssetImage(
                                          DIcons.profile_image),
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ],
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Text(
                              //   'Welcome',
                              //   style: TextStyle(
                              //     color: Colors.black.withOpacity(0.6),
                              //     fontSize: 12.sp,
                              //   ),
                              // ),
                              SizedBox(height: 2),
                              Text(
                                currentEmployee.name!.split("<").first,
                                style: TextStyle(
                                  color: DColors.primary,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                currentEmployee.designation!,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 5.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // January 01
                          Expanded(
                            flex: 1,
                            child: Container(
                              height: 130.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x1A44AEF9),
                                    offset:
                                    Offset(0, 4), // x: 0px, y: 4px
                                    blurRadius: 12, // blur: 12px
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Column(
                                spacing: 1,
                                children: [
                                  Container(
                                    height: 50.h,
                                    decoration: BoxDecoration(
                                      color: DColors.primary,
                                      borderRadius:
                                      const BorderRadius.vertical(
                                        bottom: Radius.zero,
                                        top: Radius.circular(13),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        getMonth(context,DateTime.now()
                                            .toIso8601String()),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      getDay(DateTime.now()
                                          .toIso8601String()),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: DColors.primary,
                                        fontSize: 38.h,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 130.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x1A44AEF9),
                                    offset:
                                    Offset(0, 4), // x: 0px, y: 4px
                                    blurRadius: 12, // blur: 12px
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                                  children: [
                                    // Working Hours
                                    Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                            BorderRadius.circular(10),
                                            color: Color(0xFFccd9e1),
                                          ),
                                          child: SvgPicture.asset(
                                            DIcons.work_history,
                                            width: 25.sp,
                                            height: 25.sp,
                                          ),
                                        ),
                                        Text(
                                          "${AppLocalizations.of(context)!.workingHours}",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                        Text(
                                          getTotalWorkingHours(
                                              empProvider),
                                          style: TextStyle(
                                            color: DColors.primary,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Over Time
                                    Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                            BorderRadius.circular(10),
                                            color: Color(0xFFccd9e1),
                                          ),
                                          child: SvgPicture.asset(
                                            DIcons.emp_dt_clock,
                                            width: 25.sp,
                                            height: 25.sp,
                                          ),
                                        ),
                                        Text(
                                          "${AppLocalizations.of(context)!.overtime}",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                        Text(
                                          getOvertimeHours(empProvider),
                                          style: TextStyle(
                                            color: DColors.primary,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    // _buildDetailTile(
                    //   icon: SvgPicture.asset(
                    //     DIcons.employeeId,
                    //     width: 25.sp,
                    //     height: 25.sp,
                    //   ),
                    //   title: "Id",
                    //   childTitle: "${currentEmployee.employeeId}",
                    // ),
                    // Divider(
                    //     color: DColors.primary.withOpacity(0.1),
                    //     thickness: 1),

                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.employeeId,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.employeeID}",
                      childTitle: currentEmployee.contactEmail.toString().split('|').length>1?currentEmployee.contactEmail.toString().split('|').last:"",
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.employeeAdmin,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.name}",
                      childTitle: currentEmployee.name?.split("<").first,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.calender,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.joiningDate}",
                      childTitle: currentEmployee.startDate!.contains('-')?currentEmployee.startDate:"",
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.employee_status,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.employeeStatus}",
                      // childTitle: currentEmployee.address??"",
                      child:ResignDropdownTile(addressJson: currentEmployee.address??"{}",width: 200,employee: widget.employee,eProvider: empProvider,),

                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    // _buildDetailTile(
                    //   icon: SvgPicture.asset(
                    //     DIcons.address_profile,
                    //     width: 25.sp,
                    //     height: 25.sp,
                    //   ),
                    //   title: "Address",
                    //   childTitle: currentEmployee.address,
                    // ),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.address_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.address}",
                      childTitle: addressText,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.monthly_salary,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title:
                      "${capitalize(getPayPeriodLabel(context,currentPayPeriodMap?["payPeriod"].toString()))} ${AppLocalizations.of(context)!.salary}",
                      childTitle: calCulateTotalSalary(currentPayPeriodMap),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.department_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.department}",
                      childTitle: currentEmployee.department,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.designation_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.designation}",
                      childTitle: currentEmployee.designation,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.monthly_salary,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.deviceName}",
                      childTitle: currentEmployee.deviceName,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.contact_email_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.contactEmail}",
                      childTitle: currentEmployee.contactEmail.split('|').first,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.contact_number_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.contactNumber}",
                      childTitle: currentEmployee.contactNumber,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    // _buildDetailTile(
                    //   icon: SvgPicture.asset(
                    //     DIcons.shift_profile,
                    //     height: 25.sp,
                    //     width: 25.sp,
                    //   ),
                    //   title: "Shift",
                    //   childTitle: provider.empPayPeriodMap?["shift"],
                    //   // child: _buildDropdown(
                    //   //   context: context,
                    //   //   controller: selectedShift,
                    //   //   enabled: isEditing,
                    //   //   items: ['Morning', 'Night'],
                    //   // ),
                    // ),
                    // _buildDetailTile(
                    //   icon: SvgPicture.asset(
                    //     DIcons.shift_profile,
                    //     height: 25.sp,
                    //     width: 25.sp,
                    //   ),
                    //   title: 'Shift',
                    //   child: MyShiftWidget(
                    //       employeePayperiodAndRuleProvider: provider,
                    //       employee: currentEmployee),
                    // ),
                    // Divider(
                    //     color: DColors.primary.withOpacity(0.1),
                    //     thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.payPeriod,
                        width: 25.sp,
                        height: 25.sp,
                        color: DColors.primary,
                      ),
                      title: "${AppLocalizations.of(context)!.payPeriod}",
                      child: InkWell(
                        onTap: () async {
                          // if(!_updateClick)
                          //   {
                          //     return;
                          //   }
                          await copyPayPeriodToEmpId();

                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => facePayPeriod(
                                empID: int.parse(
                                    widget.employee.employeeId),
                                macId: widget.employee.macAddress!,
                                onChanged: (int? selectedValue) {
                                  setState(() {
                                    getPayPeriodName(selectedValue);
                                  });
                                },
                              ),
                            ),
                          );
                          await loadEmployeePayPeriod();
                        },
                        child: Row(
                          children: [
                            Icon(Icons.mode_edit_outline_outlined,size: 25.h,color: DColors.primary,),
                            // if(!_updateClick) Text(capitalize(getPayPeriodLabel(context,_payPeriodType)),
                            //     style: TextStyle(fontSize: 14.sp)),
                            SizedBox(width: 10.h,),
                          ],
                        ),
                      ),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.salary_rules,
                        width: 25.sp,
                        height: 25.sp,
                        color: DColors.primary,
                      ),
                      title: "${AppLocalizations.of(context)!.salaryRules}",
                      child: InkWell(
                        onTap: ()
                        async {

                          bool pushorNot = await _autoSaveRule();


                          if (pushorNot) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FaceRules(
                                  empID: int.parse(
                                      widget.employee.employeeId),
                                ),
                              ),
                            );
                          }

                        },
                        child: Row(
                          children: [
                            Icon(Icons.mode_edit_outline_outlined,size: 25.h,color: DColors.primary,),

                            SizedBox(width: 10.h,),
                          ],
                        ),
                      ),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    EmployeeAttendanceScreen(
                                      employee: currentEmployee,
                                      payPeriodMap: payPeriodMap,
                                    )));
                      },
                      child: _buildDetailTile(
                        icon: Image.asset(
                          DIcons.face_at_machine_png,
                          width: 25.sp,
                          height: 25.sp,
                          color: DColors.primary,
                        ),
                        title: "${AppLocalizations.of(context)!.attendanceDetails}",
                      ),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    InkWell(
                      onTap: () {
                        print('epdetails: ${currentEmployee.employeeId}');
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => EmployeeQrPage(
                                  empId: currentEmployee.employeeId,
                                  show: true,
                                  data:shiftLetters("employeeId-${currentEmployee.employeeId} ; macId-${currentEmployee.macAddress} ; time-${DateTime.now().toIso8601String()}"),)));
                      },
                      child: _buildDetailTile(
                        icon: SvgPicture.asset(
                          DIcons.employee_qr_code,
                          height: 25.sp,
                          width: 25.sp,
                        ),
                        title: "${AppLocalizations.of(context)!.employeeQrCode}",
                      ),
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                    SizedBox(height: 8.h),
                    _buildDetailTile(
                      icon: SvgPicture.asset(
                        DIcons.added_by_profile,
                        width: 25.sp,
                        height: 25.sp,
                      ),
                      title: "${AppLocalizations.of(context)!.addedBy}",
                      childTitle: currentEmployee.addedBy,
                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(bottom: 20, left: 20, right: 20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if(normal_loading)
                      {
                        return;
                      }

                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AddEmployee(
                                employee: currentEmployee,
                              )));
                      await setPayPeriod();
                      await setBasicValue();

                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: 10.sp,
                        horizontal: 20.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                      side: BorderSide(color: DColors.primary),
                    ),
                    child: Text(
                      "${AppLocalizations.of(context)!.edit}",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.primary,
                      ),
                    ),
                  ),
                ),
//                  SizedBox(width: 10.w,),
//                  Expanded(
//                   child: ElevatedButton(
//                     onPressed: () async {
//
//                       CustomAlertDialog()
//                           .showAlertCircular('${AppLocalizations.of(context)!.saving}...');
//                       if(_updateClick)
//                         {
//                           //payload data
//                           final ePRProvider = Provider.of<EmployeePayperiodAndRuleProvider>(context, listen: false);
//                           final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
//
//                           Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(
//                               int.parse(widget.employee.employeeId),
//                               macId: FaceLocalData.adminMacId
//                           );
//
// // Step 1: Check DB result
//                           print('payData returned: ${payData != null}');
//                           if (payData == null) {
//                             print('No payData found for employeeId: ${widget.employee.employeeId}');
//                           }
//
// // Step 2: Inspect keys and sample values
//                           if (payData != null) {
//                             print('payData keys: ${payData.keys.toList()}');
//                             payData.forEach((k, v) {
//                               final preview = (v is String && v.length > 200) ? '${v.substring(0, 200)}... [truncated]' : v;
//                               print('payData[$k] => $preview');
//                             });
//                           }
//
// // Step 3: Check payPeriod type
//                           dynamic rawPayPeriod = payData?['payPeriod'];
//                           print('rawPayPeriod type: ${rawPayPeriod.runtimeType}');
//                           Map<String, dynamic>? payPeriodMap;
//                           if (rawPayPeriod is String) {
//                             try {
//                               final decoded = jsonDecode(rawPayPeriod);
//                               if (decoded is Map<String, dynamic>) {
//                                 payPeriodMap = decoded;
//                                 print('Decoded payPeriod to Map successfully');
//                               } else {
//                                 print('Decoded payPeriod is not a Map, type: ${decoded.runtimeType}');
//                               }
//                             } catch (e) {
//                               print('JSON decode failed for payPeriod: $e');
//                             }
//                           } else if (rawPayPeriod is Map) {
//                             payPeriodMap = Map<String, dynamic>.from(rawPayPeriod);
//                             print('payPeriod already a Map');
//                           } else {
//                             print('Unexpected payPeriod type: ${rawPayPeriod.runtimeType}');
//                           }
//
// // Step 4: Build model
//                           PayPeriodModel? payPeriodModel;
//                           if (payPeriodMap != null) {
//                             print('Creating PayPeriodModel from payPeriodMap');
//                             payPeriodModel = PayPeriodModel.fromMap(payPeriodMap);
//                           } else if (payData != null) {
//                             print('Fallback: Creating PayPeriodModel from full payData map');
//                             payPeriodModel = PayPeriodModel.fromMap(payData);
//                           }
//
// // Step 5: Inspect model and convert to JSON
//                           String payPeriodString = '999';
//                           if (payPeriodModel != null) {
//                             print('PayPeriodModel instance: $payPeriodModel');
//                             try {
//                               payPeriodString = jsonEncode(payPeriodModel.toMap());
//                               print('payPeriodString length: ${payPeriodString.length}');
//                               print('payPeriodString preview: ${payPeriodString.substring(0, payPeriodString.length.clamp(0, 200))}... [truncated]');
//                             } catch (e) {
//                               print('jsonEncode failed: $e');
//                             }
//                           }
//
// // Step 6: Set provider
//                           if (payData != null) {
//                             ePRProvider.setEmpPayPeriodMap(payData);
//                             print('setEmpPayPeriodMap called successfully');
//                           }
//
//
//                           // Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(
//                           //     int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
//                           // String payPeriodString = '999';
//                           // if (payData != null) {
//                           //   payPeriodModel = PayPeriodModel.fromMap(payData!);
//                           //   payPeriodString = jsonEncode(payPeriodModel?.toMap());
//                           //   ePRProvider.setEmpPayPeriodMap(payData);
//                           // }
//                           // else
//                           // {
//                           //   await  copyPayPeriodToEmpId();
//                           //   payData = await databaseHelper.getEmployeeById(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
//                           //   payPeriodModel = PayPeriodModel.fromMap(payData!);
//                           //   payPeriodString = jsonEncode(payPeriodModel?.toMap());
//                           //   ePRProvider.setEmpPayPeriodMap(payData);
//                           // }
//                           print('payPeriodString update: $payPeriodString');
//                           String macId = FaceLocalData.adminMacId;
//
//                           //  employee config rules data
//                           String employeerulesconfig = "999";
//                           int empIdToUse = int.parse(widget.employee.employeeId);
//                           // Fetch rules
//                           final List<Map<String, dynamic>>? ruleMaps =
//                           await databaseHelper.getRule(empIdToUse,macId: macId);
//                           if (ruleMaps != null) {
//                             final rules = ruleMaps
//                                 .where((r) => r['ruleStatus'] == 1)
//                                 .map((r) => RulesModel.fromMap(r))
//                                 .toList();
//                             ePRProvider.setEmpRules(rules);
//                             for(final r in rules)
//                               {
//                                 print('r: $r ${r.ruleId} ${r.empId}');
//                               }
//
//                             // Fetch holidays
//                             final List<Map<String, dynamic>> holidayMaps =
//                             await databaseHelper.getHolidays(empIdToUse,macId: macId);
//                             final holidays = holidayMaps.map((h) => h['date'].toString()).toSet().toList();
//
//                             // Fetch general days
//                             final List<Map<String, dynamic>> generalDayMaps =
//                             await databaseHelper.getGeneralDay(empIdToUse,macId: macId);
//                             final generalDays =
//                             generalDayMaps.map((g) => g['date'].toString()).toSet().toList();
//
//                             // Fetch replace days
//                             final List<Map<String, dynamic>> replaceDayMaps =
//                             await databaseHelper.getReplaceDay(empIdToUse,macId: macId);
//                             final List<String>replaceDays =
//                             replaceDayMaps.map((r)=>jsonEncode(r)).toList();
//
//                             // Fetch punch document days
//                             final List<Map<String, dynamic>> punchDocumetMaps =
//                             await databaseHelper.getPunchDocumentsByEmpId(empIdToUse,macId: macId);
//                             final punchDocuments =
//                             punchDocumetMaps.map((r) => jsonEncode(r)).toList();
//
//                             // Fetch late punch document days
//                             final List<Map<String, dynamic>> latePunchDocumetMaps =
//                             await databaseHelper.getLatePunchDocumentsByEmpId(empIdToUse,macId: macId);
//                             final latePunchDocuments =
//                             latePunchDocumetMaps.map((r) => jsonEncode(r)).toList();
//
//
//                             //fetch time table
//                             final List<Map<String,dynamic>> timeTableMaps = await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(),macId: macId);
//                             // print("timeMap");
//                             // for (var t in timeTableMaps) {
//                             //   t.forEach((key, value) {
//                             //     debugPrint('$key: $value (${value.runtimeType})');
//                             //   });
//                             //   debugPrint('---'); // separator for each record
//                             // }
//
//
//                             final timeTableList = timeTableMaps.map((t)=>jsonEncode(t)).toList();
//
//                             // for (var jsonString in timeTableList) {
//                             //   // Decode JSON string back to Map to inspect types
//                             //   final Map<String, dynamic> map = jsonDecode(jsonString);
//                             //
//                             //   debugPrint('--- Record ---');
//                             //   map.forEach((key, value) {
//                             //     debugPrint('$key: $value (${value.runtimeType})');
//                             //   });
//                             // }
//                             //m leave table
//                             final List<Map<String,dynamic>> m_leaveMaps = await databaseHelper.getMaternalLeaveDay(empIdToUse,macId: macId);
//                             // for(var test in m_leaveMaps)
//                             //   {
//                             //     print('test: $test');
//                             //   }
//                             final m_leaveList = m_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //ma leaves table
//                             final List<Map<String,dynamic>> mar_leaveMaps = await databaseHelper.getMarriageLeaveDay(empIdToUse,macId: macId);
//                             final mar_leaveList = mar_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //p leaves table
//                             final List<Map<String,dynamic>> p_leaveMaps = await databaseHelper.getPaternalLeaveDay(empIdToUse,macId: macId);
//                             final p_leaveList = p_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //s leaves table
//                             final List<Map<String,dynamic>> s_leaveMaps = await databaseHelper.getSickLeaveDay(empIdToUse,macId: macId);
//                             final s_leaveList = s_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //c leaves table
//                             final List<Map<String,dynamic>> c_leaveMaps = await databaseHelper.getCasualLeaveDay(empIdToUse,macId: macId);
//                             final c_leaveList = c_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //e leaves table
//                             final List<Map<String,dynamic>> e_leaveMaps = await databaseHelper.getEarnedLeaveDay(empIdToUse,macId: macId);
//                             final e_leaveList = e_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //o leaves table
//                             final List<Map<String,dynamic>> o_leaveMaps = await databaseHelper.getOtherLeaveDay(empIdToUse,macId: macId);
//                             final o_leaveList = o_leaveMaps.map((t)=>jsonEncode(t)).toList();
//
//                             //o leaves table
//                             final List<Map<String,dynamic>> w_leaves = await databaseHelper.getWithoutPayLeaveDay(empIdToUse,macId: macId);
//                             final w_leavesList = w_leaves.map((t)=>jsonEncode(t)).toList();
//
//                             //o leaves table
//                             final List<Map<String,dynamic>> r_leaves = await databaseHelper.getRestLeaveDay(empIdToUse,macId: macId);
//                             final r_leavesList = r_leaves.map((t)=>jsonEncode(t)).toList();
//
//
//                             // Store in global
//                           employeeConfigRules = EmployeeConfigRules(
//                             empId: empIdToUse,
//                             rules: rules,
//                             holidays: holidays,
//                             generalDays: generalDays,
//                             replaceDays: replaceDays,
//                             punchDocuments: punchDocuments,
//                             latePunchDocuments: latePunchDocuments,
//                             timeTables: timeTableList,
//                             m_leaves: m_leaveList,
//                             mar_leaves: mar_leaveList,
//                             p_leaves: p_leaveList,
//                             s_leaves: s_leaveList,
//                             c_leaves: c_leaveList,
//                             e_leaves: e_leaveList,
//                             o_leaves: o_leaveList,
//                             w_leaves: w_leavesList,
//                             r_leaves: r_leavesList,
//                           );
//                           employeerulesconfig = jsonEncode(employeeConfigRules?.toMap());
//                           }
//
//                           // Create updated employee object with proper null handling
//                           final updatedEmployee = Employee(
//                             id: widget.employee.id,
//                             name:widget.employee.name,
//                             employeeId:  widget.employee.employeeId,
//                             designation: widget.employee.designation,
//                             address:widget.employee.address,
//                             contactEmail: widget.employee.contactEmail,
//                             contactNumber:widget.employee.contactNumber,
//                             deviceName: widget.employee.deviceName,
//                             salary: 0.0,
//                             startDate:widget.employee.startDate,
//                             startTime: widget.employee.startTime,
//                             overtimeRate: 0.0,
//                             embedding: widget.employee.embedding,
//                             imageFile: widget.employee.imageFile,
//                             macAddress: widget.employee.macAddress,
//                             employeeType: widget.employee.employeeType,
//                             allowedAttendanceModes:
//                             widget.employee.allowedAttendanceModes,
//                             allowedAttendanceActions:
//                             widget.employee.allowedAttendanceActions,
//                             visibleDataTypes: widget.employee.visibleDataTypes,
//                             addedBy: widget.employee.addedBy ,
//                             payPeriod: payPeriodString,
//                             salaryRules: employeerulesconfig,
//                             department: widget.employee.department,
//                             isLeader: widget.employee.isLeader,
//                             listOfDevices: widget.employee.listOfDevices,
//                             asAdmin: widget.employee.asAdmin,
//                           );
//
//                           // Update employee in database
//                           await employeeProvider.updateEmployee(updatedEmployee);
//
//                           await LoadEmployeeMonthAttendance();
//
//                           await makeCurrentEmployeeReplaceDay();
//                         }
//                       if(_updateClick)
//                       {
//                         _updateClick = false;
//                       }
//                       else
//                       {
//                         _updateClick = true;
//                       }
//                       if(Navigator.canPop(context))Navigator.pop(context);
//                       if(mounted)
//                       {
//                         setState(() {
//                         });
//                       }
//
//
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: DColors.primary,
//                       padding: EdgeInsets.symmetric(
//                         vertical: 10.sp,
//                         horizontal: 20.sp,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(7),
//                       ),
//                       side: BorderSide(color: DColors.primary),
//                     ),
//                     child: Text(
//                       _updateClick == false?"${AppLocalizations.of(context)!.edit} ${AppLocalizations.of(context)!.rules}":"${AppLocalizations.of(context)!.save} ${AppLocalizations.of(context)!.rules} ",
//                       style: TextStyle(
//                         fontSize: 16.sp,
//                         fontWeight: FontWeight.w600,
//                         color: DColors.white,
//                       ),
//                     ),
//                   ),
//                 ),

              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailTile({
    required Widget icon,
    required String title,
    String? childTitle,
    Widget? child,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 25.sp,
            height: 25.sp,
            child: Center(child: icon),
          ),
          SizedBox(width: 16.w),
          Expanded(
            flex: 1,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: DColors.fBlack,
                height: 1.2,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (childTitle != null)
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.only(right: 20.w),
                child: Text(
                  childTitle,
                  style: TextStyle(fontSize: 14.sp),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          if (child != null)
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 28.h, // set your desired height here
                child: child,
              ),
            ),
        ],
      ),
    );
  }

  void showPayPeriodDetailsDialog(
      BuildContext context, Map<String, dynamic> employeeData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            '${AppLocalizations.of(context)!.payPeriod}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                infoRow('${AppLocalizations.of(context)!.name}', widget.employee.name?.split("<").first),
                infoRow('${AppLocalizations.of(context)!.payPeriod}', employeeData['payPeriod']),
                infoRow('${AppLocalizations.of(context)!.salary}', employeeData['salary'].toString()),
                infoRow('${AppLocalizations.of(context)!.othersSalary}', employeeData['otherSalary'].toString()),
                infoRow(
                  "${AppLocalizations.of(context)!.workingHours}",
                  (employeeData['name'] == null || (employeeData['name'] as String).isEmpty)
                      ? "8"
                      : employeeData['name'],
                ),

                // infoRow('Leave', employeeData['leave'].toString()),
                infoRow('${AppLocalizations.of(context)!.hourlyRate}', employeeData['hourlyRate'].toString()),
                infoRow('${AppLocalizations.of(context)!.overtime} ${AppLocalizations.of(context)!.salary}',
                    employeeData['overtimeSalary'].toString()),
                infoRow(
                    '${AppLocalizations.of(context)!.overtime} ${AppLocalizations.of(context)!.fixed}', employeeData['overtimeFixed'].toString()),
                infoRow('${AppLocalizations.of(context)!.selectedOtType}',
                    employeeData['selectedOvertimeType'] ?? ""),
                infoRow(
                    '${AppLocalizations.of(context)!.fixOt}?',
                    employeeData['isSelectedFixedOvertime'] == null
                        ? ""
                        : (employeeData['isSelectedFixedOvertime']
                        ? '${AppLocalizations.of(context)!.yes}'
                        : '${AppLocalizations.of(context)!.no}')),
                // infoRow('Status', employeeData['status'] ?? ""),
                infoRow('${AppLocalizations.of(context)!.shift}', employeeData['shift']),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('${AppLocalizations.of(context)!.close}'),
            ),
          ],
        );
      },
    );
  }

  // void showRulesDetailsDialog(
  //     BuildContext context,
  //     List<RulesModel> rules,
  //     List<Holidays> listOfHolidays,
  //     List<GeneralDay> listOfGeneralDays,
  //     List<ReplaceDay> listOfReplaceDays,
  //     // List<MaternalLeave> listOfMaternalLeave,
  //     // List<MarriageLeave> listOfMarriageLeave,
  //     // List<PaternalLeave> listOfPaternity,
  //     // List<CompanyHoliday> listOfCompanyholiday,
  //     // List<SickLeave> listOfSickLeave,
  //     ) {
  //   // print('listofHolidays :${listOfHolidays}');
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         shape:
  //         RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //         title: Text(
  //           'Rules Details',
  //           style: TextStyle(
  //             fontWeight: FontWeight.bold,
  //             fontSize: 14.sp,
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //         content: ScrollHintWidget(
  //           child: SingleChildScrollView(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 for (RulesModel rulesModel in rules) ...[
  //                   if (rulesModel.ruleId == "0") ...[
  //
  //                     if(rulesModel.param3=='normal')...
  //                      [
  //                        Container(
  //                          margin: EdgeInsets.only(bottom: 12.h),
  //                          padding: EdgeInsets.all(12.w),
  //                          decoration: BoxDecoration(
  //                            color: Colors.grey[100],
  //                            borderRadius: BorderRadius.circular(12),
  //                            boxShadow: [
  //                              BoxShadow(
  //                                color: Colors.black12,
  //                                blurRadius: 4,
  //                                offset: Offset(0, 2),
  //                              ),
  //                            ],
  //                          ),
  //                          child: Column(
  //                            crossAxisAlignment: CrossAxisAlignment.start,
  //                            children: [
  //                              Row(
  //                                children: [
  //                                  Icon(Icons.schedule,
  //                                      color: DColors.primary, size: 18.sp),
  //                                  SizedBox(width: 6.w),
  //                                  Text(
  //                                    'Work Shift Time',
  //                                    style: TextStyle(
  //                                      fontSize: 13.sp,
  //                                      fontWeight: FontWeight.w600,
  //                                      color: DColors.primary,
  //                                    ),
  //                                  ),
  //                                ],
  //                              ),
  //                              SizedBox(height: 10.h),
  //                              Wrap(
  //                                runSpacing: 6.h,
  //                                spacing: 16.w,
  //                                children: [
  //
  //                                  buildWorkingTimes(rulesModel.param1),
  //                                  // miniInfoBox(
  //                                  //     'AM Start', rulesModel.param1 ?? ""),
  //                                  // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                                  // miniInfoBox(
  //                                  //     'PM Start', rulesModel.param3 ?? ""),
  //                                  // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                                  // miniInfoBox(
  //                                  //     'OT Start', rulesModel.param5 ?? ""),
  //                                  // miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                                ],
  //                              ),
  //                            ],
  //                          ),
  //                        ),
  //                        Container(
  //                          margin: EdgeInsets.only(bottom: 12.h),
  //                          padding: EdgeInsets.all(12.w),
  //                          decoration: BoxDecoration(
  //                            color: Colors.grey[100],
  //                            borderRadius: BorderRadius.circular(12),
  //                            boxShadow: [
  //                              BoxShadow(
  //                                color: Colors.black12,
  //                                blurRadius: 4,
  //                                offset: Offset(0, 2),
  //                              ),
  //                            ],
  //                          ),
  //                          child: Column(
  //                            crossAxisAlignment: CrossAxisAlignment.start,
  //                            children: [
  //                              Row(
  //                                children: [
  //                                  Icon(Icons.schedule,
  //                                      color: DColors.primary, size: 18.sp),
  //                                  SizedBox(width: 6.w),
  //                                  Text(
  //                                    'Overtime Shift Time',
  //                                    style: TextStyle(
  //                                      fontSize: 13.sp,
  //                                      fontWeight: FontWeight.w600,
  //                                      color: DColors.primary,
  //                                    ),
  //                                  ),
  //                                ],
  //                              ),
  //                              SizedBox(height: 10.h),
  //                              Wrap(
  //                                runSpacing: 6.h,
  //                                spacing: 16.w,
  //                                children: [
  //
  //                                  buildWorkingTimes(rulesModel.param2),
  //                                  // miniInfoBox(
  //                                  //     'AM Start', rulesModel.param1 ?? ""),
  //                                  // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                                  // miniInfoBox(
  //                                  //     'PM Start', rulesModel.param3 ?? ""),
  //                                  // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                                  // miniInfoBox(
  //                                  //     'OT Start', rulesModel.param5 ?? ""),
  //                                  // miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                                ],
  //                              ),
  //                            ],
  //                          ),
  //                        ),
  //                      ]
  //                     else if(rulesModel.param3!='special')...
  //                       [Container(
  //                       margin: EdgeInsets.only(bottom: 12.h),
  //                       padding: EdgeInsets.all(12.w),
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[100],
  //                         borderRadius: BorderRadius.circular(12),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               Icon(Icons.schedule,
  //                                   color: DColors.primary, size: 18.sp),
  //                               SizedBox(width: 6.w),
  //                               Text(
  //                                 'Work Shift Time',
  //                                 style: TextStyle(
  //                                   fontSize: 13.sp,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: DColors.primary,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           SizedBox(height: 10.h),
  //                           Wrap(
  //                             runSpacing: 6.h,
  //                             spacing: 16.w,
  //                             children: [
  //                               miniInfoBox(
  //                                   'Start 1', rulesModel.param1 ?? ""),
  //                               miniInfoBox('End 1', rulesModel.param2 ?? ""),
  //                               miniInfoBox(
  //                                   'Start 2', rulesModel.param3 ?? ""),
  //                               miniInfoBox('End 2', rulesModel.param4 ?? ""),
  //                               // miniInfoBox(
  //                               //     'OT Start', rulesModel.param5 ?? ""),
  //                               // miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     Container(
  //                       margin: EdgeInsets.only(bottom: 12.h),
  //                       padding: EdgeInsets.all(12.w),
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[100],
  //                         borderRadius: BorderRadius.circular(12),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               Icon(Icons.schedule,
  //                                   color: DColors.primary, size: 18.sp),
  //                               SizedBox(width: 6.w),
  //                               Text(
  //                                 'Work Shift Time',
  //                                 style: TextStyle(
  //                                   fontSize: 13.sp,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: DColors.primary,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           SizedBox(height: 10.h),
  //                           Wrap(
  //                             runSpacing: 6.h,
  //                             spacing: 16.w,
  //                             children: [
  //                               // miniInfoBox(
  //                               //     'AM Start', rulesModel.param1 ?? ""),
  //                               // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                               // miniInfoBox(
  //                               //     'PM Start', rulesModel.param3 ?? ""),
  //                               // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                               miniInfoBox(
  //                                   'OT Start', rulesModel.param5 ?? ""),
  //                               miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                     ),]
  //                     else
  //                       Text("Special Time For Each Day"),
  //                   ],
  //                   if (rulesModel.ruleId == "1" &&
  //                       listOfHolidays.isNotEmpty) ...[
  //                     Text(
  //                       'List of Holidays',
  //                       style: TextStyle(
  //                         fontSize: 12.sp,
  //                         fontWeight: FontWeight.bold,
  //                         color: DColors.primary,
  //                       ),
  //                     ),
  //                     ...?listOfHolidays?.map((holiday) {
  //                       final rawDate = holiday?.date ?? '';
  //                       final parsedDate = DateTime.tryParse(rawDate);
  //                       final formattedDate = parsedDate != null
  //                           ? DateFormat('EEE, d MMM yyyy').format(parsedDate)
  //                           : '';
  //
  //                       return Padding(
  //                         padding: EdgeInsets.symmetric(vertical: 4.h),
  //                         child: Text(
  //                           formattedDate.isNotEmpty ? '• $formattedDate' : '',
  //                           style: TextStyle(fontSize: 11.sp),
  //                         ),
  //                       );
  //                     }).toList(),
  //                   ],
  //                   if (rulesModel.ruleId == "2") ...[
  //                     Container(
  //                       margin: EdgeInsets.only(bottom: 12.h),
  //                       padding: EdgeInsets.all(12.w),
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[100],
  //                         borderRadius: BorderRadius.circular(12),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Row(
  //                         children: [
  //                           Icon(Icons.weekend_rounded, color: DColors.primary),
  //                           SizedBox(width: 12),
  //                           Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               Text(
  //                                 'Weekend',
  //                                 style: TextStyle(
  //                                   fontWeight: FontWeight.bold,
  //                                   fontSize: 14.sp,
  //                                   color: DColors.primary,
  //                                 ),
  //                               ),
  //                               Text(
  //                                 rulesModel.param1 ?? "",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   color: Colors.black87,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                     )
  //                   ],
  //                   if (rulesModel.ruleId == "3" &&
  //                       listOfGeneralDays.isNotEmpty) ...[
  //                     Text(
  //                       'List of GeneralDays',
  //                       style: TextStyle(
  //                         fontSize: 12.sp,
  //                         fontWeight: FontWeight.bold,
  //                         color: DColors.primary,
  //                       ),
  //                     ),
  //                     ...?listOfGeneralDays?.map((holiday) {
  //                       final rawDate = holiday?.date ?? '';
  //                       final parsedDate = DateTime.tryParse(rawDate);
  //                       final formattedDate = parsedDate != null
  //                           ? DateFormat('EEE, d MMM yyyy').format(parsedDate)
  //                           : '';
  //
  //                       return Padding(
  //                         padding: EdgeInsets.symmetric(vertical: 4.h),
  //                         child: Text(
  //                           formattedDate.isNotEmpty ? '• $formattedDate' : '',
  //                           style: TextStyle(fontSize: 11.sp),
  //                         ),
  //                       );
  //                     }).toList(),
  //                   ],
  //                   if (rulesModel.ruleId == "4") ...[
  //                     Container(
  //                       padding: EdgeInsets.all(12),
  //                       decoration: BoxDecoration(
  //                         color: Colors.orange.shade50,
  //                         borderRadius: BorderRadius.circular(12),
  //                         border: Border.all(color: DColors.primary),
  //                       ),
  //                       child: Row(
  //                         children: [
  //                           Icon(Icons.access_time_rounded,
  //                               color: DColors.primary, size: 28),
  //                           SizedBox(width: 12),
  //                           Expanded(
  //                             child: Text(
  //                               'After ${rulesModel.param1} minutes, late entry will be counted.',
  //                               style: TextStyle(
  //                                 fontSize: 12.sp,
  //                                 fontWeight: FontWeight.w500,
  //                                 color: DColors.warning,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "5") ...[
  //                     SizedBox(height: 10.h),
  //                     Container(
  //                       margin: EdgeInsets.only(bottom: 12.h),
  //                       padding: EdgeInsets.all(12.w),
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[100],
  //                         borderRadius: BorderRadius.circular(12),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               Icon(Icons.access_time_rounded,
  //                                   color: DColors.primary, size: 20),
  //                               SizedBox(width: 6),
  //                               Text(
  //                                 "Grace Period",
  //                                 style: TextStyle(
  //                                   fontSize: 13.sp,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: DColors.primary,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           SizedBox(height: 6),
  //                           Row(
  //                             children: [
  //                               Text(
  //                                 "• ",
  //                                 style: TextStyle(
  //                                     fontSize: 12.sp, color: DColors.primary),
  //                               ),
  //                               Text(
  //                                 "Late Arrival: ${rulesModel.param1 ?? ""} min",
  //                                 style: TextStyle(fontSize: 12.sp),
  //                               ),
  //                             ],
  //                           ),
  //                           SizedBox(height: 2),
  //                           Row(
  //                             children: [
  //                               Text(
  //                                 "• ",
  //                                 style: TextStyle(
  //                                     fontSize: 12.sp, color: DColors.primary),
  //                               ),
  //                               Text(
  //                                 "Late Leave: ${rulesModel.param2 ?? ""} min",
  //                                 style: TextStyle(fontSize: 12.sp),
  //                               ),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "6") ...[
  //                     SizedBox(height: 10.h),
  //                     Container(
  //                       margin: EdgeInsets.only(bottom: 12.h),
  //                       padding: EdgeInsets.all(12.w),
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[100],
  //                         borderRadius: BorderRadius.circular(12),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Row(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Icon(Icons.sync_alt_rounded,
  //                               color: DColors.primary, size: 20),
  //                           SizedBox(width: 8),
  //                           Expanded(
  //                             child: Text(
  //                               "Overtime can offset lateness.\n${rulesModel.param1 ?? ""} minute late = ${rulesModel.param1 ?? ""} minute overtime used.",
  //                               style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.w500),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "7") ...[
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text:
  //                               "Overtime is only counted in blocks of  "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           TextSpan(text: " minutes"),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "8") ...[
  //                     SizedBox(height: 10.h),
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text: "Overtime on weekends is multiplied by "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "9") ...[
  //                     SizedBox(height: 10.h),
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text: "Overtime on Holidays is multiplied by "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "10") ...[
  //                     // Column(
  //                     //   crossAxisAlignment: CrossAxisAlignment.start,
  //                     //   children: [
  //                     //     buildLeaveSection(
  //                     //         'Maternal Leave',
  //                     //         listOfMaternalLeave
  //                     //             .map((e) => e.date ?? "")
  //                     //             .toList()),
  //                     //     buildLeaveSection(
  //                     //         'Marriage Leave',
  //                     //         listOfMarriageLeave
  //                     //             .map((e) => e.date ?? "")
  //                     //             .toList()),
  //                     //     buildLeaveSection(
  //                     //         'Paternity Leave',
  //                     //         listOfPaternity
  //                     //             .map((e) => e.date ?? "")
  //                     //             .toList()),
  //                     //     buildLeaveSection(
  //                     //         'Company Holidays',
  //                     //         listOfCompanyholiday
  //                     //             .map((e) => e.date ?? "")
  //                     //             .toList()),
  //                     //     buildLeaveSection(
  //                     //         'Sick Leave',
  //                     //         listOfSickLeave
  //                     //             .map((e) => e.date ?? "")
  //                     //             .toList()),
  //                     //   ],
  //                     // ),
  //                   ],
  //                   if (rulesModel.ruleId == "11") ...[],
  //                   if (rulesModel.ruleId == "12") ...[
  //
  //                     Text(
  //                       'List of Replace Days',
  //                       style: TextStyle(
  //                         fontSize: 12.sp,
  //                         fontWeight: FontWeight.bold,
  //                         color: DColors.primary,
  //                       ),
  //                     ),
  //                     ...?listOfReplaceDays?.map((day) {
  //                       final rawDate = day?.date ?? '';
  //                       final parsedDate = DateTime.tryParse(rawDate);
  //                       final formattedDate = parsedDate != null
  //                           ? DateFormat('EEE, d MMM yyyy').format(parsedDate)
  //                           : '';
  //                       final rawDate1 = day?.rdate ?? '';
  //                       final parsedDate1 = DateTime.tryParse(rawDate1);
  //                       final formattedDate1 = parsedDate1 != null
  //                           ? DateFormat('EEE, d MMM yyyy').format(parsedDate1)
  //                           : '';
  //
  //                       return Padding(
  //                         padding: EdgeInsets.symmetric(vertical: 4.h),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.start,
  //                           children: [
  //                             // Display formattedDate (if available)
  //                             if (formattedDate.isNotEmpty)
  //                               Text(
  //                                 '• $formattedDate',
  //                                 style: TextStyle(fontSize: 11.sp),
  //                               ),
  //                             // Spacer for better spacing
  //                             if (formattedDate.isNotEmpty && formattedDate1.isNotEmpty)
  //                               SizedBox(width: 8.w), // Adjust the width as needed
  //                             // Display formattedDate1 (if available)
  //                             if (formattedDate1.isNotEmpty)
  //                               Text(
  //                                 '-> $formattedDate1',
  //                                 style: TextStyle(fontSize: 11.sp),
  //                               ),
  //                           ],
  //                         ),
  //                       );
  //                     }).toList(),
  //
  //                   ],
  //                   if (rulesModel.ruleId == "13") ...[
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text:
  //                               "For one day leave ,Penalty will be deduction of  "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param2 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           TextSpan(text: " days salary "),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "14") ...[],
  //                   if (rulesModel.ruleId == "15") ...[
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text: "Employee late time will multiply by "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "16") ...[
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(
  //                               text: "Early Departure deduction will be "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "17") ...[],
  //                   if (rulesModel.ruleId == "18") ...[],
  //                   if (rulesModel.ruleId == "19") ...[],
  //                   if (rulesModel.ruleId == "20") ...[],
  //                   if (rulesModel.ruleId == "21") ...[],
  //                   if (rulesModel.ruleId == "22") ...[
  //                     RichText(
  //                       text: TextSpan(
  //                         style:
  //                         TextStyle(fontSize: 12.sp, color: Colors.black),
  //                         children: [
  //                           TextSpan(text: "More than "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param2 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           TextSpan(
  //                               text:
  //                               " 30 minute punches will incur a penalty of "),
  //                           WidgetSpan(
  //                             alignment: PlaceholderAlignment.middle,
  //                             child: Container(
  //                               padding: EdgeInsets.all(6),
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: Colors.orangeAccent.withOpacity(0.2),
  //                                 border: Border.all(color: Colors.orange),
  //                               ),
  //                               child: Text(
  //                                 "${rulesModel.param1 ?? ""}",
  //                                 style: TextStyle(
  //                                   fontSize: 12.sp,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.orange,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           TextSpan(text: " per punch."),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                   if (rulesModel.ruleId == "23") ...[],
  //                 ],
  //               ],
  //             ),
  //           ),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: Text('Close'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  Widget buildLeaveSection(String title, List<String?> dates) {
    return dates.isEmpty
        ? SizedBox.shrink()
        : Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          SizedBox(height: 8),
          ...dates.map((date) {
            if (date == null) return SizedBox.shrink();
            String formatted="";

            try {
              final parsed = DateTime.parse(date.toString());
              formatted = formatter.format(parsed);
            } catch (e) {
              try {
                final parsed = DateTime.parse(jsonDecode(date)['date'].toString());
                formatted = formatter.format(parsed);
              } catch (e) {
                print('wrong with leaves');
              }
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 18.sp, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text(
                    formatted,
                    style:
                    TextStyle(fontSize: 12.sp, color: Colors.black87),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  final DateFormat formatter = DateFormat('MMMM d, y');

  Widget miniInfoBox(String title, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget infoRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              "$title:",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.sp),
            ),
          ),
          SizedBox(
            width: 20.w,
          ),
          Expanded(
            flex: 3,
            child: Text(
              value == null ? "" : (value.isEmpty ? "-" : value),
              style: TextStyle(fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }

  String getTotalWorkingHours(EmployeeProvider empProvider) {
    final today = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd').format(today);
    final dailyAttendanceProvider =
    Provider.of<DailyAttendanceProvider>(context, listen: false);

    List<AttendanceModel> attendanceList = dailyAttendanceProvider
        .allEmployeeAttendances
        .where((e) =>
    e.empId == widget.employee.employeeId &&
        e.macId == widget.employee.macAddress &&
        e.date.toIso8601String().split('T').first == formattedDate)
        .toList();
    if (attendanceList.isNotEmpty) {
      for (var attendance in attendanceList) {
        if (attendance.checkIn != null) {
          List<String> all_times =
          List<String>.from(jsonDecode(attendance.checkIn!));
          if (all_times.length >= 2) {
            // Find the leftmost (earliest) and rightmost (latest) time, then calculate the difference
            List<DateTime> times = all_times.map((t) {
              final parts = t.split(':');
              return DateTime(today.year, today.month, today.day,
                  int.parse(parts[0]), int.parse(parts[1]));
            }).toList();

            DateTime leftMostTime =
            times.reduce((a, b) => a.isBefore(b) ? a : b);
            DateTime rightMostTime =
            times.reduce((a, b) => a.isAfter(b) ? a : b);

            Duration diff = rightMostTime.difference(leftMostTime);
            return "${diff.inHours.toString().padLeft(2, '0')} H";
          }
        }
      }
    }

    return "0 H";
  }

  String getOvertimeHours(EmployeeProvider empProvider) {
    final today = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd').format(today);
    final dailyAttendanceProvider =
    Provider.of<DailyAttendanceProvider>(context, listen: false);
    List<OvertimeEmployee> overTimeList = dailyAttendanceProvider.overtimeList;
    List<OvertimeEmployee> filteredList = overTimeList
        .where((e) =>
    e.employee_id == widget.employee.employeeId &&
        e.date?.split('T').first == formattedDate)
        .toList();
    double totalOvertimeHours = 0.0;
    // print('filteredList ${filteredList.length}');
    if (filteredList.isNotEmpty) {
      for (var overtime in filteredList) {
        totalOvertimeHours +=
        (getTotalHour(overtime.start_time, overtime.end_time));
      }
    }
    return "${totalOvertimeHours.toInt()} H";
  }

  double getTotalHour(String start_time, String end_time) {
    // "startTime": "18:00 PM",
    // "endTime": "20:00 PM",
    // Parse the start and end times and find total hours
    try {
      final start = DateFormat('HH:mm a').parse(start_time);
      final end = DateFormat('HH:mm a').parse(end_time);
      final diff = end.difference(start);
      return diff.inMinutes / 60.0;
    } catch (e) {
      return 0.0;
    }
  }

  String capitalize(String? s) {
    if (s == null || s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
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
        return ""; // or loc.unknown if you have one
    }
  }


  String shiftLetters(String input) {
    return input.split('').map((char) {
      if (char.contains(RegExp(r'[a-z]'))) {
        // shift lowercase letters
        int code = char.codeUnitAt(0);
        code = ((code - 97 + 1) % 26) + 97; // 'a' = 97
        return String.fromCharCode(code);
      } else if (char.contains(RegExp(r'[A-Z]'))) {
        // shift uppercase letters
        int code = char.codeUnitAt(0);
        code = ((code - 65 + 1) % 26) + 65; // 'A' = 65
        return String.fromCharCode(code);
      } else {
        // leave digits and symbols unchanged
        return char;
      }
    }).join('');
  }

  Future<void> copyPayPeriodToEmpId() async {
    Map<String, dynamic>? payData =
    await dbHelper.getEmployeeById(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    if(payData==null)
    {
      payData = await dbHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);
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

        await dbHelper.insertOrUpdateEmployee( payPeriod,macId: FaceLocalData.adminMacId);
      }
    }


  }

  Future<bool> _autoSaveRule() async {
    int id = int.parse(widget.employee.employeeId);

    final List<Map<String, dynamic>>? rulewithid =
    await dbHelper.getRule(id,macId: FaceLocalData.adminMacId);
    if (rulewithid != null) return true;

    // Retrieve rules for employee with employeeId = 999
    final List<Map<String, dynamic>>? rules = await dbHelper.getRule(999,macId: FaceLocalData.adminMacId);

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

          await dbHelper.insertOrUpdateRule(newRule,macId: FaceLocalData.adminMacId);
        }
      }
    }

    // Retrieve and insert holidays for employee with employeeId = 999
    final List<Map<String, dynamic>> holidays =
    await dbHelper.getHolidays(999,macId: FaceLocalData.adminMacId);
    if (holidays.isNotEmpty) {
      for (var holiday in holidays) {
        await dbHelper.insertHoliday(id, holiday['date'],macId: FaceLocalData.adminMacId);
      }
    }
    return true;
  }

  Widget buildWorkingTimes(String? encodedJson) {
    if (encodedJson == null || encodedJson.isEmpty) {
      return const Text("No data");
    }

    final List<dynamic> decoded = jsonDecode(encodedJson);
    final List<Map<String, dynamic>> list =
    decoded.cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < list.length; i++)
          Row(
            children: [
              miniInfoBox("Start ${i + 1}", list[i]['start'] ?? ""),
              miniInfoBox("End ${i + 1}", list[i]['end'] ?? ""),
            ],
          ),
      ],
    );
  }

  String calCulateTotalSalary(Map<String, dynamic>? empPayPeriodMap) {
    if (empPayPeriodMap == null) {
      return "0.0";
    }

    double total = double.tryParse(empPayPeriodMap['salary']) ?? 0.0;
    try {
      final List<dynamic> decoded = jsonDecode(empPayPeriodMap['otherSalary']);
      final List<Map<String, dynamic>> list = decoded.cast<Map<String, dynamic>>();

      for (var now in list) {
        total += double.tryParse(now['amount']) ?? 0.0;
      }
    } catch (e) {
      print("noMap");
      try {
        total += double.tryParse(empPayPeriodMap['otherSalary']) ?? 0.0;
      } catch (e) {
        print('still error: $e');
      }
    }

    return total.toStringAsFixed(2);
  }

  void getPayPeriodName(int? selectedValue) {
    switch (selectedValue) {
      case 0:
        _payPeriodType = 'normalMonthly';
        break;
      case 1:
        _payPeriodType = 'monthly';
        break;
      case 2:
        _payPeriodType = 'semiMonthly';
        break;
      case 3:
        _payPeriodType = 'biWeekly';
        break;
      case 4:
        _payPeriodType = 'weekly';
        break;
      case 5:
        _payPeriodType = 'hourly';
        break;
      default:
        _payPeriodType = "select";
    }
    setState(() {});
  }

  String capitalizeFirstLetter(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1).toLowerCase();
  }


}
