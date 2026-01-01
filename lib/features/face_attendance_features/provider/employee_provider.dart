import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/features/face_attendance_features/database/admin_as_employee_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/dept_designation_row.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/utility/global_context.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utility/snackbar_toast/snack_bar.dart';
import '../database/currentEmployeeattendance_database.dart';
import '../database/dept_designation_database.dart';
import '../database/facedatabasehelper.dart';
import '../database/temp_atttendance_database.dart';
import '../database/userdatabase.dart';
import '../localData/face_localdata.dart';
import '../models/alphabet_sort_order.dart';
import '../models/attendance_model.dart';
import '../models/employee.dart';
import '../services/admin_login_service.dart';
import '../services/employee_api_service.dart';
// Assuming Employee class is in this file

class EmployeeProvider with ChangeNotifier {
  final UserDatabase _userDatabase = UserDatabase();
  final AdminAsEmployeeDatabase _aUDatabase = AdminAsEmployeeDatabase();

  final faceDatabaseHelper _databaseHelper = faceDatabaseHelper();
  // final faceDatabaseHelper2 _databaseHelper2 = faceDatabaseHelper2();
  // final currentEmployeeattendanceDatabase = CurrentEmployeeAttendanceDatabase();
  final tempAttendanceDatabase = TempAttendanceDatabase();
  final allAttendanceDatabase = AllAttendanceDatabase();
  final deptDesignationDatabase = DeptDesignationDatabase();
  final employeeapiService = EmployeeApiService();
  final adminAsEmployeeDatabase =AdminAsEmployeeDatabase();
  final adminApiService = AdminLoginService();
  bool _isLoading = false;
  bool alreadySyncing = false;
  List<AttendanceModel> current_employee = [];
  List<Employee> _department = [];
  List<Employee> _filterDepartment = [];




  List<Employee> get profiles => _profiles;

  bool get isLoading => _isLoading;

  List<Employee> get department => _department;
  List<Employee> get filterDepartment => _filterDepartment;

  // search and filter in employee list

  List<Employee> _profiles = [];
  List<Employee> _filterProfiles = [];
  Map<String, dynamic> activeFilters = {};
  AlphabetSortOrder selectedOrder = AlphabetSortOrder.none;
  EmployeeIdSortOrder selectedEmployeeIdsOrder = EmployeeIdSortOrder.none;
  final TextEditingController _searchController = TextEditingController();

  List<Employee> get filteredProfiles => _filterProfiles;
  TextEditingController get searchController => _searchController;


  EmployeeProvider() {
    _searchController.addListener(filterEmployees);
    _searchController.addListener(filterDeptEmployees);
  }




  void filterEmployees() {

    final String query = _searchController.text.toLowerCase();
    // print('query: $query ${activeFilters}');


    if (!query.isEmpty || activeFilters.isNotEmpty) {
      // print('elseQuery');
      _filterProfiles = _profiles.where((employee) {
        if(!isValidEmployee(employee))
        {
          return false;
        }
        // print('name: ${employee.name!.split("<").first.toLowerCase()}');
        bool matchesSearch =
            query.isEmpty || employee.name!.split("<").first.toLowerCase().contains(query) ||employee.employeeId.contains(query)||employee.contactEmail.split('|').toString().toLowerCase().contains(query);
        // print('matchesSearch : $matchesSearch');

        bool matchesFilters = true;

        // print('before department filter $matchesFilters');
        // Apply designation filter
        if (activeFilters.containsKey('designation') &&
            activeFilters['designation'] != null) {
          print(
              'designation : ${employee.designation} and activeFilters: ${activeFilters['designation']}');
          matchesFilters = matchesFilters &&
              employee.department?.toLowerCase() == activeFilters['designation'].toString().toLowerCase();
        }

        if (activeFilters.containsKey('adminOrSubAdmin') &&
            activeFilters['adminOrSubAdmin'] != null) {

          matchesFilters = matchesFilters &&
              ((employee.isLeader!=null&&employee.isLeader == 1&&activeFilters['adminOrSubAdmin']=='leader') || (employee.asAdmin!=null&&employee.asAdmin.toString().toLowerCase().contains('true')&&activeFilters['adminOrSubAdmin']=='subAdmin'));

        }

// Apply employee type filter
        if (activeFilters.containsKey('employeeType') &&
            activeFilters['employeeType'] != null) {
          matchesFilters = matchesFilters &&
              employee.employeeType?.toLowerCase() == activeFilters['employeeType'].toString().toLowerCase();
        }

// Apply address filter
        if (activeFilters.containsKey('address') &&
            activeFilters['address'] != null &&
            activeFilters['address'] != 'All') {
          String onlyAddress = "";
          try{
            Map<String, dynamic> tempAddress = jsonDecode(employee.address ?? "{}");
            onlyAddress = tempAddress['des']??"";
          }
          catch(e)
          {
            onlyAddress = employee.address ??"";
            print('error address parsing');
          }
          matchesFilters =
              matchesFilters && onlyAddress.toString().trim().toLowerCase() == activeFilters['address'].toString().trim().toLowerCase();
        }

// // Apply addedBy filter
//           if (activeFilters.containsKey('addedBy') &&
//               activeFilters['addedBy'] != null &&
//               activeFilters['addedBy'] != 'All') {
//             matchesFilters =
//                 matchesFilters && employee.addedBy == activeFilters['addedBy'];
//           }

        // Apply start date (from) filter
        if (activeFilters.containsKey('hireDateFrom') &&
            activeFilters['hireDateFrom'] != null &&
            employee.startDate != null) {
          final employeeDate = DateTime.tryParse(employee.startDate!);
          print(
              'startDate : ${employee.startDate} employeeDate: $employeeDate and activeFilters: ${activeFilters['hireDateFrom']}');
          if (employeeDate != null) {
            matchesFilters = matchesFilters &&
                employeeDate.isAfter(activeFilters['hireDateFrom']);
          } else {
            matchesFilters = false; // Invalid date, exclude
          }
        }

// Apply start date (to) filter
        if (activeFilters.containsKey('hireDateTo') &&
            activeFilters['hireDateTo'] != null &&
            employee.startDate != null) {
          final employeeDate = DateTime.tryParse(employee.startDate!);
          if (employeeDate != null) {
            matchesFilters = matchesFilters &&
                employeeDate.isBefore(activeFilters['hireDateTo']);
          } else {
            matchesFilters = false; // Invalid date, exclude
          }
        }
        // print('after filter : $matchesFilters');
        return matchesSearch && matchesFilters;
      }).toList();
      if (selectedOrder == AlphabetSortOrder.ascending) {
        _filterProfiles.sort((a, b) => a.name!.split("<").first.trim().compareTo(b.name!.split("<").first.trim()));
      } else if (selectedOrder == AlphabetSortOrder.descending) {
        _filterProfiles.sort((a, b) => b.name!.split("<").first.trim().compareTo(a.name!.split("<").first.trim()));
      }

      if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.ascending) {
        _filterProfiles.sort((a, b) => a.contactEmail!.split("|").last.trim().compareTo(b.contactEmail!.split("|").last.trim()));
      } else if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.descending) {
        _filterProfiles.sort((a, b) => b.contactEmail!.split("|").last.trim().compareTo(a.contactEmail!.split("|").last.trim()));
      }

      notifyListeners();
    }
    else
    {
      _filterProfiles  = profiles.where((e)=>isValidEmployee(e)).toList();

      if (selectedOrder == AlphabetSortOrder.ascending) {
        _filterProfiles.sort((a, b) => a.name!.split("<").first.trim().compareTo(b.name!.split("<").first.trim()));
      } else if (selectedOrder == AlphabetSortOrder.descending) {
        _filterProfiles.sort((a, b) => b.name!.split("<").first.trim().compareTo(a.name!.split("<").first.trim()));
      }


      if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.ascending) {
        _filterProfiles.sort((a, b) => a.contactEmail!.split("|").last.trim().compareTo(b.contactEmail!.split("|").last.trim()));
      } else if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.descending) {
        _filterProfiles.sort((a, b) => b.contactEmail!.split("|").last.trim().compareTo(a.contactEmail!.split("|").last.trim()));
      }

      notifyListeners();
    }

  }

  void filterDeptEmployees() {

    final String query = _searchController.text.toLowerCase();
    // print('query: $query ${activeFilters}');


    if (!query.isEmpty || activeFilters.isNotEmpty) {
      // print('elseQuery');
      _filterDepartment = _department.where((employee) {
        // print('name: ${employee.name!.split("<").first.toLowerCase()} and address : ${employee.address}');

        if(!isValidEmployee(employee))
        {
          return false;
        }
        bool matchesSearch =
            query.isEmpty || employee.name!.split("<").first.toLowerCase().contains(query) ||employee.employeeId.contains(query)||employee.contactEmail.split('|').toString().toLowerCase().contains(query);
        // print('matchesSearch : $matchesSearch');

        bool matchesFilters = true;

        // print('before department filter $matchesFilters');
        // Apply designation filter
        if (activeFilters.containsKey('designation') &&
            activeFilters['designation'] != null) {
          print(
              'designation : ${employee.designation} and activeFilters: ${activeFilters['designation']}');
          matchesFilters = matchesFilters &&
              employee.department?.toLowerCase() == activeFilters['designation'].toString().toLowerCase();
        }

// Apply employee type filter
        if (activeFilters.containsKey('employeeType') &&
            activeFilters['employeeType'] != null) {
          matchesFilters = matchesFilters &&
              employee.employeeType?.toLowerCase() == activeFilters['employeeType'].toString().toLowerCase();
        }

// Apply address filter
        if (activeFilters.containsKey('address') &&
            activeFilters['address'] != null &&
            activeFilters['address'] != 'All') {
          String onlyAddress = "";
          try{
            Map<String, dynamic> tempAddress = jsonDecode(employee.address ?? "{}");
            onlyAddress = tempAddress['des']??"";
          }
          catch(e)
          {
            onlyAddress = employee.address ??"";
            print('error address parsing');
          }
          // print('active filter : ${activeFilters['address']}');
          matchesFilters =
              matchesFilters && onlyAddress.toString().trim().toLowerCase() == activeFilters['address'].toString().trim().toLowerCase();
        }

// // Apply addedBy filter
//           if (activeFilters.containsKey('addedBy') &&
//               activeFilters['addedBy'] != null &&
//               activeFilters['addedBy'] != 'All') {
//             matchesFilters =
//                 matchesFilters && employee.addedBy == activeFilters['addedBy'];
//           }

        // Apply start date (from) filter
        if (activeFilters.containsKey('hireDateFrom') &&
            activeFilters['hireDateFrom'] != null &&
            employee.startDate != null) {
          final employeeDate = DateTime.tryParse(employee.startDate!);
          print(
              'startDate : ${employee.startDate} employeeDate: $employeeDate and activeFilters: ${activeFilters['hireDateFrom']}');
          if (employeeDate != null) {
            matchesFilters = matchesFilters &&
                employeeDate.isAfter(activeFilters['hireDateFrom']);
          } else {
            matchesFilters = false; // Invalid date, exclude
          }
        }

// Apply start date (to) filter
        if (activeFilters.containsKey('hireDateTo') &&
            activeFilters['hireDateTo'] != null &&
            employee.startDate != null) {
          final employeeDate = DateTime.tryParse(employee.startDate!);
          if (employeeDate != null) {
            matchesFilters = matchesFilters &&
                employeeDate.isBefore(activeFilters['hireDateTo']);
          } else {
            matchesFilters = false; // Invalid date, exclude
          }
        }
        // print('after filter : $matchesFilters');
        return matchesSearch && matchesFilters;
      }).toList();
      if (selectedOrder == AlphabetSortOrder.ascending) {
        _filterDepartment.sort((a, b) => a.name!.split("<").first.trim().compareTo(b.name!.split("<").first.trim()));
      } else if (selectedOrder == AlphabetSortOrder.descending) {
        _filterDepartment.sort((a, b) => b.name!.split("<").first.trim().compareTo(a.name!.split("<").first.trim()));
      }

      if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.ascending) {
        _filterDepartment.sort((a, b) => a.contactEmail!.split("|").last.trim().compareTo(b.contactEmail!.split("|").last.trim()));
      } else if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.descending) {
        _filterDepartment.sort((a, b) => b.contactEmail!.split("|").last.trim().compareTo(a.contactEmail!.split("|").last.trim()));
      }

      notifyListeners();
    }
    else
    {

      _filterDepartment  =_department.where((e)=>isValidEmployee(e)).toList();
      if (selectedOrder == AlphabetSortOrder.ascending) {
        _filterDepartment.sort((a, b) => a.name!.split("<").first.trim().compareTo(b.name!.split("<").first.trim()));
      } else if (selectedOrder == AlphabetSortOrder.descending) {
        _filterDepartment.sort((a, b) => b.name!.split("<").first.trim().compareTo(a.name!.split("<").first.trim()));
      }


      if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.ascending) {
        _filterDepartment.sort((a, b) => a.contactEmail!.split("|").last.trim().compareTo(b.contactEmail!.split("|").last.trim()));
      } else if (selectedEmployeeIdsOrder == EmployeeIdSortOrder.descending) {
        _filterDepartment.sort((a, b) => b.contactEmail!.split("|").last.trim().compareTo(a.contactEmail!.split("|").last.trim()));
      }

      notifyListeners();
    }

  }

  void clearAscendingAndDescending()
  {
    selectedOrder = AlphabetSortOrder.none;
    selectedEmployeeIdsOrder = EmployeeIdSortOrder.none;
    notifyListeners();
  }

  void clearSearchController()
  {
    _searchController.clear();
    _filterProfiles = _profiles.where((e)=>isValidEmployee(e)).toList();
    _filterDepartment = _department.where((e)=>isValidEmployee(e)).toList();;
    notifyListeners();
  }

  void setLoading(bool now)
  {
    _isLoading = now;
    notifyListeners();
  }

  Future<void> loadProfiles({required bool fromAdminNavigation,required String macId}) async {
    // debugPrint('Loading profiles...');
    _isLoading = true;
    notifyListeners();
    print("From Employee : $fromAdminNavigation $macId");
    try {
      // Load from local database
      final localUsers = await _userDatabase.getMacIdUsers(macId);
      _profiles = localUsers.map(Employee.fromMap).toList();
      _filterProfiles = profiles.where((e)=>isValidEmployee(e)).toList();

      final prefs = await SharedPreferences.getInstance();
      final bool? isFirstTime = prefs.getBool('firstTime');

      final bool shouldFetchFromServer =
          isFirstTime == null || isFirstTime == false;

      if (shouldFetchFromServer) {
        debugPrint('Fetching profiles from server...');
        await prefs.setBool('firstTime', true);

        // String adminMacId = FaceLocalData.adminMacId;
        // final String employeeMacId = FaceLocalData.employeeMacId;

        // if (adminMacId.isEmpty) {
        //   adminMacId = employeeMacId;
        // }
        final serverUsers = await employeeapiService.getEmployees(macId);
        await Future.delayed(Duration(milliseconds: 20));
        // debugPrint('Fetching profiles from server...1');

        // final payPeriodString =
        //     await adminApiService.getDevicePayPeriod(adminMacId) ?? "";
        // final globalEmployeeConfigRules =
        //     await adminApiService.getDeviceRules(adminMacId);
        // await loadDepartMents();
        final List<dynamic> results = await Future.wait([
          adminApiService.getDevicePayPeriod(macId),
          adminApiService.getDeviceRules(macId),
          loadDepartMents(macId: macId),
        ]);


        // Clear local data before refreshing
        // await _userDatabase.clearUsers();
        // await _databaseHelper.clearEmployeeRulesTable();
        // await _databaseHelper2.clearEmployeeRulesTable();


        // debugPrint('Fetching profiles from server...2');
        await _userDatabase.deleteByMacId(macId);

        for (int i = 0; i < serverUsers.length; i += 25) {
          final batch = serverUsers.skip(i).take(25).toList();

          await Future.wait(batch.map((user) async {
            // print('test empId : ${user.employeeId}');
            await _userDatabase.insertOrUpdateUser(user.toMap());
            await _userDatabase.clearSyncTableOnlyThisMacId(macId:macId);
            final String? userPayPeriod = user.payPeriod;
            final String? userEmployeeConfigRules = user.salaryRules;

            if (userPayPeriod != null && userPayPeriod != "999") {
              // print('Before decodedPayperiod: $userPayPeriod');

              final decodedPayPeriod = jsonDecode(userPayPeriod);
              // print('decodedPayperiod: $decodedPayPeriod');

              await _databaseHelper.insertOrUpdateEmployee(decodedPayPeriod,macId: macId);

            }
            if (userEmployeeConfigRules != null &&
                userEmployeeConfigRules != "999") {
              await syncEmployeeConfigRulesToLocal(userEmployeeConfigRules,fromAdminNavigation: fromAdminNavigation,macId: macId);
            }
          }));
          await _userDatabase.clearSyncTableOnlyThisMacId(macId: macId);

        }
        await _userDatabase.clearSyncTableOnlyThisMacId(macId: macId);

        // for (final user in serverUsers) {
        //   print('test empId : ${user.employeeId}');
        //   await _userDatabase.insertUser(user.toMap());
        //
        //   final String? userPayPeriod = user.payPeriod;
        //   final String? userEmployeeConfigRules = user.salaryRules;
        //   if (userPayPeriod != null && userPayPeriod != "999") {
        //     final decodedPayPeriod = jsonDecode(userPayPeriod);
        //     await _databaseHelper.insertEmployee(decodedPayPeriod);
        //   }
        //   if (userEmployeeConfigRules != null &&
        //       userEmployeeConfigRules != "999") {
        //     await syncEmployeeConfigRulesToLocal(userEmployeeConfigRules);
        //   }
        // }
        // debugPrint('Fetching profiles from server...3');
        loadEmployeeAsAdmin();

        if (results[0] != null && (results[0] as String).isNotEmpty) {
          final Map<String, dynamic> payPeriod = jsonDecode(results[0] as String);

          await _databaseHelper.insertOrUpdateEmployee(payPeriod,macId: macId);


        }
        if (results[1] != null && (results[1] as String).isNotEmpty) {
          await syncEmployeeConfigRulesToLocal(results[1] as String,fromAdminNavigation: fromAdminNavigation,macId: macId);
        }

        // debugPrint('Fetching profiles from server...4');



        // Reload updated data
        final updatedUsers = await _userDatabase.getMacIdUsers(macId);
        _profiles = updatedUsers.map(Employee.fromMap).toList();
        _filterProfiles = profiles.where((e)=>isValidEmployee(e)).toList();
        // print('_profiles Size : ${_profiles.length} : $macId');
        // print('_filterProfiles Size : ${_filterProfiles.length} $macId');

        debugPrint("Profiles successfully fetched and stored locally.");
      }
    } catch (e, stackTrace) {
      debugPrint("Error loading profiles: $e\n$stackTrace");
    } finally {
      _isLoading = false;
      debugPrint('Finished loading profiles.');
      notifyListeners();
    }
  }




  int macFirst6ToInt(String mac) {
    // Remove separators like _, :, -
    String cleanMac = mac.replaceAll(RegExp(r'[_:-]'), '');

    // Take the first 6 hex digits
    String first6 = cleanMac.substring(0, 6);

    // Convert hex to decimal
    return int.parse(first6, radix: 16);
  }

  Future<void> loadDepartMents({required String macId}) async{
    // print('loadDepartments');
    try{
      DeptDesignationRow? fromApi= await adminApiService.getDepartments(
          macId6: macFirst6ToInt(macId));



      // print('fromApi : $fromApi');
      if (fromApi != null && fromApi.id != -1) {
        // print('fromApi : ${fromApi.departments} and ${fromApi.designations}');
        // await deptDesignationDatabase.clearAllData();
        await deptDesignationDatabase.insertOrUpdateDesignation(fromApi);
      } else if (fromApi != null && fromApi.id == -1) {
        // print('clearingDeptDesig');
        // await deptDesignationDatabase.clearAllData();
      }
    }catch(e)
    {
      print('crashForDepartment');
    }
  }

  // Future<Employee?> CanIAllreadyRegisterAsEmployee(String email) async {
  //   print("all:$_profiles");
  //   for (Employee employee in _profiles) {
  //     if (employee.addedBy == email) {
  //       return employee;
  //     }
  //   }
  //   return null;
  // }

  void getOnlyOneDepartment(String department) {
    // print('_profiles : ${_profiles.length} and department : $department');
    // for(var emp in _profiles)
    //   {
    //     print('name :${emp.name} department: ${emp.department?.trim().toLowerCase().toString()} current : ${department.trim().toLowerCase().toString()}');
    //   }
    _department = _profiles
        .where((employee) => employee.department?.trim().toLowerCase().toString() == department.trim().toLowerCase().toString())
        .toList();
    _filterDepartment = _department;
    notifyListeners();
    // print('_department : ${_department.length}');
    // for(var emp in _department)
    // {
    //   print('name :${emp.name} department: ${emp.department?.trim().toLowerCase().toString()} current : ${department.trim().toLowerCase().toString()}');
    // }

  }

  Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
    final decoded = jsonDecode(jsonResponse);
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

  Future<void> GetAllEmployeeFromApi(BuildContext context,{required bool fromAdminNavigation,required String macId}) async {
    // print('sony:reloading');
    //load devices
    final deviceProvider =
    Provider.of<DeviceManagementProvider>(context, listen: false);
    _isLoading = true;
    notifyListeners();

    try {

      final List<dynamic> results = await Future.wait([
        employeeapiService.getEmployees(macId).catchError((e) {
          print('getEmployees error: $e');
          return <Employee>[];
        }),
        adminApiService.getDevicePayPeriod(macId).catchError((e) {
          print('getDevicePayPeriod error: $e');
          return "";
        }),
        adminApiService.getDeviceRules(macId).catchError((e) {
          print('getDeviceRules error: $e');
          return null;
        }),
        loadDepartMents(macId: macId).catchError((e) {
          print('loadDepartments error: $e');
          return null;
        }),

      ]);

      final serverUsers = results[0] as List<Employee>;
      final payPeriodString = results[1] as String;
      final globalEmployeeConfigRules = results[2];

      // print('server: ${serverUsers.length} ${FaceLocalData.employeeDepartment}');
      await _userDatabase.deleteByMacId(macId);

      for (int i = 0; i < serverUsers.length; i += 25) {
        final batch = serverUsers.skip(i).take(25).toList();

        await Future.wait(batch.map((user) async {
          // print('test empId : ${user.employeeId}');
          await _userDatabase.insertOrUpdateUser(user.toMap());
          await _userDatabase.clearSyncTableOnlyThisMacId(macId: macId);
          final String? userPayPeriod = user.payPeriod;
          final String? userEmployeeConfigRules = user.salaryRules;

          if (userPayPeriod != null && userPayPeriod != "999") {
            // print('Before decodedPayperiod: $userPayPeriod');

            final decodedPayPeriod = jsonDecode(userPayPeriod);
            // print('decodedPayperiod: $decodedPayPeriod');
            await _databaseHelper.deleteEmployee(int.parse(user.employeeId), macId: macId);

            await _databaseHelper.insertOrUpdateEmployee(decodedPayPeriod,macId: macId);


          }
          if (userEmployeeConfigRules != null &&
              userEmployeeConfigRules != "999") {
            await syncEmployeeConfigRulesToLocal(userEmployeeConfigRules,fromAdminNavigation: fromAdminNavigation,macId: macId);
          }
        }));
        await _userDatabase.clearSyncTableOnlyThisMacId(macId: macId);

      }

      if (payPeriodString.isNotEmpty) {
        final Map<String, dynamic> payPeriod = jsonDecode(payPeriodString);

        await _databaseHelper.insertOrUpdateEmployee(payPeriod,macId: macId);


      }
      if (globalEmployeeConfigRules != null &&
          globalEmployeeConfigRules.isNotEmpty) {
        await syncEmployeeConfigRulesToLocal(globalEmployeeConfigRules,fromAdminNavigation: fromAdminNavigation,macId: macId);
      }

      final updatedUsers = await _userDatabase.getMacIdUsers(macId);
      _profiles = updatedUsers.map(Employee.fromMap).toList();
      _filterProfiles = profiles.where((e)=>isValidEmployee(e)).toList();
      debugPrint("Profiles loaded from server and stored locally.");

      deviceProvider.loadDevices(macId);
      loadEmployeeAsAdmin();



    } catch (e, stackTrace) {
      debugPrint("Failed to fetch from server: $e\n$stackTrace");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> emailExists(String email) async {
    return await _userDatabase.emailExists(email);
  }

  Future<void> insertUser(Employee employee) async {
    // Convert the Employee object to a Map<String, dynamic>
    final Map<String, dynamic> map = employee.toMap();

    // Pass the map to the database insertion function
    _isLoading = true;
    notifyListeners();

    try{
      await _userDatabase.insertUser(map);
    }catch(e)
    {
      // print('insert Not working : $e');
    }

    _isLoading = false;
    notifyListeners();
    await loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
  }

  Future<bool> hasPendingSync() async {
    return await _userDatabase.hasPendingOperations();
  }

  Future<void> syncing() async {
    await _userDatabase.syncAllPendingOperations();
    notifyListeners();
  }

  Future<void> deleteEmployee(String employeeId, String macId) async {
    await _userDatabase.deleteUser(employeeId.toString(), macId);

    await loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
  }

  Future<void> updateEmployee(Employee employee) async {
    _isLoading = true;

    await _userDatabase.updateUser(employee.id.toString(), employee);

    _isLoading = false;
    notifyListeners();
    await loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
  }

  Future<void> updateEmployeeFromManagement(Employee employee) async {
    _isLoading = true;
    print('employe management call : ${employee.name}');

    await _userDatabase.updateUser(employee.id.toString(), employee);

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkemployeebyEmployeeId(
      String employeeId, EmployeeAttendanceProvider eAP) async {
    // return await employeeapiService.doesEmployeeExist(employeeId);

    return await _userDatabase.doesEmployeeExist(employeeId, eAP);
  }
  //
  // Future<void> startSyncIfNeeded() async {
  //   if (alreadySyncing) return;
  //
  //   alreadySyncing = true;
  //   notifyListeners();
  //
  //   final pending = await hasPendingSync();
  //
  //   // print('hasPending: $hasPendingSync');
  //
  //   if (pending) {
  //     final List<InternetAddress> addressList;
  //     try {
  //       addressList = await InternetAddress.lookup('www.google.com');
  //     } catch (e) {
  //       DSnackBar.errorSnackBar(
  //           title: "No internet connection. Changes saved locally.");
  //       return;
  //     }
  //
  //     if (addressList.isNotEmpty && addressList[0].rawAddress.isNotEmpty) {
  //       // Network available, sync now
  //       await syncing();
  //     } else {
  //       // No network, notify user
  //
  //       DSnackBar.errorSnackBar(
  //           title: "No internet connection. Changes saved locally.");
  //     }
  //
  //     // // Set a one-time timer to run after 5 seconds
  //     // Timer(Duration(seconds: 2), () async {
  //     //   print("Timer tick at ${DateTime.now().second}");
  //     //   await provider.syncing();
  //     // });
  //   }
  //
  //   alreadySyncing = false;
  //   notifyListeners();
  // }

  Future<void> loadAttendanceforOneEmployee(
      {required String empId, required String macId}) async {
    // print('loadAttendanceforOneEmployee:$empId and $macId');

    try {
      current_employee = (await employeeapiService.fetchAttendance(
          macId: macId, employeeId: empId)) ??
          [];
      // print('result:$all_Attendance');

      if (current_employee.isNotEmpty) {
        // print("insertall");
        await tempAttendanceDatabase.insertMultipleAttendances(current_employee);
      }

      notifyListeners();
    } catch (e) {
      current_employee = await allAttendanceDatabase.getAttendanceByEmpId(empId: empId,macId: macId);
      await tempAttendanceDatabase.insertMultipleAttendances(current_employee);
      print("Error loading attendance: $e");
    } finally {}
  }

  Future<void> loadOnlyDepartmentAttendance(BuildContext context,{required String macId})async {
    final List<Employee> departmentEmployees = Provider.of<EmployeeProvider>(context,listen: false).department;
  }

  Future<void> loadEmployeeAsAdmin() async {
    BuildContext? tempContext = GlobalContext.context;

    if(tempContext==null)
    {
      return;
    }

    final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(tempContext, listen: false);

    final current = dailyAttendanceProvider.employee;
    if (current == null) return;

    final currentId = current.employeeId;
    if (currentId == null || currentId.isEmpty) return;

    Employee? emp;
    for (final e in profiles) {
      if (e.employeeId == currentId) {
        emp = e;
        break;
      }
    }

    if (emp == null) return;


    // keep your original method name
    dailyAttendanceProvider.setAdMinAsEmployee(emp);
    adminAsEmployeeDatabase.insertOrUpdateEmployeeAsAdmin(emp.toMap());
  }


}

bool isValidEmployee(Employee e) {
  final raw = e.address;
  if (raw == null) return true;

  final s = raw.toString().trim();
  if (s.isEmpty) return true;

  try {
    final decoded = jsonDecode(s);
    if (decoded is Map) {
      final type = decoded['type']?.toString().trim().toLowerCase() ?? '';
      final rDateStr = decoded['r_date']?.toString().trim() ?? '';

      if (type != 'resigned') return true;

      if (rDateStr.isEmpty) return true;

      final rDate = DateTime.tryParse(rDateStr);
      if (rDate != null) {
        return rDate.isAfter(DateTime.now());
      }

      return true;
    }
  } catch (_) {
    // Not JSON (plain text) -> treat as valid
    return true;
  }

  // default safe
  return true;
}