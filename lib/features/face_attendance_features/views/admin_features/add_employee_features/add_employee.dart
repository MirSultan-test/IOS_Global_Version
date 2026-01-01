import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:com.grozziie.printer/data_layer/server/repository/payment/payment_service.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/device_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/paymentLocalDB.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/employeeConfigRules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/admin_navigation_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/sub_admin_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/add_employee_features/adminFaceDetection_new.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/add_employee_shimmer_page.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/popup_dialog/alert_dialog.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../database/userdatabase.dart';
import '../../../models/device_model.dart';
import '../../../models/employee.dart';
import '../../../models/payment_info.dart';
import '../../../models/payperiod.dart';
import '../../../models/rules.dart';
import '../../../provider/addemployeeprovider.dart';
import '../../../provider/deptDesigProvider.dart';
import '../../../provider/device_management_provider.dart';
import '../../../provider/employee_payperiod_and_rule_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/employeeDetailsDialog.dart';
import '../../../widgets/required_fields_help_dialog.dart';
import '../device_settings_features/rules_management_features/face_pay_period.dart';
import '../device_settings_features/rules_management_features/face_rules.dart';
import 'add_employee_next_page.dart';
import 'adminFaceDetection.dart';

class AddEmployee extends StatefulWidget {
  Employee? employee;

  // final int? index;
  final bool? asAdmin;

  AddEmployee({this.employee, this.asAdmin, super.key});

  @override
  State<AddEmployee> createState() => _AddEmployeeState();
}

class _AddEmployeeState extends State<AddEmployee> {
  String? alreadyregisteruserName;
  PayPeriodModel? payPeriodModel;
  EmployeeConfigRules? employeeConfigRules;
  // String _payPeriodType = 'Select';

  bool _mustAdd = false;
  bool _isProcessing = false;
  bool isLoading = true;
  bool isLeader = false;
  bool hasLeavePermission = false;
  bool hasShiftPermission = false;
  bool hasOfflinePermission = false;
  Map<String, String> addressMap = {};
  bool isSubAdmin = false;
  DateTime? _startDate = DateTime.now();

  final _formKey = GlobalKey<FormState>();
  //dropdown controller

  bool basic2 = true;
  bool basic = true;
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
  bool previous = true;
  String? _precision = 'Normal';
  final _ddFocus = FocusNode();
  final employeeApiService = EmployeeApiService();
  final userDatabase = UserDatabase();

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _haveAnyDepartmentSyncNeed();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FaceLocalData.needToShowToast) showRequiredFieldsHelp();
    });
    getTotalEmployeeLimit();
  }

  Future<void> getTotalEmployeeLimit() async {
    final paymentLocalDB = PaymentLocalDB.instance;
    String emailToUse =
    LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty ? LocalData.alternateEmail : LocalData.userEmail;

    PaymentInfo? paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

    await PaymentService.instance
        .isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: emailToUse);
    paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);
    String planName = "FreeTrial";

    print('name of plan: ${paymentInfo?.package_name} ${paymentInfo?.package_name.runtimeType}');
    if (paymentInfo?.package_name != null && paymentInfo!.package_name != 'null') {
      planName = paymentInfo.package_name!;
    }

    int count = 50;
    try {
      count = await PaymentService.instance.getMaxEmployees(endPoint: "attendance/maxEmployees/", planName: planName);
      print('count from api : $count');
    } catch (e) {
      print('Getting problem max employee');
    }
    FaceLocalData.employeeLimit = count;
    print('limit: ${FaceLocalData.employeeLimit}');
    FaceLocalData.saveEmployeeLimit(count);
  }

  void showRequiredFieldsHelp() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const RequiredFieldsHelpDialog();
      },
    );
  }

  Future<void> _initializeForm() async {
    final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
    final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
    final dProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final employeeProvider = await Provider.of<EmployeeProvider>(context, listen: false);

    setState(() {
      isLoading = true;
    });
    await loadDepartmentProvider();
    try {
      if (widget.employee == null) {
        provider.clearCurrentDeviceList();

        // For new employee
        // provider.clearFields();
        // await provider.findEmployeeId();
        provider.employeeIdController.text = getstartEmployeeId(employeeProvider).toString();
        provider.customIdController.text = "";
        if (widget.asAdmin != null) {
          provider.nameController.text = LocalData.userName;
        }
        List<List<String>> deviceList = dProvider.deviceList.map((d) {
          List<String> now = [];
          now.add(d.macAddress!);
          now.add(d.deviceName ?? "No Name");
          return now;
        }).toList();
        provider.setAllDeviceList(deviceList);
        subAdminProvider.clearEditEmployeePermissions();

        final matchingDevice = deviceList.firstWhere(
              (d) => d[0] == FaceLocalData.adminMacId,
          orElse: () => [],
        );

        if (matchingDevice.isNotEmpty) {
          provider.addCurrentDevice(matchingDevice);
        }
        provider.setEmployeeType(provider.employeeTypes[0]);
      } else {
        await _loadEmployeeData(provider, subAdminProvider);
      }
    } catch (e) {
      print('Error initializing form: $e');
      // Show error toast/snackbar if needed
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.errorLoadingEmployeeData}");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> loadDepartmentProvider() async {
    final deptDesigProvider = Provider.of<DeptDesigProvider>(context, listen: false);

    if (FaceLocalData.adminMacId == null || FaceLocalData.adminMacId.isEmpty) {
      debugPrint('[DeptInit] adminMacId is null/empty');
      return;
    }

    int convertIntForMac = macFirst6ToInt(FaceLocalData.adminMacId);

    await deptDesigProvider.loadDepartmentFromLocalDatabase(macid6: convertIntForMac, macId: FaceLocalData.adminMacId);

    final row = deptDesigProvider.deptDesignationRow;
    if (row == null || row.departments == null || row.departments!.isEmpty) {
      debugPrint('[DeptInit] departments missing');
      return;
    }
    if (row.designations == null || row.designations!.isEmpty) {
      debugPrint('[DeptInit] designations missing');
      return;
    }

    final deptName = row.departments!.first;
    final designationsForDept = row.designations![deptName];
    if (designationsForDept == null || designationsForDept.isEmpty) {
      debugPrint('[DeptInit] No designations for dept "$deptName"');
      return;
    }

    // debugPrint('dpt : ${row.departments} and ${row.designations}');
    // deptDesigProvider.setSelectedDepartment(deptName);
    // deptDesigProvider.setSelectedDesignation(designationsForDept.first);
  }

  Future<void> _haveAnyDepartmentSyncNeed() async {}

  int macFirst6ToInt(String mac) {
    // Remove separators like _, :, -
    String cleanMac = mac.replaceAll(RegExp(r'[_:-]'), '');

    // Take the first 6 hex digits
    String first6 = cleanMac.substring(0, 6);

    // Convert hex to decimal
    return int.parse(first6, radix: 16);
  }

  // Future<void> _checkingPayPeriodSetOrNot() async {
  //   final Map<String, dynamic>? payData =
  //   await databaseHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);
  //   if (payData != null && payData.isNotEmpty) {
  //     payPeriodModel = PayPeriodModel.fromMap(payData);
  //     _payPeriodType = payPeriodModel!.payPeriod!;
  //   }
  // }

// Add this new method to safely load employee data
  Future<void> _loadEmployeeData(AddEmployeeProvider provider, SubAdminProvider subAdminProvider) async {
    final dProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final deptProvider = Provider.of<DeptDesigProvider>(context, listen: false);

    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
    await Future.delayed(Duration(milliseconds: 100));
    // Set text fields with null checks
    // String macId = widget.employee?.macAddress??"";
    // Employee? currentEmployee =
    // await employeeApiService.fetchEmployeeById(deviceMac: macId, employeeId: widget.employee!.employeeId);
    // if (currentEmployee != null) {
    //   widget.employee = currentEmployee;
    //   final payPeriodString = currentEmployee.payPeriod;
    //   final employeeConfigRules = currentEmployee.salaryRules;
    //   await userDatabase.insertOrUpdateUser(currentEmployee.toMap());
    //   if (payPeriodString != null && payPeriodString != "999") {
    //     // print('Before decodedPayperiod: $userPayPeriod');
    //
    //     final decodedPayPeriod = jsonDecode(payPeriodString);
    //     // print('decodedPayperiod: $decodedPayPeriod');
    //     await databaseHelper.deleteEmployee(int.parse(currentEmployee.employeeId), macId: macId);
    //
    //     await databaseHelper.insertOrUpdateEmployee(decodedPayPeriod, macId: macId);
    //   }
    //
    //   if (employeeConfigRules != null && employeeConfigRules != "999") {
    //     await syncEmployeeConfigRulesToLocal(employeeConfigRules, fromAdminNavigation: true, macId: macId);
    //   }
    // }

    provider.nameController.text = widget.employee!.name!.split("<").first;

    try {
      Map<String, dynamic> decodedData = jsonDecode(widget.employee!.address ?? "{}");
      addressMap = Map<String, String>.from(decodedData);
      provider.addressController.text = decodedData["des"] ?? "";
      hasOfflinePermission = decodedData['offline'].toString().toLowerCase() == 'yes';
      hasLeavePermission = decodedData["apply"] == "1";
      hasShiftPermission = decodedData["shift_time"] == "1";
    } catch (e) {
      provider.addressController.text = widget.employee!.address ?? "";
      print('problem decoding address');
    }

    provider.emailController.text = widget.employee!.contactEmail.toString().split('|').first;
    // provider.contactController.text =
    //     empProvider.profiles[widget.index!].contactNumber.toString();
    provider.employeeIdController.text = widget.employee!.employeeId!;
    if (widget.employee!.contactEmail.split('|').length > 1) {
      provider.customIdController.text = widget.employee!.contactEmail.split('|').last;
    } else {
      provider.customIdController.text = "";
    }
    isLeader = widget.employee!.isLeader == 1 ? true : false;

    // Set designation safely
    final department = widget.employee!.department!;
    final designation = widget.employee!.designation!;
    print('outside designation: $designation');
    if (department != null) {
      print('inside department: $department');

      deptProvider.setSelectedDepartment(department);
    }
    if (designation != null) {
      print('inside designation: $designation');
      deptProvider.setSelectedDesignation(designation);
    }
    if (widget.employee!.startDate != null && widget.employee!.startDate!.isNotEmpty) {
      try {
        _startDate = DateFormat('yyyy-MM-dd').parse(widget.employee!.startDate!);
      } catch (e) {
        print('Error parsing start date: $e');
      }
    }

    // Set employee type safely
    final employeeType = widget.employee!.employeeType;
    if (employeeType != null) {
      provider.setEmployeeType(employeeType);
    }

    List<dynamic> listOfDeviceMacTemp = jsonDecode(widget.employee!.listOfDevices!);
    List<List<String>> ListOfDevices =
    listOfDeviceMacTemp.map((e) => (e as List).map((i) => i.toString()).toList()).toList();
    List<List<String>> totalList = List<List<String>>.from(ListOfDevices);
    for (var device in dProvider.deviceList) {
      if (!checkThisMacIdPresentInListOfDevices(device.macAddress!, ListOfDevices)) {
        List<String> temp = [];
        temp.add(device.macAddress!);
        temp.add(device.deviceName!);
        totalList.add(temp);
      }
    }
    // Decode

    provider.setCurrentDeviceList(ListOfDevices);
    provider.setAllDeviceList(totalList);

    if (widget.employee?.asAdmin != null && widget.employee!.asAdmin!.isNotEmpty) {
      List<dynamic> decoded = jsonDecode(widget.employee!.asAdmin!);
      String adminEmail = decoded[0].toString();
      Map<String, dynamic> decodedMap = Map<String, dynamic>.from(decoded[1]);

      // Ensure nested Management map is also converted properly
      if (decodedMap['Management'] is Map) {
        decodedMap['Management'] = Map<String, bool>.from(decodedMap['Management']);
      }

      subAdminProvider.setEditEmployeePermissionsNewOne(decodedMap);

      // Flattened isSubAdmin check
      bool managementHasAnyPermission = false;
      if (subAdminProvider.editEmployeePermissions['Management'] is Map) {
        Map<String, bool> managementMap =
        Map<String, bool>.from(subAdminProvider.editEmployeePermissions['Management']);
        managementHasAnyPermission = managementMap.values.any((v) => v);
      }

      isSubAdmin = (subAdminProvider.editEmployeePermissions['Home'] == true) ||
          (subAdminProvider.editEmployeePermissions['Attendance'] == true) ||
          (subAdminProvider.editEmployeePermissions['Add Employee'] == true) ||
          (subAdminProvider.editEmployeePermissions['Employee List'] == true) ||
          managementHasAnyPermission;
    }

    // Handle image safely
    if (widget.employee?.imageFile != null) {
      try {
        final pickedImage = await provider.convertUint8ListToFile(widget.employee!.imageFile!);
        if (pickedImage != null) {
          provider.pickImage([pickedImage, pickedImage]);
        }
      } catch (e) {
        print('Error setting image: $e');
      }
    }
    splitPhoneNumber(widget.employee!.contactNumber!, provider);
  }

  bool checkThisMacIdPresentInListOfDevices(String mac, List<List<String>> deviceList) {
    for (var pair in deviceList) {
      if (pair.isNotEmpty && pair[0] == mac) {
        return true;
      }
    }
    return false;
  }

  void splitPhoneNumber(String fullPhone, AddEmployeeProvider addemployeeProvider) {
    final list = fullPhone.split(")");

    if (list.length == 1) {
      addemployeeProvider.contactController.text = list[0];
    } else {
      addemployeeProvider.countryCodeController.text = list[0].substring(1, list[0].length);
      addemployeeProvider.contactController.text = list[1];
    }
  }

  Future<void> updateEmployee() async {
    final addEmployeeProvider = Provider.of<AddEmployeeProvider>(context, listen: false);
    final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
    final dptProvider = Provider.of<DeptDesigProvider>(context, listen: false);

    // Form validation
    if (!_formKey.currentState!.validate()) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseFillUpAllTheFields}");
      return;
    }

    if (dptProvider.selectedDepartment == null || dptProvider.selectedDesignation == null) {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleaseSelectDepartmentAndDesignation);
      return;
    }

    if (isSubAdmin) {
      final perms = subAdminProvider.editEmployeePermissions;

      // Check if any sub-permission in "Management" is true
      bool managementHasAny = false;
      if (perms['Management'] is Map<String, bool>) {
        managementHasAny = (perms['Management'] as Map<String, bool>).values.any((v) => v);
      }

      bool anyone = perms['Home'] == true ||
          perms['Attendance'] == true ||
          perms['Punch'] == true ||
          perms['Employee List'] == true ||
          perms['Dashboard'] == true ||
          managementHasAny;
      print("perms : $perms");

      if (!anyone) {
        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseSelectAtLeastOnePermission}");
        return;
      }
    } else {
      subAdminProvider.clearEditEmployeePermissions();
    }

    if (addEmployeeProvider.image == null) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseSelectAnImage}");
      return;
    }
    if (addEmployeeProvider.selectedDeviceList.isEmpty) {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleaseSelectDevices);
    }

    // Show loading state
    setState(() {
      _isProcessing = true;
    });
    fullScreenBlurLoadingDialog();

    try {
      // Get providers
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final addemployeeProvider = Provider.of<AddEmployeeProvider>(context, listen: false);

      // Get face data safely with error handling
      List<double> embedding;
      Uint8List? byteImage;

      try {
        embedding = await addemployeeProvider.getEmbedding();
        byteImage = await addemployeeProvider.ImagetoByteImage();

        if (byteImage == null) {
          throw Exception("Failed to process employee image");
        }
      } catch (e) {
        Navigator.pop(context); // Close loading dialog
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.imageProcessingFailed}");
        setState(() => _isProcessing = false);
        return;
      }

      //payload data
      final ePRProvider = Provider.of<EmployeePayperiodAndRuleProvider>(context, listen: false);

      Map<String, dynamic>? payData = await databaseHelper
          .getEmployeeById(int.parse(addemployeeProvider.employeeIdController.text), macId: FaceLocalData.adminMacId);
      String payPeriodString = '999';
      if (payData != null) {
        payPeriodModel = PayPeriodModel.fromMap(payData!);
        payPeriodString = jsonEncode(payPeriodModel?.toMap());
        ePRProvider.setEmpPayPeriodMap(payData);
      } else {
        await copyPayPeriodToEmpId(addemployeeProvider);
        payData = await databaseHelper.getEmployeeById(int.parse(addemployeeProvider.employeeIdController.text),
            macId: FaceLocalData.adminMacId);
        payPeriodModel = PayPeriodModel.fromMap(payData!);
        payPeriodString = jsonEncode(payPeriodModel?.toMap());
        ePRProvider.setEmpPayPeriodMap(payData);
      }
      String macId = FaceLocalData.adminMacId;

      //  employee config rules data
      String employeerulesconfig = "999";
      int empIdToUse = int.parse(addemployeeProvider.employeeIdController.text);
      // Fetch rules
      final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(empIdToUse, macId: macId);
      if (ruleMaps != null) {
        final rules = ruleMaps.where((r) => r['ruleStatus'] == 1).map((r) => RulesModel.fromMap(r)).toList();
        ePRProvider.setEmpRules(rules);

        // Fetch holidays
        final List<Map<String, dynamic>> holidayMaps = await databaseHelper.getHolidays(empIdToUse, macId: macId);
        final holidays = holidayMaps.map((h) => h['date'].toString()).toSet().toList();

        // Fetch general days
        final List<Map<String, dynamic>> generalDayMaps = await databaseHelper.getGeneralDay(empIdToUse, macId: macId);
        final generalDays = generalDayMaps.map((g) => g['date'].toString()).toSet().toList();

        // Fetch replace days
        final List<Map<String, dynamic>> replaceDayMaps = await databaseHelper.getReplaceDay(empIdToUse, macId: macId);
        final List<String> replaceDays = replaceDayMaps.map((r) => jsonEncode(r)).toList();

        // Fetch punch document days
        final List<Map<String, dynamic>> punchDocumetMaps =
        await databaseHelper.getPunchDocumentsByEmpId(empIdToUse, macId: macId);
        final punchDocuments = punchDocumetMaps.map((r) => jsonEncode(r)).toList();

        // Fetch late punch document days
        final List<Map<String, dynamic>> latePunchDocumetMaps =
        await databaseHelper.getLatePunchDocumentsByEmpId(empIdToUse, macId: macId);
        final latePunchDocuments = latePunchDocumetMaps.map((r) => jsonEncode(r)).toList();

        //fetch time table
        final List<Map<String, dynamic>> timeTableMaps =
        await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(), macId: macId);
        final timeTableList = timeTableMaps.map((t) => jsonEncode(t)).toList();

        //m leave table
        final List<Map<String, dynamic>> m_leaveMaps =
        await databaseHelper.getMaternalLeaveDay(empIdToUse, macId: macId);
        final m_leaveList = m_leaveMaps.map((t) => jsonEncode(t)).toList();

        //ma leaves table
        final List<Map<String, dynamic>> mar_leaveMaps =
        await databaseHelper.getMarriageLeaveDay(empIdToUse, macId: macId);
        final mar_leaveList = mar_leaveMaps.map((t) => jsonEncode(t)).toList();

        //p leaves table
        final List<Map<String, dynamic>> p_leaveMaps =
        await databaseHelper.getPaternalLeaveDay(empIdToUse, macId: macId);
        final p_leaveList = p_leaveMaps.map((t) => jsonEncode(t)).toList();

        //s leaves table
        final List<Map<String, dynamic>> s_leaveMaps = await databaseHelper.getSickLeaveDay(empIdToUse, macId: macId);
        final s_leaveList = s_leaveMaps.map((t) => jsonEncode(t)).toList();

        //c leaves table
        final List<Map<String, dynamic>> c_leaveMaps = await databaseHelper.getCasualLeaveDay(empIdToUse, macId: macId);
        final c_leaveList = c_leaveMaps.map((t) => jsonEncode(t)).toList();

        //e leaves table
        final List<Map<String, dynamic>> e_leaveMaps = await databaseHelper.getEarnedLeaveDay(empIdToUse, macId: macId);
        final e_leaveList = e_leaveMaps.map((t) => jsonEncode(t)).toList();

        //w leaves table
        final List<Map<String, dynamic>> w_leaveMaps =
        await databaseHelper.getWithoutPayLeaveDay(empIdToUse, macId: macId);
        final w_leaveList = w_leaveMaps.map((t) => jsonEncode(t)).toList();

        //r leaves table
        final List<Map<String, dynamic>> r_leaveMaps = await databaseHelper.getRestLeaveDay(empIdToUse, macId: macId);
        final r_leaveList = r_leaveMaps.map((t) => jsonEncode(t)).toList();
        //o leaves table
        final List<Map<String, dynamic>> o_leaveMaps = await databaseHelper.getOtherLeaveDay(empIdToUse, macId: macId);
        final o_leaveList = o_leaveMaps.map((t) => jsonEncode(t)).toList();

        // Store in global
        employeeConfigRules = EmployeeConfigRules(
            empId: empIdToUse,
            rules: rules,
            holidays: holidays,
            generalDays: generalDays,
            replaceDays: replaceDays,
            punchDocuments: punchDocuments,
            latePunchDocuments: latePunchDocuments,
            timeTables: timeTableList,
            m_leaves: m_leaveList,
            mar_leaves: mar_leaveList,
            p_leaves: p_leaveList,
            s_leaves: s_leaveList,
            c_leaves: c_leaveList,
            e_leaves: e_leaveList,
            o_leaves: o_leaveList,
            w_leaves: w_leaveList,
            r_leaves: r_leaveList);
        employeerulesconfig = jsonEncode(employeeConfigRules?.toMap());
      }

      // Map<String, dynamic> data = {
      //   "des": addemployeeProvider.addressController.text,
      //   "apply": hasLeavePermission&&isLeader ? "1" : "0",
      //   "shift_time": hasShiftPermission&&isLeader ? "1" : "0",
      //   "offline":hasOfflinePermission?"Yes":"No"
      // };

      addressMap['des'] = addemployeeProvider.addressController.text.toString();
      addressMap['apply'] = hasLeavePermission && isLeader ? "1" : "0";
      addressMap['shift_time'] = hasShiftPermission && isLeader ? "1" : "0";
      addressMap['offline'] = hasOfflinePermission ? "Yes" : "No";

      String addressString = jsonEncode(addressMap);

      print("description String update : $addressString");
      // Create updated employee object with proper null handling
      final updatedEmployee = Employee(
        id: widget.employee?.id,
        name: "${addemployeeProvider.nameController.text}<${(previous) ? 1 : 0}",
        employeeId: addemployeeProvider.employeeIdController.text,
        designation: dptProvider.selectedDesignation,
        address: addressString,
        contactEmail:
        "${addemployeeProvider.emailController.text.toLowerCase()}|${addemployeeProvider.customIdController.text}",
        contactNumber:
        "(${addemployeeProvider.countryCodeController.text})${addemployeeProvider.contactController.text}",
        deviceName: addEmployeeProvider.selectedDeviceList.first[1],
        salary: 0.0,
        startDate: _startDate?.toIso8601String().split('T').first,
        startTime: getFormattedTime(_startDate!),
        overtimeRate: 0.0,
        embedding: embedding,
        imageFile: byteImage,
        macAddress: addemployeeProvider.selectedDeviceList.first[0],
        employeeType: addemployeeProvider.employeeType ?? 'Full-time',
        allowedAttendanceModes: widget.employee?.allowedAttendanceModes ?? "onsite,",
        allowedAttendanceActions: widget.employee?.allowedAttendanceActions ?? "both,",
        visibleDataTypes: widget.employee?.visibleDataTypes ?? "Absent,Late in",
        addedBy: widget.employee?.addedBy ?? LocalData.userName,
        payPeriod: payPeriodString,
        salaryRules: employeerulesconfig,
        department: dptProvider.selectedDepartment,
        isLeader: isLeader ? 1 : 0,
        listOfDevices: jsonEncode(addemployeeProvider.selectedDeviceList),
        asAdmin: jsonEncode([
          FaceLocalData.employeeRemember ? FaceLocalData.employeeAdminEmail : LocalData.userEmail,
          subAdminProvider.editEmployeePermissions
        ]),
      );

      // Update employee in database
      await employeeProvider.updateEmployee(updatedEmployee);

      addemployeeProvider.clearFields();
      subAdminProvider.clearEditEmployeePermissions();
      // Handle UI updates after successful operation
      Navigator.pop(context);
      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.employeeUpdatedSuccessFully}");
      employeeProvider.activeFilters = {};
      hideKeyboard();
      // startSyncIfNeeded();

      // Return to previous screen
      Navigator.pop(context);
    } catch (e) {
      // Error handling
      Navigator.pop(context); // Close loading dialog
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.updatefailed}");
    } finally {
      // Reset loading state
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  String getFormattedTime(DateTime time) {
    String formattedTime = DateFormat('hh:mm a').format(time);
    return formattedTime;
  }

  Future<void> _registerUser(
      AddEmployeeProvider addemployeeProvider,
      BuildContext context,
      ) async {
    final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
    final employeeprovider = Provider.of<EmployeeProvider>(
      context,
      listen: false,
    );
    final dptProvider = Provider.of<DeptDesigProvider>(context, listen: false);

    if (FaceLocalData.employeeLimit == employeeprovider.profiles.length) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.employeeLimitReached}');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseFillUpAllTheFields}");
      return;
    }

    if (addemployeeProvider.image == null) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.pleaseSelectAnImage}');
      return;
    }

    if (dptProvider.selectedDepartment == null || dptProvider.selectedDesignation == null) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.pleaseSelectDepartmentAndDesignation}');
      return;
    }

    if (isSubAdmin) {
      final perms = subAdminProvider.editEmployeePermissions;

      // Check if any sub-permission in "Management" is true
      bool managementHasAny = false;
      if (perms['Management'] is Map<String, bool>) {
        managementHasAny = (perms['Management'] as Map<String, bool>).values.any((v) => v);
      }
      print('perms : $perms');

      bool anyone = perms['Home'] == true ||
          perms['Attendance'] == true ||
          perms['Punch'] == true ||
          perms['Employee List'] == true ||
          perms['Dashboard'] == true ||
          managementHasAny;

      if (!anyone) {
        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseSelectAtLeastOnePermission}");
        return;
      }
    }

    print('registerUser');
    if (Provider.of<AddEmployeeProvider>(context, listen: false).selectedDeviceList.isEmpty) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.pleaseSelectDevices}');
      return;
    }

    final Map<String, dynamic>? payData = await databaseHelper
        .getEmployeeById(int.parse(addemployeeProvider.employeeIdController.text), macId: FaceLocalData.adminMacId);

    final Map<String, dynamic>? payData999 = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(999, macId: FaceLocalData.adminMacId);
    if (payData == null && payData999 == null && ruleMaps == null) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.pleaseSelectPayPeriodAndRules}");
      return;
    }

    setState(() => _isProcessing = true);
    fullScreenBlurLoadingDialog();

    await Future.delayed(const Duration(seconds: 2));

    try {
      // 1. Check if email already exists
      // try {
      //   final emailExists = await employeeprovider.emailExists(
      //     addemployeeProvider.emailController.text,
      //   );
      //   if (emailExists) {
      //     Navigator.pop(context); // Close loading dialog
      //     DSnackBar.informationSnackBar(title: "Email already registered!");
      //     return;
      //   }
      // } catch (e) {
      //   Navigator.pop(context);
      //   DSnackBar.errorSnackBar(title: "Error while checking email");
      //   return;
      // }

      // 2. Get Face Embedding
      late List<double> embedding;
      try {
        embedding = await addemployeeProvider.getEmbedding();
      } catch (e) {
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.failedToGenerateFaceEmbedding}");
        return;
      }

      // 3. Convert Image to Bytes
      Uint8List? byteimage;
      try {
        byteimage = await addemployeeProvider.ImagetoByteImage();
      } catch (e) {
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.failedToProcessImage}");
        return;
      }

      // 4. Check if face already registered
      try {
        // alreadyregisteruserName =
        //     await addemployeeProvider.checkFaceAlreadyRegisterOrNot(embedding);
        // if (alreadyregisteruserName != null) {
        //   Navigator.pop(context);
        //   DSnackBar.informationSnackBar(
        //     title:
        //         'This face is already registered here.\nnamed: $alreadyregisteruserName',
        //   );
        //   return;
        // }
      } catch (e) {
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.faceVerificationFailed}");
        return;
      }
      // 5. load payload data
      Map<String, dynamic>? payData = await databaseHelper
          .getEmployeeById(int.parse(addemployeeProvider.employeeIdController.text), macId: FaceLocalData.adminMacId);

      String sendpayPeriod = "999";
      if (payData != null) {
        payPeriodModel = PayPeriodModel.fromMap(payData);
        sendpayPeriod = jsonEncode(payPeriodModel?.toMap());
      } else {
        await copyPayPeriodToEmpId(addemployeeProvider);
        payData = await databaseHelper.getEmployeeById(int.parse(addemployeeProvider.employeeIdController.text),
            macId: FaceLocalData.adminMacId);
        payPeriodModel = PayPeriodModel.fromMap(payData!);
        sendpayPeriod = jsonEncode(payPeriodModel?.toMap());
      }

      //  employee config rules data
      String employeerulesconfig = "999";
      int empIdToUse = int.parse(addemployeeProvider.employeeIdController.text);
      // Fetch rules
      final List<Map<String, dynamic>>? ruleMaps =
      await databaseHelper.getRule(empIdToUse, macId: FaceLocalData.adminMacId);
      if (ruleMaps != null) {
        final rules = ruleMaps.where((r) => r['ruleStatus'] == 1).map((r) => RulesModel.fromMap(r)).toList();

        // Fetch holidays
        final List<Map<String, dynamic>> holidayMaps =
        await databaseHelper.getHolidays(empIdToUse, macId: FaceLocalData.adminMacId);
        final holidays = holidayMaps.map((h) => h['date'].toString()).toList();

        // Fetch general days
        final List<Map<String, dynamic>> generalDayMaps =
        await databaseHelper.getGeneralDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final generalDays = generalDayMaps.map((g) => g['date'].toString()).toList();

        // Fetch replace days
        // final List<Map<String, dynamic>> replaceDayMaps =
        // await databaseHelper.getReplaceDay(empIdToUse,macId: FaceLocalData.adminMacId);
        final List<String> replaceDays = [];

        // Fetch punch document days
        final List<Map<String, dynamic>> punchDocumetMaps =
        await databaseHelper.getPunchDocumentsByEmpId(empIdToUse, macId: FaceLocalData.adminMacId);
        final punchDocuments = punchDocumetMaps.map((r) => jsonEncode(r)).toList();

        //fetch time table
        final List<Map<String, dynamic>> timeTableMaps =
        await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(), macId: FaceLocalData.adminMacId);
        final timeTableList = timeTableMaps.map((t) => jsonEncode(t)).toList();

        //m leave table
        final List<Map<String, dynamic>> m_leaveMaps =
        await databaseHelper.getMaternalLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final m_leaveList = m_leaveMaps.map((t) => jsonEncode(t)).toList();

        //ma leaves table
        final List<Map<String, dynamic>> mar_leaveMaps =
        await databaseHelper.getMarriageLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final mar_leaveList = mar_leaveMaps.map((t) => jsonEncode(t)).toList();

        //p leaves table
        final List<Map<String, dynamic>> p_leaveMaps =
        await databaseHelper.getPaternalLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final p_leaveList = p_leaveMaps.map((t) => jsonEncode(t)).toList();

        //s leaves table
        final List<Map<String, dynamic>> s_leaveMaps =
        await databaseHelper.getSickLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final s_leaveList = s_leaveMaps.map((t) => jsonEncode(t)).toList();

        //c leaves table
        final List<Map<String, dynamic>> c_leaveMaps =
        await databaseHelper.getCasualLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final c_leaveList = c_leaveMaps.map((t) => jsonEncode(t)).toList();

        //e leaves table
        final List<Map<String, dynamic>> e_leaveMaps =
        await databaseHelper.getEarnedLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final e_leaveList = e_leaveMaps.map((t) => jsonEncode(t)).toList();

        //o leaves table
        final List<Map<String, dynamic>> o_leaveMaps =
        await databaseHelper.getOtherLeaveDay(empIdToUse, macId: FaceLocalData.adminMacId);
        final o_leaveList = o_leaveMaps.map((t) => jsonEncode(t)).toList();

        // Store in global
        employeeConfigRules = EmployeeConfigRules(
          empId: empIdToUse,
          rules: rules,
          holidays: holidays,
          generalDays: generalDays,
          replaceDays: replaceDays,
          punchDocuments: punchDocuments,
          timeTables: timeTableList,
          m_leaves: m_leaveList,
          mar_leaves: mar_leaveList,
          p_leaves: p_leaveList,
          s_leaves: s_leaveList,
          c_leaves: c_leaveList,
          e_leaves: e_leaveList,
          o_leaves: o_leaveList,
        );
        employeerulesconfig = jsonEncode(employeeConfigRules?.toMap());
      }

      // 5. Create and Insert Employee
      // print('--- Debugging Employee Data ---');
      // print('name: ${addemployeeProvider.nameController.text}');
      // print('employeeId: ${addemployeeProvider.employeeIdController.text}');
      // print('designation: ${addemployeeProvider.designation}');
      // print('address: ${addemployeeProvider.addressController.text}');
      // print(
      //     'contactEmail: ${addemployeeProvider.emailController.text.toLowerCase()}');
      // print('contactNumber: ${addemployeeProvider.contactController.text}');
      // print('deviceName: ${addemployeeProvider.device?.deviceName}');
      // print('startDate: ${getFormattedDate()}');
      // print('startTime: ${getFormattedTime()}');
      // print('embedding: $embedding');
      // print('imageFile: ${byteimage != null ? "Has image bytes" : "null"}');
      // print('macAddress: ${addemployeeProvider.device?.macAddress}');
      // print('employeeType: ${addemployeeProvider.employeeType}');
      // print('allowedAttendanceModes: Onsite,');
      // print('allowedAttendanceActions: both,');
      // print(
      //     'visibleDataTypes: Absent,Late in,Leaves,Overtime,Weekly activities');
      // print('addedBy: ${LocalData.userName}');
      String employeeId = addemployeeProvider.employeeIdController.text;
      String macId = addemployeeProvider.selectedDeviceList[0].first;
      String deviceName = addemployeeProvider.selectedDeviceList[0][1];
      print('isLeader = $isLeader');

      // Create the map
      // Map<String, dynamic> data = {
      //   "des": addemployeeProvider.addressController.text,
      //   "apply": hasLeavePermission&&isLeader ? "1" : "0",
      //   "shift_time": hasShiftPermission&&isLeader ? "1" : "0",
      //   "offline" : hasOfflinePermission?"Yes":"No",
      // };
      addressMap['des'] = addemployeeProvider.addressController.text.toString();
      addressMap['apply'] = hasLeavePermission && isLeader ? "1" : "0";
      addressMap['shift_time'] = hasShiftPermission && isLeader ? "1" : "0";
      addressMap['offline'] = hasOfflinePermission ? "Yes" : "No";

      String addressString = jsonEncode(addressMap);

      print("description String register : $addressString");

      hideKeyboard();
      try {
        print('before insert1');

        final employee = Employee(
          name: "${addemployeeProvider.nameController.text}<${(previous) ? 1 : 0}",
          employeeId: addemployeeProvider.employeeIdController.text,
          designation: dptProvider.selectedDesignation,
          address: addressString,
          contactEmail:
          "${addemployeeProvider.emailController.text.toLowerCase()}|${addemployeeProvider.customIdController.text}",
          contactNumber:
          "(${addemployeeProvider.countryCodeController.text})${addemployeeProvider.contactController.text}",
          deviceName: deviceName,
          salary: 0,
          overtimeRate: 0,
          startDate: _startDate?.toIso8601String().split('T').first,
          startTime: getFormattedTime(_startDate!),
          embedding: embedding,
          imageFile: byteimage!,
          macAddress: macId,
          employeeType: addemployeeProvider.employeeType,
          allowedAttendanceModes: "Onsite,",
          allowedAttendanceActions: "both",
          visibleDataTypes: 'Absent,Late in,Leaves,Overtime,Weekly activities',
          addedBy: widget.asAdmin != null ? LocalData.userEmail : LocalData.userName,
          payPeriod: sendpayPeriod,
          salaryRules: employeerulesconfig,
          department: dptProvider.selectedDepartment,
          isLeader: isLeader ? 1 : 0,
          listOfDevices: jsonEncode(addemployeeProvider.selectedDeviceList),
          asAdmin: jsonEncode([
            FaceLocalData.employeeRemember ? FaceLocalData.employeeAdminEmail : LocalData.userEmail,
            subAdminProvider.editEmployeePermissions
          ]),
        );
        print('before insert');

        await employeeprovider.insertUser(employee);

        // if (widget.asAdmin != null) {
        //   FaceLocalData.employeeRemember = true;
        //   FaceLocalData.employeeName = employee.name!.split("<").first;
        //   FaceLocalData.employeeId = employee.employeeId;
        //   FaceLocalData.employeeMacId = employee.macAddress!;
        //   FaceLocalData.employeeDepartment = employee.department!;
        //   FaceLocalData.saveEmployeeData();
        // }
      } catch (e) {
        Navigator.pop(context);
        print('exception: ${e.toString()}');
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.failedToSaveEmployee}");
        return;
      }
      startSyncIfNeeded();

      // 6. Final Success Flow
      Navigator.pop(context); // Close loading dialog
      // showSuccessPopup();
      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.employeeCreatedSuccessfully}", icon: 0);

      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => EmployeeList()),
      // );
      // Provider.of<AdminNavigationProvider>(context, listen: false).setIndex(3);

      if (widget.asAdmin != null) {
        Navigator.pop(context);
      } else {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddEmployeeNextPage(
                    empId: addemployeeProvider.employeeIdController.text,
                    data: shiftLetters(
                        "employeeId-$employeeId ; macId-$macId ; time-${DateTime.now().toIso8601String()}"))));
      }

      addemployeeProvider.clearFields();
    } catch (e) {
      Navigator.pop(context);
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.registrationFailedUnex}");
    } finally {
      setState(() => _isProcessing = false);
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

  void startSyncIfNeeded() async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(seconds: 1)); // Optional delay for app setup

    final hasPendingSync = await provider.hasPendingSync();

    print('hasPending: $hasPendingSync');

    if (hasPendingSync) {
      final List<InternetAddress> result;
      try {
        result = await InternetAddress.lookup('www.google.com');
      } catch (e) {
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.noInternetConnectionChangesSavedLocally}");
        return;
      }

      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        // Network available, sync now
        await provider.syncing();
      } else {
        // No network, notify user

        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternetConnectionChangesSavedLocally);
      }

      // // Set a one-time timer to run after 5 seconds
      // Timer(Duration(seconds: 2), () async {
      //   print("Timer tick at ${DateTime.now().second}");
      //   await provider.syncing();
      // });
    }
  }

  void fullScreenBlurLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  void showSuccessPopup([String? txt]) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.white),
          SizedBox(width: 10),
          Text(txt ?? "${AppLocalizations.of(context)?.employeeAddedSuccessfully}!"),
        ],
      ),
      backgroundColor: Color(0xFF004368),
      // Primary color
      duration: Duration(seconds: 2),
      // Auto-dismiss after 2 seconds
      behavior: SnackBarBehavior.floating,
      // Floating style
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void hideKeyboard() {
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
    final DeptDesigProvider deptDesigProvider = Provider.of<DeptDesigProvider>(context, listen: true);
    return Consumer2<AddEmployeeProvider, EmployeeProvider>(
      builder: (BuildContext context, provider, employeeProvider, Widget? child) {
        return WillPopScope(
          onWillPop: () async {
            if (provider.loading) {
              return false; // Prevent back navigation if loading
            }
            if (widget.employee != null) provider.clearFields();
            return true; // Allow back navigation
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                (widget.employee != null)
                    ? "${AppLocalizations.of(context)?.updateEmployee}"
                    : '${AppLocalizations.of(context)?.addEmployee}',
                style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
              ),
              centerTitle: true,
              actions: [
                // all fields clear
                widget.employee == null
                    ? IconButton(
                  icon: Icon(Icons.restart_alt, color: DColors.primary, size: 20.h),
                  onPressed: () {
                    provider.clearFields();
                    provider.employeeIdController.text = getstartEmployeeId(employeeProvider).toString();
                    hideKeyboard();
                  },
                )
                    : SizedBox(),
                SizedBox(
                  width: 5.w,
                ),
              ],
            ),
            body: (isLoading) || provider.loading
                ? AddEmployeeShimmerPage()
                : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () async {
                            List<File>? imgFiles = [];
                            if (previous) {
                              print('previous : $previous');
                              imgFiles = await Navigator.push<List<File>>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AdminFaceDetection(
                                    fontorback: 0,
                                  ),
                                ),
                              );
                            } else {
                              print('new : $previous');

                              imgFiles = await Navigator.push<List<File>>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AdminFaceDetectionNew(
                                    fontorback: 0,
                                  ),
                                ),
                              );
                            }

                            // await CustomAlertDialog().showAlertDialogForWidget(title: "Embedding Image", widget: Image.file(imgFiles![1],width: 160,height: 160,));
                            // await Future.delayed(Duration(minutes: 5));

                            print('imageFile length : ${imgFiles?.length}');
                            if (imgFiles != null && imgFiles.contains(null)) {
                              DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.notGetProperFace}");
                              return;
                            } else if (imgFiles != null && imgFiles.length == 4) {
                              // CustomAlertDialog().showAlertDialogForWidget(title: "4 images", widget: SingleChildScrollView(
                              //   child: Column(
                              //     children: (imgFiles ?? []).map((file) {
                              //       return Padding(
                              //         padding: const EdgeInsets.all(8.0),
                              //         child: Image.file(
                              //           file,
                              //           // width: 120,   // adjust as you like
                              //           // height: 120,
                              //           fit: BoxFit.cover,
                              //         ),
                              //       );
                              //     }).toList(),
                              //   ),
                              // ),
                              // );
                              // await Future.delayed(Duration(seconds: 5));
                              print('notNull From imageFile4');
                              final embedding = await provider.getEmbeddingFromFile(
                                imgFiles[3],
                              );
                              // print(
                              //     "first 10 embeddings : ${embedding.take(20).toList()}");
                              if (_mustAdd == true) {
                                provider.pickImage(imgFiles);
                              } else if (widget.employee == null) {
                                Employee? newEmp = (await provider
                                    .checkFaceAlreadyRegisterOrNotReturnEmployeeADDEmployee(embedding));
                                if (newEmp != null) {
                                  provider.pickImage(null);
                                  DSnackBar.successSnackBar(
                                      title:
                                      '${AppLocalizations.of(context)?.hey} ${newEmp.name?.split("<").first} ${AppLocalizations.of(context)?.youAreAlreadyRegistered}');
                                } else {
                                  provider.pickImage(imgFiles);
                                }
                              } else {
                                provider.pickImage(imgFiles);
                              }
                            } else if (imgFiles != null && imgFiles.length == 2) {
                              print('notNull From imageFile2');
                              final embedding = await provider.getEmbeddingFromFile(
                                imgFiles[1],
                              );
                              if (_mustAdd == true) {
                                provider.pickImage(imgFiles);
                              } else if (widget.employee == null) {
                                Employee? newEmp = (await provider
                                    .checkFaceAlreadyRegisterOrNotReturnEmployeeADDEmployee(embedding));
                                if (newEmp != null) {
                                  provider.pickImage(null);
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return EmployeeDetailsDialog(
                                        imageData: newEmp.imageFile ?? Uint8List(0),
                                        name: newEmp.name.toString().split("<").first,
                                        empId: newEmp.contactEmail.split("|").length > 1
                                            ? newEmp.contactEmail.split("|").last
                                            : "",
                                        department: newEmp.department ?? "",
                                        designation: newEmp.designation ?? "",
                                        onClose: () {
                                          print('Dialog closed');
                                        },
                                      );
                                    },
                                  );
                                } else {
                                  provider.pickImage(imgFiles);
                                }
                              } else {
                                provider.pickImage(imgFiles);
                              }
                            }
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 150.w,
                                height: 150.h,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 1.w,
                                    color: DColors.primary,
                                  ),
                                  shape: BoxShape.circle,
                                  image: provider.image != null
                                      ? DecorationImage(
                                    image: FileImage(getTheImage(provider.image)!),
                                    fit: BoxFit.contain,
                                  )
                                      : null,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      DColors.primary.withOpacity(0.6),
                                    ],
                                    stops: [0.75, 1.0],
                                  ),
                                ),
                                child: Center(
                                  child: provider.image == null
                                      ? Icon(
                                    Icons.person,
                                    color: Colors.blue.shade900,
                                    size: 100.sp,
                                  )
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 5,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    width: 30,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                  bottom: 0,
                                  right: 10,
                                  child: Text(
                                    '*',
                                    style: TextStyle(fontSize: 20.sp, color: Color(0xFFC90033)),
                                  )),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _mustAdd,
                              onChanged: (bool? value) {
                                _mustAdd = !_mustAdd;
                                setState(() {});
                              },
                              side: WidgetStateBorderSide.resolveWith(
                                    (states) => BorderSide(
                                  color: DColors.primary, // Unchecked border color
                                  width: 2,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Text(
                              '${AppLocalizations.of(context)?.difficultToAdd}',
                              style: TextStyle(
                                color: DColors.primary,
                                // Matches the dark teal color
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    buildTextField("Full Name", AppLocalizations.of(context)!.fullName, provider.nameController,
                        TextInputType.text,
                        isRequired: true),
                    buildTextField("Employee ID", AppLocalizations.of(context)!.employeeId,
                        provider.customIdController, TextInputType.text,
                        isRequired: true),

                    DepartmentDropdown(deptDesigProvider, "${AppLocalizations.of(context)?.department}",
                        isRequired: true),
                    SizedBox(
                      height: 5.h,
                    ),

                    DesignationDropdown(deptDesigProvider, "${AppLocalizations.of(context)?.designation}",
                        isRequired: true),
                    SizedBox(
                      height: 20.h,
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)?.joiningDate}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: DColors.primary,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            DateTime? newdate = await datePicker(_startDate ?? DateTime.now());
                            if (newdate != null) {
                              setState(() {
                                _startDate = newdate;
                              });
                            }
                          },
                          icon: SvgPicture.asset(
                            DIcons.calender,
                            height: 20.sp,
                          ),
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _startDate != null
                                    ? formatDate(_startDate!)
                                    : "${AppLocalizations.of(context)?.selectDate}",
                                style: TextStyle(fontSize: 12.sp, color: DColors.black),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: DColors.primary.withOpacity(0.6),
                              ),
                            ],
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0.5,
                            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 5.sp),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                width: 1,
                                color: DColors.fborder,
                              ),
                            ),
                          ).copyWith(
                            side: MaterialStateProperty.all(
                              BorderSide(width: 1, color: DColors.fborder),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),

                    buildTextField(
                      "Address",
                      "${AppLocalizations.of(context)?.address}",
                      provider.addressController,
                      TextInputType.streetAddress,
                    ),
                    EmployeeTypeDropdown(provider, "${AppLocalizations.of(context)?.employeeType}"),

                    buildTextField(
                      "Contact Email",
                      "${AppLocalizations.of(context)?.contactEmail}",
                      provider.emailController,
                      TextInputType.emailAddress,
                    ),

                    buildPhoneNumberFieldWithCountryPicker(
                      label: "${AppLocalizations.of(context)?.contactNumber}",
                      controller: provider.contactController,
                      countryCodeController: provider.countryCodeController,
                      context: context,
                    ),

                    // InkWell(
                    //   onLongPress: () async {
                    //     await confirmationDialogPayPeriod(
                    //         context, provider);
                    //   },
                    //   child: ListTile(
                    //     leading: Image.asset(
                    //       DIcons.payPeriodAddEmployee,
                    //       width: 25.sp,
                    //       height: 25.sp,
                    //     ),
                    //     contentPadding:
                    //     EdgeInsets.symmetric(vertical: 10.h),
                    //     title: Text(
                    //         AppLocalizations.of(context)!.payPeriod,
                    //         style: Theme.of(context)
                    //             .textTheme
                    //             .bodyLarge!
                    //             .copyWith(
                    //             color: DColors.primary,
                    //             fontSize: 14.sp,
                    //             fontWeight: FontWeight.w500)),
                    //     trailing: SizedBox(
                    //       width: MediaQuery.of(context).size.width / 2.5,
                    //       child: Row(
                    //         // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //         children: [
                    //           Text(capitalizeFirstLetter(_payPeriodType),
                    //               style: TextStyle(fontSize: 14.sp)),
                    //           Spacer(),
                    //           Icon(Icons.arrow_forward_ios,
                    //               color: Colors.black, size: 15.sp),
                    //           SizedBox(
                    //             width: 5.w,
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //     onTap: () async {
                    //       bool pushorNot = false;
                    //
                    //       pushorNot = await _autoSavePayPeriod(provider);
                    //
                    //       basic2 = false;
                    //
                    //       if (pushorNot) {
                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) => facePayPeriod(
                    //               empID: int.parse(
                    //                   provider.employeeIdController.text),
                    //               onChanged: (int? selectedValue) {
                    //                 setState(() {
                    //                   getPayPeriodName(selectedValue);
                    //                 });
                    //               },
                    //             ),
                    //           ),
                    //         );
                    //       }
                    //     },
                    //   ),
                    // ),
                    // InkWell(
                    //   onLongPress: () async {
                    //     await confirmationDialogSalaryRules(
                    //         context, provider);
                    //   },
                    //   child: ListTile(
                    //     leading: Image.asset(
                    //       DIcons.salaryRulesAddEmployee,
                    //       width: 25.sp,
                    //       height: 25.sp,
                    //     ),
                    //     contentPadding:
                    //     EdgeInsets.symmetric(vertical: 10.h),
                    //     title: Text(
                    //         AppLocalizations.of(context)!.salaryRules,
                    //         style: Theme.of(context)
                    //             .textTheme
                    //             .bodyLarge!
                    //             .copyWith(
                    //             color: DColors.primary,
                    //             fontSize: 14.sp,
                    //             fontWeight: FontWeight.w500)),
                    //     trailing: SizedBox(
                    //       width: MediaQuery.of(context).size.width / 2.5,
                    //       child: Row(
                    //         children: [
                    //           Text(AppLocalizations.of(context)!.list,
                    //               style: TextStyle(fontSize: 14.sp)),
                    //           Spacer(),
                    //           Icon(Icons.arrow_forward_ios,
                    //               color: Colors.black, size: 15.sp),
                    //           SizedBox(
                    //             width: 5.w,
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //     onTap: () async {
                    //       bool pushorNot = false;
                    //
                    //       pushorNot = await _autoSaveRule(provider);
                    //
                    //       basic = false;
                    //
                    //       if (pushorNot) {
                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) => FaceRules(
                    //               empID: int.parse(
                    //                   provider.employeeIdController.text),
                    //             ),
                    //           ),
                    //         );
                    //       }
                    //
                    //       // Navigator.pushNamed(context, '/rules_list',
                    //       //     arguments: int.parse(idController.text));
                    //     },
                    //   ),
                    // ),
                    // DeviceDropdown(provider, "Devices", context),
                    DeviceMultiSelectDropdown(provider, "${AppLocalizations.of(context)?.devices}", context),
                    const SizedBox(height: 20),

                    ImagePrecisionDropdown(
                      context: context,
                      label: "${AppLocalizations.of(context)?.imagePrecision}",
                      value: _precision,
                      onChanged: (val) {
                        setState(() {
                          if (val == 'Precise') {
                            previous = false;
                          } else {
                            previous = true;
                          }
                          _precision = val;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
// First Row: Leader
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: isLeader,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true && isSubAdmin) {
                                DSnackBar.informationSnackBar(title:'${AppLocalizations.of(context)?.youCanSelectEitherLeaderOrSubAdminAtATime}');
                                return; // don't change state
                              }
                              isLeader = value ?? false;
                            });
                          },
                          side: WidgetStateBorderSide.resolveWith(
                                (states) => BorderSide(
                              color: DColors.primary,
                              width: 2,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Text(
                          '${AppLocalizations.of(context)?.makeEmployeeAsALeader}',
                          style: TextStyle(
                            color: isSubAdmin ? Colors.grey : DColors.primary, // grey if SubAdmin selected
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.start,
                    //   crossAxisAlignment: CrossAxisAlignment.center,
                    //   children: [
                    //     Checkbox(
                    //       value: isLeader,
                    //       onChanged: (bool? value) {
                    //         setState(() {
                    //           isLeader = value ?? false;
                    //         });
                    //       },
                    //       side: WidgetStateBorderSide.resolveWith(
                    //         (states) => BorderSide(
                    //           color: DColors.primary,
                    //           width: 2,
                    //         ),
                    //       ),
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(4),
                    //       ),
                    //     ),
                    //     Text(
                    //       '${AppLocalizations.of(context)?.makeEmployeeAsALeader}',
                    //       style: TextStyle(
                    //         color: DColors.primary,
                    //         fontSize: 14.sp,
                    //         fontWeight: FontWeight.w500,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    SizedBox(height: 10.h),

                    if (isLeader) ...[
                      // SizedBox(height: 5.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppLocalizations.of(context)?.permissions}',
                                style: TextStyle(fontSize: 14.sp),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                alignment: WrapAlignment.start,
                                runAlignment: WrapAlignment.start,
                                spacing: 15,
                                runSpacing: 2,
                                children: [
                                  FilterChip(
                                    label: Text('${AppLocalizations.of(context)?.askForLeave}',
                                        style: TextStyle(fontSize: 12.sp)),
                                    selected: hasLeavePermission,
                                    onSelected: (selected) {
                                      setState(() {
                                        hasLeavePermission = selected;
                                      });
                                    },
                                    selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                    checkmarkColor: Theme.of(context).colorScheme.primary,
                                  ),
                                  FilterChip(
                                    label: Text('${AppLocalizations.of(context)?.setShiftTime}',
                                        style: TextStyle(fontSize: 12.sp)),
                                    selected: hasShiftPermission,
                                    onSelected: (selected) {
                                      setState(() {
                                        hasShiftPermission = selected;
                                      });
                                    },
                                    selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                    checkmarkColor: Theme.of(context).colorScheme.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
                    // Second Row: SubAdmin
                    // Second Row: SubAdmin
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: isSubAdmin,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true && isLeader) {
                                DSnackBar.informationSnackBar(title:'${AppLocalizations.of(context)?.youCanSelectEitherLeaderOrSubAdminAtATime}');
                                return; // don't change state
                              }
                              isSubAdmin = value ?? false;
                            });
                          },
                          side: WidgetStateBorderSide.resolveWith(
                                (states) => BorderSide(
                              color: DColors.primary,
                              width: 2,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Text(
                          '${AppLocalizations.of(context)?.makeEmployeeAsASubAdmin}',
                          style: TextStyle(
                            color: isLeader ? Colors.grey : DColors.primary, // grey if Leader selected
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    if (isSubAdmin) ...[
                      // SizedBox(height: 5.h),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppLocalizations.of(context)?.permissions}',
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                // First render all top-level except Management
                                ...subAdminProvider.editEmployeePermissions.entries
                                    .where((entry) => entry.key != 'Management')
                                    .map((entry) {
                                  final key = entry.key;
                                  final value = entry.value as bool;
                                  return FilterChip(
                                    label: Text(key, style: TextStyle(fontSize: 12.sp)),
                                    selected: value,
                                    onSelected: (selected) {
                                      setState(() {
                                        subAdminProvider.editEmployeePermissions[key] = selected;
                                      });
                                    },
                                    selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                    checkmarkColor: Theme.of(context).colorScheme.primary,
                                  );
                                }),

                                // Now render Management chip
                                FilterChip(
                                  label: Text('${AppLocalizations.of(context)?.management}',
                                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
                                  selected: (subAdminProvider.editEmployeePermissions['Management']
                                  as Map<String, bool>)
                                      .values
                                      .any((selected) => selected),
                                  onSelected: (selected) {
                                    setState(() {
                                      // When unselecting Management, clear all sub-permissions
                                      if (!selected) {
                                        (subAdminProvider.editEmployeePermissions['Management']
                                        as Map<String, bool>)
                                            .updateAll((key, value) => false);
                                      } else {
                                        // When selecting Management, set 'main' or any default sub-permission true if you want
                                        (subAdminProvider.editEmployeePermissions['Management']
                                        as Map<String, bool>)
                                            .updateAll((key, value) => true);
                                      }
                                    });
                                  },
                                  selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                  checkmarkColor: Theme.of(context).colorScheme.primary,
                                ),

                                // Render sub-permissions only if any Management sub-permission is true
                                if ((subAdminProvider.editEmployeePermissions['Management'] as Map<String, bool>)
                                    .values
                                    .any((selected) => selected))
                                  ...((subAdminProvider.editEmployeePermissions['Management']
                                  as Map<String, bool>)
                                      .entries
                                      .map((subEntry) {
                                    return Padding(
                                      padding: const EdgeInsets.only(left: 16.0),
                                      child: FilterChip(
                                        label: Text(subEntry.key, style: TextStyle(fontSize: 12.sp)),
                                        selected: subEntry.value,
                                        onSelected: (selected) {
                                          setState(() {
                                            final nested = subAdminProvider.editEmployeePermissions['Management']
                                            as Map<String, bool>;
                                            nested[subEntry.key] = selected;
                                          });
                                        },
                                        selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                        checkmarkColor: Theme.of(context).colorScheme.primary,
                                      ),
                                    );
                                  }))
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton.icon(
                        onPressed: _isProcessing
                            ? null
                            : (widget.employee == null)
                            ? () async {
                          await _registerUser(provider, context);
                        }
                            : () async {
                          await updateEmployee();
                        },
                        label: Text(
                          (widget.employee == null)
                              ? "${AppLocalizations.of(context)?.addEmployee}"
                              : "${AppLocalizations.of(context)?.save}",
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF004368),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6.w),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> switchToDefaultSalaryRulesSetting(AddEmployeeProvider addEmployeeProvider) async {
    String currentId = addEmployeeProvider.employeeIdController.text.toString();
    final currentSalaryRules = await databaseHelper.getRule(int.parse(currentId), macId: FaceLocalData.adminMacId);
    if (currentSalaryRules != null) {
      await databaseHelper.deleteAllRulesForEmployee(int.parse(currentId), macId: FaceLocalData.adminMacId);
    }
  }

  Future<void> onlyDuplicate999ToThisEmployee(AddEmployeeProvider addemployeeProvider) async {
    final Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': int.parse(addemployeeProvider.employeeIdController.text),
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

      await databaseHelper.insertOrUpdateEmployee(payPeriod, macId: FaceLocalData.adminMacId);
    }
  }

  Future<void> copyPayPeriodToEmpId(AddEmployeeProvider addemployeeProvider) async {
    final Map<String, dynamic>? payData = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    if (payData != null && payData.isNotEmpty) {
      final payPeriod = {
        'employeeId': int.parse(addemployeeProvider.employeeIdController.text),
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

      await databaseHelper.insertOrUpdateEmployee(payPeriod, macId: FaceLocalData.adminMacId);
    }
  }

  Widget buildTextField(
      String label,
      String labelShowingOnly,
      TextEditingController controller,
      TextInputType textInputType, {
        String? prefix,
        String? hintText,
        bool? isRequired = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                labelShowingOnly,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isRequired == true) ...[
                SizedBox(width: 2),
                InkWell(
                  onTap: showRequiredFieldsHelp,
                  child: Text(
                    '*',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Color(0xFFC90033),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          TextFormField(
            readOnly: (label == 'ID' || label == 'Salary') ? true : false,
            style: TextStyle(
              fontSize: 12.sp,
              color: DColors.fBlack,
            ),
            maxLength: (label == 'Contact Number') ? 11 : null,
            controller: controller,
            keyboardType: textInputType,
            decoration: InputDecoration(
              counterText: '',
              hintText: hintText ?? labelShowingOnly,
              prefixText: prefix,
              hintStyle: TextStyle(fontSize: 12.sp, color: DColors.grey),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              labelStyle: TextStyle(
                fontSize: 12.sp,
                color: Colors.black.withOpacity(0.6),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Color(0x66004368)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: DColors.primary),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: Color(0xFFC90033)),
              ),
            ),
            validator: (value) {
              if (isRequired == true && (value == null || value.trim().isEmpty)) {
                return "$labelShowingOnly ${AppLocalizations.of(context)?.required}";
              }
              if (label == 'Contact Email' &&
                  value != null &&
                  value.isNotEmpty &&
                  !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value!.trim())) {
                return "${AppLocalizations.of(context)?.enterValidEmail}";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  String? validateInput(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }
    return null; // Validation successful
  }

  // get play store version
  Widget DepartmentDropdown(DeptDesigProvider deptDesigProvider, String label, {bool? isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: DColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired == true) ...[
              SizedBox(width: 2),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Color(0xFFC90033),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          focusNode: _ddFocus,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0x66004368)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: DColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Color(0xFFC90033)),
            ),
          ),
          //value: deptDesigProvider.selectedDepartment ?? "",
          value: (deptDesigProvider.selectedDepartment != null &&
              deptDesigProvider.deptDesignationRow?.departments?.contains(deptDesigProvider.selectedDepartment) ==
                  true)
              ? deptDesigProvider.selectedDepartment
              : null,
          onChanged: (value) async {
            if (value == 'add_new_department') {
              await _showAddDepartmentDialog(deptDesigProvider);
              if (mounted) {
                print('before load');
                await loadDepartmentProvider();
                setState(() {});
              }
            } else {
              deptDesigProvider.setSelectedDepartment(value!);
              deptDesigProvider.setSelectedDesignation(null);
              setState(() {});
            }
          },
          hint: Text(
            "${AppLocalizations.of(context)?.pleaseSelectADepartment}",
            style: TextStyle(fontSize: 12.sp, color: DColors.grey, fontWeight: FontWeight.w500),
          ),
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
          items: _buildDepartmentItems(deptDesigProvider),
          selectedItemBuilder: (context) {
            final departments = deptDesigProvider.deptDesignationRow?.departments ?? [];

            // If there are no items, return an empty list (must match items.length).
            if (departments.isEmpty) return const [];

            return departments.map((department) {
              return Row(
                mainAxisSize: MainAxisSize.min, // shrink-wrap horizontally
                children: [
                  // No Expanded here — use Flexible(loose) or just Text.
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      department,
                      style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                  //  SizedBox(width: 20.w),
                  // Icon(Icons.edit, size: 16.sp, color: DColors.primary),
                  //  SizedBox(width: 10.w),
                  // Icon(Icons.delete, size: 16.sp, color: DColors.warning),
                ],
              );
            }).toList();
          },

          validator: (value) => value == null || value == 'add_new_department'
              ? '${AppLocalizations.of(context)?.pleaseSelectADepartment}'
              : null,
        ),
      ],
    );
  }

  /*Widget DepartmentDropdown(
    DeptDesigProvider? deptDesigProvider,
    String? label, {
    bool? isRequired = false,
  }) {
    // Safety checks
    if (deptDesigProvider == null) {
      return const SizedBox.shrink();
    }

    final safeLabel = label ?? 'Department';
    final departments = deptDesigProvider.deptDesignationRow?.departments ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              safeLabel,
              style: TextStyle(
                fontSize: 14.sp,
                color: DColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired == true) ...[
              const SizedBox(width: 2),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: const Color(0xFFC90033),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          focusNode: _ddFocus,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0x66004368)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: DColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFC90033)),
            ),
          ),
          value: _getValidDepartmentValue(deptDesigProvider, departments),
          onChanged: (value) async {
            if (value == null) return;

            try {
              if (value == 'add_new_department') {
                await _showAddDepartmentDialog(deptDesigProvider);
                if (mounted) {
                  await loadDepartmentProvider();
                  if (mounted) {
                    setState(() {});
                  }
                }
              } else {
                deptDesigProvider.setSelectedDepartment(value);
                deptDesigProvider.setSelectedDesignation(null);
                if (mounted) {
                  setState(() {});
                }
              }
            } catch (e) {
              DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
            }
          },
          hint: Text(
            AppLocalizations.of(context)!.pleaseSelectADepartment,
            style: TextStyle(
              fontSize: 12.sp,
              color: DColors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
          items: _buildSafeDepartmentItems(deptDesigProvider),
          selectedItemBuilder: (context) {
            if (departments.isEmpty) return const [];

            return departments.map((department) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      department ?? '',
                      style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          validator: (value) {
            if (isRequired != true) return null;
            if (value == null || value == 'add_new_department') {
              return AppLocalizations.of(context)!.pleaseSelectADepartment;
            }
            return null;
          },
        ),
      ],
    );
  }*/

// Helper method to validate department value
  String? _getValidDepartmentValue(
      DeptDesigProvider provider,
      List<String> departments,
      ) {
    final selected = provider.selectedDepartment;
    if (selected == null) return null;
    if (selected == 'add_new_department') return selected;

    // Verify the value exists in the list
    if (departments.contains(selected)) {
      return selected;
    }

    // Reset if invalid
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.setSelectedDepartment(null);
    });
    return null;
  }

// Helper method to build department items safely
  List<DropdownMenuItem<String>>? _buildSafeDepartmentItems(
      DeptDesigProvider provider,
      ) {
    try {
      final departments = provider.deptDesignationRow?.departments;
      if (departments == null || departments.isEmpty) {
        return [];
      }

      return departments.map((department) {
        return DropdownMenuItem<String>(
          value: department,
          child: Text(
            department ?? '',
            style: TextStyle(
              fontSize: 12.sp,
              color: DColors.fBlack,
              fontWeight: FontWeight.normal,
            ),
          ),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error building department items: $e');
      return [];
    }
  }

// Build department dropdown items with edit/delete options
  List<DropdownMenuItem<String>> _buildDepartmentItems(DeptDesigProvider provider) {
    List<DropdownMenuItem<String>> items = [];

    // Add existing departments with edit/delete options
    if (provider.deptDesignationRow?.departments != null) {
      // print('Departments: ${provider.deptDesignationRow?.departments}');
      for (String department in provider.deptDesignationRow!.departments!) {
        items.add(
          DropdownMenuItem<String>(
            value: department,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  department,
                  style: TextStyle(fontSize: 12.sp, color: DColors.fBlack, fontWeight: FontWeight.normal),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await _showAddDepartmentDialog(provider, department: department);
                        if (mounted) {
                          await loadDepartmentProvider();
                          setState(() {});
                        }
                      },
                      child: Icon(
                        Icons.edit,
                        size: 16.sp,
                        color: DColors.primary,
                      ),
                    ),
                    SizedBox(width: 16),
                    GestureDetector(
                      onTap: () async {
                        await _showDeleteDepartmentDialog(provider, department);
                        if (mounted) {
                          await loadDepartmentProvider();
                          setState(() {});
                        }
                      },
                      child: Icon(
                        Icons.delete,
                        size: 16.sp,
                        color: DColors.warning,
                      ),
                    ),
                    SizedBox(
                      width: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }

    // Add "Create New Department" option
    items.add(
      DropdownMenuItem<String>(
        value: 'add_new_department',
        child: Row(
          children: [
            Icon(Icons.add, size: 16.sp, color: DColors.primary),
            const SizedBox(width: 8),
            Text(
              "${AppLocalizations.of(context)?.createNewDepartment}",
              style: TextStyle(fontSize: 12.sp, color: DColors.primary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );

    return items;
  }

  // Designation Dropdown (unchanged design)
  // plystore get
  Widget DesignationDropdown(DeptDesigProvider deptDesigProvider, String label, {bool? isRequired}) {
    // Validate that the selected value exists in the list
    String? validatedValue = deptDesigProvider.selectedDesignation;

    if (validatedValue != null && deptDesigProvider.selectAllDesignation != null) {
      final matchCount = deptDesigProvider.selectAllDesignation!.where((item) => item == validatedValue).length;

      if (matchCount != 1) {
        validatedValue = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          deptDesigProvider.setSelectedDesignation(null);
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: DColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired == true) ...[
              SizedBox(width: 2),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Color(0xFFC90033),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          isDense: false,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0x66004368)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Colors.blue),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Color(0xFFC90033)),
            ),
          ),
          value: validatedValue,
          onChanged: (value) {
            deptDesigProvider.setSelectedDesignation(value!);
          },
          hint: Text(
            "${AppLocalizations.of(context)?.pleaseSelectADesignation}",
            style: TextStyle(fontSize: 12.sp, color: DColors.grey, fontWeight: FontWeight.w500),
          ),
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
          items: deptDesigProvider.selectAllDesignation?.map((designation) {
            return DropdownMenuItem<String>(
              value: designation,
              child: Text(
                designation,
                style: TextStyle(fontSize: 12.sp, color: DColors.fBlack, fontWeight: FontWeight.normal),
              ),
            );
          }).toList(),
          validator: (value) => value == null ? AppLocalizations.of(context)?.pleaseSelectADesignation : null,
        ),
      ],
    );
  }

  /*Widget DesignationDropdown(
    DeptDesigProvider? deptDesigProvider,
    String? label, {
    bool? isRequired = false,
  }) {
    // Safety checks
    if (deptDesigProvider == null) {
      return const SizedBox.shrink();
    }

    final safeLabel = label ?? 'Designation';
    final designations = deptDesigProvider.selectAllDesignation ?? [];

    // Validate that the selected value exists in the list
    String? validatedValue = _getValidDesignationValue(
      deptDesigProvider,
      designations,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              safeLabel,
              style: TextStyle(
                fontSize: 14.sp,
                color: DColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired == true) ...[
              const SizedBox(width: 2),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: const Color(0xFFC90033),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          isDense: false,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0x66004368)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Colors.blue),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFC90033)),
            ),
          ),
          value: validatedValue,
          onChanged: designations.isEmpty
              ? null
              : (value) {
                  try {
                    if (value != null) {
                      deptDesigProvider.setSelectedDesignation(value);
                      if (mounted) {
                        setState(() {});
                      }
                    }
                  } catch (e) {
                    debugPrint('Designation dropdown error: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Error selecting designation'),
                        ),
                      );
                    }
                  }
                },
          hint: Text(
            AppLocalizations.of(context)?.pleaseSelectADesignation ?? 'Please select a designation',
            style: TextStyle(
              fontSize: 12.sp,
              color: DColors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
          items: designations.isEmpty
              ? []
              : designations.map((designation) {
                  return DropdownMenuItem<String>(
                    value: designation,
                    child: Text(
                      designation ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: DColors.fBlack,
                        fontWeight: FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  );
                }).toList(),
          validator: (value) {
            if (isRequired != true) return null;
            if (value == null || value.isEmpty) {
              return AppLocalizations.of(context)?.pleaseSelectADesignation ?? 'Please select a designation';
            }
            return null;
          },
        ),
      ],
    );
  }*/

// Helper method to validate designation value
  String? _getValidDesignationValue(
      DeptDesigProvider provider,
      List<String?> designations,
      ) {
    final selected = provider.selectedDesignation;
    if (selected == null || designations.isEmpty) return null;

    // Count occurrences to ensure uniqueness
    final matchCount = designations.where((item) => item == selected).length;

    if (matchCount == 1 && designations.contains(selected)) {
      return selected;
    }

    // Reset if invalid or duplicate
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.setSelectedDesignation(null);
    });
    return null;
  }

// Designation Dropdown (unchanged design)
//   Widget DesignationDropdown(
//       DeptDesigProvider deptDesigProvider,
//       String label,{bool? isRequired}
//       ) {
//
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 14.sp,
//                 color: DColors.primary,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             if (isRequired == true) ...[
//               SizedBox(width: 2),
//               Text(
//                 '*',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   color: Color(0xFFC90033),
//                   fontWeight: FontWeight.bold,
//                 ),
//
//               ),
//             ],
//           ],
//         ),
//         const SizedBox(height: 5),
//         DropdownButtonFormField<String>(
//           isDense: false,
//           decoration: InputDecoration(
//             floatingLabelBehavior: FloatingLabelBehavior.never,
//             labelStyle: TextStyle(
//               fontSize: 12.sp,
//               color: Colors.black.withOpacity(0.6),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 10,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(9),
//               borderSide: BorderSide(color: Colors.grey.shade400),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(9),
//               borderSide: const BorderSide(color: Color(0x66004368)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(9),
//               borderSide: const BorderSide(color: Colors.blue),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(9),
//               borderSide: BorderSide(color: Color(0xFFC90033)),
//             ),
//           ),
//           value: deptDesigProvider.selectedDesignation,
//           onChanged: (value) {
//             deptDesigProvider.setSelectedDesignation(value!);
//           },
//           hint: Text(
//             "Please select a designation",
//             style: TextStyle(
//                 fontSize: 12.sp,
//                 color: DColors.grey,
//                 fontWeight: FontWeight.w500),
//           ),
//           style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
//           items: deptDesigProvider.selectAllDesignation?.map((designation) {
//             return DropdownMenuItem<String>(
//               value: designation,
//               child: Text(
//                 designation,
//                 style: TextStyle(
//                     fontSize: 12.sp,
//                     color: DColors.fBlack,
//                     fontWeight: FontWeight.normal),
//               ),
//             );
//           }).toList(),
//           validator: (value) =>
//           value == null ? 'Please select a designation' : null,
//         ),
//       ],
//     );
//   }

  Future<void> _showAddDepartmentDialog(DeptDesigProvider provider, {String? department}) async {
    final departmentController = TextEditingController();
    final designationController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    List<String> designations = [];
    bool isLoading = false;
    if (department != null) {
      departmentController.text = department;
      designations = provider.deptDesignationRow!.designations?[department] ?? [];
    }

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent accidental dismissal
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 24.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: double.maxFinite,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                  maxWidth: 500.w, // Maximum width for larger screens
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: DColors.primary.withOpacity(0.1),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              department == null
                                  ? '${AppLocalizations.of(context)?.createNewDp}'
                                  : "${AppLocalizations.of(context)?.updateDp}",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: DColors.primary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.close,
                              color: Colors.grey[600],
                              size: 20.sp,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content
                    Flexible(
                      child: Form(
                        key: formKey,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(20.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppLocalizations.of(context)?.departmentName}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: departmentController,
                                enabled: !isLoading,
                                style: TextStyle(fontSize: 12.sp),
                                textCapitalization: TextCapitalization.words,
                                decoration: _inputDecoration(
                                  '${AppLocalizations.of(context)?.departmentName}',
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return '${AppLocalizations.of(context)?.departmentNameIsRequired}';
                                  }
                                  if (value.trim().length < 2) {
                                    return '${AppLocalizations.of(context)?.departmentNameMustBeAtLeast2Characters}';
                                  }
                                  return null;
                                },
                              ),

                              SizedBox(height: 24.h),

                              Text(
                                '${AppLocalizations.of(context)?.addDesignation}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),

                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: designationController,
                                      enabled: !isLoading,
                                      textCapitalization: TextCapitalization.words,
                                      decoration: _inputDecoration(
                                        '${AppLocalizations.of(context)?.enterDesignationTitle}',
                                      ),
                                      onFieldSubmitted: (value) => _addDesignation(
                                        designationController,
                                        designations,
                                        setState,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  ElevatedButton.icon(
                                    onPressed: isLoading
                                        ? null
                                        : () => _addDesignation(
                                      designationController,
                                      designations,
                                      setState,
                                    ),
                                    icon: Icon(Icons.add, size: 16.sp),
                                    label: Text(
                                      '${AppLocalizations.of(context)?.add}',
                                      style: TextStyle(fontSize: 12.sp),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: DColors.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 12.h,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 16.h),

                              // Added Designations List
                              if (designations.isNotEmpty) ...[
                                Row(
                                  children: [
                                    Text(
                                      '${AppLocalizations.of(context)?.addedDesignations} (${designations.length})',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: DColors.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton.icon(
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                        setState(() {
                                          designations.clear();
                                        });
                                      },
                                      icon: Icon(Icons.clear_all, size: 14.sp),
                                      label: Text(
                                        '${AppLocalizations.of(context)?.clearAll}',
                                        style: TextStyle(fontSize: 12.sp),
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: DColors.warning,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Container(
                                  constraints: BoxConstraints(
                                    maxHeight: 200.h,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: designations.length,
                                    separatorBuilder: (context, index) => Divider(
                                      height: 1,
                                      color: Colors.grey[200],
                                    ),
                                    itemBuilder: (context, index) {
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 4.h,
                                        ),
                                        leading: CircleAvatar(
                                          radius: 12.r,
                                          backgroundColor: DColors.primary.withOpacity(0.1),
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              color: DColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          designations[index],
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        trailing: IconButton(
                                          icon: Icon(
                                            Icons.delete_outline,
                                            size: 18.sp,
                                            color: DColors.primary,
                                          ),
                                          onPressed: isLoading
                                              ? null
                                              : () {
                                            setState(() {
                                              designations.removeAt(index);
                                            });
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(20.w),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.work_off_outlined,
                                        size: 32.sp,
                                        color: Colors.grey[400],
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        '${AppLocalizations.of(context)?.noDesignationsAddedYet}',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '${AppLocalizations.of(context)?.addAtLeastOneDesignationToCreateDepartment}',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: Colors.grey[500],
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Actions
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: DColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                disabledBackgroundColor: Colors.grey.shade300,
                              ),
                              child: Text(
                                '${AppLocalizations.of(context)?.cancel}',
                                style: TextStyle(
                                  color: isLoading ? Colors.grey : DColors.primary,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading || !_canCreate(departmentController.text, designations)
                                  ? null
                                  : () async {
                                if (formKey.currentState!.validate()) {
                                  setState(() {
                                    isLoading = true;
                                  });

                                  if (department == null) {
                                    try {
                                      await provider.addNewDepartmentWithDesignations(
                                        departmentController.text.trim(),
                                        designations,
                                      );
                                      Navigator.of(context).pop();
                                      // Show success message
                                      DSnackBar.successSnackBar(
                                          title:
                                          "'${AppLocalizations.of(context)?.departmentCreatedSuccessfully}!'");
                                      if (mounted) {
                                        setState(() {});
                                      }
                                    } catch (e) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                      DSnackBar.errorSnackBar(
                                          title: '${AppLocalizations.of(context)?.failedToCreateDepartment}');
                                    }
                                  } else {
                                    try {
                                      await provider.updateDepartmentWithDesignations(
                                        department,
                                        departmentController.text.trim(),
                                        designations,
                                      );
                                      Navigator.of(context).pop();
                                      // Show success message
                                      DSnackBar.successSnackBar(
                                          title:
                                          "${AppLocalizations.of(context)?.departmentUpdatedSuccessfully}!");
                                      if (mounted) {
                                        setState(() {});
                                      }
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() {
                                        isLoading = false;
                                      });
                                      DSnackBar.errorSnackBar(
                                          title: '${AppLocalizations.of(context)?.failedToUpdateDepartment}');
                                    }
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: DColors.primary,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8), side: BorderSide(color: DColors.primary)),
                              ),
                              child: isLoading
                                  ? CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              )
                                  : Text(
                                department == null
                                    ? '${AppLocalizations.of(context)?.createDepartment}'
                                    : '${AppLocalizations.of(context)?.updateDepartment}',
                                style:
                                TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: DColors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // child: Row(
                      //   children: [
                      //     Expanded(
                      //       child: OutlinedButton(
                      //         onPressed: isLoading
                      //             ? null
                      //             : () => Navigator.of(context).pop(),
                      //         style: OutlinedButton.styleFrom(
                      //           side: BorderSide(color: DColors.primary!),
                      //           shape: RoundedRectangleBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //           ),
                      //           padding: EdgeInsets.symmetric(vertical: 12.h),
                      //         ),
                      //         child: Text(
                      //           'Cancel',
                      //           style: TextStyle(
                      //             color: DColors.primary,
                      //             fontSize: 14.sp,
                      //             fontWeight: FontWeight.w500,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //     SizedBox(width: 12.w),
                      //     Expanded(
                      //       child: ElevatedButton(
                      //         onPressed: isLoading || !_canCreate(departmentController.text, designations)
                      //             ? null
                      //             : () async {
                      //           if (formKey.currentState!.validate()) {
                      //             setState(() {
                      //               isLoading = true;
                      //             });
                      //
                      //             try {
                      //               await provider.addNewDepartmentWithDesignations(
                      //                 departmentController.text.trim(),
                      //                 designations,
                      //               );
                      //               Navigator.of(context).pop();
                      //               // Show success message
                      //               DSnackBar.successSnackBar(title: "'Department created successfully!'");
                      //             } catch (e) {
                      //               setState(() {
                      //                 isLoading = false;
                      //               });
                      //               // Show error message
                      //               ScaffoldMessenger.of(context).showSnackBar(
                      //                 SnackBar(
                      //                   content: Text('Failed to create department: $e'),
                      //                   backgroundColor: Colors.red,
                      //                 ),
                      //               );
                      //             }
                      //           }
                      //         },
                      //         style: ElevatedButton.styleFrom(
                      //           backgroundColor: DColors.primary,
                      //           foregroundColor: Colors.white,
                      //           shape: RoundedRectangleBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //           ),
                      //           padding: EdgeInsets.symmetric(vertical: 12.h),
                      //         ),
                      //         child: isLoading
                      //             ? Row(
                      //           mainAxisAlignment: MainAxisAlignment.center,
                      //           children: [
                      //             SizedBox(
                      //               width: 16.w,
                      //               height: 16.h,
                      //               child: CircularProgressIndicator(
                      //                 strokeWidth: 2,
                      //                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      //               ),
                      //             ),
                      //             SizedBox(width: 8.w),
                      //             Text(
                      //               'Creating...',
                      //               style: TextStyle(
                      //                 fontSize: 14.sp,
                      //                 fontWeight: FontWeight.w500,
                      //                 color: DColors.white
                      //               ),
                      //             ),
                      //           ],
                      //         )
                      //             : Text(
                      //           'Create Department',
                      //           style: TextStyle(
                      //             fontSize: 14.sp,
                      //             fontWeight: FontWeight.w500,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _addDesignation(
      TextEditingController controller,
      List<String> designations,
      StateSetter setState,
      ) {
    final designation = controller.text.trim();
    if (designation.isNotEmpty && !designations.contains(designation)) {
      setState(() {
        designations.add(designation);
        controller.clear();
      });
    } else if (designations.contains(designation)) {
      // Show duplicate warning
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.thisDesignationAlreadyExists}');
    }
  }

  bool _canCreate(String departmentName, List<String> designations) {
    return departmentName.trim().isNotEmpty && designations.isNotEmpty;
  }

  /// Extracted input decoration for reuse
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12.sp,
        color: DColors.grey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0x66004368)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Colors.blue),
      ),
    );
  }

  Future<void> _showDeleteDepartmentDialog(DeptDesigProvider provider, String department) async {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        bool loadingNow = false;
        return StatefulBuilder(
          builder: (context, DSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Avatar with question mark
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade50,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          DIcons.sure,
                          height: 50.sp,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title text
                    Text(
                      '${AppLocalizations.of(context)?.areYouSure}?',
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                        fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                        color: DColors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description text
                    Text(
                      '${AppLocalizations.of(context)?.areYouSureYouWantToDelete} $department ${AppLocalizations.of(context)?.department}?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                        fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
                        color: DColors.black.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Delete button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              DSetState(() {
                                loadingNow = true;
                              });
                              await provider.deleteDepartment(department);

                              await Future.delayed(Duration(seconds: 1));
                              DSetState(() {
                                loadingNow = false;
                              });

                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(width: 1, color: DColors.primary),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ).copyWith(
                              side: MaterialStateProperty.all(
                                BorderSide(width: 1, color: DColors.primary),
                              ),
                            ),
                            child: loadingNow
                                ? CircularProgressIndicator(
                              color: DColors.white,
                            )
                                : Text('${AppLocalizations.of(context)?.remove}'),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              foregroundColor: DColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(AppLocalizations.of(context)!.cancel),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget EmployeeTypeDropdown(
      AddEmployeeProvider addemployeeProvider,
      String label,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          isDense: false,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0x66004368)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Colors.blue),
            ),
          ),
          value: addemployeeProvider.employeeType,
          onChanged: (value) {
            addemployeeProvider.setEmployeeType(value!);
          },
          hint: Text(
            "${AppLocalizations.of(context)?.pleaseSelectAType}",
            style: TextStyle(fontSize: 12.sp, color: DColors.grey, fontWeight: FontWeight.w500),
          ),
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
          items: addemployeeProvider.employeeTypes.map((employeetype) {
            return DropdownMenuItem<String>(
              value: employeetype,
              child: Text(
                getEmployeeType(context, employeetype),
                style: TextStyle(fontSize: 12.sp, color: DColors.fBlack, fontWeight: FontWeight.normal),
              ),
            );
          }).toList(),
          validator: (value) => value == null ? '${AppLocalizations.of(context)?.pleaseSelectAType}' : null,
        ),
      ],
    );
  }

  String getEmployeeType(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case 'Full-Time':
        return loc.fullTime;
      case 'Part-Time':
        return loc.partTime;
      case 'Contractual':
        return loc.contractual;
      case 'Intern':
        return loc.intern;
      default:
        return type;
    }
  }

  Widget DeviceMultiSelectDropdown(AddEmployeeProvider addemployeeProvider, String label, BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        StatefulBuilder(
          builder: (context, setState) {
            return InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return StatefulBuilder(
                      builder: (context, innerSetState) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "${AppLocalizations.of(context)?.selectDevices}",
                                  style: TextStyle(fontSize: 16.sp, color: DColors.popUpBody),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.refresh, color: DColors.popUpBody),
                                tooltip: "${AppLocalizations.of(context)?.refreshDeviceList}",
                                onPressed: () async {
                                  await RefreshDeviceList(addemployeeProvider);
                                  innerSetState(() {}); // update dialog UI
                                },
                              ),
                            ],
                          ),
                          content: SizedBox(
                            width: double.maxFinite,
                            child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: addemployeeProvider.allDeviceList.length,
                                // itemBuilder: (context, index) {
                                //   final device = addemployeeProvider.allDeviceList[index];
                                //   final isSelected = addemployeeProvider.selectedDeviceList.contains(device);
                                //
                                //   return CheckboxListTile(
                                //     value: isSelected,
                                //     onChanged: (bool? selected) {
                                //       innerSetState(() {
                                //         if (selected == true) {
                                //           addemployeeProvider.addCurrentDevice(device);
                                //         } else {
                                //           addemployeeProvider.RemoveCurrentDevice(device);
                                //         }
                                //       });
                                //       setState(() {}); // Update UI outside dialog
                                //     },
                                //     title: Text(device.last,style: TextStyle(fontSize: 14.sp,color: DColors.popUpBody),),
                                //
                                //   );
                                // },
                                itemBuilder: (context, index) {
                                  final device = addemployeeProvider.allDeviceList[index]; // ["adminMacId","Name"]
                                  final isSelected = addemployeeProvider.selectedDeviceList.contains(device);

                                  // Lock when editing (widget.employee != null) AND this row is the admin device
                                  final bool adminLocked =
                                      (widget.employee != null) && (device[0] == FaceLocalData.adminMacId);

                                  return CheckboxListTile(
                                    value: isSelected,
                                    // Disable toggling if locked by passing null
                                    onChanged: adminLocked
                                        ? null
                                        : (bool? selected) {
                                      innerSetState(() {
                                        if (selected == true) {
                                          addemployeeProvider.addCurrentDevice(device);
                                        } else {
                                          addemployeeProvider.RemoveCurrentDevice(device);
                                        }
                                      });
                                      setState(() {}); // Update outside UI too
                                    },
                                    // title: Text(
                                    //   device[1],
                                    //   style: TextStyle(
                                    //       fontSize: 14.sp,
                                    //       color: DColors.popUpBody),
                                    // ),
                                    title: FutureBuilder<String?>(
                                      future: DeviceDatabase()
                                          .getAdditionalNameByMacId(device[0]), // Assuming device[0] is macAddress
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState == ConnectionState.waiting) {
                                          return Text(
                                            "${AppLocalizations.of(context)?.loading}...", // Loading state
                                            style: TextStyle(fontSize: 14.sp, color: DColors.popUpBody),
                                          );
                                        }

                                        if (snapshot.hasError) {
                                          return Text(
                                            device[1], // Error state
                                            style: TextStyle(fontSize: 14.sp, color: DColors.popUpBody),
                                          );
                                        }

                                        // If the Future completes successfully
                                        String additionalName =
                                            snapshot.data ?? device[1]; // Default to "No additional name" if null
                                        return Text(
                                          additionalName,
                                          style: TextStyle(fontSize: 14.sp, color: DColors.popUpBody),
                                        );
                                      },
                                    ),

                                    secondary: adminLocked
                                        ? const Icon(
                                      Icons.lock,
                                      color: DColors.primary,
                                    )
                                        : null,
                                  );
                                }),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("${AppLocalizations.of(context)?.done}"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
              child: SizedBox(
                width: double.infinity,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0x66004368)),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    addemployeeProvider.selectedDeviceList.isEmpty
                        ? "${AppLocalizations.of(context)?.pleaseSelectDevices}"
                        : addemployeeProvider.selectedDeviceList.map((d) => d[1]).join(', '),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: addemployeeProvider.selectedDeviceList.isEmpty ? DColors.grey : DColors.fBlack,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget ImagePrecisionDropdown({
    required BuildContext context,
    required String label,
    required String? value,
    required Function(String?) onChanged,
  }) {
    final Map<String, String> localizedOptions = {
      "Normal": AppLocalizations.of(context)!.normal,
      "Precise": AppLocalizations.of(context)!.preC,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          value: value, // keeps English value
          onChanged: onChanged,
          hint: Text(
            AppLocalizations.of(context)!.selectImagePrecision,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey),
          ),
          style: TextStyle(fontSize: 12.sp, color: Colors.black),
          items: localizedOptions.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key, // internal English value
              child: Text(entry.value), // localized display
            );
          }).toList(),
          validator: (v) => v == null ? AppLocalizations.of(context)!.pleaseSelectPrecision : null,
        ),
      ],
    );
  }

  // Widget ImagePrecisionDropdown({
  //   required String label,
  //   required String? value,
  //   required Function(String?) onChanged,
  // }) {
  //   final List<String> options = ["Normal", "Precise"];
  //
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         label,
  //         style: TextStyle(
  //           fontSize: 14.sp,
  //           color: DColors.primary,
  //           // replace with DColors.primary if you use it
  //           fontWeight: FontWeight.w500,
  //         ),
  //       ),
  //       const SizedBox(height: 5),
  //       DropdownButtonFormField<String>(
  //         isDense: false,
  //         decoration: InputDecoration(
  //           floatingLabelBehavior: FloatingLabelBehavior.never,
  //           filled: true,
  //           fillColor: Colors.white,
  //           contentPadding: const EdgeInsets.symmetric(horizontal: 10),
  //           border: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(9),
  //             borderSide: BorderSide(color: Colors.grey.shade400),
  //           ),
  //           enabledBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(9),
  //             borderSide: const BorderSide(color: Color(0x66004368)),
  //           ),
  //           focusedBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(9),
  //             borderSide: const BorderSide(color: Colors.blue),
  //           ),
  //         ),
  //         value: value,
  //         onChanged: onChanged,
  //         hint: Text(
  //           "${AppLocalizations.of(context)?.selectImagePrecision}",
  //           style: TextStyle(fontSize: 12.sp, color: Colors.grey),
  //         ),
  //         style: TextStyle(fontSize: 12.sp, color: Colors.black),
  //         items: options.map((opt) {
  //           return DropdownMenuItem<String>(
  //             value: opt,
  //             child: Text(opt, style: TextStyle(fontSize: 12.sp)),
  //           );
  //         }).toList(),
  //         validator: (v) => v == null ? "${AppLocalizations.of(context)?.pleaseSelectPrecision}" : null,
  //       ),
  //     ],
  //   );
  // }

  Future<void> RefreshDeviceList(AddEmployeeProvider addEmployeeProvider) async {
    final dProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    if (FaceLocalData.employeeAdminEmail.isNotEmpty) {
      print('Admin email from employee : ${FaceLocalData.employeeAdminEmail}');
      await dProvider.getAllDevicesFromApi(FaceLocalData.adminMacId, adminEmail: FaceLocalData.employeeAdminEmail);
    } else {
      print("Admin email from employee : Not found");
      await dProvider.getAllDevicesFromApi(FaceLocalData.adminMacId, adminEmail: LocalData.userEmail);
    }
    if (widget.employee != null) {
      List<dynamic> listOfDeviceMacTemp = jsonDecode(widget.employee!.listOfDevices!);
      List<List<String>> ListOfDevices =
      listOfDeviceMacTemp.map((e) => (e as List).map((i) => i.toString()).toList()).toList();
      List<List<String>> totalList = List<List<String>>.from(ListOfDevices);
      for (var device in dProvider.deviceList) {
        if (!checkThisMacIdPresentInListOfDevices(device.macAddress!, ListOfDevices)) {
          List<String> temp = [];
          temp.add(device.macAddress!);
          temp.add(device.deviceName ?? "no name");
          totalList.add(temp);
        }
      }
      // Decode

      addEmployeeProvider.setCurrentDeviceList(ListOfDevices);
      addEmployeeProvider.setAllDeviceList(totalList);
    } else {
      List<List<String>> totalList = [];

      for (var device in dProvider.deviceList) {
        List<String> temp = [];
        temp.add(device.macAddress!);
        temp.add(device.deviceName ?? "no name");
        totalList.add(temp);
      }
      addEmployeeProvider.setCurrentDeviceList([]);
      addEmployeeProvider.setAllDeviceList(totalList);
    }
  }

  int getstartEmployeeId(EmployeeProvider employeeProvider) {
    String first = LocalData.userId;
    String second = generateFourDigitNumber().toString();

    int max = -1;
    int startid = 0;
    bool found = false;
    if (employeeProvider.profiles.isNotEmpty) {
      for (var employee in employeeProvider.profiles) {
        String last = employee.employeeId.substring(5);
        // print('llast: $last');
        if (max < int.parse(last)) {
          max = int.parse(last);
        }
        if (employee.employeeId.substring(0, 5) == first) {
          found = true;
        }
      }
    }
    if (!found) {
      startid = int.parse("$first$second");
      print('first : $first and second : $second startId : $startid');
    } else {
      max++;
      startid = int.parse("$first${max.toString()}");
    }

    // print('first : $first and second : $second startId : $startid');
    return startid;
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
    return 100 + random.nextInt(900); // Generates a number between 1000 and 9999
  }

  Widget buildPhoneNumberFieldWithCountryPicker({
    required String label,
    required TextEditingController controller,
    required TextEditingController countryCodeController,
    required BuildContext context,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: DColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: () {
                    showCountryPicker(
                      context: context,
                      showPhoneCode: true,
                      onSelect: (Country country) {
                        countryCodeController.text = "+${country.phoneCode}";
                        setState(() {});
                      },
                    );
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: const Color(0x66004368)),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          countryCodeController.text.isNotEmpty ? countryCodeController.text : '+880',
                          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 7,
                child: TextFormField(
                  style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                  maxLength: 11,
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    // ⬅️ allow only numbers
                  ],
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '${AppLocalizations.of(context)?.contactNumber}',
                    hintStyle: TextStyle(fontSize: 12.sp, color: DColors.grey),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: BorderSide(color: Colors.grey.shade400),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: Color(0x66004368)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: BorderSide(color: DColors.primary),
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty && (value.length < 6 || value.length > 15)) {
                      return "${AppLocalizations.of(context)?.enterAValidPhoneNumber}";
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String capitalizeFirstLetter(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1).toLowerCase();
  }

  File? getTheImage(List<File>? image) {
    if (image == null) {
      return null;
    } else if (image != null && image?.length == 4) {
      return image[2];
    } else if (image != null && image?.length == 2) {
      return image[0];
    }
  }

  Future<DateTime?> datePicker(DateTime datetime) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: datetime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    return newDate;
  }

  String formatDate(DateTime selectedDate) {
    return "${selectedDate.day.toString().padLeft(2, '0')} ${getMonthName(selectedDate.month)} ${selectedDate.year}";
  }

  String getMonthName(int month) {
    switch (month) {
      case 1:
        return AppLocalizations.of(context)!.january;
      case 2:
        return AppLocalizations.of(context)!.february;
      case 3:
        return AppLocalizations.of(context)!.march;
      case 4:
        return AppLocalizations.of(context)!.april;
      case 5:
        return AppLocalizations.of(context)!.may;
      case 6:
        return AppLocalizations.of(context)!.june;
      case 7:
        return AppLocalizations.of(context)!.july;
      case 8:
        return AppLocalizations.of(context)!.august;
      case 9:
        return AppLocalizations.of(context)!.september;
      case 10:
        return AppLocalizations.of(context)!.october;
      case 11:
        return AppLocalizations.of(context)!.november;
      case 12:
        return AppLocalizations.of(context)!.december;
      default:
        return '';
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

// Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,
//     {required bool fromAdminNavigation, required String macId}) async {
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
//     await databaseHelper.insertOrUpdateRule(rulesModel.toMap(), macId: macId);
//   }
//
//   // print('before : ${decoded['holidays']}');
//   final holidays = jsonDecode(decoded['holidays'] ?? "[]");
//   final generalDays = jsonDecode(decoded['generalDays'] ?? "[]");
//   final replaceDays = jsonDecode(decoded['replaceDays'] ?? "[]");
//   final punchDocuments = jsonDecode(decoded['punchDocuments'] ?? "[]");
//   final latePunchDocuments = jsonDecode(decoded['latePunchDocuments'] ?? "[]");
//   final timeTables = jsonDecode(decoded['timeTables'] ?? "[]");
//   final maternity_leaves = jsonDecode(decoded['m_leaves'] ?? "[]");
//   final marriage_leaves = jsonDecode(decoded['mar_leaves'] ?? "[]");
//   final paternity_leaves = jsonDecode(decoded['p_leaves'] ?? "[]");
//   final sick_leaves = jsonDecode(decoded['s_leaves'] ?? "[]");
//   final casual_leaves = jsonDecode(decoded['c_leaves'] ?? "[]");
//   final earn_leaves = jsonDecode(decoded['e_leaves'] ?? "[]");
//   final without_leaves = jsonDecode(decoded['w_leaves'] ?? "[]");
//   final rest_leaves = jsonDecode(decoded['r_leaves'] ?? "[]");
//   final others_leaves = jsonDecode(decoded['o_leaves'] ?? "[]");
//
//   // print('holidays : ${holidays.runtimeType}');
//
//   // Insert holidays
//   if (holidays != null) {
//     await databaseHelper.deleteHolidays(empId, macId: macId);
//     for (var date in holidays) {
//       // print("for loop ${date.runtimeType}");
//
//       await databaseHelper.insertHoliday(empId, date, macId: macId);
//     }
//   }
//
//   // Insert general days
//   if (generalDays != null) {
//     await databaseHelper.deleteGeneralDay(empId, macId: macId);
//     for (var date in generalDays) {
//       await databaseHelper.insertGeneralDay(empId, date, macId: macId);
//     }
//   }
//
//   // Insert replace days
//   // print('replaceDays : $replaceDays');
//   if (replaceDays != null) {
//     // print('notNull');
//     for (var temp in replaceDays) {
//       // print('temp: $temp type :${temp.runtimeType}');
//       Map<String, dynamic> now = {};
//       if (temp.length <= 25) {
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
//       );
//     }
//   }
//
//   // print('punchDocuments prev : $punchDocuments');
//
//   if (punchDocuments != null) {
//     for (var data in punchDocuments) {
//       // print('rawData : $data');
//       Map<String, dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//       await databaseHelper.insertOrUpdatePunchDocument(
//           nowData['empId'], nowData['date'], nowData['image_path'], nowData['CutSalary'],
//           macId: macId);
//     }
//   }
//
//   // print("latePunchDocuments : $latePunchDocuments");
//   if (latePunchDocuments != null) {
//     for (var data in latePunchDocuments) {
//       Map<String, dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//       await databaseHelper.insertOrUpdateLatePunchDocument(nowData, macId: macId);
//     }
//   }
//
//   if (timeTables != null) {
//     await databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(), macId: macId);
//     for (var data in timeTables) {
//       Map<String, dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//
//       await databaseHelper.insertOrUpdateSpecialOne(nowData, macId: macId);
//     }
//   }
//
//   // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}
//
//   if (maternity_leaves != null) {
//     for (var data in maternity_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.insertMaternalLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (marriage_leaves != null) {
//     for (var data in marriage_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.insertMarriageLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (paternity_leaves != null) {
//     for (var data in paternity_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.insertPaternalLeaveDay(empId, now['date'], macId: macId);
//     }
//   }
//
//   if (sick_leaves != null) {
//     for (var data in sick_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.createOrUpdateSickLeaveDay(
//           empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//           macId: macId);
//     }
//   }
//
//   if (casual_leaves != null) {
//     for (var data in casual_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       try {
//         await databaseHelper.createOrUpdateCasualLeaveDay(
//             empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//             macId: macId);
//       } catch (e) {
//         print("inserting casual leave error : $e");
//       }
//     }
//   }
//
//   if (earn_leaves != null) {
//     for (var data in earn_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.createOrUpdateEarnedLeaveDay(
//           empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//           macId: macId);
//     }
//   }
//
//   // print("withoutLeaves  : $without_leaves");
//   if (without_leaves != null) {
//     for (var data in without_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.createOrUpdateWithoutPayLeaveDay(
//           empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//           macId: macId);
//     }
//   }
//   // print("rest leaves  : $rest_leaves");
//
//   if (rest_leaves != null) {
//     for (var data in rest_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.createOrUpdateRestLeaveDay(
//           empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//           macId: macId);
//     }
//   }
//
//   if (others_leaves != null) {
//     for (var data in others_leaves) {
//       Map<String, dynamic> now = jsonDecode(data);
//
//       await databaseHelper.createOrUpdateOtherLeaveDay(
//           empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
//           macId: macId);
//     }
//   }
//   // print('complete punch works;00');
// }
}
