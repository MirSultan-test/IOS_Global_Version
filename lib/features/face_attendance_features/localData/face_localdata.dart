import 'dart:convert';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:shared_preferences/shared_preferences.dart';

// List<CameraDescription> cameras = <CameraDescription>[];

class FaceLocalData {
  // Admin-specific static variables
  static bool adminRemember = false;
  static String adminId = '';
  static String adminName = '';
  static String adminMacId = '';
  // static String adminPassword = '';
  static String adminEmployeeId = '';
  static String adminAsEmployeeMacId = '';

  // Employee-specific static variables
  static bool employeeRemember = false;
  static String employeeId = '';
  static String employeeName = '';
  static String employeeMacId = '';
  static String employeeDepartment = '';
  static String employeeEmail = '';
  static String employeeAdminEmail = '';
  static bool updateNeed = false;
  static bool isCurrentAdmin = false;
  static String currentPhoto = "";
  static double similarity = 0.70;
  static bool previous  = true;
  static int employeeLimit = 50;
  static bool needToShowToast = true;
  static bool home_showcase = true;
  static bool attendamce_showcase = true;
  static bool addEmployee_showcase = true;
  static bool employeeList_showcase = true;
  static bool management_showcase = true;
  static bool admin_navigation_showcase = true;
  static bool employee_attendance_showcase = true;
  static bool admin_attendance_showcase = true;
  static bool myActivities_showcase = true;
  static bool notice_showcase = true;
  static bool leave_showcase = true;
  static bool leaderManagement_showcase = true;
  static bool factoryFeature = false;
  static bool countApiOpen = false;
  static bool salaryPaymentWarningShow = false;
  static bool isFreeTrial = false;
  //https://grozziie.zjweiting.com:3091/grozziie-attendance
  // static String apiBase = 'http://192.168.1.180:8787';
  static String apiBase = 'https://grozziie.zjweiting.com:3091/grozziie-attendance-debug';
  // static String webSocket = 'ws://192.168.1.180:8787/ws';
  static String webSocket = 'wss://grozziie.zjweiting.com:3091/grozziie-attendance-debug/ws';

  // http://192.168.1.181:8787/swagger-ui/index.html

  //other
  static bool logOut = false;
  static bool popUpConfirmationLeader = false;
  static bool popUpConfirmationAdmin  = false;
  static int _countApi =0;
  static int get countApi => _countApi;
  static String? _expireTime;
  static String? get expireTime => _expireTime;
  // static bool modelDownloaded = false;



  static Map<String, String> deviceCredentials = {};

  // Load data from SharedPreferences (for both Admin and Employee)
  static Future<void> initialize() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    adminRemember = prefs.getBool('adminRemember') ?? false;
    adminId = prefs.getString('adminId') ?? '';
    adminName = prefs.getString('adminName') ?? '';
    adminMacId = prefs.getString('adminMacId') ?? '';
    // adminPassword = prefs.getString('adminPassword') ?? '';
    adminEmployeeId = prefs.getString('adminEmployeeId') ?? '';
    adminAsEmployeeMacId = prefs.getString('adminAsEmployeeMacId') ?? '';
    popUpConfirmationAdmin = prefs.getBool('popUpConfirmationAdmin')??false;

    employeeRemember = prefs.getBool('employeeRemember') ?? false;
    employeeId = prefs.getString('employeeId') ?? '';
    employeeName = prefs.getString('employeeName') ?? '';
    employeeMacId = prefs.getString('employeeMacId') ?? '';
    employeeDepartment = prefs.getString('employeeDepartment') ?? '';
    popUpConfirmationLeader = prefs.getBool('popUpConfirmationLeader')??false;
    await prefs.setString('apiBase',apiBase);
    await prefs.setString('webSocket',webSocket);
    apiBase = prefs.getString('apiBase') ?? '';
    webSocket = prefs.getString('webSocket') ?? '';
    logOut = prefs.getBool('logOut') ?? false;
    currentPhoto = prefs.getString('photo') ?? '';
    employeeEmail = prefs.getString('employeeEmail') ?? '';
    employeeAdminEmail = prefs.getString('employeeAdminEmail') ?? '';
    previous = prefs.getBool('previous')??true;
    home_showcase = prefs.getBool('home_showcase')??true;
    attendamce_showcase = prefs.getBool('attendamce_showcase')??true;
    addEmployee_showcase = prefs.getBool('addEmployee_showcase')??true;
    employeeList_showcase = prefs.getBool('employeeList_showcase')??true;
    management_showcase = prefs.getBool('management_showcase')??true;
    admin_navigation_showcase = prefs.getBool('admin_navigation_showcase')??true;
    needToShowToast = prefs.getBool('needToShowToast')??true;
    employee_attendance_showcase = prefs.getBool('employee_attendance_showcase')??true;
    admin_attendance_showcase = prefs.getBool('admin_attendance_showcase')??true;
    myActivities_showcase = prefs.getBool('myActivities_showcase')??true;
    notice_showcase = prefs.getBool('notice_showcase')??true;
    leave_showcase = prefs.getBool('leave_showcase')??true;
    leaderManagement_showcase = prefs.getBool('leaderManagement_showcase')??true;
    employeeLimit = prefs.getInt('employeeLimit')??50;
    _countApi = prefs.getInt('countApi')??0;
    _expireTime = prefs.getString('expireTime');
    salaryPaymentWarningShow  = prefs.getBool('salaryPaymentWarningShow')??false;
    isFreeTrial = prefs.getBool('isFreeTrial')??false;
    // modelDownloaded = prefs.getBool('modelDownloaded')??false;


    // Load device credentials map
    String? deviceCredentialsJson = prefs.getString('deviceCredentials');
    if (deviceCredentialsJson != null && deviceCredentialsJson.isNotEmpty) {
      try {
        Map<String, dynamic> decoded = jsonDecode(deviceCredentialsJson);
        deviceCredentials = decoded.map((key, value) => MapEntry(key, value.toString()));
      } catch (e) {
        deviceCredentials = {};
      }
    }

  }
  static Future<void> setFreeTrail(bool now) async
  {
    isFreeTrial = now;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isFreeTrial', now);
    print("set free trial : $isFreeTrial");
  }
  // static Future<void> setModelDownloaded(bool now) async
  // {
  //   // modelDownloaded = now;
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   prefs.setBool('modelDownloaded', now);
  // }

  static Future<void> setSalaryPaymentWarningShowTrue() async
  {
    salaryPaymentWarningShow = true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('salaryPaymentWarningShow', salaryPaymentWarningShow);

  }
  static Future<void> setSalaryPaymentWarningShowFalse() async
  {
    salaryPaymentWarningShow = false;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('salaryPaymentWarningShow', salaryPaymentWarningShow);

  }


  static Future<void> setExpireTime(String expireTime) async {
    _expireTime = expireTime;
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setString('expireTime', expireTime);
  }

  static Future<void> clearExpireTime() async {
    _expireTime = null;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('expireTime', "");
  }

  static Future<void> incrementCountApi() async {
    // _countApi++;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('countApi', _countApi);
  }

  static Future<void> resetCountApi() async
  {
    _countApi = 0;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('countApi', _countApi);
  }

  // Save device credentials
  static Future<void> saveDeviceCredentials() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String jsonString = jsonEncode(deviceCredentials);
    await prefs.setString('deviceCredentials', jsonString);
  }


  static Future<void> addDeviceCredential(String macId, String password) async {
    deviceCredentials[macId] = password;
    await saveDeviceCredentials();
  }

  // Remove a device credential
  static Future<void> removeDeviceCredential(String macId) async {
    deviceCredentials.remove(macId);
    await saveDeviceCredentials();
  }

  // Get password for a specific macId
  static String? getPasswordForDevice(String macId) {
    return deviceCredentials[macId];
  }

  // Check if a device exists
  static bool deviceExists(String macId) {
    return deviceCredentials.containsKey(macId);
  }

  // Clear all device credentials
  static Future<void> clearDeviceCredentials() async {
    deviceCredentials.clear();
    await saveDeviceCredentials();
  }
  static Future<void> savePrecision()async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("previous", previous);
  }
  static Future<void> saveAdminPopUpConfirmation()async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("popUpConfirmationAdmin", popUpConfirmationAdmin);
  }
  static Future<void> saveNeedToShowToast()async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("needToShowToast", needToShowToast);

  }
  static Future<void> saveEmployeeLimit(int count)async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    employeeLimit = count;
    prefs.setInt("employeeLimit", employeeLimit);

  }
  static Future<void> saveAllShowcase()async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("home_showcase", home_showcase);
    prefs.setBool("attendamce_showcase", attendamce_showcase);
    prefs.setBool("addEmployee_showcase", addEmployee_showcase);
    prefs.setBool("employeeList_showcase", employeeList_showcase);
    prefs.setBool("management_showcase", management_showcase);
    prefs.setBool("admin_navigation_showcase", admin_navigation_showcase);
    prefs.setBool("admin_attendance_showcase", admin_attendance_showcase);
  }
  static Future<void> saveAllShowcaseEmployeeSide() async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("employee_attendance_showcase", employee_attendance_showcase);
    prefs.setBool("myActivities_showcase", myActivities_showcase);
    prefs.setBool("notice_showcase", notice_showcase);
    prefs.setBool("employeeList_showcase", employeeList_showcase);
    prefs.setBool("leave_showcase", leave_showcase);
    prefs.setBool("leaderManagement_showcase", leaderManagement_showcase);
  }


  static Future<void> saveLeaderPopUpConfirmation()async
  {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("popUpConfirmationLeader", popUpConfirmationLeader);
  }

  // Save data to SharedPreferences (for both Admin and Employee)
  static Future<void> saveAdminData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('adminRemember', adminRemember);
    prefs.setString('adminId', adminId);
    prefs.setString('adminName', adminName);
    prefs.setString('adminMacId', adminMacId);
    // prefs.setString('adminPassword', adminPassword);
    prefs.setString('adminEmployeeId', adminEmployeeId);
    prefs.setString('adminAsEmployeeMacId', adminAsEmployeeMacId);
  }

  static Future<void> saveEmployeeData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('employeeRemember', employeeRemember);
    prefs.setString('employeeId', employeeId);
    prefs.setString('employeeName', employeeName);
    prefs.setString('employeeMacId', employeeMacId);
    prefs.setString('employeeDepartment', employeeDepartment);
    prefs.setString('employeeEmail', employeeEmail);
    prefs.setString('employeeAdminEmail', employeeAdminEmail);
  }

  static Future<void> saveApiData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('apiBase', apiBase);
    prefs.setString('webSocket', webSocket);
    prefs.setBool('logOut', logOut);
    apiBase = prefs.getString('apiBase') ?? '';
    webSocket = prefs.getString('webSocket') ?? '';
    logOut = prefs.getBool('logOut') ?? false;
  }

  // Reset admin data
  static Future<void> resetAdmin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('adminRemember');
    prefs.remove('adminId');
    prefs.remove('adminName');
    prefs.remove('adminMacId');
    prefs.remove('adminPassword');
    prefs.remove('popUpConfirmationAdmin');
    prefs.remove('adminEmployeeId');
    prefs.remove('adminAsEmployeeMacId');
    adminRemember = false;
  }

  // Reset employee data
  static Future<void> resetEmployee() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('employeeRemember');
    prefs.remove('employeeId');
    prefs.remove('employeeName');
    prefs.remove('employeeMacId');
    prefs.remove('employeeDepartment');
    prefs.remove('employeeEmail');
    prefs.remove('employeeAdminEmail');
    prefs.remove('popUpConfirmationLeader');
    employeeRemember = false;
  }

  static Future<void> resetApiData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('apiBase');
    prefs.remove('webSocket');
  }

  // Reset all data
  static Future<void> resetAll() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('adminRemember');
    prefs.remove('adminId');
    prefs.remove('adminName');
    prefs.remove('adminMacId');
    prefs.remove('employeeRemember');
    prefs.remove('employeeId');
    prefs.remove('employeeName');
    prefs.remove('employeeMacId');
    prefs.remove('employeeDepartment');
    prefs.remove('employeeEmail');
    prefs.remove('employeeAdminEmail');
    prefs.remove('adminPassword');
    prefs.remove('popUpConfirmationAdmin');
    prefs.remove('popUpConfirmationLeader');
    prefs.remove('salaryPaymentWarningShow');
    prefs.remove('employeeLimit');
    prefs.remove('isFreeTrial');
    clearExpireTime();

    adminRemember = false;
    employeeRemember = false;
  }
}
