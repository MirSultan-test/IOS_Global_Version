import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../database/facedatabasehelper.dart';
import '../models/employee.dart';
import '../provider/employee_payperiod_and_rule_provider.dart';
import '../provider/employee_provider.dart';
import '../services/admin_login_service.dart';

class MyShiftWidget extends StatefulWidget {
  EmployeePayperiodAndRuleProvider? employeePayperiodAndRuleProvider;
  Employee employee;

  MyShiftWidget(
      {Key? key, this.employeePayperiodAndRuleProvider, required this.employee})
      : super(key: key);

  @override
  _MyShiftWidgetState createState() => _MyShiftWidgetState();
}

class _MyShiftWidgetState extends State<MyShiftWidget> {
  String? selectedShift;
  final adminApiService = AdminLoginService();
  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    selectedShift =
        widget.employeePayperiodAndRuleProvider?.empPayPeriodMap?["shift"] ?? "Morning";
  }

  @override
  Widget build(BuildContext context) {
    final employeeProvider =
    Provider.of<EmployeeProvider>(context, listen: false);
    return DropdownButton<String>(
      value: selectedShift,
      onChanged: (String? newValue) async {
        if (newValue != null) {
          setState(() {
            isLoading = true;
            selectedShift = newValue;
          });
          final oldMap =
              widget.employeePayperiodAndRuleProvider?.empPayPeriodMap;
          if (oldMap != null) {
            final newMap = Map<String, dynamic>.from(oldMap);

            newMap["shift"] = newValue;
            print("here");
            widget.employeePayperiodAndRuleProvider?.setEmpPayPeriodMap(newMap);
            if (newMap['employeeId'] == 999) {
              print("here1");
              newMap['employeeId'] = widget.employee.employeeId.toString();
            }
            await databaseHelper.insertOrUpdateEmployee(newMap, macId: FaceLocalData.adminMacId);
            print("here2");

            final updatedEmployee = Employee(
              id: widget.employee.id,
              name: widget.employee.name,
              employeeId: widget.employee.employeeId,
              designation: widget.employee.designation,
              address: widget.employee.address,
              contactEmail: widget.employee.contactEmail,
              contactNumber: widget.employee.contactNumber,
              deviceName: widget.employee.deviceName,
              salary: 0.0,
              startTime: widget.employee.startTime,
              startDate: widget.employee.startDate,
              overtimeRate: 0.0,
              embedding: widget.employee.embedding,
              imageFile: widget.employee.imageFile,
              macAddress: widget.employee.macAddress,
              employeeType: widget.employee.employeeType,
              allowedAttendanceModes: widget.employee.allowedAttendanceModes,
              allowedAttendanceActions:
              widget.employee.allowedAttendanceActions,
              visibleDataTypes: widget.employee.visibleDataTypes,
              addedBy: widget.employee.addedBy,
              payPeriod: jsonEncode(newMap),
              salaryRules: widget.employee.salaryRules,
              department: widget.employee.department,
              isLeader: widget.employee.isLeader,
              listOfDevices: widget.employee.listOfDevices,
            );

            // Update employee in database
            await employeeProvider.updateEmployee(updatedEmployee);
            print("here3");

            setState(() {
              isLoading = false;
            });
          }
        }
      },
      items: <String>['Morning', 'Evening', 'Night'].map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            getLocal(context, value),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
          ),
        );
      }).toList(),
      underline: SizedBox(),
      isDense: false,
    );
  }

  String getLocal(BuildContext context, String value) {
    switch (value) {
      case "Morning":
        return "${AppLocalizations
            .of(context)
            ?.morning}";
        break;
      case "Evening":
        return "${AppLocalizations
            .of(context)
            ?.evening}";
        break;
      case "Night":
        return "${AppLocalizations
            .of(context)
            ?.night}";
        break;
      default:
        {
          return "${AppLocalizations
              .of(context)
              ?.morning}";
        }
    }
  }
}
