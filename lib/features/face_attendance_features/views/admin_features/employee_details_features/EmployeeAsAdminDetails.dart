import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/companyholiday.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/marriageleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/maternalleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/overtimeemployee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paternalleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/replaceday.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/sickleave.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/addemployeeprovider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/home_page_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/employeeAttendanceScreen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/myshiftwidget.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../attendance_machine/calculation/calculation_function_provider.dart';
import '../../../../../attendance_machine/pay_period.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../../../database/OvertimeEmployeeDatabase.dart';
import '../../../database/admin_as_employee_database.dart';
import '../../../database/admin_notification_db_helper.dart';
import '../../../database/all_admin_database.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/currentemployeedatabase.dart';
import '../../../database/dept_designation_database.dart';
import '../../../database/device_database.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../database/leave_application_database.dart';
import '../../../database/task_database.dart';
import '../../../database/userdatabase.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee.dart';
import '../../../models/employeeConfigRules.dart';
import '../../../models/generalday.dart';
import '../../../models/holidays.dart';
import '../../../models/payPeriodModel.dart';
import '../../../models/payperiod.dart';
import '../../../models/rules.dart';
import '../../../provider/admin_navigation_provider.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../provider/employee_payperiod_and_rule_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../provider/sub_admin_provider.dart';
import '../../../widgets/scrollhintWidget.dart';
import '../add_employee_features/add_employee.dart';
import '../device_settings_features/rules_management_features/face_pay_period.dart';
import '../device_settings_features/rules_management_features/face_rules.dart';
import 'employee_qr_page.dart';

class EmployeeAsAdminDetails extends StatefulWidget {
  final Employee? employee;

  EmployeeAsAdminDetails({
    super.key,
    this.employee,
  });

  @override
  State<EmployeeAsAdminDetails> createState() => _EmployeeAsAdminDetailsState();
}

class _EmployeeAsAdminDetailsState extends State<EmployeeAsAdminDetails> {
  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectedGeneralDays = [];
  double normalOvertimeRate = 0.0;
  bool overtimePayOrNot = false;
  final dbHelper = faceDatabaseHelper();
  final List<bool> daysChecked = List<bool>.filled(7, false);
  List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  bool _updateClick = false;
  final databaseHelper = faceDatabaseHelper();
  File? selectedImageFile;
  bool isEditing = false;
  String _payPeriodType = 'Select';
  PayPeriodModel? payPeriodModel;
  EmployeeConfigRules? employeeConfigRules;
  bool isLogOuting  = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController employeeNameController = TextEditingController();
  TextEditingController monthlySalaryController = TextEditingController();
  TextEditingController otherSalaryController = TextEditingController();
  TextEditingController overtimeController = TextEditingController();
  TextEditingController maxOvertimeHourController = TextEditingController();

  TextEditingController shiftController = TextEditingController();
  TextEditingController activeStatusController = TextEditingController();

  bool normal_loading = false;
  Map<String, dynamic>? payPeriodMap;
  String addressText = "";

  @override
  void initState() {
    super.initState();
    // weekdays = [
    //   AppLocalizations.of(context)!.monday,
    //   AppLocalizations.of(context)!.tuesday,
    //   AppLocalizations.of(context)!.wednesday,
    //   AppLocalizations.of(context)!.thursday,
    //   AppLocalizations.of(context)!.friday,
    //   AppLocalizations.of(context)!.saturday,
    //   AppLocalizations.of(context)!.sunday,
    // ];


    // Only initialize if employee is not null
    if (widget.employee != null) {
      setBasicValue();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        loadEmployeePayPeriod();
      });
    }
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


  Future<void> loadEmployeePayPeriod() async {
    if (widget.employee == null) return;

    if (widget.employee?.payPeriod == "999") {
      payPeriodMap = await databaseHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    } else {
      payPeriodMap = await databaseHelper.getEmployeeById(
          int.parse(widget.employee!.employeeId), macId: FaceLocalData.adminMacId);
    }

    if (payPeriodMap != null && payPeriodMap!.isNotEmpty) {
      payPeriodModel = PayPeriodModel.fromMap(payPeriodMap!);
      _payPeriodType =
          payPeriodModel!.payPeriod!.substring(0, 1).toUpperCase() +
              payPeriodModel!.payPeriod!.substring(1);
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> setPayPeriod() async {
    final provider =
    Provider.of<EmployeePayperiodAndRuleProvider>(context, listen: false);
    payPeriodMap = provider.empPayPeriodMap;
  }

  Future<void> setBasicValue() async {
    if (widget.employee == null) return;

    final result;
    if (widget.employee!.salaryRules == '999') {
      result = await dbHelper.getRule(999, macId: FaceLocalData.adminMacId);
    } else {
      result = await dbHelper.getRule(int.parse(widget.employee!.employeeId), macId: FaceLocalData.adminMacId);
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
              int dayIndex = weekdays.indexOf(day) + 1;
              if (dayIndex > 0) {
                weekendDayIndices.add(dayIndex);
              }
            }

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
    if (widget.employee!.salaryRules == '999') {
      generalDay = await dbHelper.getGeneralDay(999, macId: FaceLocalData.adminMacId);
    } else {
      generalDay = await dbHelper.getGeneralDay(int.parse(widget.employee!.employeeId), macId: FaceLocalData.adminMacId);
    }

    _selectedGeneralDays = generalDay
        .map<DateTime>((item) => DateTime.parse(item['date']))
        .toList();

    final holidays;
    if (widget.employee!.salaryRules == '999') {
      holidays = await dbHelper.getHolidays(999, macId: FaceLocalData.adminMacId);
    } else {
      holidays = await dbHelper.getHolidays(int.parse(widget.employee!.employeeId), macId: FaceLocalData.adminMacId);
    }

    _selectedHolidays = holidays
        .map<DateTime>((holiday) => DateTime.parse(holiday['date']))
        .toList();

    await LoadEmployeeMonthAttendance();
    await makeCurrentEmployeeReplaceDay();
  }

  Future<void> makeCurrentEmployeeReplaceDay() async {
    if (widget.employee == null) return;

    final int empId = int.parse(widget.employee!.employeeId);
    List<Map<String, dynamic>> prev = await dbHelper.getReplaceDay(empId, macId: FaceLocalData.adminMacId);
    List<ReplaceDay> allPrev = prev.map((r) => ReplaceDay.fromMap(r)).toList();

    await dbHelper.deleteReplaceDay(empId, macId: FaceLocalData.adminMacId);

    if (!mounted || !context.mounted) {
      return;
    }
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);

    if (empProvider.current_employee.isNotEmpty) {
      for (var attendance in empProvider.current_employee) {
        DateTime date = attendance.date;

        ReplaceDay? existingReplaceDay = allPrev.firstWhere(
              (prevDay) => prevDay.date == date.toIso8601String() && prevDay.rdate != null,
          orElse: () => ReplaceDay(date: date.toIso8601String(), empId: int.parse(attendance.empId)),
        );

        if (existingReplaceDay.rdate != null) {
          await dbHelper.insertReplaceDay(empId, date.toIso8601String(),
              rdate: existingReplaceDay.rdate, macId: FaceLocalData.adminMacId);
        } else {
          if ((_isHoliday(date) || _isWeekend(date)) && !_isGeneralDay(date)) {
            try {
              await dbHelper.insertReplaceDay(empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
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
    return _selectedGeneralDays.any((generalDay) => isSameDay(date, generalDay));
  }

  Future<void> LoadEmployeeMonthAttendance() async {
    if (widget.employee == null) return;

    await Provider.of<EmployeeProvider>(context, listen: false)
        .loadAttendanceforOneEmployee(
        macId: widget.employee!.macAddress!,
        empId: widget.employee!.employeeId);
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
    try {
      DateTime date = DateTime.parse(s);
      return date.day.toString();
    } catch (e) {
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
  final adminAsEmployeeDataBase = AdminAsEmployeeDatabase();


  @override
  Widget build(BuildContext context) {
    return Consumer3<EmployeePayperiodAndRuleProvider, EmployeeProvider,HomePageProvider>(
      builder: (context, provider, empProvider,homeProvider, Widget? child) {
        Employee? currentEmployee;
        if(widget.employee!=null){
          // final tempEmployee = adminAsEmployeeDataBase.getEmployeeAsAdminByEmployeeId(widget.employee!.employeeId,);
          currentEmployee = widget.employee;
          // currentEmployee = empProvider.profiles.firstWhere((e) => e.employeeId == widget.employee?.employeeId);
          try {
            // Try to decode JSON if possible
            final decoded = jsonDecode(currentEmployee?.address ?? "{}");
            addressText = decoded["des"] ?? "";
          } catch (e) {
            // If it's not valid JSON, use raw value
            addressText = currentEmployee?.address ?? "";
          }
        }

        // print('EmpDetailsConsumer2');
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)!.employee}',
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: normal_loading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
            onRefresh: () async {
              if(widget.employee!=null) {
                await empProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
              }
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
                                    // If employee or imageFile is null/empty, do nothing
                                    if (currentEmployee == null ||
                                        currentEmployee.imageFile == null ||
                                        currentEmployee.imageFile!.isEmpty) {
                                      return;
                                    }

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => Scaffold(
                                          backgroundColor: Colors.black.withOpacity(0.9),
                                          body: Stack(
                                            children: [
                                              // --- Full screen image ---
                                              Center(
                                                child: Hero(
                                                  tag: 'employeeImage_${currentEmployee?.employeeId}',
                                                  child: Image.memory(
                                                    currentEmployee!.imageFile!,
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                              ),

                                              // --- Top right close button ---
                                              Positioned(
                                                top: 40,
                                                right: 20,
                                                child: GestureDetector(
                                                  onTap: () => Navigator.pop(context),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.black54,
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
                                  },
                                  child: Hero(
                                    tag: 'employeeImage_${currentEmployee?.employeeId ?? "unknown"}',
                                    child: CircleAvatar(
                                      radius: 50.h,
                                      backgroundImage: (currentEmployee != null &&
                                          currentEmployee.imageFile != null &&
                                          currentEmployee.imageFile!.isNotEmpty)
                                          ? MemoryImage(currentEmployee.imageFile!)
                                          : getProfileImage(homeProvider.profileImage),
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
                              SizedBox(height: 2),
                              Text(
                                currentEmployee == null
                                    ? LocalData.userName
                                    : currentEmployee.name!.split("<").first,
                                style: TextStyle(
                                  color: DColors.primary,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                currentEmployee == null
                                    ? '...'
                                    : currentEmployee.designation!,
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
                      childTitle: (currentEmployee != null &&
                          currentEmployee.contactEmail != null &&
                          currentEmployee.contactEmail.toString().contains('|'))
                          ? currentEmployee.contactEmail.toString().split('|').last
                          : "",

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
                      title: "${AppLocalizations.of(context)!.employeeName}",
                      childTitle: currentEmployee == null
                          ? ""
                          : (currentEmployee.name?.split("<").first ?? ""),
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
                      childTitle: (currentEmployee?.startDate != null && currentEmployee!.startDate!.contains('-'))
                          ? currentEmployee.startDate!
                          : "",

                    ),
                    Divider(
                        color: DColors.primary.withOpacity(0.1),
                        thickness: 1),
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
                      "${capitalize(getPayPeriodLabel(context,provider.empPayPeriodMap?["payPeriod"].toString()))} ${AppLocalizations.of(context)!.salary}",
                      childTitle: calCulateTotalSalary(provider.empPayPeriodMap),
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
                      childTitle: currentEmployee==null?"":currentEmployee.department,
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
                      childTitle: currentEmployee==null?"":currentEmployee.designation,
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
                      childTitle: currentEmployee==null?"":currentEmployee.deviceName,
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
                      childTitle: currentEmployee==null?"":currentEmployee.contactEmail.split('|').first,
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
                      childTitle: currentEmployee==null?"":currentEmployee.contactNumber,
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
                          if(!_updateClick||widget.employee==null)
                          {
                            return;
                          }
                          await copyPayPeriodToEmpId();

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => facePayPeriod(
                                empID: int.parse(widget.employee!.employeeId),
                                macId: widget.employee!.macAddress!,
                                onChanged: (int? selectedValue) {
                                  setState(() {
                                    getPayPeriodName(selectedValue);
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            if(_updateClick) Icon(Icons.mode_edit_outline_outlined,size: 25.h,color: DColors.primary,),
                            if(!_updateClick) Text(capitalize(getPayPeriodLabel(context,_payPeriodType)),
                                style: TextStyle(fontSize: 14.sp)),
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
                          if(!_updateClick||widget.employee==null)
                          {
                            return;
                          }
                          bool pushorNot = await _autoSaveRule();


                          if (pushorNot) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FaceRules(
                                  empID: int.parse(
                                      widget.employee!.employeeId),
                                ),
                              ),
                            );
                          }

                        },
                        child: Row(
                          children: [
                            if(_updateClick) Icon(Icons.mode_edit_outline_outlined,size: 25.h,color: DColors.primary,),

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
                        if(widget.employee==null)
                        {
                          return;
                        }
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    EmployeeAttendanceScreen(
                                      employee: currentEmployee!,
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
                        if(widget.employee==null)
                        {
                          return;
                        }
                        // print('epdetails: ${currentEmployee.employeeId}');
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => EmployeeQrPage(
                                  empId: currentEmployee!.employeeId,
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
                      childTitle: currentEmployee==null?"":currentEmployee.addedBy,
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
                      bool yesOrNo = await _showLogOutConfirmationDialog(context);
                      if(yesOrNo)
                      {
                        CustomAlertDialog()
                            .showAlertCircular('${AppLocalizations.of(context)!.logOut}...');
                        await resetFullData();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
                              (Route<dynamic> route) => false,
                        );

                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      foregroundColor: DColors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: 10.sp,
                        horizontal: 20.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                      side: BorderSide(color: DColors.primary),
                    ),
                    child:  Text(
                      "${AppLocalizations.of(context)!.logOut}",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.white,
                      ),
                    ),
                  ),
                ),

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
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 28.h, // set your desired height here
                  child: child,
                ),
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
                infoRow('${AppLocalizations.of(context)!.name}', widget.employee!.name?.split("<").first),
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
                    '${AppLocalizations.of(context)!.overTimeFixed}', employeeData['overtimeFixed'].toString()),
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
  //           '${AppLocalizations.of(context)!.rulesDetails}',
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
  //                     [
  //                       Container(
  //                         margin: EdgeInsets.only(bottom: 12.h),
  //                         padding: EdgeInsets.all(12.w),
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey[100],
  //                           borderRadius: BorderRadius.circular(12),
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black12,
  //                               blurRadius: 4,
  //                               offset: Offset(0, 2),
  //                             ),
  //                           ],
  //                         ),
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Row(
  //                               children: [
  //                                 Icon(Icons.schedule,
  //                                     color: DColors.primary, size: 18.sp),
  //                                 SizedBox(width: 6.w),
  //                                 Text(
  //                                   '${AppLocalizations.of(context)!.workShiftTime}',
  //                                   style: TextStyle(
  //                                     fontSize: 13.sp,
  //                                     fontWeight: FontWeight.w600,
  //                                     color: DColors.primary,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                             SizedBox(height: 10.h),
  //                             Wrap(
  //                               runSpacing: 6.h,
  //                               spacing: 16.w,
  //                               children: [
  //
  //                                 buildWorkingTimes(rulesModel.param1),
  //                                 // miniInfoBox(
  //                                 //     'AM Start', rulesModel.param1 ?? ""),
  //                                 // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                                 // miniInfoBox(
  //                                 //     'PM Start', rulesModel.param3 ?? ""),
  //                                 // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                                 // miniInfoBox(
  //                                 //     'OT Start', rulesModel.param5 ?? ""),
  //                                 // miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                               ],
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       Container(
  //                         margin: EdgeInsets.only(bottom: 12.h),
  //                         padding: EdgeInsets.all(12.w),
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey[100],
  //                           borderRadius: BorderRadius.circular(12),
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black12,
  //                               blurRadius: 4,
  //                               offset: Offset(0, 2),
  //                             ),
  //                           ],
  //                         ),
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Row(
  //                               children: [
  //                                 Icon(Icons.schedule,
  //                                     color: DColors.primary, size: 18.sp),
  //                                 SizedBox(width: 6.w),
  //                                 Text(
  //                                   'Overtime Shift Time',
  //                                   style: TextStyle(
  //                                     fontSize: 13.sp,
  //                                     fontWeight: FontWeight.w600,
  //                                     color: DColors.primary,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                             SizedBox(height: 10.h),
  //                             Wrap(
  //                               runSpacing: 6.h,
  //                               spacing: 16.w,
  //                               children: [
  //
  //                                 buildWorkingTimes(rulesModel.param2),
  //                                 // miniInfoBox(
  //                                 //     'AM Start', rulesModel.param1 ?? ""),
  //                                 // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                                 // miniInfoBox(
  //                                 //     'PM Start', rulesModel.param3 ?? ""),
  //                                 // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                                 // miniInfoBox(
  //                                 //     'OT Start', rulesModel.param5 ?? ""),
  //                                 // miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                               ],
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ]
  //                     else if(rulesModel.param3!='special')...
  //                     [Container(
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
  //                       Container(
  //                         margin: EdgeInsets.only(bottom: 12.h),
  //                         padding: EdgeInsets.all(12.w),
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey[100],
  //                           borderRadius: BorderRadius.circular(12),
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black12,
  //                               blurRadius: 4,
  //                               offset: Offset(0, 2),
  //                             ),
  //                           ],
  //                         ),
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Row(
  //                               children: [
  //                                 Icon(Icons.schedule,
  //                                     color: DColors.primary, size: 18.sp),
  //                                 SizedBox(width: 6.w),
  //                                 Text(
  //                                   'Work Shift Time',
  //                                   style: TextStyle(
  //                                     fontSize: 13.sp,
  //                                     fontWeight: FontWeight.w600,
  //                                     color: DColors.primary,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                             SizedBox(height: 10.h),
  //                             Wrap(
  //                               runSpacing: 6.h,
  //                               spacing: 16.w,
  //                               children: [
  //                                 // miniInfoBox(
  //                                 //     'AM Start', rulesModel.param1 ?? ""),
  //                                 // miniInfoBox('AM End', rulesModel.param2 ?? ""),
  //                                 // miniInfoBox(
  //                                 //     'PM Start', rulesModel.param3 ?? ""),
  //                                 // miniInfoBox('PM End', rulesModel.param4 ?? ""),
  //                                 miniInfoBox(
  //                                     'OT Start', rulesModel.param5 ?? ""),
  //                                 miniInfoBox('OT End', rulesModel.param6 ?? ""),
  //                               ],
  //                             ),
  //                           ],
  //                         ),
  //                       ),]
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
    if(widget.employee==null)
    {
      return  "0 H";
    }
    final today = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd').format(today);
    final dailyAttendanceProvider =
    Provider.of<DailyAttendanceProvider>(context, listen: false);

    List<AttendanceModel> attendanceList = dailyAttendanceProvider
        .allEmployeeAttendances
        .where((e) =>
    e.empId == widget.employee!.employeeId &&
        e.macId == widget.employee!.macAddress &&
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
    e.employee_id == widget.employee!.employeeId &&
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
    await dbHelper.getEmployeeById(int.parse(widget.employee!.employeeId),macId: FaceLocalData.adminMacId);
    if(payData==null)
    {
      payData = await dbHelper.getEmployeeById(999,macId: FaceLocalData.adminMacId);
      if (payData != null && payData.isNotEmpty) {
        final payPeriod = {
          'employeeId': int.parse(widget.employee!.employeeId),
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
    int id = int.parse(widget.employee!.employeeId);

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

  ImageProvider getProfileImage(String image) {
    if (image.isEmpty) {
      return AssetImage(DIcons.profile_image);
    }
    try {
      // print('getPRofile first $image');

      return MemoryImage(base64Decode(image));
    } catch (e) {
      print("[problem] Base64 decoding failed: $e");
    }
    // print('getPRofile');

    return AssetImage(DIcons.profile_image);
  }

  Future<bool> _showLogOutConfirmationDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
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
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade100,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.sure,
                      height: 30.sp,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title text
                Text(
                  '${AppLocalizations.of(context)!.areYouSure}?',
                  style: TextStyle(
                    fontSize:
                    Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)!.doYouWantToLogoutFromAdmin} ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize:
                    Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.labelSmall?.fontWeight,
                    color: DColors.black.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // return true when confirmed
                          Navigator.of(context).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              width: 1,
                              color: DColors.primary,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child:  Text('${AppLocalizations.of(context)!.yes}'),
                      ),
                    ),
                    const SizedBox(width: 16),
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
                        child:  Text('${AppLocalizations.of(context)!.no}'),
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

    // Return true only if user pressed "Remove"
    return result ?? false;
  }


  Future<void> resetFullData() async {
    final employeeNotificaitonProvider =
    Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    final adminNotificaitonProvider =
    Provider.of<AdminNavigationProvider>(context, listen: false);
    final subAdminProvider = Provider.of<SubAdminProvider>(context,listen:false);
    // final currentEmployeeAtDatabase = CurrentEmployeeAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final dptDatabase = DeptDesignationDatabase();
    final deviceDatabase = DeviceDatabase();
    final databaseHelper = faceDatabaseHelper();
    final notiDbHelper = AdminNotificationDbHelper();
    final uDatabase = UserDatabase();
    // final taskHelper = TaskDatabase();
    final overtimeHelper = OvertimeEmployeeDatabase();
    final allAttendanceHelper = AllAttendanceDatabase();
    final adminHelper = AdminDatabase();

    // await currentEmployeeAtDatabase.clearAttendanceTable();
    await databaseHelper.deleteAllMacIdsData();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    // await taskHelper.clearAll();
    await overtimeHelper.clear();
    await allAttendanceHelper.clearAllAttendanceTables();
    await FaceLocalData.resetAll();
    await adminHelper.clearAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
    employeeNotificaitonProvider.disconnectNotificationSocket();
    adminNotificaitonProvider.disconnectNotificationSocket();
    subAdminProvider.SetAllTruePermissions();

  }
}
