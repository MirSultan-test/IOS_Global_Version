// Add these methods to your existing DeptDesigProvider class

import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/features/face_attendance_features/database/dept_designation_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dept_designation_row.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';

import '../services/admin_login_service.dart';

class DeptDesigProvider extends ChangeNotifier {
  final AdminLoginService adminApiService = AdminLoginService();
  final deptDesignationDatabase = DeptDesignationDatabase.instance;
  DeptDesignationRow? _deptDesignationRow;
  // Selections
  String? _selectedDepartment;
  String? _selectedDesignation;
  List<String> _selectAllDesignation=[];

  int _freshMinutes = 5;
  String _lastFetchKey = 'dept_designation_lastFetch';

  DeptDesignationRow? get deptDesignationRow => _deptDesignationRow;
  String? get selectedDepartment =>_selectedDepartment;
  String? get selectedDesignation =>_selectedDesignation;
  List<String> get selectAllDesignation =>_selectAllDesignation;


  Future<void> loadDepartmentFromApi({required String macId}) async {
    int macIdInt = macFirst6ToInt(macId);
    try {
      _deptDesignationRow =
      await adminApiService.getDepartments(macId6: macIdInt);
      if (_deptDesignationRow == null) {
        await loadDepartmentFromLocalDatabase(macid6: macIdInt,macId: macId);
        return;
      }
      deptDesignationDatabase.insertOrUpdateDesignation(_deptDesignationRow!);
      notifyListeners(); // Added this
    } catch (e) {
      loadDepartmentFromLocalDatabase(macid6: macIdInt,macId: macId);
    }
  }


  Future<void> loadDepartmentFromLocalDatabaseWithOnlyMacId({required int macid6,required String macId}) async {
    try {
      int currentId = 0;
      currentId = macFirst6ToInt(macId);


      DeptDesignationRow? fromOnline;

      try {
        // Try fetching from API with 1 second timeout
        fromOnline = await adminApiService.getDepartments(macId6: currentId)
            .timeout(const Duration(seconds: 5));
        print('fromOnline Dept: $fromOnline');

        if (fromOnline != null) {
          await deptDesignationDatabase.insertOrUpdateDesignation(fromOnline);
        }
      } catch (_) {
        // Timeout or API error, fallback silently to local
        print('API not responding, using local database');
      }

    } catch (e) {
      print(e);
    }

    // Always fetch from local database at the end
    _deptDesignationRow = await deptDesignationDatabase.getByDepartmentId(macid6);
    notifyListeners();
  }

  Future<void> loadDepartmentFromLocalDatabase({required int macid6,required String macId }) async {
    try {
      int currentId = 0;
        currentId = macFirst6ToInt(macId);


      DeptDesignationRow? fromOnline;

      try {
        // Try fetching from API with 1 second timeout
        fromOnline = await adminApiService.getDepartments(macId6: currentId)
            .timeout(const Duration(seconds: 5));
        print('fromOnline Dept: $fromOnline');

        if (fromOnline != null) {
          await deptDesignationDatabase.insertOrUpdateDesignation(fromOnline);
        }
      } catch (_) {
        // Timeout or API error, fallback silently to local
        print('API not responding, using local database');
      }

    } catch (e) {
      print(e);
    }

    // Always fetch from local database at the end
    _deptDesignationRow = await deptDesignationDatabase.getByDepartmentId(macid6);
    notifyListeners();
  }


  Future<bool> checkInternet({Duration cacheDuration = const Duration(seconds: 5)}) async {
    bool hasConnection = await haveInternetConnect();
    if (!hasConnection) {
      print('No base internet connection.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final lastCheckMillis = prefs.getInt('last_successful_api_check_dpt');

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
        await prefs.setInt('last_successful_api_check_dpt', now.millisecondsSinceEpoch);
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


  // Renamed and updated your existing method
  Future<void> AddNewDepartmentToLocalDatabase(String name,
      List<String> designations) async {
    _deptDesignationRow?.departments?.add(name);
    _deptDesignationRow?.designations?[name] = designations;
    await deptDesignationDatabase.insertOrUpdateDesignation(_deptDesignationRow!);
    notifyListeners();
  }

  Future<void> AddNewDepartmentToApi() async {
    if (_deptDesignationRow == null) return;

    bool prev_create = await CheckPreviousHaveOrNot();
    bool haveInternet = await checkInternet();
    if(prev_create&&haveInternet)
    {
      await  adminApiService.updateDepartments(deptDesignationRow!);
    }
    else if(haveInternet)
    {
      await adminApiService.createDepartments(_deptDesignationRow!);

    }
  }

  Future<bool> CheckPreviousHaveOrNot() async{
    int currentId=0;
    if(FaceLocalData.adminRemember)
    {
      currentId= macFirst6ToInt(FaceLocalData.adminMacId);
    }
    else if(FaceLocalData.employeeRemember)
    {
      currentId=macFirst6ToInt(FaceLocalData.employeeMacId);
    }
    try{
      DeptDesignationRow now =
      await adminApiService.getDepartments(macId6: currentId);
      if(now.id==-1)
      {
        return false;
      }
      return true;

    }catch(e)
    {
      return false;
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

  void setSelectedDepartment(String? department) {
    _selectedDepartment = department;
    // Reset designation when department changes
    setSelectedDesignation(null);
    _selectAllDesignation = _deptDesignationRow!.designations![_selectedDepartment]??[];
    // print('select designation : $_selectAllDesignation');
    notifyListeners();
  }

  // Set selected designation
  void setSelectedDesignation(String? designation) {
    _selectedDesignation = designation;
    notifyListeners();
  }

  // Add new department with designations (Enhanced version of your existing method)
  Future<void> addNewDepartmentWithDesignations(String departmentName,
      List<String> designations) async {
    if (_deptDesignationRow != null) {




      // Add new department and its designations
      if (!_deptDesignationRow!.departments!.contains(departmentName)) {
        _deptDesignationRow!.departments!.add(departmentName);
        _deptDesignationRow!.designations![departmentName] =
        List<String>.from(designations);

        // Save to local database
        // await deptDesignationDatabase.clearAllData();
        await deptDesignationDatabase.insertOrUpdateDesignation(_deptDesignationRow!);

        // Set the newly created department as selected
        setSelectedDepartment(null);

      }
      else
      {

      }
    }
    else
    {
      int now=0;
      if(FaceLocalData.adminRemember) {
        now=macFirst6ToInt(FaceLocalData.adminMacId);
      }else if(FaceLocalData.employeeRemember) {
        now=macFirst6ToInt(FaceLocalData.employeeMacId);
      }
      _deptDesignationRow  = DeptDesignationRow(departmentId:now, departments: [departmentName], designations: {
        departmentName: List<String>.from(designations)
      });
      // await deptDesignationDatabase.clearAllData();
      await deptDesignationDatabase.insertOrUpdateDesignation(_deptDesignationRow!);


    }
    await AddNewDepartmentToApi();
    notifyListeners();
  }

  // Update existing department and its designations
  Future<void> updateDepartmentWithDesignations(String oldDepartmentName,
      String newDepartmentName, List<String> designations) async {
    if (_deptDesignationRow != null &&
        _deptDesignationRow!.departments != null &&
        _deptDesignationRow!.designations != null) {
      // Find and update department name
      int departmentIndex = _deptDesignationRow!.departments!.indexOf(
          oldDepartmentName);
      if (departmentIndex != -1) {
        _deptDesignationRow!.departments![departmentIndex] = newDepartmentName;

        // Remove old designation mapping and add new one
        _deptDesignationRow!.designations!.remove(oldDepartmentName);
        _deptDesignationRow!.designations![newDepartmentName] =
        List<String>.from(designations);

        // Save to local database
        await deptDesignationDatabase.updateDeptDesignation(_deptDesignationRow!);

        // Update selected department if it was the one being edited
        if (selectedDepartment == oldDepartmentName) {
          setSelectedDepartment(null);
        }
        await AddNewDepartmentToApi();
        notifyListeners();
      }
    }

  }

  // Delete department and its designations
  Future<void> deleteDepartment(String departmentName) async {
    if (_deptDesignationRow != null &&
        _deptDesignationRow!.departments != null &&
        _deptDesignationRow!.designations != null) {
      // Remove department and its designations
      _deptDesignationRow!.departments!.remove(departmentName);
      _deptDesignationRow!.designations!.remove(departmentName);

      // Save to local database
      await deptDesignationDatabase.insertOrUpdateDesignation(_deptDesignationRow!);

      // Clear selection if the deleted department was selected
      if (selectedDepartment == departmentName) {
        _selectedDepartment = null;
        _selectedDesignation = null;
      }
      await AddNewDepartmentToApi();
      notifyListeners();
    }

  }


}