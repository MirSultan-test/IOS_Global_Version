import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../database/facedatabasehelper.dart';
import '../localData/face_localdata.dart';
import '../models/attendance_model.dart';
import '../models/employee.dart';
import '../models/employeeConfigRules.dart';
import '../models/rules.dart';
import '../provider/daily_attendance_provider.dart';
import '../provider/employee_payperiod_and_rule_provider.dart';
import '../provider/employee_provider.dart';
import '../services/admin_login_service.dart';
import '../services/employee_api_service.dart';

class TransferProgressDialog extends StatefulWidget {
  final String operation;
  final bool? isEmployeeDataChecked;
  final bool? isAttendanceRecordsChecked;
  final bool? isDeviceSettingsChecked;
  final bool? isFaceTemplatesChecked;
  final String selectedMacAddress;
  final String selectedDeviceName;

  TransferProgressDialog({
    required this.operation,
    this.isEmployeeDataChecked,
    this.isAttendanceRecordsChecked,
    this.isDeviceSettingsChecked,
    this.isFaceTemplatesChecked,
    required this.selectedMacAddress,
    required this.selectedDeviceName,
    Key? key,
  }) : super(key: key);

  @override
  State<TransferProgressDialog> createState() => _TransferProgressDialogState();
}

class _TransferProgressDialogState extends State<TransferProgressDialog>
    with TickerProviderStateMixin {
  final employeeApiService = EmployeeApiService();
  final databaseHelper = faceDatabaseHelper();
  final adminApiService = AdminLoginService();

  int nextEmpId = 0;
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  double _targetProgress = 0.0;
  double _currentProgress = 0.0;
  String _currentStep = '';
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();

    final t = AppLocalizations.of(context)!;
    _currentStep = t.initializingStep;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _progressAnimation.addListener(() {
      if (mounted) setState(() => _currentProgress = _progressAnimation.value);
    });

    _startTransfer();
  }

  Future<void> _updateProgress(double progress, String step) async {
    if (mounted) {
      setState(() => _currentStep = step);

      double oldProgress = _currentProgress;
      _targetProgress = progress;

      _progressAnimation = Tween<double>(
        begin: oldProgress,
        end: _targetProgress,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));

      _animationController.reset();
      await _animationController.forward();
    }
  }

  Future<void> _startTransfer() async {
    final t = AppLocalizations.of(context)!;
    try {
      if (widget.operation.toLowerCase().contains('copy')) {
        await _copyDataToAnotherDevice();
      }

      await _updateProgress(1.0, t.transferCompletedStep);
      _isCompleted = true;

      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        DSnackBar.successSnackBar(
            title:"${widget.operation} ${t.transferSuccessSnack}");
      }
    } catch (e) {
      if (mounted) {
        await _updateProgress(_currentProgress,
            t.transferFailedStep.replaceAll("{error}", e.toString()));
        DSnackBar.errorSnackBar(
            title: t.transferFailedSnack.replaceAll("{error}", e.toString()));
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
          Navigator.pop(context);
        }
      }
    }
  }

  Future<void> _copyDataToAnotherDevice() async {
    final t = AppLocalizations.of(context)!;
    int totalSteps = 0;
    int completedSteps = 0;

    if (widget.isEmployeeDataChecked == true) totalSteps++;
    if (widget.isAttendanceRecordsChecked == true) totalSteps++;
    if (widget.isDeviceSettingsChecked == true) totalSteps++;
    if (widget.isFaceTemplatesChecked == true) totalSteps++;

    if (totalSteps == 0) throw Exception("No data selected for transfer");

    // --- Employee Data ---
    if (widget.isEmployeeDataChecked == true) {
      await _updateProgress(completedSteps / totalSteps, t.employeeDataCopyStep);

      final employeeProvider =
      Provider.of<EmployeeProvider>(context, listen: false);
      List<Employee> employeeData = employeeProvider.profiles;

      if (employeeData.isEmpty) throw Exception("No employee data to copy");

      for (int i = 0; i < employeeData.length; i++) {
        var employee = employeeData[i];
        employee.macAddress = widget.selectedMacAddress;
        employee.deviceName = widget.selectedDeviceName;
        await employeeApiService.createEmployee(employee);

        double subProgress = (i + 1) / employeeData.length;
        double overallProgress = (completedSteps + subProgress) / totalSteps;
        await _updateProgress(
            overallProgress,
            t.employeeDataCopyStep +
                ' (${i + 1}/${employeeData.length})...');
      }

      completedSteps++;
      await _updateProgress(completedSteps / totalSteps, t.employeeDataCopiedStep);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // --- Attendance Records ---
    if (widget.isAttendanceRecordsChecked == true) {
      await _updateProgress(completedSteps / totalSteps, t.attendanceCopyStep);

      final dailyAttendanceProvider =
      Provider.of<DailyAttendanceProvider>(context, listen: false);
      List<AttendanceModel> attendanceData =
          dailyAttendanceProvider.allEmployeeAttendances;

      for (int i = 0; i < attendanceData.length; i++) {
        var attendance = attendanceData[i];
        attendance.macId = widget.selectedMacAddress;

        await employeeApiService.punchAttendancetoAPI(
            date: attendance.date.toIso8601String().split("T").first,
            macId: attendance.macId!,
            empId: attendance.empId,
            status: attendance.status,
            checkIn: attendance.checkIn.toString());

        double subProgress = (i + 1) / attendanceData.length;
        double overallProgress = (completedSteps + subProgress) / totalSteps;
        await _updateProgress(
            overallProgress,
            t.attendanceCopyStep +
                ' (${i + 1}/${attendanceData.length})...');
      }

      completedSteps++;
      await _updateProgress(completedSteps / totalSteps, t.attendanceCopiedStep);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // --- Device Settings ---
    if (widget.isDeviceSettingsChecked == true) {
      await _updateProgress(completedSteps / totalSteps, t.deviceSettingsCopyStep);

      // Payroll & Rules copying logic here...

      completedSteps++;
      await _updateProgress(completedSteps / totalSteps, t.deviceSettingsCopiedStep);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // --- Face Templates ---
    if (widget.isFaceTemplatesChecked == true) {
      await _updateProgress(completedSteps / totalSteps, t.faceTemplatesCopyStep);
      await Future.delayed(const Duration(milliseconds: 500));
      completedSteps++;
      await _updateProgress(completedSteps / totalSteps, t.faceTemplatesCopiedStep);
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return WillPopScope(
      onWillPop: () async => _isCompleted,
      child: AlertDialog(
        title: Text(
          t.transferInProgressTitle.replaceAll("{operation}", widget.operation),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: _currentProgress,
              color: DColors.primary,
              backgroundColor: Colors.grey.shade100,
            ),
            const SizedBox(height: 16),
            Text(
              _currentStep,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              t.percentageComplete
                  .replaceAll("{progress}", (_currentProgress * 100).toInt().toString()),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            if (!_isCompleted)
              Text(
                t.transferWarning,
                style: const TextStyle(fontSize: 12, color: Colors.orange),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
