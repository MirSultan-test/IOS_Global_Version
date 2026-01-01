import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:com.grozziie.printer/features/face_attendance_features/models/attendance_entry.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paymentModel.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/pricing_plans_screen.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../attendance_machine/calculation/calculation_function.dart';
import '../../../../../attendance_machine/calculation/calculation_function_provider.dart';
import '../../../../../common_function/style/button/primary_button.dart';
import '../../../../../data_layer/server/repository/payment/payment_service.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/default_sizes/sizes.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../database/paymentLocalDB.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/employee.dart';
import '../../../models/payment_info.dart';
import '../../../models/rules.dart';
import '../../../widgets/upgrade_to_pro.dart';

class salaryCalculationPage extends StatefulWidget {
  final Employee employee;
  final DateTime currentMonth;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<AttendanceEntry> list;

  const salaryCalculationPage(
      {required this.employee, required this.currentMonth, required this.list, this.fromDate, this.toDate, super.key});

  @override
  State<salaryCalculationPage> createState() => _salaryCalculationPageState();
}

class _salaryCalculationPageState extends State<salaryCalculationPage> {
  bool isLoading = true;
  List<List<String>> valuesList = [];
  List<List<String>> displayValuesList = [];
  List<int> weekendDayIndices = [];
  double standardPay = 0.0;
  double overtimePay = 0.0;

  double allDeduction = 0.0;
  double deduction = 0.0;
  double absentDeduction = 0.0;
  double lateArrivalDeduction = 0.0;
  double earlyDepartureDeduction = 0.0;
  double missPunchDeduction= 0.0;
  double leaveDeduction = 0.0;
  double totalOvertimePay = 0.0;
  Duration totalStandardTime = Duration.zero;
  Duration totalOvertime = Duration.zero;
  int lateCount = 0;
  int dayLateCount = 0;
  int nightLateCount = 0;
  bool isNightShift = false;
  int leftSideLateCount = 0;
  // int rightSideLateCount = 0;
  int totalLateMinutes = 0;
  List<int> dailyLateMinutes = [];
  int earlyDepartureCount = 0;
  double totalLatenessHours = 0;

  double workingDaysInNormalMonth = 0;
  double workingDaysInMonth = 0;
  double workingDaysInWeek = 0;
  double workingDaysInBiWeek = 0;
  double workingDaysInSemiMonth = 0;
  int oneDayAbsenceCostDay = 0;

  int unitProduce = 0;
  double unitRate = 0;
  int weeklyWorkingDay = 0;

  double latePenalty = 0;
  double earlyPenalty = 0;

  double hourlyRateForLate = 0;
  double hourlyLateTime = 0;

  double graceTime = 0;
  double fixedPenalty = 0;

  double incrementalRate = 0;

  String shift = '';
  double dayRate = 0;
  double nightRate = 0;

  // String lastLateTime = '00:00';
  // String lastLatePMTime = '00:00';
  int lastLateTimeInMinute = 0;

  String name = "";

  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectedGeneralDays = [];
  List<DateTime> _selectedPunchDocument = [];
  List<DateTime> _selectedLatePunchDocumentDates = [];
  Map<DateTime, DateTime?> _selectReplaceDays = {};
  List<DateTime> _onlyReplaceDays = [];

  List<DateTime> _selectedMaternalLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraMaternalLeave = {};
  List<DateTime> _selectedPaternalLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraPaternalLeave = {};
  List<DateTime> _selectedMarriageLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraMarriageLeave = {};
  List<DateTime> _selectedSickLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraSickLeave = {};
  List<DateTime> _selectedCasualLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraCasualLeave = {};
  List<DateTime> _selectedEarnedLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraEarnedLeave = {};
  List<DateTime> _selectRestLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraRestLeave = {};

  List<DateTime> _selectedWithoutPayLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraWithoutPayLeave = {};
  // List<DateTime> _selectedCompanyLeave = [];
  List<DateTime> _selectedOtherLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraOtherLeave = {};

  String? currentLeaveType;

  List<TimeOfDay>? _extraCurrentLeave;
  double hourlyTotalLeaveTimeInMinutes = 0;


  final List<bool> daysChecked = List<bool>.filled(7, false);
  final List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // double weekendOvertimeRate = 0.0;
  double weekendOverTimeMultiplyRate = 0.0;
  // double holidayOvertimeRate = 0.0;
  double holidayOverTimeMultiplyRate = 0.0;
  double normalOvertimeRate = 0.0;

  int missedPunch = 0;
  int missedFullPunch = 0;
  int missedHalfPunch = 0;
  int noReasonHalf = 0;
  int noReasonFull = 0;
  int missedPunchAcceptance = 0;
  double castPerMissPunch = 0;

  double minuteLate = 0;
  double goAfterMinute = 0;

  int overtimeCounter = 60;

  int lateTimeForCastOverTime = 1;
  int castTimeForLateTime = 1;

  int overTimeCountPer = 1;

  double overtimeRate = 0;
  bool overtimePayOrNot = false;

  Duration normalOverTime = Duration.zero;
  Duration weekendWorkingFullDayCount = Duration.zero;
  Duration holiDayWorkingFullDayCount = Duration.zero;

  Duration TotalnormalOverTime = Duration.zero;
  Duration TotalweekendOverTime = Duration.zero;
  Duration TotalholyDayOverTime = Duration.zero;

  double fixedWorkingDay = 0;
  bool isSelectedFixedHourlyRate = false;

  bool isMonthly = true;
  bool isSemiMonthly = false;
  int currentWeekIndex = 0;
  int currentSemiIndex = 0;
  List<String> weekLength = [];
  List<String> semiLength = [];

  double monthlySalaryBasic = 0;
  double monthlySalaryOther = 0;
  double monthlySalaryOtherOnlyChecked = 0;
  double overtimeSalaryByBasic = 0;
  double overtimeSalaryFixed = 0;
  bool selectedOvertimeOption = false;
  String payPeriod = '';
  String weekStartDay = '';
  int? startDayMonth;

  bool showSecondSection = false;

  List<Map<String, dynamic>> _selectMissPunchDocuments = [];
  List<Map<String, dynamic>> _selectLatePunchDocuments = [];

  List<Map<String, String>> oneEmployeeData = [];
  List<Map<String, dynamic>> workingTimeSlots = [];
  List<Map<String, dynamic>> overtimeSlots = [];

  String _selectedType = "";
  int workingTimeLengthCount = 0;
  int overtimeTimeLengthCount = 0;

  List<Map<String, dynamic>> EveryLeaveDayCost = [];
  int perDayWorkingHour = 8;
  List<String> askForLeave = [
    "maternity",
    "marriage",
    "paternity",
    'sick',
    'casual',
    'earned',
    'withoutpay',
    'restleave',
    'others'
  ];
  int totalAbsentCount = 0;
  int absentCountAfterToday = 0;
  int hourslyRemainingTimeAfterLeaveTimeInMinutes = 0;
  int withoutPayLeaveCount = 0;
  double withoutPayLeaveTotalMinutes = 0;
  int otherLeaveCount = 0;
  double otherLeaveTotalMinutes = 0;
  int sickLeaveCount = 0;
  double sickLeaveTotalMinutes = 0;
  bool _isDataGetting  = true;
  bool _isCalCulating  = true;
  double overTimeMoneyHourly = 0.0;
  List<String> absentDays = [];
  bool rule6SelectSoNoLateMinutes = false;
  //rewards and penalties
  List<Map<String,dynamic>> rewards = [];
  List<Map<String,dynamic>> penalties = [];

  final faceDatabaseHelper dbHelper = faceDatabaseHelper();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callMethod();
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(widget.currentMonth);
    final fromLabel = widget.fromDate != null ? DateFormat('yyyy-MM-dd').format(widget.fromDate!) : 'Select';
    final toLabel = widget.toDate != null ? DateFormat('yyyy-MM-dd').format(widget.toDate!) : 'Select';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.viewAttendance}',
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        actions: [
          UpgradeToProButton(onPressed: () async {
            CustomAlertDialog()
                .showAlertCircular('${AppLocalizations.of(context)!.loading}...');
            final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
            List<PaymentModel> planMapInfo =  await PaymentService.instance.getPlanInfoIfInternetThenServerIfNotThenLocalAll();

            // Navigator.pop(context);
            await  Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (context) => PricingPlansScreen(options: planMapInfo)));
            print("endofPRincePlans");

            String emailToUse =
            LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
                ? LocalData.alternateEmail
                : LocalData.userEmail;

            // DSnackBar.successSnackBar(title: 'Payment successful');

            PaymentInfo? prevPaymentInfo =await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

            await PaymentService.instance.isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: emailToUse);

            PaymentInfo? paymentInfo =await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

            print("New PaymentInfo: ${paymentInfo?.toJson()}");
            print("New ExpireTime: ${prevPaymentInfo?.toJson()}");
            // if(paymentInfo!=null&&paymentInfo.paymentExpireTime!=prevPaymentInfo?.paymentExpireTime)
            //   {
            //     DSnackBar.successSnackBar(title: 'Payment Successful');
            Navigator.pop(context);
            Navigator.pop(context);

            // }

          },),
          SizedBox(width: 10,)
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Month display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: DColors.primary.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Icon(Icons.calendar_today, size: 18),
                  const Spacer(),
                  Text(
                    monthLabel,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: DColors.primary,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.lock, size: 20.sp, color: DColors.primary.withOpacity(0.6)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Date range display
            if (widget.fromDate != null || widget.toDate != null)
              Row(
                children: [
                  Text('${AppLocalizations.of(context)!.dateRange}:', style: TextStyle(fontSize: 14.sp, color: DColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: DColors.primary.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        fromLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${AppLocalizations.of(context)!.to}', style: TextStyle(fontSize: 12.sp)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: DColors.primary.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        toLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 20),
            _buildRow(
              title: '${AppLocalizations.of(context)!.employeeName} : ',
              value: '${widget.employee.name?.split("<").first}',
              titleStyle: TextStyle(
                  fontSize: 14.sp,
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2),
              valueStyle: TextStyle(
                  fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w400, letterSpacing: 0.2),
            ),
            const SizedBox(height: 10),
            _buildRow(
              title: '${AppLocalizations.of(context)!.id} : ',
              value: widget.employee.employeeId,
              titleStyle: TextStyle(
                  fontSize: 14.sp,
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2),
              valueStyle: TextStyle(
                  fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w400, letterSpacing: 0.2),
            ),
            const SizedBox(height: 10),
            if (widget.employee.contactEmail.split('|').length > 1) ...[
              _buildRow(
                title: '${AppLocalizations.of(context)!.employeeID} : ',
                value: widget.employee.contactEmail.split('|').last,
                titleStyle: TextStyle(
                    fontSize: 14.sp,
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2),
                valueStyle: TextStyle(
                    fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w400, letterSpacing: 0.2),
              ),
              const SizedBox(height: 10),
            ],

            displayValuesList.isNotEmpty
                ? Expanded(
              child: ListView.builder(
                itemCount: displayValuesList.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    horizontalTitleGap: 0.0,
                    dense: true,
                    title: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: Colors.grey,
                          width: 0.4.w,
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: List.generate(
                            displayValuesList[index].length * 2 - 1,
                                (i) {
                              if (i.isEven) {
                                final colIndex = i ~/ 2;
                                if (i == 0) {
                                  // Date column - fixed width, not flexible
                                  return Container(
                                    width: 80.w, // Fixed width for date column
                                    padding: EdgeInsets.all(5.sp),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(8.r),
                                        topLeft: Radius.circular(8.r),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        isMonthly
                                            ? Text(
                                          DateFormat('dd', Localizations.localeOf(context).toString())
                                              .format(
                                            DateTime(
                                              widget.currentMonth.year,
                                              widget.currentMonth.month,
                                              getDay(displayValuesList[index][colIndex]),
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.white,
                                          ),
                                        )
                                            : isSemiMonthly
                                            ? Text(
                                          DateFormat('dd/M', Localizations.localeOf(context).toString())
                                              .format(
                                            DateTime(
                                              widget.currentMonth.year,
                                              widget.currentMonth.month,
                                              getDay(displayValuesList[index][colIndex]),
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.white,
                                          ),
                                        )
                                            : Text(
                                          DateFormat('dd/M', Localizations.localeOf(context).toString())
                                              .format(
                                            DateTime(
                                              widget.currentMonth.year,
                                              widget.currentMonth.month,
                                              int.tryParse(displayValuesList[index][colIndex].split("-").last)??1,
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          DateFormat('EEE', Localizations.localeOf(context).toString()).format(
                                            DateTime(
                                              widget.currentMonth.year,
                                              widget.currentMonth.month,
                                              getDay(displayValuesList[index][colIndex]),
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                  // Data columns - fixed width for consistent layout
                                  String cellData = displayValuesList[index][colIndex];
                                  print('cellData : $cellData');

                                  // Check if the cell contains text (not just time format like "08:30")
                                  bool isTextContent = _isTextContent(cellData);

                                  return Container(
                                    width: isTextContent ? 80.w : 60.w, // Wider for text content
                                    padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 4.h),
                                    child: Text(
                                      getlocalization(cellData.split('#').last),
                                      textAlign: TextAlign.center,
                                      maxLines: isTextContent ? 2 : 1, // Allow 2 lines for text
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: isTextContent ? 9.sp : 11.sp, // Smaller font for text
                                          color: _getTextColor(cellData, context),
                                          fontWeight:  FontWeight.bold),
                                    ),
                                  );
                                }
                              } else {
                                // Separator
                                return Container(
                                  width: 1.w,
                                  height: 40.h,
                                  alignment: Alignment.center, // This centers both horizontally and vertically
                                  child: Text(
                                    "|",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ):_isDataGetting||_isCalCulating?Center(child: CircularProgressIndicator(color: DColors.primary,),)
                : Center(
                child: Text(
                  "${AppLocalizations.of(context)!.noDataFound}",
                  style: TextStyle(fontSize: 14.sp),
                )),
            // /// Attendance list
            // displayValuesList.isNotEmpty
            //     ? Expanded(
            //         child: ListView.builder(
            //           itemCount: displayValuesList.length,
            //           itemBuilder: (context, index) {
            //             return ListTile(
            //               horizontalTitleGap: 0.0,
            //               dense: true,
            //               title: Container(
            //                 decoration: BoxDecoration(
            //                   color: Colors.white,
            //                   borderRadius: BorderRadius.circular(8.r),
            //                   border: Border.all(
            //                     color: Colors.grey,
            //                     width: 0.4.w,
            //                   ),
            //                 ),
            //                 child: Row(
            //                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //                   children: List.generate(
            //                     displayValuesList[index].length * 2 - 1,
            //                     (i) {
            //                       if (i.isEven) {
            //                         final colIndex = i ~/ 2;
            //                         if (i == 0) {
            //                           return Expanded(
            //                             flex: 3,
            //                             child: Container(
            //                               padding: EdgeInsets.all(5.sp),
            //                               decoration: BoxDecoration(
            //                                 color: Theme.of(context).primaryColor,
            //                                 borderRadius: BorderRadius.only(
            //                                   bottomLeft: Radius.circular(8.r),
            //                                   topLeft: Radius.circular(8.r),
            //                                 ),
            //                               ),
            //                               child: Column(
            //                                 children: [
            //                                   isMonthly
            //                                       ? Text(
            //                                           DateFormat('dd', Localizations.localeOf(context).toString())
            //                                               .format(
            //                                             DateTime(
            //                                               widget.currentMonth.year,
            //                                               widget.currentMonth.month,
            //                                               getDay(displayValuesList[index][colIndex]),
            //                                             ),
            //                                           ),
            //                                           style: TextStyle(
            //                                             fontSize: 14.sp,
            //                                             color: Colors.white,
            //                                           ),
            //                                         )
            //                                       : isSemiMonthly
            //                                           ? Text(
            //                                               DateFormat('dd/M', Localizations.localeOf(context).toString())
            //                                                   .format(
            //                                                 DateTime(
            //                                                   widget.currentMonth.year,
            //                                                   widget.currentMonth.month,
            //                                                   int.parse(displayValuesList[index][colIndex]),
            //                                                 ),
            //                                               ),
            //                                               style: TextStyle(
            //                                                 fontSize: 14.sp,
            //                                                 color: Colors.white,
            //                                               ),
            //                                             )
            //                                           : Text(
            //                                               DateFormat('dd/M', Localizations.localeOf(context).toString())
            //                                                   .format(
            //                                                 DateTime(
            //                                                   widget.currentMonth.year,
            //                                                   widget.currentMonth.month,
            //                                                   int.parse(displayValuesList[index][colIndex].split("-").last),
            //                                                 ),
            //                                               ),
            //                                               style: TextStyle(
            //                                                 fontSize: 14.sp,
            //                                                 color: Colors.white,
            //                                               ),
            //                                             ),
            //                                   Text(
            //                                     DateFormat('EEE', Localizations.localeOf(context).toString()).format(
            //                                       DateTime(
            //                                         widget.currentMonth.year,
            //                                         widget.currentMonth.month,
            //                                         getDay(displayValuesList[index][colIndex]),
            //                                       ),
            //                                     ),
            //                                     style: TextStyle(
            //                                       fontSize: 14.sp,
            //                                       color: Colors.white,
            //                                     ),
            //                                   ),
            //                                 ],
            //                               ),
            //                             ),
            //                           );
            //                         } else {
            //                           return Expanded(
            //                             flex: 2,
            //                             child: Text(
            //                               displayValuesList[index][colIndex],
            //                               style: TextStyle(
            //                                   fontSize: 11.sp,
            //                                   color: Theme.of(context).primaryColor,
            //                                   fontWeight: FontWeight.bold),
            //                             ),
            //                           );
            //                         }
            //                       } else {
            //                         return Text(
            //                           "|",
            //                           style: TextStyle(
            //                             fontSize: 20,
            //                             color: Theme.of(context).primaryColor.withOpacity(0.3),
            //                           ),
            //                         );
            //                       }
            //                     },
            //                   ),
            //                 ),
            //               ),
            //             );
            //           },
            //         ),
            //       )
            //     : Center(
            //         child: Text(
            //         "No Data Found",
            //         style: TextStyle(fontSize: 14.sp),
            //       )),

            displayValuesList.isNotEmpty
                ? Padding(
              padding: DPaddingTheme.bottomNavigationBarPadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // First Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppLocalizations.of(context)!.grandtotalPay} : ',
                        style: TextStyle(fontWeight: FontWeight.w600, color: DColors.fBlack, fontSize: 16.sp),
                      ),
                      Text(
                        (standardPay + overtimePay).toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w600, color: DColors.fBlack, fontSize: 16.sp),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  SizedBox(
                    width: double.infinity, // Make the button take full width
                    child: Row(
                      children: [
                        Flexible(
                          child: PrimaryButton(
                            icon: DIcons.xls_download,
                            onPressed: () async {
                              try {
                                var excel = ex.Excel.createExcel();
                                var defaultSheetName = excel.sheets.keys.first;
                                // excel.rename(defaultSheetName, "PunchData");
                                var sheet = excel[defaultSheetName];

                                // first row is name
                                String? name = widget.employee.name?.split("<").first;
                                //second row is id
                                String id = widget.employee.employeeId;
                                String customId = widget.employee.contactEmail.split('|').length > 1
                                    ? widget.employee.contactEmail.split('|').last
                                    : "";
                                //third row is from and right side to date
                                String fromDate = DateFormat('yyyy-MM-dd').format(widget.fromDate!);
                                String ToDate = DateFormat('yyyy-MM-dd').format(widget.toDate!);

                                sheet.appendRow(["${AppLocalizations.of(context)!.frm} : ", fromDate]);
                                sheet.appendRow(["${AppLocalizations.of(context)!.to} :", ToDate]);
                                sheet.appendRow([
                                  "${AppLocalizations.of(context)!.exportTime}",
                                  "${DateTime.now().toIso8601String().split("T").first}",
                                  "${DateTime.now().toIso8601String().split("T")[1].split('.')[0]}"
                                ]);
                                sheet.appendRow([""]);

                                List<String> headers = [
                                  AppLocalizations.of(context)!.date,
                                  "${AppLocalizations.of(context)!.name}",
                                  "${AppLocalizations.of(context)!.id}",
                                  "${AppLocalizations.of(context)!.department}",
                                  "${AppLocalizations.of(context)!.designation}",
                                  ...List.generate(32, (index) => "${AppLocalizations.of(context)!.punch} ${index + 1}")
                                  // Generates Punch 1, Punch 2, ..., Punch 32
                                ];

                                sheet.appendRow(headers);
                                DateTime start = widget.fromDate ?? DateTime.now();
                                for (var row in displayValuesList) {
                                  List<String> nextOneStringList = [start.toIso8601String().split("T").first];
                                  nextOneStringList.add(name ?? "");
                                  nextOneStringList.add(customId);
                                  nextOneStringList.add(widget.employee.department ?? "");
                                  nextOneStringList.add(widget.employee.designation ?? "");
                                  List<String> temp = [];
                                  // sheet.appendRow(nextOneStringList);
                                  for (var time in row) {
                                    if (time == '00:00') {
                                      temp.add("-");
                                    } else {
                                      temp.add(time.split('#').last);
                                    }
                                  }
                                  temp.removeAt(0);
                                  nextOneStringList.addAll(temp);
                                  sheet.appendRow(nextOneStringList);
                                  start = start.add(Duration(days: 1));
                                }

                                // final storageStatus = await Permission.storage.request();
                                // final manageStorageStatus = await Permission.manageExternalStorage.request();

                                // if (storageStatus.isGranted ) {
                                try {
                                  Directory? downloadsDir = Directory('/storage/emulated/0/Download');
                                  if (Platform.isIOS) {
                                    downloadsDir = await getApplicationDocumentsDirectory();
                                  }

                                  // Generate dynamic file name
                                  String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
                                  String outputPath =
                                      '${downloadsDir.path}/${name}_${widget.currentMonth.month}_${timestamp}.xlsx';

                                  File(outputPath)
                                    ..createSync(recursive: true)
                                    ..writeAsBytesSync(excel.encode()!);

                                  final box = context.findRenderObject() as RenderBox?;
                                  await Future.delayed(Duration(milliseconds: 20));
                                  // Share the file using ShareParams and SharePlus.instance
                                  final params = ShareParams(
                                    text: 'Salar Calculate Data',
                                    subject: 'Salar Calculate',
                                    files: [XFile(outputPath)],
                                    sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                                  );

                                  final result = await SharePlus.instance.share(params);

                                  if (result.status == ShareResultStatus.success) {
                                    // print('Salar Calculate successfully shared');
                                  } else if (result.status == ShareResultStatus.dismissed) {
                                    // print('Salar Calculate was dismissed');
                                  }

                                  DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.downloadLocally}");
                                } catch (e) {
                                  DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.downloadFailed}", message: e.toString());
                                }
                                // } else {
                                //   DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.permissionDenied);
                                // }
                              } catch (e) {
                                DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
                              }
                            },
                            height: DSizes.buttonHeight,
                            tittleText: Text("${AppLocalizations.of(context)!.share} ${AppLocalizations.of(context)!.excel}"),
                          ),
                        ),
                        SizedBox(
                          width: DSizes.spaceBtwItems,
                        ),
                        Flexible(
                          child: PrimaryButton(
                            onPressed: () async {
                              showPayDetailsDialog(context);
                            },
                            height: DSizes.buttonHeight,
                            tittleText: Text(AppLocalizations.of(context)!.showDetails),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            )
                : Container(),
          ],
        ),
      ),
    );
  }

  void callMethod() async {
    await setBasicValue();
    await _loadAttendanceData();
  }

  Future<void> setBasicValue() async {
    Map<String, dynamic>? employeeData;
    if (widget.employee.payPeriod == '999') {
      employeeData = await dbHelper.getEmployeeById(999, macId: FaceLocalData.adminMacId);
    } else {
      employeeData =
      await dbHelper.getEmployeeById(int.parse(widget.employee.employeeId), macId: FaceLocalData.adminMacId);
    }
    // print('Ruledata:${employeeData}');

    if (employeeData != null) {
      name = widget.employee.name?.split("<").first ?? "No name";
      perDayWorkingHour = int.tryParse(employeeData['name']) ?? 0;
      payPeriod = employeeData['payPeriod'] ?? 'monthly';
      startDayMonth = employeeData['startDay'] != null ? int.parse(employeeData['startDay'].toString().trim()) : null;
      monthlySalaryBasic = double.tryParse(employeeData['salary'] ?? '') ?? 0;
      monthlySalaryOther = calculateOtherSalary(employeeData['otherSalary'] ?? '[]');
      monthlySalaryOtherOnlyChecked = calculateOtherSalaryWithChecked(employeeData['otherSalary'] ?? '[]');
      fixedWorkingDay = double.tryParse(employeeData['hourlyRate'] ?? '') ?? 0;
      overtimeSalaryByBasic = double.tryParse(employeeData['overtimeSalary'] ?? '') ?? 0;
      overtimeSalaryFixed = double.tryParse(employeeData['overtimeFixed'] ?? '') ?? 0;

      // get Rewards and Penalties
      await getRewardsMap(employeeData['otherSalary']??"[]");
      print("rewards and penalties : $rewards ");
      print('$penalties');
      // penalties = getPenaltiesMap(employeeData['otherSalary']??"[]");


      weekStartDay = employeeData['leave'] ?? '';
      try{
        selectedOvertimeOption = employeeData['selectedOvertimeOption'] == "1"||employeeData['selectedOvertimeOption'] == 1 ? true : false;
      }catch(e)
      {
        print('something wrong');
      }
      isSelectedFixedHourlyRate = bool.tryParse(employeeData['isSelectedFixedHourlyRate'] ?? '') ?? false;

      shift = employeeData['shift'] ?? "day";

      isMonthly = (payPeriod == 'monthly' || payPeriod == 'hourly') ? true : false;
      isSemiMonthly = (payPeriod == 'semiMonthly') ? true : false;

      if (fixedWorkingDay != 0) {
        workingDaysInMonth = fixedWorkingDay;
      }
    }

    final result;
    if (widget.employee.salaryRules == '999') {
      result = await dbHelper.getRule(999, macId: FaceLocalData.adminMacId);
    } else {
      result = await dbHelper.getRule(int.parse(widget.employee.employeeId), macId: FaceLocalData.adminMacId);
    }

    if (result != null) {
      for (var rule in result) {
        int ruleId = int.parse(rule['ruleId']);
        switch (ruleId) {
          case 0:
            if (rule['param3'] == 'normal') {
              _selectedType = rule['param3'];
              print('now1 : $_selectedType');
              List<dynamic> workingDecoded = jsonDecode(rule['param1'] ?? '[]');
              List<dynamic> overtimeDecoded = jsonDecode(rule['param2'] ?? '[]');

              workingTimeSlots = List<Map<String, dynamic>>.from(workingDecoded);
              overtimeSlots = List<Map<String, dynamic>>.from(overtimeDecoded);
            } else if (rule['param3'] == 'special') {
              _selectedType = rule['param3'];
              try {
                List<Map<String, dynamic>> temp = await dbHelper.getAllSpecialForEmployee(
                    widget.employee.employeeId,
                    macId: FaceLocalData.adminMacId
                );

                oneEmployeeData = temp.map((map) {
                  return Map<String, String>.fromEntries(
                      map.entries.map((entry) => MapEntry(
                          entry.key,
                          entry.value is String ? entry.value : (entry.value?.toString() ?? '')
                      ))
                  );
                }).toList();
              } catch (e) {
                print("Error converting employee data: $e");
                oneEmployeeData = []; // Fallback to empty list
              }
            } else {
              _selectedType = 'normal';
              workingTimeSlots = [
                {'start': rule['param1'] ?? "00:00", 'end': rule['param2'] ?? "00:00"},
                {'start': rule['param3'] ?? "00:00", 'end': rule['param4'] ?? "00:00"}
              ];

              overtimeSlots = [
                {'start': rule['param5'] ?? "00:00", 'end': rule['param6'] ?? "00:00"}
              ];
            }

            break;

          case 2:
            if(rule['ruleStatus']==0) {
              break;
            }
            String savedDays = rule['param1'] ?? '';
            List<String> savedDaysList = savedDays.split(',');
            print("SavedDaysList : $savedDaysList");

            // Update daysChecked array
            for (int i = 0; i < weekdays.length; i++) {
              daysChecked[i] = savedDaysList.contains(weekdays[i]);
            }

            break;

          case 4:
            if(rule['ruleStatus']==0) {
              break;
            }
            lastLateTimeInMinute = int.tryParse(rule['param1'] ?? "0") ?? 0;
            break;

          case 5:
            if(rule['ruleStatus']==0) {
              break;
            }
            rule6SelectSoNoLateMinutes = true;
            minuteLate = double.tryParse(rule['param1'] ?? '') ?? 0.0;
            goAfterMinute = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;

          case 6:
            if(rule['ruleStatus']==0) {
              break;
            }
            lateTimeForCastOverTime = int.tryParse(rule['param1'] ?? '') ?? 1;
            castTimeForLateTime = int.tryParse(rule['param2'] ?? '') ?? 1;
            break;

          case 7:
            if(rule['ruleStatus']==0) {
              break;
            }
            overTimeCountPer = int.tryParse(rule['param1'] ?? '') ?? 1;
            break;

          case 8:
            if(rule['ruleStatus']==0) {
              break;
            }
            // weekendOvertimeRate = double.tryParse(rule['param1'] ?? '') ?? 0.0;
            weekendOverTimeMultiplyRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;

          case 9:
            if(rule['ruleStatus']==0) {
              break;
            }
            // holidayOvertimeRate = double.tryParse(rule['param1'] ?? '') ?? 0.0;
            holidayOverTimeMultiplyRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;

          case 10:
            if(rule['ruleStatus']==0) {
              break;
            }
            try {
              // print('rule10: $rule');
              final List<dynamic> decoded = jsonDecode(rule['param1'] ?? '[]');

              EveryLeaveDayCost = List<Map<String, dynamic>>.from(decoded);
              print('rule10 after: $EveryLeaveDayCost');
            } catch (e) {
              print("Error decoding JSON: $e");
            }
            break;

          case 12:
            if(rule['ruleStatus']==0) {
              break;
            }
            try {
              final rows = await dbHelper.getReplaceDay(int.parse(widget.employee!.employeeId!),
                  macId: FaceLocalData.adminMacId);

              final Map<DateTime, DateTime?> tmp = {};
              for (final r in rows) {
                final date = DateTime.parse(r['date'] as String);
                final rdate = (r['rdate'] == null || (r['rdate'] as String).isEmpty)
                    ? null
                    : DateTime.parse(r['rdate'] as String);
                tmp[date] = rdate;
                if(rdate!=null)_onlyReplaceDays.add(rdate);
              }

              _selectReplaceDays = tmp;
            } catch (e) {
              print('replaceDay:problem');
            }

            break;

          case 13:
            if(rule['ruleStatus']==0) {
              break;
            }
            oneDayAbsenceCostDay = int.tryParse(rule['param2'] ?? '') ?? 0;
            break;

          case 14:
            if(rule['ruleStatus']==0) {
              break;
            }
            unitProduce = int.tryParse(rule['param1'] ?? '') ?? 0;
            unitRate = double.tryParse(rule['param2'] ?? '') ?? 0;
            break;

          case 15:
            if(rule['ruleStatus']==0) {
              break;
            }
            latePenalty = double.tryParse(rule['param1'] ?? '') ?? 0;
            break;

          case 16:
            if(rule['ruleStatus']==0) {
              break;
            }
            earlyPenalty = double.tryParse(rule['param1'] ?? '') ?? 0;
            break;

          case 18:
            if(rule['ruleStatus']==0) {
              break;
            }
            hourlyLateTime = double.tryParse(rule['param1'] ?? '') ?? 0;
            hourlyRateForLate = double.tryParse(rule['param2'] ?? '') ?? 0;

            break;

          case 19:
            if(rule['ruleStatus']==0) {
              break;
            }
            graceTime = double.tryParse(rule['param1'] ?? '') ?? 0;
            fixedPenalty = double.tryParse(rule['param2'] ?? '') ?? 0;
            break;

          case 20:
            if(rule['ruleStatus']==0) {
              break;
            }
            incrementalRate = double.tryParse(rule['param1'] ?? '') ?? 0;
            break;

          case 21:
            if(rule['ruleStatus']==0) {
              break;
            }
            dayRate = double.tryParse(rule['param1'] ?? '') ?? 0;
            nightRate = double.tryParse(rule['param2'] ?? '') ?? 0;
            break;

          case 22:
            if(rule['ruleStatus']==0) {
              break;
            }
            castPerMissPunch = double.tryParse(rule['param1'] ?? '') ?? 0;
            missedPunchAcceptance = int.tryParse(rule['param2'] ?? '') ?? 0;
            break;
          case 23:
            if(rule['ruleStatus']==0) {
              break;
            }
            overtimePayOrNot = bool.tryParse(rule['param1'] ?? '') ?? false;
            // print('OverTimePayorNot: $overtimePayOrNot');
            normalOvertimeRate = double.tryParse(rule['param2'] ?? '') ?? 0.0;
            break;
        }
      }
    }

    if (widget.employee.salaryRules == '999') {
      _selectMissPunchDocuments = await dbHelper.getPunchDocumentsByEmpId(999, macId: FaceLocalData.adminMacId);
    } else {
      _selectMissPunchDocuments = await dbHelper.getPunchDocumentsByEmpId(int.parse(widget.employee.employeeId),
          macId: FaceLocalData.adminMacId);
    }
    _selectedPunchDocument = _selectMissPunchDocuments.map((punchData) => DateTime.parse(punchData['date'])).toList();

    if (widget.employee.salaryRules == '999') {
      _selectLatePunchDocuments = await dbHelper.getLatePunchDocumentsByEmpId(999, macId: FaceLocalData.adminMacId);
    } else {
      _selectLatePunchDocuments = await dbHelper.getLatePunchDocumentsByEmpId(int.parse(widget.employee.employeeId),
          macId: FaceLocalData.adminMacId);
    }

    _selectedLatePunchDocumentDates = _selectLatePunchDocuments.map((punchData) => DateTime.parse(punchData['date'])).toList();

    final holidays;
    if (widget.employee.salaryRules == '999') {
      holidays = await dbHelper.getHolidays(999, macId: FaceLocalData.adminMacId);
    } else {
      holidays = await dbHelper.getHolidays(int.parse(widget.employee.employeeId), macId: FaceLocalData.adminMacId);
    }

    _selectedHolidays = holidays.map<DateTime>((holiday) => DateTime.parse(holiday['date'])).toList();

    final generalDay;
    if (widget.employee.salaryRules == '999') {
      generalDay = await dbHelper.getGeneralDay(999, macId: FaceLocalData.adminMacId);
    } else {
      generalDay = await dbHelper.getGeneralDay(int.parse(widget.employee.employeeId), macId: FaceLocalData.adminMacId);
    }
    // print('generalDay :${generalDay.toString()}');

    // generalDay
    //     .map((item) =>
    // 'Date: ${item['date']}, Type: ${item['date'].runtimeType}')
    //     .forEach(print);
    // print('generalDay 1');

    _selectedGeneralDays = generalDay.map<DateTime>((item) => DateTime.parse(item['date'])).toList();

    // print('generalDay 2');

    String ruleEmpId = "999";
    if (widget.employee.salaryRules != ruleEmpId) {
      ruleEmpId = widget.employee.employeeId;
    }

    await _loadMaternalDays(ruleEmpId);
    await _loadMarriageDays(ruleEmpId);
    await _loadPaternalDays(ruleEmpId);
    await _loadCasualDays(ruleEmpId);
    await _loadSickDays(ruleEmpId);
    await _loadEarnedDays(ruleEmpId);
    await _loadOtherDays(ruleEmpId);
    await _loadWithoutPayDays(ruleEmpId);
    await _loadRestDays(ruleEmpId);
  }

  Future<void> _loadMaternalDays(String empId) async {
    final maternalDays = await dbHelper.getMaternalLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempMaternalLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraMaternalLeave = {};

    for (var row in maternalDays) {
      // Assuming row is a Map with a field containing your json string
      // e.g., row['data'] or row['maternalLeaveDay']
      final data = jsonDecode(row['date']); // adjust key if needed

      DateTime date = DateTime.parse(data['date']);
      tempMaternalLeave.add(date);

      List<TimeOfDay> extra = [];
      // print('data part : ${data['start']}');
      if (data['start'] != null) {
        List<String> startParts = data['start'].split(':');
        if(startParts.length>=2)
        {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
            minute: int.parse(startParts[1].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
          ));
        }

      }
      if (data['end'] != null) {
        List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
            minute: int.parse(endParts[1].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraMaternalLeave[date] = extra;
      }
    }

    setState(() {
      _selectedMaternalLeave = tempMaternalLeave.toList();
      _extraMaternalLeave = tempExtraMaternalLeave;
    });
  }

  Future<void> _loadMarriageDays(String empId) async {
    final marriageDays = await dbHelper.getMarriageLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempMarriageLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraMarriageLeave = {};

    for (var row in marriageDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column name storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempMarriageLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraMarriageLeave[date] = extra;
      }
    }

    setState(() {
      _selectedMarriageLeave = tempMarriageLeave.toList();
      _extraMarriageLeave = tempExtraMarriageLeave;
    });
  }

  Future<void> _loadPaternalDays(String empId) async {
    final paternalDays = await dbHelper.getPaternalLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempPaternalLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraPaternalLeave = {};

    for (var row in paternalDays) {
      // decode json string stored in DB
      final data = jsonDecode(row['date']); // adjust key if different

      DateTime date = DateTime.parse(data['date']);
      tempPaternalLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraPaternalLeave[date] = extra;
      }
    }

    setState(() {
      _selectedPaternalLeave = tempPaternalLeave.toList();
      _extraPaternalLeave = tempExtraPaternalLeave;
    });
  }

  Future<void> _loadCasualDays(String empId) async {
    final casualDays = await dbHelper.getCasualLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempCasualLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraCasualLeave = {};

    for (var row in casualDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempCasualLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraCasualLeave[date] = extra;
      }
    }

    setState(() {
      _selectedCasualLeave = tempCasualLeave.toList();
      _extraCasualLeave = tempExtraCasualLeave;
    });
  }

  Future<void> _loadSickDays(String empId) async {
    final sickDays = await dbHelper.getSickLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempSickLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraSickLeave = {};

    for (var row in sickDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempSickLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraSickLeave[date] = extra;
      }
    }

    setState(() {
      _selectedSickLeave = tempSickLeave.toList();
      // print('_sickLeave : $_sickLeave');
      _extraSickLeave = tempExtraSickLeave;
    });
  }

  Future<void> _loadEarnedDays(String empId) async {
    final earnedDays = await dbHelper.getEarnedLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempEarnedLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraEarnedLeave = {};

    for (var row in earnedDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempEarnedLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraEarnedLeave[date] = extra;
      }
    }

    setState(() {
      _selectedEarnedLeave = tempEarnedLeave.toList();
      _extraEarnedLeave = tempExtraEarnedLeave;
    });
  }

  Future<void> _loadOtherDays(String empId) async {
    final otherDays = await dbHelper.getOtherLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    Set<DateTime> tempOtherLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraOtherLeave = {};

    for (var row in otherDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempOtherLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> endParts = data['end'].split(':');
        if(endParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtraOtherLeave[date] = extra;
      }
    }

    setState(() {
      _selectedOtherLeave = tempOtherLeave.toList();
      _extraOtherLeave = tempExtraOtherLeave;
    });
  }

  Future<void> _loadWithoutPayDays(String empId) async {
    final rows = await dbHelper.getWithoutPayLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    final Set<DateTime> tempDays = {};
    final Map<DateTime, List<TimeOfDay>> tempExtra = {};

    for (final row in rows) {
      final data = jsonDecode(row['date']); // JSON stored in 'date' column
      final DateTime date = DateTime.parse(data['date']);
      tempDays.add(date);

      final List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> parts = (data['start'] as String).split(':');
        if(parts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> parts = (data['end'] as String).split(':');
        if(parts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtra[date] = extra;
      }
    }

    setState(() {
      _selectedWithoutPayLeave = tempDays.toList();
      _extraWithoutPayLeave = tempExtra;
    });
  }

  Future<void> _loadRestDays(String empId) async {
    final rows = await dbHelper.getRestLeaveDay(int.parse(empId), macId: FaceLocalData.adminMacId);

    final Set<DateTime> tempDays = {};
    final Map<DateTime, List<TimeOfDay>> tempExtra = {};

    for (final row in rows) {
      // 'date' column contains a JSON string like {"date": "...", "start": "HH:mm", "end": "HH:mm"}
      final data = jsonDecode(row['date']);

      final DateTime date = DateTime.parse(data['date']);
      tempDays.add(date);

      final List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final List<String> parts = (data['start'] as String).split(':');
        if(parts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final List<String> parts = (data['end'] as String).split(':');
        if(parts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          ));
        }
      }

      if (extra.isNotEmpty) {
        tempExtra[date] = extra;
      }
    }

    setState(() {
      _selectRestLeave = tempDays.toList();
      _extraRestLeave = tempExtra;
    });
  }

  Future<void> _loadAttendanceData() async {
    await assignValue();
    List<Map<String, dynamic>> allAttendanceData = widget.list.map((entry) => entry.toMap()).toList();
    // print('all attendance pass: $allAttendanceData');
    int empID = int.parse(widget.employee.employeeId);

    if (isMonthly) {
      //nothing
    } else if (isSemiMonthly) {
      semiLength.clear();
      semiLength = await dbHelper.getDistinctSemiIDs(empID, macId: FaceLocalData.adminMacId);

      if (currentSemiIndex == 0) {
        currentSemiIndex = currentSemiIndex + semiLength.length;
      }
    } else {
      weekLength.clear();
      weekLength = await dbHelper.getDistinctWeekIDs(empID, macId: FaceLocalData.adminMacId);
      if (currentWeekIndex == 0) {
        currentWeekIndex = currentWeekIndex + weekLength.length;
      }
    }

    List<Map<String, dynamic>> activeRules = await getActiveRules(empID);

    double daySalary = 0;
    double daySalaryWithChecked = 0;
    double monthlySalary = monthlySalaryBasic + monthlySalaryOther;
    double monthlySalaryWithChecked = monthlySalaryBasic +monthlySalaryOtherOnlyChecked;
    // print('monthly salary: $monthlySalary');
    setState(() {});


    setState(() {
      _isDataGetting = false;
    });

    valuesList = buildAttendanceValues(allAttendanceData, widget.fromDate, widget.toDate);

    workingDaysInSemiMonth = calculateWorkingDaysInSemiMonth(widget.currentMonth.year, widget.currentMonth.month,
        _selectedHolidays, weekendDayIndices, _selectedGeneralDays);


    if (payPeriod == 'normalMonthly') {
      if (isSelectedFixedHourlyRate) {
        daySalary = overtimeSalaryByBasic;
      } else {
        daySalary = (monthlySalary / workingDaysInNormalMonth);
        daySalaryWithChecked = (monthlySalaryWithChecked / workingDaysInNormalMonth);
      }
      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = (daySalary / perDayWorkingHour);
      }
      await _calculatePayMonthly(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
    } else if (payPeriod == 'monthly') {
      if (isSelectedFixedHourlyRate) {
        daySalary = overtimeSalaryByBasic;
      } else {
        daySalary = (monthlySalary / workingDaysInMonth);
        daySalaryWithChecked = (monthlySalaryWithChecked / workingDaysInMonth);
      }
      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = (daySalary / perDayWorkingHour);
      }
      await _calculatePayMonthly(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
    } else if (payPeriod == 'hourly') {
      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = monthlySalary;
      }
      // _calculatePayHourly(overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
      await _calculatePayHourlyWithRules(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID,fixedWorkingDay);
    } else if (payPeriod == 'weekly') {
      if (isSelectedFixedHourlyRate) {
        daySalary = overtimeSalaryByBasic;
      } else {
        daySalary = (monthlySalary / workingDaysInWeek);
        daySalaryWithChecked = (monthlySalaryWithChecked/workingDaysInWeek);
      }

      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = (daySalary / perDayWorkingHour);
      }

      await _calculatePayMonthly(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
    } else if (payPeriod == 'semiMonthly') {
      if (isSelectedFixedHourlyRate) {
        daySalary = overtimeSalaryByBasic;
      } else {
        daySalary = (monthlySalary / workingDaysInSemiMonth);
        daySalaryWithChecked = (monthlySalaryWithChecked/workingDaysInSemiMonth);
      }

      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = (daySalary / perDayWorkingHour);
      }
      await _calculatePayMonthly(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
    } else if (payPeriod == 'biWeekly') {
      if (isSelectedFixedHourlyRate) {
        daySalary = overtimeSalaryByBasic;
      } else {
        daySalary = (monthlySalary / workingDaysInBiWeek);
        daySalaryWithChecked = (monthlySalaryWithChecked/workingDaysInBiWeek);
      }

      if (selectedOvertimeOption) {
        overtimeRate = overtimeSalaryFixed;
      } else {
        overtimeRate = (daySalary / perDayWorkingHour);
      }

      await _calculatePayMonthly(activeRules, overtimeRate, monthlySalary,monthlySalaryWithChecked, empID);
    }

    displayValuesList = await buildAttendanceValuesWithLeaveMark(allAttendanceData, widget.fromDate, widget.toDate);
    setState(() {
      _isCalCulating = false;
    });
  }

  List<List<String>> buildAttendanceValues(
      List<Map<String, dynamic>> allAttendanceData,
      DateTime? fromDate,
      DateTime? toDate,
      ) {
    if (fromDate == null || toDate == null) return [];

    // Convert to map for quick lookup by date (yyyy-MM-dd)
    final dataMap = {
      for (var row in allAttendanceData) row['date'].toString().split('T').first: row,
    };
    // print('dataMap: $dataMap');

    List<List<String>> result = [];

// Find the maximum size of the times list by looking at all the rows
    int maxSize = 0;
    for (var row in dataMap.values) {
      List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
      maxSize = max(maxSize, decoded.length);
    }

// Iterate day by day
    for (DateTime date = fromDate; !date.isAfter(toDate); date = date.add(const Duration(days: 1))) {
      final key = date.toIso8601String().split('T').first;
      final row = dataMap[key];
      // print('key: $key');
      // print('row: $row');
      List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
      String count = row?['out1'] ?? "0";
      // Fill the times list with "00:00" if it's smaller than the maximum size
      List<String> times = List<String>.from(decoded);
      int useSize = (count == '0') ? maxSize : int.tryParse(count) ?? 0;
      while (times.length < useSize) {
        times.add("00:00");
      }

      // print('dataMap Times : $times');

      result.add([
        key, // only day part
        ...times,
      ]);
    }

    // print('All together : $result');
    for (var x in result) {
      print('x : $x\n');
    }

    return result;
  }

  List<List<String>> buildAttendanceValuesWithLeaveMark(
      List<Map<String, dynamic>> allAttendanceData,
      DateTime? fromDate,
      DateTime? toDate,
      ) {

    if (fromDate == null || toDate == null) return [];

    final dataMap = {
      for (var row in allAttendanceData) row['date'].toString().split('T').first: row,
    };

    List<List<String>> result = [];

    int maxSize = 0;
    for (var row in dataMap.values) {
      List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
      maxSize = max(maxSize, decoded.length);
    }

    String dateKey(DateTime d) => d.toIso8601String().split('T').first;
    String formatTimeOfDay(TimeOfDay t) {
      final h = t.hour.toString().padLeft(2, '0');
      final m = t.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }

    int minutesDiff(TimeOfDay start, TimeOfDay end) {
      final s = start.hour * 60 + start.minute;
      final e = end.hour * 60 + end.minute;
      return max(0, e - s);
    }

    bool containsDate(List<DateTime> list, DateTime d) {
      final k = dateKey(d);
      return list.any((x) => dateKey(x) == k);
    }

    List<TimeOfDay> extrasFor(Map<DateTime, List<TimeOfDay>> m, DateTime d) {
      final k = dateKey(d);
      for (final key in m.keys) {
        if (dateKey(key) == k) return m[key] ?? [];
      }
      return [];
    }

    for (DateTime date = fromDate; !date.isAfter(toDate); date = date.add(const Duration(days: 1))) {
      final key = dateKey(date);
      final row = dataMap[key];

      List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
      String count = row?['out1'] ?? "0";

      // Base times from decoded (strings like "08:30")
      List<String> times = List<String>.from(decoded.map((e) => e.toString()));
      List<String> hourlyLeaveData = []; // Separate list for hourly leave data

      // --- Inline leave-check logic (updated) ---
      bool isAnyLeave = false;
      bool isFullLeave = false;
      String? leaveType;
      List<TimeOfDay> leaveExtras = [];
      int totalExtraMinutes = 0;

      // Check full-day selected lists first
      final fullChecks = [
        {'type': 'maternal', 'list': _selectedMaternalLeave, 'extra': _extraMaternalLeave},
        {'type': 'paternal', 'list': _selectedPaternalLeave, 'extra': _extraPaternalLeave},
        {'type': 'marriage', 'list': _selectedMarriageLeave, 'extra': _extraMarriageLeave},
        {'type': 'sick', 'list': _selectedSickLeave, 'extra': _extraSickLeave},
        {'type': 'casual', 'list': _selectedCasualLeave, 'extra': _extraCasualLeave},
        {'type': 'earned', 'list': _selectedEarnedLeave, 'extra': _extraEarnedLeave},
        {'type': 'rest', 'list': _selectRestLeave, 'extra': _extraRestLeave},
        {'type': 'withoutPay', 'list': _selectedWithoutPayLeave, 'extra': _extraWithoutPayLeave},
        {'type': 'other', 'list': _selectedOtherLeave, 'extra': _extraOtherLeave},
      ];

      for (final c in fullChecks) {
        final list = c['list'] as List<DateTime>;
        if (containsDate(list, date)) {
          final extrasMap = c['extra'] as Map<DateTime, List<TimeOfDay>>;
          final extras = extrasFor(extrasMap, date);

          if (extras.isEmpty) {
            // Full-day leave
            isAnyLeave = true;
            isFullLeave = true;
            leaveType = c['type'] as String;
            leaveExtras = [];
            totalExtraMinutes = 0;
          } else {
            // Hourly/partial leave (keep attendance times)
            isAnyLeave = true;
            isFullLeave = false;
            leaveType = c['type'] as String;
            leaveExtras = extras;
            for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
              totalExtraMinutes += minutesDiff(leaveExtras[i], leaveExtras[i + 1]);
            }
          }
          break;
        }
      }

      // If not found in selected lists, check extras maps alone (partial leave cases)
      if (!isAnyLeave) {
        final partialMaps = [
          {'type': 'maternal', 'map': _extraMaternalLeave},
          {'type': 'paternal', 'map': _extraPaternalLeave},
          {'type': 'marriage', 'map': _extraMarriageLeave},
          {'type': 'sick', 'map': _extraSickLeave},
          {'type': 'casual', 'map': _extraCasualLeave},
          {'type': 'earned', 'map': _extraEarnedLeave},
          {'type': 'rest', 'map': _extraRestLeave},
          {'type': 'withoutPay', 'map': _extraWithoutPayLeave},
          {'type': 'other', 'map': _extraOtherLeave},
        ];

        for (final p in partialMaps) {
          final m = p['map'] as Map<DateTime, List<TimeOfDay>>;
          final extras = extrasFor(m, date);
          if (extras.isNotEmpty) {
            isAnyLeave = true;
            isFullLeave = false;
            leaveType = p['type'] as String;
            leaveExtras = extras;
            for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
              totalExtraMinutes += minutesDiff(leaveExtras[i], leaveExtras[i + 1]);
            }
            break;
          }
        }
      }

      // --- Apply markers based on discovered leave info ---
      if (isFullLeave) {
        // Full-day leave: replace attendance with leave markers
        times = [];
        times.add('L:${leaveType ?? 'full'}');

        // Add any extra time ranges for full leave (if applicable)
        for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
          final s = formatTimeOfDay(leaveExtras[i]);
          final e = formatTimeOfDay(leaveExtras[i + 1]);
          times.add('Ex:$s-$e');
        }
        if (totalExtraMinutes > 0) times.add('EX:$totalExtraMinutes');

      } else if (isAnyLeave && !isFullLeave) {
        // Hourly/partial leave: keep normal attendance times, add hourly leave data at the end
        hourlyLeaveData.add('Type:\n${leaveType ?? 'hourly'}');

        // Add hourly leave time ranges
        for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
          final s = formatTimeOfDay(leaveExtras[i]);
          final e = formatTimeOfDay(leaveExtras[i + 1]);
          hourlyLeaveData.add('S:$s-E:$e');
        }

        // Add total minutes for hourly leave
        // if (totalExtraMinutes > 0) {
        //   hourlyLeaveData.add('TOTAL_MIN:$totalExtraMinutes');
        // }
      }

      // Decide how many columns to output for normal attendance data
      int useSize = (count == '0') ? maxSize : int.tryParse(count) ?? times.length;

      // For normal attendance (non-full-leave days), pad with "00:00"
      if (!isFullLeave) {
        while (times.length < useSize) {
          times.add("00:00");
        }
      } else {
        // For full leave days, pad with "leave" markers if needed
        while (times.length < useSize) {
          times.add('leave');
        }
      }

      // Build the final row: [date, normal_times..., hourly_leave_data...]
      List<String> rowData = [key];
      // print('key : $rowData $absentDays');
      if(rowData.isNotEmpty&&absentDays.contains(rowData[0]))
      {
        List<String> absentString = [];
        while (absentString.length < useSize) {
          absentString.add('Absent');
        }
        rowData.addAll(absentString);

      }
      else if(rowData.isNotEmpty&&hasZeroAndNonZeroTime(times))
      {
        times =markZeroTimes(times);
        rowData.addAll(times);
      }
      else
      {
        rowData.addAll(times);
        rowData.addAll(hourlyLeaveData);
      }


      result.add(rowData);
    }

    return result;
  }
  // List<List<String>> buildAttendanceValuesWithLeaveMark(
  //     List<Map<String, dynamic>> allAttendanceData,
  //     DateTime? fromDate,
  //     DateTime? toDate,
  //     ) {
  //
  //   if (fromDate == null || toDate == null) return [];
  //
  //
  //   final dataMap = {
  //     for (var row in allAttendanceData) row['date'].toString().split('T').first: row,
  //   };
  //
  //   List<List<String>> result = [];
  //
  //
  //   int maxSize = 0;
  //   for (var row in dataMap.values) {
  //     List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
  //     maxSize = max(maxSize, decoded.length);
  //   }
  //
  //
  //   String dateKey(DateTime d) => d.toIso8601String().split('T').first;
  //   String formatTimeOfDay(TimeOfDay t) {
  //     final h = t.hour.toString().padLeft(2, '0');
  //     final m = t.minute.toString().padLeft(2, '0');
  //     return '$h:$m';
  //   }
  //
  //   int minutesDiff(TimeOfDay start, TimeOfDay end) {
  //     final s = start.hour * 60 + start.minute;
  //     final e = end.hour * 60 + end.minute;
  //     return max(0, e - s);
  //   }
  //
  //   bool containsDate(List<DateTime> list, DateTime d) {
  //     final k = dateKey(d);
  //     return list.any((x) => dateKey(x) == k);
  //   }
  //
  //   List<TimeOfDay> extrasFor(Map<DateTime, List<TimeOfDay>> m, DateTime d) {
  //     final k = dateKey(d);
  //     for (final key in m.keys) {
  //       if (dateKey(key) == k) return m[key] ?? [];
  //     }
  //     return [];
  //   }
  //
  //   for (DateTime date = fromDate; !date.isAfter(toDate); date = date.add(const Duration(days: 1))) {
  //     final key = dateKey(date);
  //     final row = dataMap[key];
  //
  //     List<dynamic> decoded = jsonDecode(row?['in1'] ?? "[]");
  //     String count = row?['out1'] ?? "0";
  //
  //     // Base times from decoded (strings like "08:30")
  //     List<String> times = List<String>.from(decoded.map((e) => e.toString()));
  //
  //     // --- Inline leave-check logic (updated) ---
  //     bool isAnyLeave = false;
  //     bool isFullLeave = false;
  //     String? leaveType;
  //     List<TimeOfDay> leaveExtras = [];
  //     int totalExtraMinutes = 0;
  //
  //     // Check full-day selected lists first (but interpret empty extras => full-day,
  //     // non-empty extras => hourly/partial leave)
  //     final fullChecks = [
  //       {'type': 'maternal', 'list': _selectedMaternalLeave, 'extra': _extraMaternalLeave},
  //       {'type': 'paternal', 'list': _selectedPaternalLeave, 'extra': _extraPaternalLeave},
  //       {'type': 'marriage', 'list': _selectedMarriageLeave, 'extra': _extraMarriageLeave},
  //       {'type': 'sick', 'list': _selectedSickLeave, 'extra': _extraSickLeave},
  //       {'type': 'casual', 'list': _selectedCasualLeave, 'extra': _extraCasualLeave},
  //       {'type': 'earned', 'list': _selectedEarnedLeave, 'extra': _extraEarnedLeave},
  //       {'type': 'rest', 'list': _selectRestLeave, 'extra': _extraRestLeave},
  //       {'type': 'without_pay', 'list': _selectedWithoutPayLeave, 'extra': _extraWithoutPayLeave},
  //       {'type': 'other', 'list': _selectedOtherLeave, 'extra': _extraOtherLeave},
  //     ];
  //
  //     for (final c in fullChecks) {
  //       final list = c['list'] as List<DateTime>;
  //       if (containsDate(list, date)) {
  //         // Found date in selected list. Now check extras for that date:
  //         final extrasMap = c['extra'] as Map<DateTime, List<TimeOfDay>>;
  //         final extras = extrasFor(extrasMap, date);
  //
  //         if (extras.isEmpty) {
  //           // NO extra ranges => treat as full-day leave
  //           isAnyLeave = true;
  //           isFullLeave = true;
  //           leaveType = c['type'] as String;
  //           leaveExtras = [];
  //           totalExtraMinutes = 0;
  //         } else {
  //           // Extras present => treat as hourly/partial leave (keep attendance times)
  //           isAnyLeave = true;
  //           isFullLeave = false;
  //           leaveType = c['type'] as String;
  //           leaveExtras = extras;
  //           for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
  //             totalExtraMinutes += minutesDiff(leaveExtras[i], leaveExtras[i + 1]);
  //           }
  //         }
  //         break; // first selected-list match handled
  //       }
  //     }
  //
  //     // If not found in selected lists, check extras maps alone (partial leave cases)
  //     if (!isAnyLeave) {
  //       final partialMaps = [
  //         {'type': 'maternal', 'map': _extraMaternalLeave},
  //         {'type': 'paternal', 'map': _extraPaternalLeave},
  //         {'type': 'marriage', 'map': _extraMarriageLeave},
  //         {'type': 'sick', 'map': _extraSickLeave},
  //         {'type': 'casual', 'map': _extraCasualLeave},
  //         {'type': 'earned', 'map': _extraEarnedLeave},
  //         {'type': 'rest', 'map': _extraRestLeave},
  //         {'type': 'without_pay', 'map': _extraWithoutPayLeave},
  //         {'type': 'other', 'map': _extraOtherLeave},
  //       ];
  //       for (final p in partialMaps) {
  //         final m = p['map'] as Map<DateTime, List<TimeOfDay>>;
  //         final extras = extrasFor(m, date);
  //         if (extras.isNotEmpty) {
  //           isAnyLeave = true;
  //           isFullLeave = false;
  //           leaveType = p['type'] as String;
  //           leaveExtras = extras;
  //           for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
  //             totalExtraMinutes += minutesDiff(leaveExtras[i], leaveExtras[i + 1]);
  //           }
  //           break;
  //         }
  //       }
  //     }
  //
  //     // --- Apply markers based on discovered leave info ---
  //     if (isFullLeave) {
  //       // Full-day leave: discard recorded attendance times (or keep if you want)
  //       times = [];
  //       times.add('L:${leaveType ?? 'full'}');
  //       // No extras expected, but keep code consistent (in case)
  //       for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
  //         final s = formatTimeOfDay(leaveExtras[i]);
  //         final e = formatTimeOfDay(leaveExtras[i + 1]);
  //         times.add('EX:$s-$e');
  //       }
  //       if (totalExtraMinutes > 0) times.add('EX:$totalExtraMinutes');
  //     } else if (isAnyLeave && !isFullLeave) {
  //       // Partial/hourly leave: keep recorded times and append PARTIAL_LEAVE ranges
  //       for (int i = 0; i + 1 < leaveExtras.length; i += 2) {
  //         final s = formatTimeOfDay(leaveExtras[i]);
  //         final e = formatTimeOfDay(leaveExtras[i + 1]);
  //         times.add('Hour\nS:$s');
  //         times.add('Hour\nE:$e');
  //       }
  //       if (totalExtraMinutes > 0) times.add('Min:$totalExtraMinutes');
  //     }
  //
  //     // Decide how many columns to output:
  //     int useSize = (count == '0') ? maxSize : int.tryParse(count) ?? times.length;
  //
  //     // Ensure times list has at least useSize elements (pad with "00:00" or leave markers)
  //     while (times.length < useSize) {
  //       if (isFullLeave && times.isNotEmpty && times.first.startsWith('L')) {
  //         times.add('leave');
  //       } else {
  //         times.add("00:00");
  //       }
  //     }
  //
  //     result.add([
  //       key,
  //       ...times,
  //     ]);
  //   }
  //
  //   return result;
  // }

  List<String> markZeroTimes(List<String> times) {
    print('markZeroTimes : $times');

    return times.map((time) {
      if (time == '00:00') {
        return 'L#00:00';
      } else {
        return time;
      }
    }).toList();
  }

  bool hasZeroAndNonZeroTime(List<String> times) {
    bool hasZero = false;
    bool hasNonZero = false;

    for (var time in times) {
      // Skip invalid formats
      if (time.length != 5 || time[2] != ':') continue;

      if (time == '00:00') {
        hasZero = true;
      } else {
        hasNonZero = true;
      }

      // If both conditions are met, we can return early
      if (hasZero && hasNonZero) {
        return true;
      }
    }

    return false;
  }


  Future<void> _calculatePayMonthly(
      List<Map<String, dynamic>> activeRules, double overtimeRateOfUser, double monthlySalary,double monthlySalaryWithChecked, int empID) async {
    if (valuesList.isEmpty) {
      return;
    }

    // print('widget list : ${widget.list.length} and value list : ${valuesList.length}');
    for (int i =0;i<valuesList.length;i++) {
      if(i>=widget.list.length)
      {
        print("Absent date :outside ${valuesList[i][0]}");
        absentCountAfterToday++;
        // totalAbsentCount++;
        // absentDays.add(valuesList[i][0]);
        continue;
      }
      DateTime date = DateTime.parse(valuesList[i][0]);


      //punch Document
      bool hasPunchDocument = _selectedPunchDocument.contains(date);
      bool hasCutSalary = false;

      for (var document in _selectMissPunchDocuments) {
        final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
        String formattedDate = dateFormatter.format(date);

        if (document['date'] == formattedDate && document['CutSalary'] == 'Yes') {
          hasCutSalary = true;
          break;
        }
      }

      //Late Time punch Document
      bool hasLatePunchDocument = _selectedLatePunchDocumentDates.contains(date);
      bool hasLateCutSalary = false;
      TimeOfDay? startTime;
      TimeOfDay? endTime;

      for (var document in _selectLatePunchDocuments) {
        final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
        String formattedDate = dateFormatter.format(date);

        if(document['startTime']!=null)
        {
          startTime = TimeOfDay(hour: int.parse(document['startTime'].toString().split(':').first), minute: int.parse(document['startTime'].toString().split(':').last));
          endTime = TimeOfDay(hour: int.parse(document['endTime'].toString().split(':').first), minute: int.parse(document['endTime'].toString().split(':').last));
        }
        if (document['date'].toString().split('T').first == formattedDate && document['CutSalary'] == 'Yes') {
          // print('date : ${document['date']} and date : $formattedDate');
          hasLateCutSalary = true;
          break;
        }
      }

      //Render Times Rules and count
      if (_selectedType == 'normal') {
        workingTimeLengthCount = workingTimeSlots.length * 2;
        overtimeTimeLengthCount = overtimeSlots.length * 2;
      } else if (_selectedType == 'special') {
        Map<String, String>? todayRow;
        for (var t in oneEmployeeData) {
          if (t['date'] == date.toIso8601String().split("T").first &&
              t['empId'] == widget.employee.employeeId.toString()) {
            todayRow = t;
            break; // Exit loop once we find the first match
          }
        }
        if (todayRow != null) {
          workingTimeSlots = List<Map<String, dynamic>>.from(jsonDecode(todayRow['param1'] ?? "[]"));
          overtimeSlots = List<Map<String, dynamic>>.from(jsonDecode(todayRow['param2'] ?? "[]"));
          print('current workingTimeSlots ${workingTimeSlots.length} : values: $workingTimeSlots overtimeSlots : ${overtimeSlots.length} : values : $overtimeSlots');

        }
        else
        {
          Map<String, dynamic>? rule0Map = await faceDatabaseHelper().getRuleDetail(999, 0,macId: FaceLocalData.adminMacId);
          RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
          workingTimeSlots = List<Map<String, dynamic>>.from(jsonDecode(rulesModel.param1 ?? "[]"));
          overtimeSlots = List<Map<String, dynamic>>.from(jsonDecode(rulesModel.param2 ?? "[]"));


        }
        print('current workingTimeSlots ${workingTimeSlots.length} overtimeSlots : ${overtimeSlots.length}');

        workingTimeLengthCount = workingTimeSlots.length * 2;
        overtimeTimeLengthCount = overtimeSlots.length * 2;

      } else {
        workingTimeLengthCount = 4;
        overtimeTimeLengthCount = 2;
      }
      String? middleTime = await findMiddleTime(workingTimeSlots);

      await anyLeaveTodayOrNot(date);

      // 1 Replacement second date check
      // print('replaceDay : ${_selectReplaceDays[date]} && $date');
      if (_onlyReplaceDays.contains(date)) {
        continue;
      }
      //  full leave day
      //   print('currentLeavetype : $date $currentLeaveType $_extraCurrentLeave');
      if (currentLeaveType != null &&
          (_extraCurrentLeave == null || (_extraCurrentLeave != null && _extraCurrentLeave!.isEmpty))) {
        if (currentLeaveType == askForLeave[6]) {
          withoutPayLeaveCount++;
        }
        if (currentLeaveType == askForLeave[8]) {
          otherLeaveCount++;
        }
        if(currentLeaveType == askForLeave[3])
        {
          sickLeaveCount++;
        }
        continue;
      } else if (currentLeaveType != null &&
          (_extraCurrentLeave != null && _extraCurrentLeave!.isNotEmpty) &&
          _extraCurrentLeave!.length == 2) {
        if (currentLeaveType == askForLeave[6]) {
          withoutPayLeaveTotalMinutes += differenceInMinutesTimeOfDay(_extraCurrentLeave![1], _extraCurrentLeave![0]);
          // print('withoutPayleaveTotalMinutes $i: $withoutPayLeaveTotalMinutes');
        }
        else if (currentLeaveType == askForLeave[3]) {
          sickLeaveTotalMinutes += differenceInMinutesTimeOfDay(_extraCurrentLeave![1], _extraCurrentLeave![0]);
          // print('otherleaveTotalMinutes : $sickLeaveTotalMinutes');
        }
        else if (currentLeaveType == askForLeave[8]) {
          otherLeaveTotalMinutes += differenceInMinutesTimeOfDay(_extraCurrentLeave![1], _extraCurrentLeave![0]);
          // print('otherleaveTotalMinutes : $otherLeaveTotalMinutes');
        }else
        {
          hourlyTotalLeaveTimeInMinutes+=differenceInMinutesTimeOfDay(_extraCurrentLeave![1], _extraCurrentLeave![0]);
          // print('hourlytotalLeaveTimeInMinutes $i: $hourlyTotalLeaveTimeInMinutes');
        }

      }

      List<String> allWorkingTimeRules = [];
      List<String> allOvertimeRules = [];

      for (int j = 0; j < workingTimeSlots.length; j++) {
        allWorkingTimeRules.add(workingTimeSlots[j]['start'] ?? "00:00");
        allWorkingTimeRules.add(workingTimeSlots[j]['end'] ?? "00:00");
      }


      for (int j = 0; j < overtimeSlots.length; j++) {
        allOvertimeRules.add(overtimeSlots[j]['start'] ?? "00:00");
        allOvertimeRules.add(overtimeSlots[j]['end'] ?? "00:00");
      }
      if(allWorkingTimeRules.isEmpty)
      {
        allWorkingTimeRules.add( "00:00");
        allWorkingTimeRules.add("00:00");
        allWorkingTimeRules.add( "00:00");
        allWorkingTimeRules.add("00:00");
      }
      if(allOvertimeRules.isEmpty)
      {
        allOvertimeRules.add( "00:00");
        allOvertimeRules.add( "00:00");
      }
      isNightShift =  await isThisNightShift(allWorkingTimeRules,allOvertimeRules);
      // no data
      bool allEmpty = false;
      if (!allZeroZeroOrNot(valuesList[i]) && currentLeaveType == null) {
        allEmpty = true;
        if (!_isHoliday(date) && !_isWeekend(date)) {
          print('Absent date sure : $date');
          if(date.isAfter(DateTime.now())){
            absentCountAfterToday++;
          }
          else
          {
            totalAbsentCount++;
            absentDays.add(valuesList[i][0]);
          }
          continue;
        }
      }

      print('\"Miss Punch\" mispunch workingTimeLength : ${workingTimeLengthCount+1}');
      for (int j = 1; j < workingTimeLengthCount+1 && !allEmpty; j++) {

        print('\"Miss Punch\" full value : ${valuesList[i][j] }');
        if (valuesList[i][j] == '00:00' && (!hasPunchDocument || (hasPunchDocument && hasCutSalary))) {
          print('\"Miss Punch\" : $date');


          if (currentLeaveType != null &&
              _extraCurrentLeave != null &&
              _extraCurrentLeave!.length > 1 &&
              _greaterOrEqual(timeOfDayToString(_extraCurrentLeave![0]) , allWorkingTimeRules[j - 1]) &&
              _smallerOrEqual(timeOfDayToString(_extraCurrentLeave![1]) , allWorkingTimeRules[j - 1])) {
            print('\"Miss Punch\" continue');
            continue;
          } else if (currentLeaveType == null ) {
            missedPunch++;
            print('\"Miss Punch\" Miss punch count increment ');
          }
        }
      }



      int now = isLate(valuesList[i][1], addMinutes(allWorkingTimeRules[0], lastLateTimeInMinute));

      if (now < 0&&!allZero(allWorkingTimeRules)) {

        double? result = ((-now) * goAfterMinute) / minuteLate;

        int timeExtraNeeded;
        if (result.isNaN || result.isInfinite) {
          timeExtraNeeded = 0;
        } else {
          timeExtraNeeded = result.toInt();
        }
        int endNow = isEarly(valuesList[i][2], addMinutes(allWorkingTimeRules[1], timeExtraNeeded));
        if (endNow > 0&&valuesList[i][2]!='00:00') {
          // print('ssdate: $date : ${valuesList[i][2]}');
          earlyDepartureCount++;
        }

        if (middleTime != null && isAfterMiddleTime(valuesList[i][1], middleTime)) {
          leftSideLateCount++;
        } else if (middleTime != null && isBeforeMiddleTime(valuesList[i][1], middleTime)) {
          leftSideLateCount++;
        }

        if(hasLatePunchDocument&&!hasLateCutSalary&&(startTime==null||(startTime!=null &&endTime!=null&&isTimeWithinRange(valuesList[i][1],[startTime,endTime!])))){
        }
        else
        {
          if(!rule6SelectSoNoLateMinutes) {
            lateCount++;
            if(isNightShift) {
              nightLateCount++;
            }
            else
            {
              dayLateCount++;
            }
          }
          totalLateMinutes += (-now);
          print('Late date : $date late minutes : ${-now} rule : ${addMinutes(allWorkingTimeRules[0], lastLateTimeInMinute)} rule : ${allWorkingTimeRules[0]}');
        }

      }
      else
      {
        int endNow = isEarly(valuesList[i][2], allWorkingTimeRules[1] );
        if(endNow>0&&valuesList[i][2]!='00:00')
        {
          // print('ssdate: $date : ${valuesList[i][2]}');
          earlyDepartureCount++;
        }
      }
      bool allSelected = true;
      if (allSelected) {
        for (int j = 3; j < workingTimeLengthCount + 1; j += 2) {
          int now = isLate(valuesList[i][j], addMinutes(allWorkingTimeRules[j - 1], lastLateTimeInMinute));
          // print('punch time:${valuesList[i][j]} and rule time :${allWorkingTimeRules[j-1]} date now calculation : $date now: $now goafter $goAfterMinute minute late : $minuteLate');

          if (now < 0&&!allZero(allWorkingTimeRules)) {

            double? result = ((-now) * goAfterMinute) / minuteLate;

            int timeExtraNeeded;
            if (result.isNaN || result.isInfinite) {
              timeExtraNeeded = 0;
            } else {
              timeExtraNeeded = result.toInt();
            }

            int endNow = isEarly(valuesList[i][j + 1], addMinutes(allWorkingTimeRules[j], timeExtraNeeded));
            // print('punch time:${valuesList[i][j]} and rule time :${allWorkingTimeRules[j-1]} date now calculation : $date now: $now goafter $goAfterMinute minute late : $minuteLate');
            if (endNow > 0&&valuesList[i][j+1]!='00:00') {
              // print('ssdate: $date : ${valuesList[i][j+1]}');

              earlyDepartureCount++;
            }

            if (middleTime != null && isAfterMiddleTime(valuesList[i][j], middleTime)) {
              leftSideLateCount++;
            } else if (middleTime != null && isBeforeMiddleTime(valuesList[i][j], middleTime)) {
              leftSideLateCount++;
            }

            if(hasLatePunchDocument&&!hasLateCutSalary&&(startTime==null||(startTime!=null &&endTime!=null&&isTimeWithinRange(valuesList[i][j],[startTime,endTime!])))){

            }
            else
            {
              if(!rule6SelectSoNoLateMinutes) {
                lateCount++;
                if(isNightShift) {
                  nightLateCount++;
                }
                else
                {
                  dayLateCount++;
                }
              }
              totalLateMinutes += (-now);
              print('Late date : $date late minutes : ${-now}');
            }


          }
          else
          {
            int endNow = isEarly(valuesList[i][j+1], allWorkingTimeRules[j] );
            if(endNow>0&&valuesList[i][j+1]!='00:00')
            {
              // print('ssdate: $date : ${valuesList[i][j+1]}');
              earlyDepartureCount++;
            }
          }
        }
      }

      print('working times rules : $allWorkingTimeRules');
      // bool pleaseCountNormalWeekendWorkingCount = false;
      if (_isWeekend(date)) {

        int diffMinutes =0;
        for (int j = 1; j < workingTimeLengthCount + 1; j += 2) {
          Duration start = Duration(
            hours: int.parse(valuesList[i][j].split(":")[0]),
            minutes: int.parse(valuesList[i][j].split(":")[1]),
          );
          Duration firstRule = Duration(
            hours: int.parse(allWorkingTimeRules[j-1].split(":")[0]),
            minutes: int.parse(allWorkingTimeRules[j-1].split(":")[1]),
          );

          Duration end = Duration(
            hours: int.parse(valuesList[i][j + 1].split(":")[0]),
            minutes: int.parse(valuesList[i][j + 1].split(":")[1]),
          );
          Duration secondRule = Duration(
            hours: int.parse(allWorkingTimeRules[j].split(":")[0]),
            minutes: int.parse(allWorkingTimeRules[j].split(":")[1]),
          );


          if(start==Duration.zero&&end==Duration.zero)
          {
            continue;
          }
          if(start<firstRule)
          {
            start = firstRule;
          }


          if(end==Duration.zero||end>secondRule)
          {
            end = secondRule;
          }
          if(end<start)
          {
            continue;
          }
          diffMinutes+= (end - start).inMinutes;



        }
        diffMinutes-=(diffMinutes%overTimeCountPer);

        weekendWorkingFullDayCount += Duration(minutes: diffMinutes );
        print('weekend Date : $date And $weekendWorkingFullDayCount');

      } else if (_isHoliday(date) && !_isGeneralDay(date)) {
        print('holiday date : $date');
        int diffMinutes =0;
        for (int j = 1; j < workingTimeLengthCount + 1; j += 2) {
          Duration start = Duration(
            hours: int.parse(valuesList[i][j].split(":")[0]),
            minutes: int.parse(valuesList[i][j].split(":")[1]),
          );
          Duration firstRule = Duration(
            hours: int.parse(allWorkingTimeRules[j-1].split(":")[0]),
            minutes: int.parse(allWorkingTimeRules[j-1].split(":")[1]),
          );

          Duration end = Duration(
            hours: int.parse(valuesList[i][j + 1].split(":")[0]),
            minutes: int.parse(valuesList[i][j + 1].split(":")[1]),
          );
          Duration secondRule = Duration(
            hours: int.parse(allWorkingTimeRules[j].split(":")[0]),
            minutes: int.parse(allWorkingTimeRules[j].split(":")[1]),
          );


          if(start==Duration.zero&&end==Duration.zero)
          {
            continue;
          }
          if(start<firstRule)
          {
            start = firstRule;
          }


          if(end==Duration.zero||end>secondRule)
          {
            end = secondRule;
          }
          print("sstart $start end $end");

          if(end<start)
          {
            continue;
          }
          diffMinutes+= (end - start).inMinutes;



        }

        diffMinutes-=(diffMinutes%overTimeCountPer);

        holiDayWorkingFullDayCount += Duration(minutes: diffMinutes );
        print('holiday Date : $date And $holiDayWorkingFullDayCount');

      } else {
        for (int j = workingTimeLengthCount + 1; j < valuesList[i].length; j += 2) {
          print('allOvertimeRules :$allOvertimeRules j :$j');
          Duration start = Duration(
            hours: int.parse(valuesList[i][j].split(":")[0]),
            minutes: int.parse(valuesList[i][j].split(":")[1]),
          );
          if(start==Duration.zero)
          {
            start =  Duration(

              hours: int.parse(allOvertimeRules[j-workingTimeLengthCount-1].split(":")[0]),
              minutes: int.parse(allOvertimeRules[j-workingTimeLengthCount-1].split(":")[1]),
            );
            // print('allOvertimeRules :${allOvertimeRules[j-workingTimeLengthCount-1]}');

          }

          Duration end = Duration(
            hours: int.parse(valuesList[i][j + 1].split(":")[0]),
            minutes: int.parse(valuesList[i][j + 1].split(":")[1]),
          );

          // print('N OT:date: $date');


          int diffMinutes = (end - start).inMinutes;
          if (diffMinutes < 0) {
            continue;
          }
          // print('N OT:date: $date diffMinutes for overtime: $normalOverTime');
          diffMinutes-=(diffMinutes%overTimeCountPer);
          normalOverTime += Duration(minutes: diffMinutes );
          print('[hr] normalOvertime date : $date $normalOverTime');
        }
      }
    }

    // TotalnormalOverTime = normalOverTime;
    // TotalweekendOverTime =  weekendOverTime;
    // TotalholyDayOverTime =  holyDayOverTime;

    for (var rule in activeRules) {
      switch (rule['ruleId']) {
        case '6':
        // print('6: ddtion $totalLateMinutes $normalOverTime');

          int ratio = (castTimeForLateTime/lateTimeForCastOverTime).toInt();
          // print('cast time : $castTimeForLateTime and ratio : $ratio $lateTimeForCastOverTime');
          if (totalLateMinutes > 0) {
            // Deduct from holyDayOverTime without going negative
            if (holiDayWorkingFullDayCount.inMinutes > 0) {
              int deductionAmount =
              totalLateMinutes > holiDayWorkingFullDayCount.inMinutes ? holiDayWorkingFullDayCount.inMinutes : totalLateMinutes;
              holiDayWorkingFullDayCount -= Duration(minutes: deductionAmount*ratio);
              totalLateMinutes -= deductionAmount;
            }
            if (holiDayWorkingFullDayCount.isNegative) {
              holiDayWorkingFullDayCount = Duration.zero;
            }
            // print('after 1 : $totalLateMinutes $normalOverTime');

            // Deduct from weekendOverTime without going negative
            if (totalLateMinutes > 0 && weekendWorkingFullDayCount.inMinutes > 0) {
              int deductionAmount =
              totalLateMinutes > weekendWorkingFullDayCount.inMinutes ? weekendWorkingFullDayCount.inMinutes: totalLateMinutes;
              weekendWorkingFullDayCount -= Duration(minutes: deductionAmount*ratio);
              totalLateMinutes -= deductionAmount;
            }
            if (weekendWorkingFullDayCount.isNegative) {
              weekendWorkingFullDayCount = Duration.zero;
            }
            // print('after 2 : $totalLateMinutes $normalOverTime');

            // Deduct from normalOverTime without going negative
            if (totalLateMinutes > 0 && normalOverTime.inMinutes > 0) {
              int deductionAmount =
              totalLateMinutes > normalOverTime.inMinutes ? normalOverTime.inMinutes : totalLateMinutes;
              normalOverTime -= Duration(minutes: deductionAmount*ratio);
              totalLateMinutes -= deductionAmount;
            }
            if (normalOverTime.isNegative) {
              normalOverTime = Duration.zero;
            }
            // print('after 3 : $totalLateMinutes $normalOverTime');

          }

          break;

        case '13':
          double daySalary = monthlySalaryWithChecked / workingDaysInMonth;
          double deductionValue = totalAbsentCount * daySalary * oneDayAbsenceCostDay;
          print('daySalary: $daySalary $totalAbsentCount $oneDayAbsenceCostDay');
          print('13 : $deductionValue ddtion');
          absentDeduction+=deductionValue;
          deduction += deductionValue;
          print('13 r:r $deduction');
          break;

        case '15':
          double deductionValue = lateCount * latePenalty;
          // print('15 : $deductionValue ddtion');
          lateArrivalDeduction+=deductionValue;
          deduction += deductionValue;
          print('15 r:r $deduction');

          break;

        case '16':
          double deductionValue = earlyDepartureCount * earlyPenalty;
          // print('16 : $deductionValue ddtion');
          earlyDepartureDeduction+=deductionValue;
          deduction += deductionValue;
          print('16 r:r $deduction');


          break;

        case '17':
          double daySalary = (monthlySalaryWithChecked/ workingDaysInMonth);
          double deductionValue = 0;
          double totalHalfDayReduce = ((daySalary/2) * leftSideLateCount);
          // double totalFullDayReduce = daySalary * rightSideLateCount;
          deductionValue += totalHalfDayReduce;
          // deductionValue += totalFullDayReduce;
          // print('17 : $deductionValue ddtion');
          deduction += deductionValue;
          lateArrivalDeduction+=deductionValue;
          print('17 r:r $deduction');


          break;

        case '18':
          double deductionValue = (totalLateMinutes / 60.0) * hourlyRateForLate;
          // print('18 : $deductionValue ddtion');
          deduction += deductionValue;
          lateArrivalDeduction+=deductionValue;
          print('18 r:r $deduction');


          break;

        case '19':
          double deductionValue = (totalLateMinutes > graceTime) ? fixedPenalty : 0;
          // print('19 : $deductionValue ddtion');
          deduction += deductionValue;
          lateArrivalDeduction+=deductionValue;
          print('19 r:r $deduction');

          break;

        case '20':
          var deductionValue = 0.0 ;

          int temp = lateCount;//7
          double penalty = incrementalRate;//100
          while (temp > 0) {
            deductionValue += penalty;
            penalty += incrementalRate;
            temp--;
          }
          // print('20: $deductionValue ddtion');
          deduction += deductionValue;
          lateArrivalDeduction+=deductionValue;
          print('20 r:r $deduction');

          break;

        case '21':
          var deductionValue = calculateDayAndNightShiftLateness(dayLateCount, nightLateCount, dayRate, nightRate);
          // print('21 :$deductionValue ddtion');
          deduction += deductionValue.isNaN ? 0 : deductionValue;
          lateArrivalDeduction+=deductionValue;
          print('21 r:r $deduction');

          break;

        case '22':
          var deductionValue = calculateMissPunchDeduction(castPerMissPunch, missedPunch, missedPunchAcceptance);
          // print('22 :$deductionValue ddtion');
          deduction += deductionValue.isNaN ? 0 : deductionValue;
          missPunchDeduction+=deductionValue;
          print('22 r:r $deduction');


          break;
      }
    }



    //leave money cut without pay cut
    String dayCount1 = "0";
    String amount1  = "0";

    // print('everyLeaveDayCost list : $EveryLeaveDayCost');
    if (EveryLeaveDayCost.length > 6 && EveryLeaveDayCost[6] != null) {
      dayCount1 = EveryLeaveDayCost[6]['dayCount'] ?? "0";
      amount1   = EveryLeaveDayCost[6]['cost'] ?? "0";
    }

    double? oneDayWithoutPay1 = (double.tryParse(amount1)??0)/(double.tryParse(dayCount1)??0);
    if(oneDayWithoutPay1.isNaN)
    {
      oneDayWithoutPay1=0.0;

    }
    // print('oneDayWithPay1 : ${oneDayWithoutPay1}');

    double perMinuteCostForWithoutPay = oneDayWithoutPay1/(perDayWorkingHour*60);

    //  Sick Leave pay cut
    String dayCountS1 = "0";
    String amountS2  = "0";

    // print('everyLeaveDayCost list : $EveryLeaveDayCost');
    if (EveryLeaveDayCost.length > 3 && EveryLeaveDayCost[3] != null) {
      dayCountS1 = EveryLeaveDayCost[3]['dayCount'] ?? "0";
      amountS2   = EveryLeaveDayCost[3]['cost'] ?? "0";
    }

    double? oneDaySickLeaveCost1 = (double.tryParse(amountS2)??0)/(double.tryParse(dayCountS1)??0);
    if(oneDaySickLeaveCost1.isNaN)
    {
      oneDaySickLeaveCost1=0.0;

    }

    double perMinuteCostForSickLeave = oneDaySickLeaveCost1/(perDayWorkingHour*60);

    String dayCount2 = "0";
    String amount2  = "0";

    if (EveryLeaveDayCost.length > 8 && EveryLeaveDayCost[8] != null) {
      dayCount2 = EveryLeaveDayCost[8]['dayCount'] ?? "0";
      amount2   = EveryLeaveDayCost[8]['cost'] ?? "0";
    }


    double? oneDayOtherPay = (double.tryParse(amount2)??0)/(double.tryParse(dayCount2)??0);

    if (oneDayOtherPay.isNaN) {
      oneDayOtherPay = 0.0;
    }
    // print('oneDayOtherPay : ${oneDayOtherPay}');

    double perMinuteCostForOtherLeave = oneDayOtherPay/(perDayWorkingHour*60);



    double? leaveDuduction = 0;

    if (perMinuteCostForWithoutPay != 0) leaveDuduction += safeDouble(withoutPayLeaveTotalMinutes * (perMinuteCostForWithoutPay??0.0));
    print('[leaveDuduction] afterwithoutLeavePay $leaveDuduction');

    if(leaveDuduction.isNaN)
    {
      leaveDuduction = 0;
    }
    if (perMinuteCostForOtherLeave != 0) leaveDuduction += safeDouble(otherLeaveTotalMinutes * (perMinuteCostForOtherLeave??0.0));
    if(leaveDuduction.isNaN)
    {
      leaveDuduction = 0;
    }
    print('[leaveDuduction] afterOtherLeavePay $leaveDuduction');

    if (perMinuteCostForSickLeave != 0) leaveDuduction += safeDouble(sickLeaveTotalMinutes * (perMinuteCostForSickLeave??0.0));

    if(leaveDuduction.isNaN)
    {
      leaveDuduction = 0;
    }
    print('[leaveDuduction] afterSickLeavePay $leaveDuduction');

    double overtimeMoney = 0;



    overTimeMoneyHourly = 0.0;
    print("selectedOvertimeOption : $selectedOvertimeOption");
    if (selectedOvertimeOption) {
      // print('overTimeMoneyHourly if: $overTimeMoneyHourly');
      overTimeMoneyHourly = (overtimeSalaryFixed.isFinite ? overtimeSalaryFixed : 0.0);
    } else {
      if (perDayWorkingHour != 0 && perDayWorkingHour.isFinite) {
        overTimeMoneyHourly = (overtimeSalaryByBasic.isFinite ? overtimeSalaryByBasic : 0.0) / perDayWorkingHour;
        // print('overTimeMoneyHourly else if: $overTimeMoneyHourly');

      } else {
        overTimeMoneyHourly = 0.0;
        print('overTimeMoneyHourly else else: $overTimeMoneyHourly');

      }
    }
    double fulldaymoney = 0.0;
    if (selectedOvertimeOption) {
      fulldaymoney = (overtimeSalaryFixed.isFinite ? overtimeSalaryFixed*perDayWorkingHour : 0.0);
    } else {
      if (perDayWorkingHour != 0 && perDayWorkingHour.isFinite) {
        fulldaymoney = (overtimeSalaryByBasic.isFinite ? overtimeSalaryByBasic : 0.0) ;
      } else {
        fulldaymoney = 0.0;
      }
    }
    // print('overtimeMoney Hourly : $overTimeMoneyHourly');
    // print('HolidayPercent : $holidayNormalWorkingMoney');

    print('###: $weekendOverTimeMultiplyRate $holidayOverTimeMultiplyRate  $weekendWorkingFullDayCount $holiDayWorkingFullDayCount');


    double normalOvertimeMoney = (normalOvertimeRate * normalOverTime.inMinutes*(overTimeMoneyHourly/60.0));

    TotalnormalOverTime = normalOverTime;
    TotalnormalOverTime = normalOverTime;
    print("Normal OT Rate: $normalOvertimeRate");
    print("Normal OT Minutes: ${normalOverTime.inMinutes}");
    print("Normal OT Money: $normalOvertimeMoney");
    print('--- Overtime Calculation Debug ---');
    print('normalOvertimeRate: $normalOvertimeRate');
    print('normalOverTime (minutes): ${normalOverTime.inMinutes}');
    print('overTimeMoneyHourly: $overTimeMoneyHourly $normalOvertimeRate');
    print('normalOvertimeMoney: $normalOvertimeMoney');
    print('----------------------------------');

    double holidayOvertimeMoney = (holidayOverTimeMultiplyRate * holiDayWorkingFullDayCount.inMinutes*(overTimeMoneyHourly/60.0));
    TotalholyDayOverTime = holiDayWorkingFullDayCount;

    print("Holiday OT Money: $holidayOvertimeMoney");

    double weekdayOvertimeMoney = (weekendOverTimeMultiplyRate * weekendWorkingFullDayCount.inMinutes*(overTimeMoneyHourly/60.0));
    TotalweekendOverTime = weekendWorkingFullDayCount;

    print("Weekend OT Money: $weekdayOvertimeMoney");


    overtimePay += normalOvertimeMoney;
    overtimePay += holidayOvertimeMoney;
    overtimePay += weekdayOvertimeMoney;

    if(!rule6SelectSoNoLateMinutes)totalLatenessHours = Duration(minutes: totalLateMinutes).inMinutes.toDouble();
    else
    {
      totalLatenessHours = 0.0;
    }


    double xxx = 0;
    try {
      // print("costW0 : $EveryLeaveDayCost");
      // int dayCountW = int.tryParse(EveryLeaveDayCost[6]['dayCount'] ?? "0") ?? 0;
      // int costW = int.tryParse(EveryLeaveDayCost[6]['cost'] ?? "0") ?? 0;
      // print('costW : $costW dayCountW : $dayCountW ');
      print('withoutPayLeaveCount: $withoutPayLeaveCount $oneDayWithoutPay1');
      xxx = oneDayWithoutPay1 * withoutPayLeaveCount;
    } catch (e) {
      print('/0 problem');
    }

    try {
      // print("costW0 : $EveryLeaveDayCost");
      // int dayCountW = int.tryParse(EveryLeaveDayCost[6]['dayCount'] ?? "0") ?? 0;
      // int costW = int.tryParse(EveryLeaveDayCost[6]['cost'] ?? "0") ?? 0;
      // print('costW : $costW dayCountW : $dayCountW ');
      print('SickLeaveCount: $sickLeaveCount $oneDaySickLeaveCost1');
      xxx+= oneDaySickLeaveCost1 * sickLeaveCount;
    } catch (e) {
      print('/0 problem');
    }

    try {
      // int dayCountO = int.tryParse(EveryLeaveDayCost[8]['dayCount'] ?? "") ?? 0;
      // int costO = int.tryParse(EveryLeaveDayCost[8]['cost'] ?? "") ?? 0;
      print('withoutPayLeaveCount: $otherLeaveCount $oneDayOtherPay');

      xxx += oneDayOtherPay * otherLeaveCount;
    } catch (e) {
      print('/0 problem');
    }
    if (!overtimePayOrNot) {
      overtimePay = 0;
      // weekendNormalWorkingMoney = 0;
      // holidayNormalWorkingMoney = 0;
    }

    setState(() {
      standardPay =
          safe(monthlySalary) -
              safe(deduction) -
              safe(xxx) -
              safe(leaveDuduction) ;



      // day after today absent reduce
      double daySalary = monthlySalaryWithChecked / workingDaysInMonth;
      if(oneDayAbsenceCostDay!=0)standardPay-=(absentCountAfterToday*daySalary);

      allDeduction = safe(deduction)+ safe(xxx) + safe(leaveDuduction);

      leaveDeduction = (leaveDeduction ?? 0) + (xxx ?? 0);


      print('Debug Standard Pay Calculation:');
      print('monthlySalary: ${safe(monthlySalary)}');
      print('deduction: ${safe(deduction)}');
      print('xxx: ${safe(xxx)}');
      print('leaveDuduction: ${safe(leaveDuduction)}');
      print('overtime : $overtimeMoney');
      print('=> standardPay: $standardPay');
      savePay(empID);
    });
  }

  Future<void> _calculatePayHourlyWithRules(
      List<Map<String, dynamic>> activeRules, double overtimeRateOfUser, double monthlySalary,double monthlySalaryWithChecked, int empID,double minimumMinuteNeedFor) async {
    if (valuesList.isEmpty) {
      return;
    }

    double totalHoursWorked = 0.0;
    double totalMinutesWorked = 0.0;

    // print('widget list : ${widget.list.length} and value list : ${valuesList.length}');
    for (int i =0;i<valuesList.length;i++) {

      DateTime date = DateTime.parse(valuesList[i][0]);


      //Render Times Rules and count
      if (_selectedType == 'normal') {
        workingTimeLengthCount = workingTimeSlots.length * 2;
        overtimeTimeLengthCount = overtimeSlots.length * 2;
      } else if (_selectedType == 'special') {
        Map<String, String>? todayRow;
        for (var t in oneEmployeeData) {
          if (t['date'] == date.toIso8601String().split("T").first &&
              t['empId'] == widget.employee.employeeId.toString()) {
            todayRow = t;
            break; // Exit loop once we find the first match
          }
        }
        if (todayRow != null) {
          workingTimeSlots = List<Map<String, dynamic>>.from(jsonDecode(todayRow['param1'] ?? "[]"));
          overtimeSlots = List<Map<String, dynamic>>.from(jsonDecode(todayRow['param2'] ?? "[]"));
          print('current workingTimeSlots ${workingTimeSlots.length} : values: $workingTimeSlots overtimeSlots : ${overtimeSlots.length} : values : $overtimeSlots');

        }
        else
        {
          Map<String, dynamic>? rule0Map = await faceDatabaseHelper().getRuleDetail(999, 0,macId: FaceLocalData.adminMacId);
          RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
          workingTimeSlots = List<Map<String, dynamic>>.from(jsonDecode(rulesModel.param1 ?? "[]"));
          overtimeSlots = List<Map<String, dynamic>>.from(jsonDecode(rulesModel.param2 ?? "[]"));


        }
        print('current workingTimeSlots ${workingTimeSlots.length} overtimeSlots : ${overtimeSlots.length}');

        workingTimeLengthCount = workingTimeSlots.length * 2;
        overtimeTimeLengthCount = overtimeSlots.length * 2;

      } else {
        workingTimeLengthCount = 4;
        overtimeTimeLengthCount = 2;
      }
      List<String> allRules = [];

      for (int j = 0; j < workingTimeSlots.length; j++) {
        allRules.add(workingTimeSlots[j]['start'] ?? "00:00");
        allRules.add(workingTimeSlots[j]['end'] ?? "00:00");
      }


      for (int j = 0; j < overtimeSlots.length; j++) {
        allRules.add(overtimeSlots[j]['start'] ?? "00:00");
        allRules.add(overtimeSlots[j]['end'] ?? "00:00");
      }

      double totalMinuteToday = await  calculateTotalMinutesToday(allRules,valuesList[i]);

      if(totalMinuteToday>=minimumMinuteNeedFor) {
        totalMinutesWorked+=totalMinuteToday;
      }


    }


    totalHoursWorked = totalMinutesWorked/60;
    double totalPay = totalHoursWorked * monthlySalary;

    savePay(empID);

    setState(() {
      standardPay = totalPay;
      overtimePay = 0;
    });
  }

  double safe(double? value) => value ?? 0;

  double safeDouble(num? v) {
    if (v == null) return 0.0;
    final d = v.toDouble();
    if (!d.isFinite) return 0.0;
    return d;
  }


  bool isThisNightShift(
      List<String> workingTimes,
      List<String> overtimeTimes,
      ) {
    final times = [...workingTimes, ...overtimeTimes]
        .where((t) => t != "00:00")
        .toList();

    if (times.length < 2) return false;

    int toMinutes(String time) {
      final parts = time.split(":");
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    return toMinutes(times.last) < toMinutes(times.first);
  }

  // void _calculatePayHourly(double overtimeRate, double monthlySalary,double monthLySalaryWithChecked, int empID) {
  //
  //   double totalHoursWorked = calculateTotalHours();
  //
  //   double totalPay = totalHoursWorked * monthlySalary;
  //
  //   savePay(empID);
  //
  //   setState(() {
  //     standardPay = totalPay;
  //     overtimePay = 0; // No overtime calculation in this version
  //   });
  // }

  // double calculateTotalHours() {
  //
  //
  //   double totalHours = 0.0;
  //
  //   for (int i = 1; i < valuesList.length; i++) {
  //     String startStr = valuesList[i - 1][1];
  //     String endStr = valuesList[i][2];
  //
  //     if (startStr == "00:00" || endStr == "00:00") continue;
  //
  //     int startHour = int.parse(startStr.split(":")[0]);
  //     int startMinute = int.parse(startStr.split(":")[1]);
  //
  //     int endHour = int.parse(endStr.split(":")[0]);
  //     int endMinute = int.parse(endStr.split(":")[1]);
  //
  //     int startTotalMinutes = startHour * 60 + startMinute;
  //     int endTotalMinutes = endHour * 60 + endMinute;
  //
  //     if (endTotalMinutes < startTotalMinutes) {
  //       endTotalMinutes += 24 * 60;
  //     }
  //
  //     double diffHours = (endTotalMinutes - startTotalMinutes) / 60.0;
  //
  //     totalHours += diffHours;
  //   }
  //
  //   return totalHours;
  // }

  Future<List<Map<String, dynamic>>> getActiveRules(int employeeId) async {
    List<Map<String, dynamic>>? rules = await dbHelper.getRule(employeeId, macId: FaceLocalData.adminMacId);
    if (rules == null || rules.isEmpty) {
      rules = await dbHelper.getRule(999, macId: FaceLocalData.adminMacId);
    }
    final activeRules = rules?.where((rule) => rule['ruleStatus'] == 1).toList() ?? [];

    // Sort activeRules by id numerically
    activeRules.sort((a, b) => int.parse(a['ruleId'].toString()).compareTo(int.parse(b['ruleId'].toString())));

    return activeRules;
  }

  Future<void> assignValue() async {
    weekendDayIndices = daysChecked
        .asMap()
        .entries
        .where((entry) => entry.value)
        .map((entry) => entry.key + 1) // +1 because DateTime's Monday is 1
        .toList();

    workingDaysInNormalMonth = calculateWorkingDaysInNormalMonth(widget.currentMonth.year, widget.currentMonth.month,
        _selectedHolidays, weekendDayIndices, _selectedGeneralDays);

    workingDaysInMonth = calculateWorkingDaysInMonth(widget.currentMonth.year, widget.currentMonth.month,
        _selectedHolidays, weekendDayIndices, _selectedGeneralDays);

    workingDaysInWeek = calculateWorkingDaysInWeek(weekendDayIndices);

    workingDaysInBiWeek = workingDaysInWeek * 2;

    print('working day in month :$workingDaysInMonth');
    print('working day in week :$workingDaysInWeek');
  }

  double calculateWorkingDaysInWeek(
      List<int> weekendDays,
      ) {
    double workingDays = 0;

    workingDays = 7 - double.parse(weekendDays.length.toString());

    return workingDays * fixedWorkingDay;
  }

  double calculateWorkingDaysInNormalMonth(
      int year, int month, List<DateTime> holidays, List<int> weekendDays, List<DateTime> generalDays) {
    double workingDays = 0;
    int daysInMonth = DateTime(year, month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);

      final isWeekend = weekendDays.contains(date.weekday);
      final isHoliday = holidays.any((d) => isSameDay(date, d));
      final isGeneral = generalDays.any((d) => isSameDay(date, d));

      if ((!isWeekend && !isHoliday) || isGeneral) {
        workingDays++;
      }
    }

    if (isSelectedFixedHourlyRate) {
      workingDays = fixedWorkingDay; //rule1
    }

    return workingDays;
  }

  double calculateWorkingDaysInMonth(
      int year, int month, List<DateTime> holidays, List<int> weekendDays, List<DateTime> generalDays) {
    double workingDays = 0;
    int daysInMonth = DateTime(year, month + 1, 0).day;

    final int start = startDayMonth ?? 1;

    for (int day = start; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);

      final isWeekend = weekendDays.contains(date.weekday);
      final isHoliday = holidays.any((h) => isSameDay(h, date));
      final isGeneral = generalDays.any((g) => isSameDay(g, date));

      if ((!isWeekend && !isHoliday) || isGeneral) {
        workingDays++;
      }
    }

    for (int day = 1; day < (startDayMonth ?? 1); day++) {
      DateTime date = DateTime(year, month + 1, day);
      if (date.month > 12) {
        date = DateTime(year + 1, 1, day);
      }

      final isWeekend = weekendDays.contains(date.weekday);
      final isHoliday = holidays.any((h) => isSameDay(h, date));
      final isGeneral = generalDays.any((g) => isSameDay(g, date));

      if ((!isWeekend && !isHoliday) || isGeneral) {
        workingDays++;
      }
    }

    if (isSelectedFixedHourlyRate) {
      workingDays = fixedWorkingDay; //rule1
    }

    return workingDays;
  }

  double calculateWorkingDaysInSemiMonth(
      int year,
      int month,
      List<DateTime> holidays,
      List<int> weekendDays,
      List<DateTime> generalDays,
      ) {
    double workingDays = 0;

    // Get the first valid date from valuesList
    // print('valueList : ${valuesList}');
    // print('valueList first : ${valuesList.first}');
    DateTime firstValidDate = DateTime(year, month, getDay(valuesList.first[0]));

    int daysInMonth = DateTime(year, month + 1, 0).day;

    if (firstValidDate.day < fixedWorkingDay) {
      // Calculate working days in the first period (1st day to fixedWorkingDay)
      for (int day = firstValidDate.day; day <= fixedWorkingDay; day++) {
        DateTime date = DateTime(year, month, day);

        final isWeekend = weekendDays.contains(date.weekday);
        final isHoliday = holidays.any((h) => isSameDay(h, date));
        final isGeneral = generalDays.any((g) => isSameDay(g, date));

        if ((!isWeekend && !isHoliday) || isGeneral) {
          workingDays++;
        }
      }
    } else {
      // Calculate working days in the second period (fixedWorkingDay+1 to end of month)
      for (int day = firstValidDate.day; day <= daysInMonth; day++) {
        DateTime date = DateTime(year, month, day);

        final isWeekend = weekendDays.contains(date.weekday);
        final isHoliday = holidays.any((h) => isSameDay(h, date));
        final isGeneral = generalDays.any((g) => isSameDay(g, date));

        if ((!isWeekend && !isHoliday) || isGeneral) {
          workingDays++;
        }
      }
    }

    return workingDays;
  }

  Future<void> savePay(int empID) async {
    final payDetails = {
      'standardPay': standardPay.toStringAsFixed(2),
      'empId': empID,
      'overtimePay': overtimePay.toStringAsFixed(2),
      'grandTotalPay': (standardPay + overtimePay).toStringAsFixed(2),
      'normalOvertime': formatDuration(TotalnormalOverTime),
      'weekendOvertime': formatDuration(TotalweekendOverTime),
      'holidayOvertime': formatDuration(TotalholyDayOverTime),
      'lateCount': lateCount,
      'earlyDepartureCount': earlyDepartureCount,
      'totalLatenessHours': totalLatenessHours,
      'missedPunch': missedPunch,
      'noReasonFull': totalAbsentCount,
      'date': DateFormat('MM-yyyy').format(widget.currentMonth),

      // New deduction fields
      'absentDeduction': absentDeduction.toStringAsFixed(2),
      'lateArrivalDeduction': lateArrivalDeduction.toStringAsFixed(2),
      'earlyDepartureDeduction': earlyDepartureDeduction.toStringAsFixed(2),
      'missPunchDeduction': missPunchDeduction.toStringAsFixed(2),
      'leaveDeduction': leaveDeduction.toStringAsFixed(2),

      // New total deduction field
      'totalDeduction': (absentDeduction +
          lateArrivalDeduction +
          earlyDepartureDeduction +
          missPunchDeduction +
          leaveDeduction).toStringAsFixed(2),
    };

    try {
      await dbHelper.insertOrUpdatePayDetails(
        payDetails,
        macId: FaceLocalData.adminMacId,
      );
    } catch (e) {
      print(e.toString());
    }
  }


  String formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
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

  Duration roundOvertime(Duration duration, int overTimeCountPer) {
    int minutes = duration.inMinutes;
    int roundedMinutes = ((minutes / overTimeCountPer).floor() * overTimeCountPer);
    return Duration(minutes: roundedMinutes);
  }

  Duration timeDifferenceWithRound(
      String start,
      String end, {
        required int overTimeCountPer, // e.g. 15, 30, 60
      }) {
    try {
      final startParts = start.split(':');
      final endParts = end.split(':');

      if (startParts.length < 2 || endParts.length < 2) {
        return Duration.zero;
      }

      final startHour = int.parse(startParts[0]);
      final startMinute = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMinute = int.parse(endParts[1]);

      DateTime startTime = DateTime(2022, 1, 1, startHour, startMinute);
      DateTime endTime = DateTime(2022, 1, 1, endHour, endMinute);

      // Handle overnight case (e.g. 22:00 -> 02:00)
      if (endTime.isBefore(startTime)) {
        endTime = endTime.add(const Duration(days: 1));
      }

      final difference = endTime.difference(startTime);

      if (difference.isNegative || overTimeCountPer <= 0) {
        return Duration.zero;
      }

      // Round to nearest overTimeCountPer minutes
      final roundedMinutes =
          ((difference.inMinutes + overTimeCountPer / 2) ~/ overTimeCountPer) *
              overTimeCountPer;

      return Duration(minutes: roundedMinutes);
    } catch (_) {
      return Duration.zero;
    }
  }


  void showPayDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: REdgeInsets.all(32.0), // Adjust padding if needed
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // First Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.totalStandardPay} : ',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                          Text(
                            standardPay.toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.totalOvertimePay} :',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                          Text(
                            overtimePay.toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.totalDeduction} :',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                          Text(
                            allDeduction.toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.grandtotalPay} : ',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                          Text(
                            (standardPay + overtimePay).toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      const Divider(thickness: 1, color: Colors.grey),
                      SizedBox(height: 5.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.totalNormalOverTime,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            formatDuration(TotalnormalOverTime),
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.totalWeekendOverTime,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            formatDuration(TotalweekendOverTime),
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.totalHolidayOverTime,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            formatDuration(TotalholyDayOverTime),
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${AppLocalizations.of(context)!.selectedOvertimeMethod}:",
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            (!selectedOvertimeOption ? '${AppLocalizations.of(context)!.auto}..': '${AppLocalizations.of(context)!.fixed}' ),
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${AppLocalizations.of(context)!.hourlyOvertimeRate}",
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            overTimeMoneyHourly.toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.lateAttendanceCount,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            '$lateCount',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.earlyLeaveCount,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            '$earlyDepartureCount',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.totalLateMinute,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            '$totalLatenessHours',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.missPunchCount,
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            '$missedPunch',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${AppLocalizations.of(context)!.absent}",
                            style: TextStyle(fontSize: 12.r),
                          ),
                          Text(
                            '${totalAbsentCount}',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 10.0.h),
                  const Divider(thickness: 1, color: Colors.grey),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.absentDeduction}:",
                        style: TextStyle(fontSize: 12.r),
                      ),
                      Text(
                        absentDeduction.toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.lateArrivalDeduction}:",
                        style: TextStyle(fontSize: 12.r),
                      ),
                      Text(
                        lateArrivalDeduction.toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.earlyDepartureDeduction}:",
                        style: TextStyle(fontSize: 12.r),
                      ),
                      Text(
                        earlyDepartureDeduction.toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.missPunchDeduction}:",
                        style: TextStyle(fontSize: 12.r),
                      ),
                      Text(
                        missPunchDeduction.toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.leaveDeduction}:",
                        style: TextStyle(fontSize: 12.r),
                      ),
                      Text(
                        leaveDeduction.toStringAsFixed(2),
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0.h),


                  if(rewards.isNotEmpty)...[
                    const Divider(thickness: 1, color: Colors.grey),
                    SizedBox(height: 10.0.h),
                    ...rewards.map((r)=> Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${r['type']}",
                          style: TextStyle(fontSize: 12.r),
                        ),
                        Text(
                          r['amount'],
                          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                        ),
                      ],
                    ),).toList(),
                  ],
                  if(penalties.isNotEmpty)...[
                    const Divider(thickness: 1, color: Colors.grey),
                    SizedBox(height: 10.0.h),
                    ...penalties.map((r)=> Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${r['type']}",
                          style: TextStyle(fontSize: 12.r),
                        ),
                        Text(
                          r['amount'],
                          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12.r),
                        ),
                      ],
                    ),).toList(),
                  ],


                  // Button to close the dialog
                  SizedBox(
                    height: DSizes.spaceBtwItems,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: PrimaryButton(
                          // icon: DIcons.xls_download,
                          onPressed: () async {
                            /// need to export in excel function in here
                            try {
                              var excel = ex.Excel.createExcel();
                              var sheet = excel[excel.sheets.keys.first];

                              List<String> headers = [
                                AppLocalizations.of(context)!.name,
                                AppLocalizations.of(context)!.data,
                              ];
                              sheet.appendRow(headers);

                              // Add rows from your displayed column
                              sheet.appendRow(
                                  [AppLocalizations.of(context)!.totalStandardPay, standardPay.toStringAsFixed(2)]);
                              sheet.appendRow(
                                  [AppLocalizations.of(context)!.totalOvertimePay, overtimePay.toStringAsFixed(2)]);
                              sheet.appendRow(["${AppLocalizations.of(context)!.totalDeduction}", allDeduction.toStringAsFixed(2)]);
                              sheet.appendRow([
                                AppLocalizations.of(context)!.grandtotalPay,
                                (standardPay + overtimePay).toStringAsFixed(2)
                              ]);
                              sheet.appendRow([
                                AppLocalizations.of(context)!.totalNormalOverTime,
                                formatDuration(TotalnormalOverTime)
                              ]);
                              sheet.appendRow([
                                AppLocalizations.of(context)!.totalWeekendOverTime,
                                formatDuration(TotalweekendOverTime)
                              ]);
                              sheet.appendRow([
                                AppLocalizations.of(context)!.totalHolidayOverTime,
                                formatDuration(TotalholyDayOverTime)
                              ]);
                              sheet.appendRow([
                                "${AppLocalizations.of(context)!.selectedOvertimeMethod}:",
                                (selectedOvertimeOption ? '${AppLocalizations.of(context)!.fixed}' : '${AppLocalizations.of(context)!.hourly}')
                              ]);
                              sheet.appendRow([
                                "${AppLocalizations.of(context)!.hourlyOvertimeRate}:",
                                overTimeMoneyHourly.toStringAsFixed(2)
                              ]);
                              sheet.appendRow([AppLocalizations.of(context)!.lateAttendanceCount, '$lateCount']);
                              sheet.appendRow([AppLocalizations.of(context)!.earlyLeaveCount, '$earlyDepartureCount']);
                              sheet.appendRow([AppLocalizations.of(context)!.totalLateMinute, '$totalLatenessHours']);
                              sheet.appendRow([AppLocalizations.of(context)!.missPunchCount, '$missedPunch']);
                              sheet.appendRow(["${AppLocalizations.of(context)!.absent}", '${totalAbsentCount}']);
                              sheet.appendRow(["${AppLocalizations.of(context)!.absentDeduction}", absentDeduction.toStringAsFixed(2)]);
                              sheet.appendRow(["${AppLocalizations.of(context)!.lateArrivalDeduction}", lateArrivalDeduction.toStringAsFixed(2)]);
                              sheet.appendRow(["${AppLocalizations.of(context)!.earlyDepartureDeduction}", earlyDepartureDeduction.toStringAsFixed(2)]);
                              sheet.appendRow(["${AppLocalizations.of(context)!.missPunchDeduction}", missPunchDeduction.toStringAsFixed(2)]);
                              sheet.appendRow(["${AppLocalizations.of(context)!.leaveDeduction}", leaveDeduction.toStringAsFixed(2)]);
                              // add my rewards map and penalties map here
                              if(rewards.isNotEmpty){
                                for(var r in rewards){
                                  sheet.appendRow([r['type'],r['amount']]);
                                }
                              }
                              if(penalties.isNotEmpty)
                              {
                                for(var r in penalties){
                                  sheet.appendRow([r['type'],r['amount']]);
                                }
                              }


                              // final storageStatus = await Permission.storage.request();
                              // final manageStorageStatus = await Permission.manageExternalStorage.request();

                              // if (storageStatus.isGranted ) {
                              Directory? downloadsDir = Directory('/storage/emulated/0/Download');
                              if (Platform.isIOS) {
                                downloadsDir = await getApplicationDocumentsDirectory();
                              }

                              // Generate dynamic file name
                              String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
                              String outputPath =
                                  '${downloadsDir.path}/${name}_${widget.currentMonth.month}_${timestamp}_${AppLocalizations.of(context)!.details}.xlsx';

                              File(outputPath)
                                ..createSync(recursive: true)
                                ..writeAsBytesSync(excel.encode()!);

                              Navigator.of(context).pop();

                              final box = context.findRenderObject() as RenderBox?;
                              await Future.delayed(Duration(milliseconds: 20));
                              // Share the file using ShareParams and SharePlus.instance
                              final params = ShareParams(
                                text: 'Salary Details',
                                subject: 'Salary Details',
                                files: [XFile(outputPath)],
                                sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                              );

                              final result = await SharePlus.instance.share(params);

                              if (result.status == ShareResultStatus.success) {
                                print('Salary Details successfully shared');
                              } else if (result.status == ShareResultStatus.dismissed) {
                                print('Salary Details was dismissed');
                              }

                              DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.downloadLocally}");
                              // } else {
                              //   DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.permissionDenied);
                              // }
                            } catch (e) {
                              DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
                            }
                          },
                          height: DSizes.buttonHeight,
                          tittleText: Text("${AppLocalizations.of(context)!.share}"),
                        ),
                      ),
                      SizedBox(
                        width: DSizes.spaceBtwItems,
                      ),
                      Flexible(
                        child: PrimaryButton(
                          height: DSizes.buttonHeight,
                          onPressed: () {
                            Navigator.of(context).pop(); // Close the dialog when the button is pressed
                          },
                          tittleText: Text(AppLocalizations.of(context)!.oK),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow({
    required String title,
    required String value,
    required TextStyle titleStyle,
    required TextStyle valueStyle,
  }) {
    return Row(
      children: [
        Text(title, style: titleStyle),
        const SizedBox(width: 10),
        Text(value, style: valueStyle),
      ],
    );
  }

  double calculateOtherSalary(String otherSalary) {
    // print('calculate Other Salary : $otherSalary');
    if (otherSalary.isEmpty) {
      return 0.0;
    }
    try {
      return double.parse(otherSalary);
    } catch (e) {
      final List<dynamic> decodeList = jsonDecode(otherSalary);
      List<Map<String, dynamic>> tempList = List<Map<String, dynamic>>.from(decodeList);
      if (tempList.isNotEmpty) {
        double total = 0.0;
        for (var item in tempList) {
          total += double.tryParse(item['amount'].toString()) ?? 0.0;
        }
        return total;
      }
      return 0.0;
    }
  }

  double calculateOtherSalaryWithChecked(String otherSalary) {
    // print('calculate Other Salary : $otherSalary');
    if (otherSalary.isEmpty) {
      return 0.0;
    }
    try {
      return double.parse(otherSalary);
    } catch (e) {
      final List<dynamic> decodeList = jsonDecode(otherSalary);
      List<Map<String, dynamic>> tempList = List<Map<String, dynamic>>.from(decodeList);
      if (tempList.isNotEmpty) {
        double total = 0.0;
        for (var item in tempList) {
          bool takeOrNot = bool.tryParse(item["isChecked"]??"false")??false;
          total += takeOrNot?double.tryParse(item['amount'].toString()) ?? 0.0:0.0;
        }
        return total;
      }
      return 0.0;
    }
  }

  Future<void> getRewardsMap(String otherSalary) async {
    // print('calculate Other Salary : $otherSalary');
    if (otherSalary.isEmpty) {
      return ;
    }

    try{
      // print('otherSalary: $otherSalary');
      final List<dynamic> decodeList = jsonDecode(otherSalary);
      // print('otherSalary first decode : $decodeList');
      List<Map<String, dynamic>> tempList = List<Map<String, dynamic>>.from(decodeList);
      // print('otherSalary second decode : $tempList');
      if (tempList.isNotEmpty) {
        double total = 0.0;
        for (var item in tempList) {
          // print('each item : $item');
          bool takeOrNot = bool.tryParse(item["isChecked"]??"false")??false;
          double money = double.tryParse(item['amount']??"0.0")??0.0;
          if(!takeOrNot&&money>=0)rewards.add(item);
          if(!takeOrNot&&money<0)penalties.add(item);

        }

      }

    }catch(e)
    {
      print('Something wrong with rewards and penalties : $e');
    }

  }

  DateTime parseTime(String time) {
    DateFormat timeFormat = DateFormat("HH:mm");
    return timeFormat.parse(time);
  }

  bool isAfter(String time1, String time2) {
    DateTime t1 = parseTime(time1);
    DateTime t2 = parseTime(time2);

    if (t1.isAfter(t2)) {
      t2 = t2.add(Duration(days: 1));
    }

    return t1.isAfter(t2);
  }

  int differenceInMinutes(String time1, String time2) {
    DateTime t1 = parseTime(time1);
    DateTime t2 = parseTime(time2);

    if (t1.isAfter(t2)) {
      t2 = t2.add(Duration(days: 1));
    }

    return t2.difference(t1).inMinutes.abs();
  }

  double differenceInHours(String time1, String time2) {
    DateTime t1 = parseTime(time1);
    DateTime t2 = parseTime(time2);

    // If time1 is after time2, add 1 day to time2
    if (t1.isAfter(t2)) {
      t2 = t2.add(Duration(days: 1));
    }

    // Calculate difference in minutes, then convert to hours as double
    return t2.difference(t1).inMinutes.abs() / 60.0;
  }

  Future<void> anyLeaveTodayOrNot(DateTime date) async {
    currentLeaveType = null;
    _extraCurrentLeave = null;

    // print('_selectedWithoutPayLeave : $_selectedWithoutPayLeave');
    if (_selectedMaternalLeave.contains(date)) {
      currentLeaveType = askForLeave[0];
      _extraCurrentLeave = _extraMaternalLeave[date];
    } else if (_selectedMarriageLeave.contains(date)) {
      currentLeaveType = askForLeave[1];
      _extraCurrentLeave = _extraMarriageLeave[date];
    } else if (_selectedPaternalLeave.contains(date)) {
      currentLeaveType = askForLeave[2];
      _extraCurrentLeave = _extraPaternalLeave[date];
    } else if (_selectedSickLeave.contains(date)) {
      currentLeaveType = askForLeave[3];
      _extraCurrentLeave = _extraSickLeave[date];
    } else if (_selectedCasualLeave.contains(date)) {
      currentLeaveType = askForLeave[4];
      _extraCurrentLeave = _extraCasualLeave[date];
    } else if (_selectedEarnedLeave.contains(date)) {
      currentLeaveType = askForLeave[5];
      _extraCurrentLeave = _extraEarnedLeave[date];
    } else if (_selectedWithoutPayLeave.contains(date)) {
      currentLeaveType = askForLeave[6];
      _extraCurrentLeave = _extraWithoutPayLeave[date];
    } else if (_selectRestLeave.contains(date)) {
      currentLeaveType = askForLeave[7];
      _extraCurrentLeave = _extraRestLeave[date];
    } else if (_selectedOtherLeave.contains(date)) {
      currentLeaveType = askForLeave[8];
      _extraCurrentLeave = _extraOtherLeave[date];
    }
  }

  Future<int> calculateRemainingTimeAfterLeave(DateTime date) async {
    int remainingTimeAfterLeave = 0;

    return remainingTimeAfterLeave;
  }

  String addMinutes(String time, int minutesToAdd) {
    List<String> timeParts = time.split(":");
    int hours = int.parse(timeParts[0]);
    int minutes = int.parse(timeParts[1]);
    minutes += minutesToAdd;
    while (minutes >= 60) {
      minutes -= 60;
      hours++;
      if (hours == 24) {
        hours = 0;
      }
    }

    String formattedTime = "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}";
    return formattedTime;
  }

  String subtractMinutes(String time, int minutesToSubtract) {
    List<String> timeParts = time.split(":");
    int hours = int.parse(timeParts[0]);
    int minutes = int.parse(timeParts[1]);
    minutes -= minutesToSubtract;

    while (minutes < 0) {
      minutes += 60;
      hours--;
      if (hours < 0) {
        hours = 23;
      }
    }

    String formattedTime = "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}";
    return formattedTime;
  }

  bool allZeroZeroOrNot(List<String> dayData) {
    bool found = false;
    for (int i = 1; i < dayData.length; i++) {
      if (dayData[i] != '00:00') {
        found = true;
        break;
      }
    }

    return found;
  }

  int isLate(String employeeArrivalTime, String ruleTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime arrivalTime = timeFormat.parse(employeeArrivalTime);
    DateTime ruleTimeParsed = timeFormat.parse(ruleTime);
    print('arrivalTime : $arrivalTime');
    print('ruleTimeParsed : $ruleTimeParsed');

    if (arrivalTime.isAfter(ruleTimeParsed)) {
      return arrivalTime.difference(ruleTimeParsed).inMinutes * -1;
    } else {
      return 0;
    }
  }

  int isEarly(String employeeArrivalTime, String ruleTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime arrivalTime = timeFormat.parse(employeeArrivalTime);
    DateTime ruleTimeParsed = timeFormat.parse(ruleTime);

    if (arrivalTime.isBefore(ruleTimeParsed)) {
      return ruleTimeParsed.difference(arrivalTime).inMinutes;
    } else {
      return 0;
    }
  }

  Future<String?> findMiddleTime(List<Map<String, dynamic>> workingTimeSlots) async {
    if (workingTimeSlots.isEmpty) return null;
    DateTime now = DateTime.now();
    List<String> startParts = workingTimeSlots.first['start']!.split(":");
    if(startParts.length<2)
    {
      return null;
    }
    DateTime startDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(startParts[0]),
      int.parse(startParts[1]),
    );
    List<String> endParts = workingTimeSlots.last['end']!.split(":");
    DateTime endDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(endParts[0]),
      int.parse(endParts[1]),
    );
    if (endDateTime.isBefore(startDateTime)) {
      endDateTime = endDateTime.add(Duration(days: 1));
    }
    Duration diff = endDateTime.difference(startDateTime);
    DateTime middle = startDateTime.add(Duration(minutes: diff.inMinutes ~/ 2));
    String middleTime = "${middle.hour.toString().padLeft(2, '0')}:${middle.minute.toString().padLeft(2, '0')}";
    return middleTime;
  }

  bool isBeforeMiddleTime(String time, String middleTime) {
    return _parseTime(time).isBefore(_parseTime(middleTime));
  }

  bool isAfterMiddleTime(String time, String middleTime) {
    return _parseTime(time).isAfter(_parseTime(middleTime));
  }

  DateTime _parseTime(String time) {
    final parts = time.split(":");
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  int differenceInMinutesTimeOfDay(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    if(endMinutes<startMinutes)
    {
      return 0;
    }
    return endMinutes - startMinutes;
  }

  int getDay(String isoDate) {
    DateTime date = DateTime.parse(isoDate);
    return date.day;
  }


  // leaveStartTime<=ruleTime
  bool _greaterOrEqual(String leaveStartTime, String ruleTime) {
    DateTime leaveStart = parseOnlyTime(leaveStartTime);
    DateTime ruleT = parseOnlyTime(ruleTime);
    return leaveStart.isBefore(ruleT) ||leaveStart.isAtSameMomentAs(ruleT);
  }

  bool _smallerOrEqual(String leaveStartTime, String ruleTime) {
    DateTime leaveStart = parseOnlyTime(leaveStartTime);
    DateTime ruleT = parseOnlyTime(ruleTime);
    return leaveStart.isAfter(ruleT) || leaveStart.isAtSameMomentAs(ruleT);
  }

  String timeOfDayToString(TimeOfDay t) {
    String hour = t.hour.toString().padLeft(2, '0');
    String minute = t.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }


  DateTime parseOnlyTime(String time) {
    final parts = time.split(":");
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(1899, 12, 30, hour, minute); // dummy date
  }

  bool _isTextContent(String content) {
    // Check for various text patterns
    if (content.contains(':') && !RegExp(r'^\d{2}:\d{2}$').hasMatch(content)) {
      return true; // Contains colon but not time format
    }
    if (content.toLowerCase().contains('leave') ||
        content.toLowerCase().contains('hour') ||
        content.toLowerCase().contains('min') ||
        content.toLowerCase().contains('ex') ||
        content.toLowerCase().contains('type')) {
      return true;
    }
    if (content.length > 5 && !RegExp(r'^\d{2}:\d{2}$').hasMatch(content)) {
      return true; // Long text that's not time format
    }
    return false;
  }

// Helper function to get appropriate text color based on content
  Color _getTextColor(String content, BuildContext context) {
    String lowerContent = content.toLowerCase();
    print('lowerContent: $lowerContent');

    // Leave-related content - use different colors
    if (lowerContent.contains('leave') || lowerContent.startsWith('l:')) {
      return DColors.warning;
    } else if (lowerContent.contains('hour') || lowerContent.contains('ex:')) {
      return DColors.warning;
    } else if (lowerContent.contains('min') || lowerContent.contains('total')) {
      return DColors.warning;
    } else if (lowerContent.contains('type')) {
      return DColors.warning;

    }else if(lowerContent.contains('absent'))
    {
      return DColors.warning;
    }
    else if(lowerContent.contains("l#"))
    {
      return DColors.warning;
    }
    else {
      return DColors.primary;
    }
  }

  bool isTimeWithinRange(String timeStr, List<TimeOfDay> range) {
    if (range.length != 2) {
      throw ArgumentError("Range must contain exactly 2 TimeOfDay values");
    }

    // Convert string "HH:mm" to minutes
    final parts = timeStr.split(":");
    final int nowMinutes =
        int.parse(parts[0]) * 60 + int.parse(parts[1]);

    final int startMinutes = range[0].hour * 60 + range[0].minute;
    final int endMinutes = range[1].hour * 60 + range[1].minute;

    if (startMinutes <= endMinutes) {
      // Normal case: e.g., 08:00–17:00
      return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
    } else {
      // Overnight case: e.g., 22:00–06:00
      return nowMinutes >= startMinutes || nowMinutes <= endMinutes;
    }
  }

  String getlocalization(String last) {

    final lb = AppLocalizations.of(context)!;
    String temp = last.toLowerCase();
    if(temp.contains('absent'))
    {
      return lb.absent;
    }
    return last;
  }

  double calculateDayAndNightShiftLateness(int dayLate,int nightLate, double dayRate, double nightRate) {
    print("day late count : $dayLate and night late count : $nightLate ");
    print("day late rate : $dayRate and night late rate : $nightRate ");
    double total =  dayRate*dayLate + nightRate*nightLate;
    return total;

  }

  Future<double> calculateTotalMinutesToday(
      List<String> rules,
      List<String> punches,
      ) async {
    print("\n========== START CALCULATION ==========");
    print("Rules received: $rules (count: ${rules.length})");
    print("Punches received: $punches (count: ${punches.length})");

    // Validation
    if (rules.isEmpty || punches.isEmpty) {
      print("ERROR: Empty rules or punches list");
      return 0;
    }

    if (punches.length % 2 != 0) {
      print("WARNING: Punches list has odd length (${punches.length}). Last punch will be ignored.");
    }

    double total = 0;
    int pairIndex = 0;

    for (int i = 1; i < punches.length; i += 2) {
      pairIndex++;
      print("\n--- Processing Pair #$pairIndex (index $i) ---");

      // Safety check for array bounds
      if (i >= punches.length) {
        print("ERROR: Index $i out of bounds for punches");
        break;
      }
      if (i - 1 >= rules.length || i >= rules.length) {
        print("ERROR: Not enough rules for punch pair $pairIndex");
        break;
      }

      String firstPunch = punches[i];
      String secondPunch = punches[i + 1];
      String firstRuleStr = rules[i - 1];
      String secondRuleStr = rules[i];

      print("Raw punch IN:  $firstPunch");
      print("Raw punch OUT: $secondPunch");
      print("Rule window:   $firstRuleStr - $secondRuleStr");

      // Parse times with error handling
      try {
        Duration start = _parseDuration(firstPunch);
        Duration end = _parseDuration(secondPunch);
        Duration firstRule = _parseDuration(firstRuleStr);
        Duration secondRule = _parseDuration(secondRuleStr);

        print("Parsed punch IN:  ${_formatDuration(start)}");
        print("Parsed punch OUT: ${_formatDuration(end)}");
        print("Parsed rule start: ${_formatDuration(firstRule)}");
        print("Parsed rule end:   ${_formatDuration(secondRule)}");

        // Skip empty punches
        if (start == Duration.zero && end == Duration.zero) {
          print("SKIPPED: Both punches are 00:00");
          continue;
        }

        // Handle overnight rule window
        bool overnightRule = secondRule < firstRule;
        if (overnightRule) {
          print("Overnight rule detected: adjusting end rule +24 hours");
          secondRule += const Duration(hours: 24);
          print("Adjusted rule end: ${_formatDuration(secondRule)}");
        }

        // Handle overnight punch
        bool overnightPunch = end < start;
        if (overnightPunch) {
          print("Overnight punch detected: adjusting end punch +24 hours");
          end += const Duration(hours: 24);
          print("Adjusted punch OUT: ${_formatDuration(end)}");
        }

        Duration originalStart = start;
        Duration originalEnd = end;

        // Apply rule limits
        if (start < firstRule) {
          print("Punch IN before rule start: clamping to rule start");
          start = firstRule;
          print("Adjusted punch IN: ${_formatDuration(start)}");
        }

        if (end == Duration.zero || end > secondRule) {
          print("Punch OUT after rule end (or zero): clamping to rule end");
          end = secondRule;
          print("Adjusted punch OUT: ${_formatDuration(end)}");
        }

        // Calculate duration
        if (end > start) {
          Duration duration = end - start;
          double minutes = duration.inMinutes.toDouble();
          total += minutes;
          print("Valid time span: ${_formatDuration(duration)} (${minutes.toStringAsFixed(2)} minutes)");
          print("Running total: ${total.toStringAsFixed(2)} minutes");
        } else {
          print("INVALID: End time not after start time (skipped)");
          print("   Start: ${_formatDuration(start)}");
          print("   End:   ${_formatDuration(end)}");
        }

      } catch (e) {
        print("ERROR parsing times for pair #$pairIndex: $e");
        continue;
      }
    }

    print("\n========== FINAL RESULT ==========");
    print("Total minutes: ${total.toStringAsFixed(2)}");
    print("Total hours: ${(total / 60).toStringAsFixed(2)}");
    print("======================================\n");

    return total;
  }

// Helper function to parse time string to Duration
  Duration _parseDuration(String time) {
    List<String> parts = time.split(":");
    if (parts.length != 2) {
      throw FormatException("Invalid time format: $time");
    }
    int hours = int.parse(parts[0].trim());
    int minutes = int.parse(parts[1].trim());
    return Duration(hours: hours, minutes: minutes);
  }

// Helper function to format Duration for display
  String _formatDuration(Duration duration) {
    int totalHours = duration.inHours;
    int minutes = duration.inMinutes.remainder(60);
    return "${totalHours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}";
  }

  // Future<double> calculateTotalMinutesToday(
  //     List<String> rules,
  //     List<String> punches,
  //     ) async {
  //   double total = 0;
  //   print("rules hourly : $rules");
  //   print('punches hourly : $punches');
  //
  //   for (int i = 1; i < punches.length; i += 2) {
  //     String firstPunch = punches[i];
  //     String secondPunch = punches[i + 1];
  //
  //     Duration start = Duration(
  //       hours: int.parse(firstPunch.split(":")[0]),
  //       minutes: int.parse(firstPunch.split(":")[1]),
  //     );
  //
  //     Duration end = Duration(
  //       hours: int.parse(secondPunch.split(":")[0]),
  //       minutes: int.parse(secondPunch.split(":")[1]),
  //     );
  //
  //     Duration firstRule = Duration(
  //       hours: int.parse(rules[i - 1].split(":")[0]),
  //       minutes: int.parse(rules[i - 1].split(":")[1]),
  //     );
  //
  //     Duration secondRule = Duration(
  //       hours: int.parse(rules[i].split(":")[0]),
  //       minutes: int.parse(rules[i].split(":")[1]),
  //     );
  //
  //     // skip empty punches
  //     if (start == Duration.zero && end == Duration.zero) {
  //       continue;
  //     }
  //
  //     // ---- handle overnight rule window ----
  //     if (secondRule < firstRule) {
  //       secondRule += const Duration(hours: 24);
  //     }
  //
  //     // ---- handle overnight punch ----
  //     if (end < start) {
  //       end += const Duration(hours: 24);
  //     }
  //
  //     // apply rule limits
  //     if (start < firstRule) {
  //       start = firstRule;
  //     }
  //
  //     if (end == Duration.zero || end > secondRule) {
  //       end = secondRule;
  //     }
  //
  //     if (end > start) {
  //       total += (end - start).inMinutes;
  //     }
  //   }
  //
  //   return total;
  // }


  bool allZero(List<String> dayData) {
    // Return true if every element equals "00:00"
    return dayData.every((time) => time == "00:00");
  }



}
