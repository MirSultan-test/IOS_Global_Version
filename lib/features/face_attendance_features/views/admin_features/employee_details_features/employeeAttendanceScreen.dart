import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paymentModel.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payment_info.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/pricing_plans_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/attendance_entry.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/salaryCalculation_page.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../common_function/style/button/primary_button.dart';
import '../../../../../data_layer/server/repository/payment/payment_service.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/default_sizes/sizes.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../../base_section/provider/base_provider.dart';
import '../../../database/device_database.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../database/paymentLocalDB.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/device_model.dart';
import '../../../models/employee.dart';
import '../../../provider/employee_provider.dart';

class EmployeeAttendanceScreen extends StatefulWidget {
  final Employee employee;
  final Map<String, dynamic>? payPeriodMap;

  const EmployeeAttendanceScreen({super.key, required this.employee, required this.payPeriodMap});

  @override
  State<EmployeeAttendanceScreen> createState() => _EmployeeAttendanceScreenState();
}

class _EmployeeAttendanceScreenState extends State<EmployeeAttendanceScreen> {
  DateTime _selectedMonth = DateTime.now();
  final databaseHelper = faceDatabaseHelper();
  DateTime? _fromDate;
  DateTime? _toDate;
  double standardPay = 0;
  double overtimePay = 0;
  List<AttendanceModel> filteredList = [];
  List<AttendanceModel> filteredListAll = [];
  bool loading = true;
  DateTime? deviceLifeTime = DateTime.now().add(Duration(days: 1));
  bool isThisTrialTimeOrPlanExpire = true;
  bool isLoadingDeviceLifetime = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setPayPeriodData();
    countDeviceLifeTime();
  }

  Future<void> warningShowOrNot() async {
    if (!FaceLocalData.salaryPaymentWarningShow) {
      if (!Platform.isIOS) showPaymentWarning(context);
      await FaceLocalData.setSalaryPaymentWarningShowTrue();
    }
  }

  Future<void> showPaymentWarning(BuildContext context) async {
    showDialog<bool>(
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
                // Warning icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: DColors.primary.withOpacity(0.1),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.sure, // proper warning icon
                      height: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title text
                Text(
                  '${AppLocalizations.of(context)!.paymentWarning}!',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.primary,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  isThisTrialTimeOrPlanExpire
                      ? "${AppLocalizations.of(context)!.yourTrialExpireSoon}"
                      : '${AppLocalizations.of(context)!.yourPaymentValidityExpiring}.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
                    color: DColors.black.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Skip button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.grey.withOpacity(0.1),
                          foregroundColor: Colors.grey.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        ),
                        child: Text('${AppLocalizations.of(context)!.skipForNow}', style: TextStyle(fontSize: 14.sp)),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Upgrade plan button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
                          Navigator.pop(context); // close warning dialog

                          // Fetch plan info from API or local DB
                          List<PaymentModel> planList =
                              await PaymentService.instance.getPlanInfoIfInternetThenServerIfNotThenLocalAll();

                          bool? isPaid = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PricingPlansScreen(options: planList),
                            ),
                          );
                          String emailToUse = LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
                              ? LocalData.alternateEmail
                              : LocalData.userEmail;

                          await PaymentService.instance.isPaymentValidForSalaryCalculation(
                            endPoint: "attendance/paymentInfo/",
                            userEmail: emailToUse,
                          );
                          PaymentInfo? paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

                          if (paymentInfo != null && paymentInfo.paymentExpireTime != null) {
                            try {
                              deviceLifeTime = DateTime.tryParse(paymentInfo.paymentExpireTime!);
                              print('deviceLifeTime : $deviceLifeTime');

                              if (mounted) {
                                setState(() {}); // refresh UI
                              }

                              DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.paymentSuccessful}');
                            } catch (e) {
                              print('Error parsing payment expire time: $e');
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        ),
                        child: Text('${AppLocalizations.of(context)!.upgradePlan}', style: TextStyle(fontSize: 14.sp)),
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
  }

  Future<void> countDeviceLifeTime() async {
    // Set loading to true at start
    if (mounted) {
      setState(() {
        isLoadingDeviceLifetime = true;
      });
    }

    final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
    int freeTrialDays = 0;

    DeviceModel? deviceModel = await DeviceDatabase().getDeviceByMac(FaceLocalData.adminMacId);

    String emailToUse =
        LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty ? LocalData.alternateEmail : LocalData.userEmail;

    if (deviceModel != null && deviceModel.createdAt != null) {
      print('deviceModel Time : ${deviceModel.createdAt.toString()}');
      deviceLifeTime = parseDeviceTime(deviceModel.createdAt!);
      await PaymentService.instance.isPaymentValidForSalaryCalculation(
        endPoint: "attendance/paymentInfo/",
        userEmail: emailToUse,
      );

      PaymentInfo? paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

      // Fetch plan info (from API if internet, else local)
      List<PaymentModel> planList = await PaymentService.instance.getPlanInfoIfInternetThenServerIfNotThenLocalAll();

      if (planList.isNotEmpty) {
        for (final plan in planList) {
          print("plan : ${plan.package_name}");
          if ((plan.package_name ?? '').toLowerCase() == 'freetrial') {
            freeTrialDays = (plan.duration_months ?? 0) * 30;
            break;
          }
        }
      }
      // await PaymentService.instance.isPaymentValidForSalaryCalculation(
      //   endPoint: "attendance/paymentInfo/",
      //   userEmail: LocalData.userEmail,
      // );
      // Fetch payment info if null

      paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

      if (mounted && deviceLifeTime != null) {
        deviceLifeTime = deviceLifeTime?.add(Duration(days: freeTrialDays));
        print('freeTrial days : $freeTrialDays, deviceLifeTime : $deviceLifeTime');

        if (paymentInfo != null && paymentInfo.paymentExpireTime != null) {
          final parsedPaymentExpireTime = DateTime.tryParse(paymentInfo.paymentExpireTime!);
          print('parseTime : $parsedPaymentExpireTime');

          if (parsedPaymentExpireTime != null) {
            if (deviceLifeTime == null || parsedPaymentExpireTime.isAfter(deviceLifeTime!)) {
              deviceLifeTime = parsedPaymentExpireTime;
              isThisTrialTimeOrPlanExpire = false;

              final now = DateTime.now();
              final remainingDays = deviceLifeTime!.difference(now).inDays;

              if (remainingDays <= 7 && remainingDays >= 0) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  warningShowOrNot();
                });
                print("Remaining days: $remainingDays");
              }
            }
          }
        }

        // Set loading to false after everything is done
        setState(() {
          isLoadingDeviceLifetime = false;
          print("mounted");
          print('deviceLifeTime : $deviceLifeTime');
        });
      }

      FaceLocalData.setFreeTrail(isThisTrialTimeOrPlanExpire);
    } else {
      // If no device found, also stop loading
      if (mounted) {
        setState(() {
          isLoadingDeviceLifetime = false;
        });
      }
    }
  }

  DateTime? parseDeviceTime(String? s) {
    if (s == null) return null;
    final str = s.trim(); // remove extra spaces
    try {
      final format = DateFormat("dd-MMM-yyyy HH:mm", "en_US");
      return format.parseStrict(str);
    } catch (e) {
      // fallback or log
      print('Date parse failed: $e');
      return null;
    }
  }

  Future<void> setPayPeriodData() async {
    setState(() {
      loading = true;
    });

    if (widget.payPeriodMap == null) {
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.noPayPeriodForThis}!');
      Navigator.pop(this.context);
      return;
    }

    DateTime now = _selectedMonth;
    print('payPeriod : ${widget.payPeriodMap?['payPeriod'].toString().toLowerCase()}');
    if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'normalmonthly') {
      print('here:');
      int startDay = int.parse(widget.payPeriodMap!['startDay'] ?? "1");
      _fromDate = DateTime(now.year, now.month, startDay);
      _toDate = DateTime(now.year, now.month + 1, 0);
    } else if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'monthly') {
      int startDay = int.parse(widget.payPeriodMap!['startDay'] ?? "1");
      _fromDate = DateTime(now.year, now.month, startDay);
      _toDate = DateTime(_fromDate!.year, _fromDate!.month + 1, _fromDate!.day).subtract(Duration(days: 1));
    } else if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'semimonthly') {
      _fromDate = DateTime(now.year, now.month, 1);
      int endDay = int.parse(widget.payPeriodMap!['startDay'] ?? "15");
      _toDate = DateTime(now.year, now.month, endDay);
    } else if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'biweekly') {
      int Weekday = int.parse(widget.payPeriodMap!['startDay'] ?? "1");
      int dayOnly = int.parse(widget.payPeriodMap!['startWeek'] ?? "1");

      DateTime? source = findClosestMatchingDate(weekdayIndex: Weekday, day: dayOnly);
      if (source == null) {
        DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}');
        Navigator.pop(this.context);
        return;
      }
      _fromDate = getMatchingWeekdayInMonth(
        sourceDate: source,
        targetYear: now.year,
        targetMonth: now.month, // September
      );
      print('source : $source');

      if (_fromDate == null) {
        DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}');
        Navigator.pop(this.context);
        return;
      }
      print('from : $_fromDate');

      _toDate = _fromDate?.add(Duration(days: 13));

      print('To : $_toDate');
    } else if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'weekly') {
      int Weekday = int.parse(widget.payPeriodMap!['startDay'] ?? "1");
      _fromDate = getFirstWeekdayOfMonth(weekdayIndex: Weekday, month: now.month, year: now.year);
      _toDate = _fromDate?.add(Duration(days: 6));
    } else if (widget.payPeriodMap?['payPeriod'].toString().toLowerCase() == 'hourly') {
      //do nothing.
    }

    if (!mounted) {
      return;
    }
    await Future.delayed(Duration(milliseconds: 20));
    setState(() {
      loading = false;
    });
    // print('check loading : $loading');
  }

  DateTime? getFirstWeekdayOfMonth({
    required int weekdayIndex, // 0 = Monday, ..., 6 = Sunday
    required int year,
    required int month,
  }) {
    if (weekdayIndex < 0 || weekdayIndex > 6) return null;

    int desiredWeekday = weekdayIndex + 1; // Dart weekday: Monday=1, Sunday=7
    DateTime firstDay = DateTime(year, month, 1);

    // Check first 7 days to find the first matching weekday
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      DateTime date = firstDay.add(Duration(days: dayOffset));
      if (date.weekday == desiredWeekday) {
        return date;
      }
    }

    return null; // Should never happen because weekday must occur once in a week
  }

  DateTime? findClosestMatchingDate({
    required int weekdayIndex, // 0 = Monday, ..., 6 = Sunday
    required int day, // Day of month: 1–31
  }) {
    if (weekdayIndex < 0 || weekdayIndex > 6 || day < 1 || day > 31) return null;

    final today = DateTime.now();
    int weekdayDart = weekdayIndex + 1; // Dart: Monday = 1

    DateTime? closestDate;
    int minDiff = 99999;

    // Search ±24 months
    for (int offset = -24; offset <= 24; offset++) {
      final testMonth = today.month + offset;
      final testYear = today.year + ((testMonth - 1) ~/ 12);
      final normalizedMonth = ((testMonth - 1) % 12) + 1;

      try {
        final testDate = DateTime(testYear, normalizedMonth, day);
        if (testDate.weekday == weekdayDart) {
          final diff = (testDate.difference(today).inDays).abs();
          if (diff < minDiff) {
            minDiff = diff;
            closestDate = testDate;
          }
        }
      } catch (_) {
        // Skip invalid dates like Feb 30
        continue;
      }
    }

    return closestDate;
  }

  int getWeekOfMonth(DateTime date) {
    final firstDay = DateTime(date.year, date.month, 1);
    final weekDayOffset = firstDay.weekday - DateTime.monday; // assuming week starts on Monday
    return ((date.day + weekDayOffset - 1) / 7).floor(); // 0-based week index
  }

  DateTime? getMatchingWeekdayInMonth({
    required DateTime sourceDate,
    required int targetYear,
    required int targetMonth,
  }) {
    int weekday = sourceDate.weekday;
    int weekIndex = getWeekOfMonth(sourceDate); // 0-based

    // Start from the 1st of the target month
    DateTime firstDayOfTarget = DateTime(targetYear, targetMonth, 1);
    int added = 0;
    List<DateTime> sameWeekdays = [];

    // Collect all dates in the target month matching the weekday
    while (true) {
      DateTime date = firstDayOfTarget.add(Duration(days: added));
      if (date.month != targetMonth) break;
      if (date.weekday == weekday) {
        sameWeekdays.add(date);
      }
      added++;
    }

    // Get the desired one
    return (weekIndex < sameWeekdays.length) ? sameWeekdays[weekIndex] : null;
  }

  Future<void> _pickMonth() async {
    showMonthPicker(
      context: this.context,
      initialDate: DateTime.now(),
      monthPickerDialogSettings: MonthPickerDialogSettings(
          dateButtonsSettings: PickerDateButtonsSettings(
        selectedMonthBackgroundColor: DColors.primary,
        selectedMonthTextColor: DColors.white,
      )),
    ).then((date) {
      if (date != null) {
        setState(() {
          _selectedMonth = date;
          setPayPeriodData();
        });
      }
    });
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: this.context,
      initialDate: _selectedMonth,
      firstDate: _selectedMonth.firstDayOfMonth()!,
      lastDate: _selectedMonth.lastDayOfMonth()!,
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked;
        _toDate = null; // Reset toDate because fromDate has changed
      });
    }
  }

  Future<void> _pickToDate() async {
    if (_fromDate == null) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.pleaseSelectFromDateFirst}');
      return;
    }

    // Calculate maxToDate based on pay period, regardless of month

    final picked = await showDatePicker(
      context: this.context,
      initialDate: _fromDate!,
      firstDate: _fromDate!,
      lastDate: DateTime(2030),
      // Not tied to selectedMonth anymore
    );

    if (picked != null) {
      setState(() => _toDate = picked);
    }
  }

  bool haveWeeklyBiWeeklySemiMonthly(String s) {
    return s.toLowerCase() == 'weekly' || s.toLowerCase() == 'biweekly' || s.toLowerCase() == 'semimonthly';
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(_selectedMonth);
    final fromLabel = _fromDate != null ? DateFormat('yyyy-MM-dd').format(_fromDate!) : 'Select';
    final toLabel = _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : 'Select';

    return Consumer<EmployeeProvider>(
      builder: (BuildContext context, EmployeeProvider value, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)!.punches}',
              style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
            // actions: [
            //   UpgradeToProButton(onPressed: () async {
            //     CustomAlertDialog()
            //         .showAlertCircular('Loading...');
            //     final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
            //     List<Map<String,dynamic>> planMapInfo =  await PaymentService.instance.getPlanInfoIfInternetThenServerIfNotThenLocal();
            //     Navigator.pop(context);
            //   bool? isPaid =  await  Navigator.push<bool>(
            //         context, MaterialPageRoute(builder: (context) => PricingPlansScreen(options: planMapInfo)));
            //
            //   if(isPaid!=null&&isPaid)
            //     {
            //       PaymentInfo? paymentInfo =await paymentLocalDB.getPaymentInfoByEmail(LocalData.userEmail);
            //       if(paymentInfo==null)
            //       {
            //         await PaymentService.instance.isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: LocalData.userEmail);
            //       }
            //       paymentInfo =await paymentLocalDB.getPaymentInfoByEmail(LocalData.userEmail);
            //         try {
            //           deviceLifeTime = DateTime.tryParse(paymentInfo!.paymentExpireTime!);
            //           if(mounted)
            //             {
            //               setState(() {
            //
            //               });
            //             }
            //           DSnackBar.successSnackBar(title: 'Payment Successful');
            //
            //         } catch (e) {
            //           print('');
            //         }
            //       }
            //   },),
            //   SizedBox(width: 10,)
            // ],
          ),
          body: loading
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'weekly') ...[
                        Text(
                          '${AppLocalizations.of(context)!.weekly} ${AppLocalizations.of(context)!.salary}',
                          style: TextStyle(color: DColors.primary, fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          height: 10.h,
                        ),
                      ],
                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'biweekly') ...[
                        Text(
                          '${AppLocalizations.of(context)!.biWeekly} ${AppLocalizations.of(context)!.salary}',
                          style: TextStyle(color: DColors.primary, fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          height: 10.h,
                        ),
                      ],
                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'semimonthly') ...[
                        Text(
                          '${AppLocalizations.of(context)!.semiMonthly} ${AppLocalizations.of(context)!.salary}',
                          style: TextStyle(color: DColors.primary, fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          height: 10.h,
                        ),
                      ],
                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'hourly') ...[
                        Text(
                          '${AppLocalizations.of(context)!.hourly} ${AppLocalizations.of(context)!.salary}',
                          style: TextStyle(color: DColors.primary, fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          height: 10.h,
                        ),
                      ],

                      /// Row for month selection
                      InkWell(
                        onTap: _pickMonth,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15.0,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: widget.payPeriodMap!['payPeriod'] == 'hourly'
                                    ? DColors.primary.withOpacity(0.1)
                                    : DColors.white),
                            color: DColors.primary,
                            borderRadius: BorderRadius.circular(9.0),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              IconButton(
                                onPressed: () {
                                  _selectedMonth = DateTime(
                                    _selectedMonth.year,
                                    _selectedMonth.month - 1,
                                  );
                                  setPayPeriodData();
                                },
                                icon: Icon(
                                  Icons.arrow_back_ios_new,
                                  color: DColors.white,
                                ),
                              ),
                              SizedBox(
                                width: 10.w,
                              ),
                              Text(
                                formatDate(_selectedMonth),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: DColors.white,
                                ),
                              ),
                              SizedBox(
                                width: 10.w,
                              ),
                              IconButton(
                                onPressed: () {
                                  _selectedMonth = DateTime(
                                    _selectedMonth.year,
                                    _selectedMonth.month + 1,
                                  );
                                  setPayPeriodData();
                                },
                                icon: Icon(Icons.arrow_forward_ios, color: DColors.white),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// Date range selection
                      Row(
                        children: [
                          haveWeeklyBiWeeklySemiMonthly(widget.payPeriodMap!['payPeriod'])
                              ? IconButton(
                                  onPressed: () {
                                    setState(() {
                                      // print('left click 1');

                                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'weekly') {
                                        // print('left click 1.1');

                                        _fromDate = _fromDate?.subtract(Duration(days: 7));
                                        _toDate = _toDate?.subtract(Duration(days: 7));
                                        if (_fromDate!.month < _selectedMonth.month) {
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month - 1,
                                          );
                                        }
                                      } else if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'biweekly') {
                                        // print('left click 1.2');

                                        _fromDate = _fromDate?.subtract(Duration(days: 14));
                                        _toDate = _toDate?.subtract(Duration(days: 14));
                                        if (_fromDate!.month < _selectedMonth.month) {
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month - 1,
                                          );
                                        }
                                      } else if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'semimonthly') {
                                        // print('left click 1.3');

                                        // print('hereSemi:');
                                        if (_fromDate?.day == 1) {
                                          int endDay = int.parse(widget.payPeriodMap!['startDay']);

                                          _fromDate = DateTime(_fromDate!.year, _fromDate!.month - 1, endDay + 1);
                                          _toDate = DateTime(_fromDate!.year, _fromDate!.month + 1, 0);
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month - 1,
                                          );
                                        } else {
                                          int endDay = int.parse(widget.payPeriodMap!['startDay']);
                                          _fromDate = DateTime(_fromDate!.year, _fromDate!.month, 1);
                                          _toDate = DateTime(_fromDate!.year, _fromDate!.month, endDay);
                                        }
                                      }
                                    });
                                    print('left click 2');
                                  },
                                  icon: Icon(Icons.arrow_back_ios_new),
                                )
                              : Text(
                                  widget.payPeriodMap!['payPeriod'] == 'hourly'
                                      ? '${AppLocalizations.of(context)!.selectDate}: '
                                      : "${AppLocalizations.of(context)!.frm}",
                                  style: TextStyle(fontSize: 14.sp, color: DColors.primary)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: widget.payPeriodMap!['payPeriod'] == 'hourly' ? _pickFromDate : null,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: widget.payPeriodMap!['payPeriod'] == 'hourly' ? DColors.primary : DColors.white),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$fromLabel',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '${AppLocalizations.of(context)!.to}',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          SizedBox(
                            width: 8.w,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => widget.payPeriodMap!['payPeriod'] == 'hourly' ? _pickToDate() : null,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: widget.payPeriodMap!['payPeriod'] == 'hourly' ? DColors.primary : DColors.white),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$toLabel',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12.sp, color: DColors.primary),
                                ),
                              ),
                            ),
                          ),
                          haveWeeklyBiWeeklySemiMonthly(widget.payPeriodMap!['payPeriod'])
                              ? IconButton(
                                  onPressed: () {
                                    setState(() {
                                      if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'weekly') {
                                        _fromDate = _fromDate?.add(Duration(days: 7));
                                        _toDate = _toDate?.add(Duration(days: 7));
                                        if (_fromDate!.month > _selectedMonth.month) {
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month + 1,
                                          );
                                        }
                                      } else if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'biweekly') {
                                        _fromDate = _fromDate?.add(Duration(days: 14));
                                        _toDate = _toDate?.add(Duration(days: 14));
                                        if (_fromDate!.month > _selectedMonth.month) {
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month + 1,
                                          );
                                        }
                                      } else if (widget.payPeriodMap!['payPeriod'].toString().toLowerCase() == 'semimonthly') {
                                        if (_fromDate?.day == 1) {
                                          int endDay = int.parse(widget.payPeriodMap!['startDay']);

                                          _fromDate = DateTime(_fromDate!.year, _fromDate!.month, endDay + 1);
                                          _toDate = DateTime(_fromDate!.year, _fromDate!.month + 1, 0);
                                        } else {
                                          int endDay = int.parse(widget.payPeriodMap!['startDay']);
                                          _fromDate = DateTime(_fromDate!.year, _fromDate!.month + 1, 1);
                                          _toDate = DateTime(_fromDate!.year, _fromDate!.month, endDay);
                                          _selectedMonth = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month + 1,
                                          );
                                        }
                                      }
                                    });
                                  },
                                  icon: Icon(Icons.arrow_forward_ios),
                                )
                              : SizedBox(),
                        ],
                      ),

                      const SizedBox(height: 20),

                      /// Expanded area for your custom design
                      Expanded(
                        child: _buildAttendanceList(value),
                      ),
                    ],
                  ),
                ),
          bottomNavigationBar: Padding(
            padding: DPaddingTheme.bottomNavigationBarPadding(context).copyWith(
              bottom: 40.h,
            ),
            child: SizedBox(
              width: double.infinity,
              height: DSizes.buttonHeight * 2,
              child: Column(
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: PrimaryButton(
                          icon: DIcons.xls_download,
                          onPressed: () async {
                            /// Export excel function
                            try {
                              var excel = ex.Excel.createExcel();
                              var defaultSheetName = excel.sheets.keys.first;
                              var sheet = excel[defaultSheetName];

                              String? name = widget.employee.name?.split("<").first;
                              String id = widget.employee.employeeId;
                              String customId = widget.employee.contactEmail.split('|').length > 1
                                  ? widget.employee.contactEmail.split('|').last
                                  : "";
                              String fromDate = DateFormat('yyyy-MM-dd').format(_fromDate!);
                              String ToDate = DateFormat('yyyy-MM-dd').format(_toDate!);

                              sheet.appendRow(["From : ", fromDate]);
                              sheet.appendRow(["To :", ToDate]);
                              sheet.appendRow([
                                "${AppLocalizations.of(context)!.exportDateAndTime}",
                                (DateTime.now().toIso8601String().split("T").first),
                                (DateTime.now().toIso8601String().split("T")[1].split('.')[0])
                              ]);
                              sheet.appendRow([""]);

                              List<String> headers = [
                                AppLocalizations.of(context)!.date,
                                "${AppLocalizations.of(context)!.name}",
                                "${AppLocalizations.of(context)!.id}",
                                "${AppLocalizations.of(context)!.department}",
                                "${AppLocalizations.of(context)!.designation}",
                                ...List.generate(32, (index) => "Punch ${index + 1}")
                              ];

                              sheet.appendRow(headers);
                              for (var row in filteredList) {
                                final List<dynamic> nowList = jsonDecode(row.checkIn!);
                                List<String> nowStringList = List<String>.from(nowList);
                                List<String> nextOneStringList = [row.date.toIso8601String().split("T").first];
                                nextOneStringList.add(name ?? "");
                                nextOneStringList.add(customId);
                                nextOneStringList.add(widget.employee.department ?? "");
                                nextOneStringList.add(widget.employee.designation ?? "");
                                nextOneStringList.addAll(nowStringList);
                                sheet.appendRow(nextOneStringList);
                              }

                              // final storageStatus = await Permission.storage.request();
                              // final manageStorageStatus =
                              // await Permission.manageExternalStorage.request();

                              // if (storageStatus.isGranted ) {
                              try {
                                Directory? downloadsDir = Directory('/storage/emulated/0/Download');
                                if (Platform.isIOS) {
                                  downloadsDir = await getApplicationDocumentsDirectory();
                                }

                                String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
                                String outputPath = '${downloadsDir.path}/${name}_${_fromDate?.month}_${timestamp}.xlsx';

                                File(outputPath)
                                  ..createSync(recursive: true)
                                  ..writeAsBytesSync(excel.encode()!);

                                final box = context.findRenderObject() as RenderBox?;
                                await Future.delayed(Duration(milliseconds: 20));

                                final params = ShareParams(
                                  text: 'Pre-Calculate Data',
                                  subject: 'Punch Data',
                                  files: [XFile(outputPath)],
                                  sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                                );

                                final result = await SharePlus.instance.share(params);

                                if (result.status == ShareResultStatus.success) {
                                  print('Pre-Punch Data successfully shared');
                                } else if (result.status == ShareResultStatus.dismissed) {
                                  print('Pre-Punch Data was dismissed');
                                }

                                DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.downloadLocally}");
                              } catch (e) {
                                DSnackBar.errorSnackBar(
                                    title: "${AppLocalizations.of(context)!.downloadFailed}", message: e.toString());
                              }
                              // } else {
                              //   DSnackBar.errorSnackBar(
                              //       title: AppLocalizations.of(context)!.permissionDenied);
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
                        child: FutureBuilder<String>(
                          future: ShowInfoAboutPay(),
                          builder: (context, snapshot) {
                            Widget child;

                            if (snapshot.connectionState == ConnectionState.waiting) {
                              // Show circular loading while waiting
                              child = SizedBox(
                                height: DSizes.buttonHeight,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: DColors.white,
                                    strokeWidth: 1.0,
                                  ),
                                ),
                              );
                            } else if (snapshot.hasError) {
                              // Show error text if future failed
                              child = PrimaryButton(
                                onPressed: () {},
                                height: DSizes.buttonHeight,
                                tittleText: Text(
                                  "${AppLocalizations.of(context)!.error}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              );
                            } else {
                              // Future completed successfully
                              child = PrimaryButton(
                                onPressed: () async {
                                  if (Platform.isIOS) {
                                    DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.notAvailableYet}");
                                    return;
                                  }

                                  final baseProvider = Provider.of<BaseProvider>(context, listen: false);

                                  if (_fromDate == null || _toDate == null) {
                                    DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleaseSelectFromAndToDate);
                                    return;
                                  }

                                  if (context.mounted) {
                                    CustomAlertDialog().showAlertCircular(
                                      FaceLocalData.expireTime == null
                                          ? "${AppLocalizations.of(context)!.checkingPaymentStatus}"
                                          : "${AppLocalizations.of(context)!.loading}",
                                    );

                                    await baseProvider.selectSalaryCalculation(context, value,
                                        filteredList: filteredList,
                                        filteredListAll: filteredListAll,
                                        employee: widget.employee,
                                        selectedMonth: _selectedMonth,
                                        fromDate: _fromDate!,
                                        toDate: _toDate!,
                                        dTime: deviceLifeTime!);
                                  }
                                },
                                height: DSizes.buttonHeight,
                                tittleText: Text(
                                  Platform.isIOS
                                      ? "${AppLocalizations.of(context)!.calculateSalary}"
                                      : snapshot.data ?? "${AppLocalizations.of(context)!.loading}...",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              );
                            }

                            return child;
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildExpiryTimer(deviceLifeTime),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<String> ShowInfoAboutPay() async {
    if (deviceLifeTime != null && deviceLifeTime!.isBefore(DateTime.now())) {
      return '${AppLocalizations.of(context)!.upgradePlan}';
    }
    String emailToUse =
        LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty ? LocalData.alternateEmail : LocalData.userEmail;

    final paymentLocalDB = PaymentLocalDB.instance;
    PaymentInfo? paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(emailToUse);

    String extraText;
    if (isThisTrialTimeOrPlanExpire) {
      extraText = "\n(${AppLocalizations.of(context)!.freeTrial})";
    } else {
      extraText = "\n(${paymentInfo?.package_name ?? ""} ${AppLocalizations.of(context)!.plan})";
    }

    return "${AppLocalizations.of(context)!.calculateSalary}$extraText";

    // return "Calculate Salary${isThisTrialTimeOrPlanExpire ? "\n(3 months Free)" : "\n(${paymentInfo!=null&&paymentInfo.package_name!=null&&paymentInfo.package_name!='null'?paymentInfo.package_name:""} plan"})";
  }

  Widget _buildExpiryTimer(DateTime? expiryTime) {
    // Show loading indicator while data is being fetched
    if (isLoadingDeviceLifetime) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(DColors.primary),
            ),
          ),
          SizedBox(width: 8),
          Text(
            "${AppLocalizations.of(context)!.loading}...",
            style: TextStyle(
              color: DColors.textSecondary,
              fontSize: 12.sp,
            ),
          ),
        ],
      );
    }

    // Show "No expiry set" if still no time after loading
    if (expiryTime == null) {
      return Text(
        "${AppLocalizations.of(context)!.noExpirySet}",
        style: TextStyle(
          color: DColors.textSecondary,
          fontSize: 12.sp,
        ),
      );
    }

    final now = DateTime.now();
    final difference = expiryTime.difference(now);

    bool isExpired = difference.isNegative;
    Duration displayDuration = isExpired ? difference.abs() : difference;

    final days = displayDuration.inDays;
    final hours = displayDuration.inHours % 24;
    final minutes = displayDuration.inMinutes % 60;

    if (isExpired) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            color: DColors.warning,
            size: 16.sp,
          ),
          SizedBox(width: 4),
          Text(
            AppLocalizations.of(context)!.expired,
            style: TextStyle(
              color: DColors.warning,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: DColors.textSecondary,
          fontSize: 12.sp,
        ),
        children: [
          TextSpan(text: "${AppLocalizations.of(context)!.expireIn}: "),
          TextSpan(
            text:
                "${days} ${AppLocalizations.of(context)!.day} ${hours} ${AppLocalizations.of(context)!.hour} ${minutes} ${AppLocalizations.of(context)!.minute}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: DColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(DateTime selectedDate) {
    return "${getMonthName(selectedDate.month)} ${selectedDate.year}";
  }

  Future<DateTime?> datePicker(DateTime datetime) async {
    DateTime? newDate = await showDatePicker(
      context: this.context,
      initialDate: datetime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    return newDate;
  }

  String getMonthName(int month) {
    final localization = AppLocalizations.of(context)!;
    switch (month) {
      case 1:
        return localization.january;
      case 2:
        return localization.february;
      case 3:
        return localization.march;
      case 4:
        return localization.april;
      case 5:
        return localization.may;
      case 6:
        return localization.june;
      case 7:
        return localization.july;
      case 8:
        return localization.august;
      case 9:
        return localization.september;
      case 10:
        return localization.october;
      case 11:
        return localization.november;
      case 12:
        return localization.december;
      default:
        return ''; // Or throw an exception for invalid month
    }
  }

  List<AttendanceModel> filterAttendanceData({
    required List<AttendanceModel> data,
    DateTime? selectedMonth,
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    return data.where((entry) {
      final entryDate = entry.date;

      // Filter by selectedMonth if provided
      if (selectedMonth != null) {
        if (entryDate.year != selectedMonth.year || entryDate.month != selectedMonth.month) {
          return false;
        }
      }

      // Filter by fromDate if provided
      if (fromDate != null && entryDate.isBefore(fromDate)) {
        return false;
      }

      // Filter by toDate if provided
      if (toDate != null && entryDate.isAfter(toDate)) {
        return false;
      }

      return true;
    }).toList();
  }

  Widget _buildAttendanceList(EmployeeProvider provider) {
    List<AttendanceModel> attendanceData = provider.current_employee;
    // print('allattendance: ${attendanceData}');

    filteredList = filterAttendanceData(
      data: attendanceData,
      fromDate: _fromDate,
      toDate: _toDate,
    );
    filteredListAll = attendanceData;

    return RefreshIndicator(
      onRefresh: () async {
        // Call your refresh logic here
        await provider.loadAttendanceforOneEmployee(
            empId: widget.employee.employeeId, macId: widget.employee.macAddress!); // for example
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // ensures scroll even if not enough content
        child: filteredList.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: MediaQuery.of(this.context).size.height * 0.2,
                    ),
                    SvgPicture.asset(
                      DIcons.no_attendance, // Replace with your actual path
                      height: 150,
                    ),
                  ],
                ),
              )
            : Column(
                children: filteredList.map(_buildAttendanceItem).toList(),
              ),
      ),
    );
  }

  Widget _buildAttendanceItem(AttendanceModel attendanceModel) {
    final List<String> punchesAsStrings =
        attendanceModel?.checkIn != null ? List<String>.from(jsonDecode(attendanceModel!.checkIn!)) : [];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 52.h,
      decoration: BoxDecoration(
        color: DColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            height: 52.h,
            width: 50.w,
            decoration: BoxDecoration(
              color: const Color(0xFF0A4E7C),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  attendanceModel.date.day.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                ),
                Text(
                  getWeekdayName(attendanceModel.date).substring(0, 3),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: punchesAsStrings.asMap().entries.map((entry) {
                  int index = entry.key;
                  String time = entry.value;
                  return _buildTimeColumn(
                    time,
                    '${AppLocalizations.of(context)!.punch} ${index + 1}',
                    DColors.primary.withOpacity(0.1),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // String getWeekdayName(DateTime date) {
  //   const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  //   return weekdayNames[date.weekday - 1];
  // }
  String getWeekdayName(DateTime date) {
    final localization = AppLocalizations.of(context)!;

    // Map the DateTime.weekday integer (1=Monday to 7=Sunday) to the localized string
    Map<int, String> weekdayMap = {
      1: localization.monday,
      2: localization.tuesday,
      3: localization.wednesday,
      4: localization.thursday,
      5: localization.friday,
      6: localization.saturday,
      7: localization.sunday,
    };

    // The null-aware operator '??' is used for safety, though it should always find a key 1-7.
    return weekdayMap[date.weekday] ?? '';
  }

  Widget _buildTimeColumn(String time, String label, Color bgColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: DColors.primary, fontWeight: FontWeight.w400, fontSize: 8.sp),
          ),
          SizedBox(
            height: 5.h,
          ),
          Text(
            time,
            style: TextStyle(color: DColors.primary, fontWeight: FontWeight.w600, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  // Future<void> SaveLocallyAndMovetoCaculateScreen(EmployeeProvider employeeProvider) async {
  //   // DSnackBar.informationSnackBar(title: 'Working On that..');
  //   // return;
  //   List<AttendanceEntry> savedData = await SaveLocally(employeeProvider);
  //   // print('savedData : $savedData');
  //
  //   if (savedData == null || savedData.isEmpty) {
  //     DSnackBar.informationSnackBar(title: "No Data found here");
  //     return;
  //   }
  //   NavigateToCaculateScreen(savedData);
  // }

  Future<List<AttendanceEntry>> SaveLocally(EmployeeProvider employeeProvider) async {
    final faceDatabaseHelper dbHelper = faceDatabaseHelper();

    // //testing with garbage data
    // List<List<String>> testPunchData = [
    //   ['07:55', '12:01', '12:55', '17:01', '17:56', '20:01'],
    //   ['07:56', '12:02', '12:55', '17:02', '17:56', '20:01'],
    //   ['12:03', '12:57', '17:03', '17:58', '20:03'],
    //   ['07:57', '12:01', '12:57', '17:59', '20:03'],
    //   ['07:58', '12:02', '17:01', '17:55', '20:05'],
    //   ['07:56', '12:03', '12:58', '17:03', '17:57', '20:06'],
    //   ['07:57', '12:03', '12:55', '17:03', '17:58', '20:07'],
    //   ['07:55', '12:04', '12:56', '17:04', '17:58', '20:02'],
    //   [],
    //   ['07:55', '12:01', '12:56', '17:02'],
    //   ['07:56', '12:01', '12:56', '17:03'],
    //   ['07:57', '12:03', '12:58', '17:05'],
    //   ['07:58', '12:03', '17:05'],
    //   ['07:55', '12:05', '12:57', '17:06'],
    //   ['07:57', '12:05', '12:57', '17:07'],
    // ];
    //
    // List<AttendanceModel> filteredList = List.generate(
    //   testPunchData.length,
    //   (index) => AttendanceModel(
    //     empId: "5762",
    //     date:
    //         DateTime.parse('2025-06-${(index + 1).toString().padLeft(2, '0')}'),
    //     checkIn: jsonEncode(testPunchData[index]),
    //   ),
    // );

    List<AttendanceEntry> attendanceEntries = [];
    List<Map<String, dynamic>> oneEmployeeData =
        await databaseHelper.getAllSpecialForEmployee(widget.employee.employeeId, macId: FaceLocalData.adminMacId);

    // for (AttendanceModel attendanceModel in filteredList) {
    //   final List<String> punchesAsStrings =
    //   attendanceModel.checkIn != null ? List<String>.from(jsonDecode(attendanceModel.checkIn!)) : [];
    //   print("CheckIn Times : $punchesAsStrings");
    //
    //   Map<String, dynamic>? rule0Map = await dbHelper.getRuleDetail(int.parse(attendanceModel.empId), 0,macId:  FaceLocalData.adminMacId);
    //
    //   rule0Map ??= await dbHelper.getRuleDetail(999, 0,macId: FaceLocalData.adminMacId);
    //   print('map: $rule0Map');
    //
    //   RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
    //
    //   print('model : $rulesModel');
    //
    //   AttendanceEntry attendanceEntry =
    //   await convertPunchesWithStrictRules(punchesAsStrings, rulesModel, attendanceModel.date, oneEmployeeData);
    //
    //   print('attendanceEntry: $attendanceEntry');
    //   attendanceEntries.add(attendanceEntry);
    // }
    DateTime start = _fromDate ?? DateTime.now();
    DateTime end = _toDate ?? DateTime.now();
    for (DateTime date = start; !date.isAfter(end); date = date.add(Duration(days: 1))) {
      bool haveThisDate = filteredList.map((at) => at.date).contains(date);
      List<String> punchesAsStrings = [];
      List<String> previousPunchesAsStrings = [];
      Map<String, dynamic>? rule0Map =
          await dbHelper.getRuleDetail(int.parse(widget.employee.employeeId), 0, macId: FaceLocalData.adminMacId);
      rule0Map ??= await dbHelper.getRuleDetail(999, 0, macId: FaceLocalData.adminMacId);
      RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
      if (haveThisDate) {
        AttendanceModel attendanceModel = filteredList.firstWhere((at) => at.date == date);
        AttendanceModel? previousAttendanceModel = filteredList.firstWhereOrNull(
          (at) => at.date == date.subtract(Duration(days: 1)),
        );

        punchesAsStrings = attendanceModel.checkIn != null ? List<String>.from(jsonDecode(attendanceModel.checkIn!)) : [];
        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];

        //   print('map: $rule0Map');

        AttendanceEntry attendanceEntry = await convertPunchesWithStrictRules(
            punchesAsStrings, previousPunchesAsStrings, rulesModel, attendanceModel.date, oneEmployeeData);
        attendanceEntries.add(attendanceEntry);
      } else {
        AttendanceModel? previousAttendanceModel = filteredList.firstWhereOrNull(
          (at) => at.date == date.subtract(Duration(days: 1)),
        );

        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];
        AttendanceEntry attendanceEntry =
            await convertPunchesWithStrictRules(punchesAsStrings, previousPunchesAsStrings, rulesModel, date, oneEmployeeData);
        attendanceEntries.add(attendanceEntry);
      }
    }

    dbHelper.insertOrUpdateAttendanceEntries(attendanceEntries, macId: FaceLocalData.adminMacId);

    return attendanceEntries;
  }

  void NavigateToCaculateScreen(List<AttendanceEntry> allEntries) {
    print('garbage:');
    allEntries.map((e) => e.toMap()).forEach(print);

    Navigator.push(
        this.context,
        MaterialPageRoute(
            builder: (context) => salaryCalculationPage(
                  employee: widget.employee,
                  currentMonth: _selectedMonth,
                  fromDate: _fromDate,
                  toDate: _toDate,
                  list: allEntries,
                )));
  }

  void debugRule(RulesModel rule) {
    print('''
Rule Debug Info:
  id: ${rule.id}
  empId: ${rule.empId}
  ruleId: ${rule.ruleId}
  ruleStatus: ${rule.ruleStatus}
  param1: ${rule.param1}
  param2: ${rule.param2}
  param3: ${rule.param3}
  param4: ${rule.param4}
  param5: ${rule.param5}
  param6: ${rule.param6}
''');
  }

  Future<AttendanceEntry> convertPunchesWithStrictRules(List<String> punchesAsStrings, List<String> previousDayPunchesAsStrings,
      RulesModel rulesModel, DateTime date, List<Map<String, dynamic>> oneEmployeeData) async {
    String? _selectedType;
    debugRule(rulesModel);
    List<String> punches = List.from(punchesAsStrings);
    punches.sort();
    // print('date: $date and punches : $punches');
    List<String> normalAllRules = [];

    if (rulesModel.param3 == 'normal') {
      _selectedType = rulesModel.param3;
      print('now1 : $_selectedType');
      List<dynamic> workingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
      List<dynamic> overtimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

      for (var now in workingDecoded) {
        normalAllRules.add(now['start']);
        normalAllRules.add(now['end']);
      }

      for (var now in overtimeDecoded) {
        normalAllRules.add(now['start']);
        normalAllRules.add(now['end']);
      }

      // print('now5 : $_selectedType');
    } else if (rulesModel.param3 == 'special') {
      _selectedType = rulesModel.param3;
      bool found = false;
      for (Map<String, dynamic> now in oneEmployeeData) {
        if (now[date] == date.toIso8601String().split('T').first) {
          found = true;
          List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
          List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');

          for (var now in workingDecoded) {
            normalAllRules.add(now['start']);
            normalAllRules.add(now['end']);
          }

          for (var now in overtimeDecoded) {
            normalAllRules.add(now['start']);
            normalAllRules.add(now['end']);
          }

          break;
        }
      }

      if (!found) {
        Map<String, dynamic>? rule0Map = await faceDatabaseHelper().getRuleDetail(999, 0, macId: FaceLocalData.adminMacId);
        RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
        List<dynamic> tempWorkingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
        List<dynamic> tempOvertimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

        for (var now in tempWorkingDecoded) {
          normalAllRules.add(now['start']);
          normalAllRules.add(now['end']);
        }

        for (var now in tempOvertimeDecoded) {
          normalAllRules.add(now['start']);
          normalAllRules.add(now['end']);
        }
      }
    } else {
      normalAllRules.add(rulesModel.param1 ?? "00:00");
      normalAllRules.add(rulesModel.param2 ?? "00:00");
      normalAllRules.add(rulesModel.param3 ?? "00:00");
      normalAllRules.add(rulesModel.param4 ?? "00:00");
      normalAllRules.add(rulesModel.param5 ?? "00:00");
      normalAllRules.add(rulesModel.param6 ?? "00:00");
    }
    // print("normal all rules :${normalAllRules}");

    List<String> takenPunches = [];

    if (isTimeGreater(normalAllRules[0], normalAllRules.last)) {
      // Define Target Time and Window (shared for both removal and prepending)
      final targetTime = parseTime(normalAllRules[0]);
      final oneHourBefore = targetTime.subtract(const Duration(hours: 1));
      final oneHourAfter = targetTime.add(const Duration(hours: 1));

      String? closestPunchToRemove;
      Duration smallestDifferenceToRemove = const Duration(days: 365);

      for (final punchTimeStr in punchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);

        final isWithinWindow = (currentPunchTime.isAfter(oneHourBefore) || currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
            (currentPunchTime.isBefore(oneHourAfter) || currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();

          if (difference < smallestDifferenceToRemove) {
            smallestDifferenceToRemove = difference;
            closestPunchToRemove = punchTimeStr;
          }
        }
      }

      if (closestPunchToRemove != null) {
        punchesAsStrings.remove(closestPunchToRemove);
      }

      String? closestPreviousPunch;
      Duration smallestDifference = const Duration(days: 365);

      for (final punchTimeStr in previousDayPunchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);

        // Check if the punch falls WITHIN or EXACTLY ON the 1-hour window boundary
        final isWithinWindow = (currentPunchTime.isAfter(oneHourBefore) || currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
            (currentPunchTime.isBefore(oneHourAfter) || currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();

          // Check if this punch is closer than the previously found closest one
          if (difference < smallestDifference) {
            smallestDifference = difference;
            closestPreviousPunch = punchTimeStr;
          }
        }
      }

      // Prepend the Found Punch
      if (closestPreviousPunch != null) {
        punchesAsStrings.insert(0, closestPreviousPunch);
      }
    }

    for (int i = 0; i < normalAllRules.length; i++) {
      String previousTime = normalAllRules[(i - 1 + normalAllRules.length) % normalAllRules.length];
      String currentTime = normalAllRules[i];
      String nextTime = normalAllRules[(i + 1) % normalAllRules.length];

      String leftSideBorder = findMiddleTime(previousTime, currentTime);
      String rightSideBorder = findMiddleTime(currentTime, nextTime);

      bool matchone = false;
      for (int i = 0; i < punches.length; i++) {
        bool yesIn = inclusiveInorNot(leftSideBorder, rightSideBorder, punches[i]);
        if (yesIn) {
          matchone = true;
          takenPunches.add(punches[i]);
          punches.removeAt(i);
          break;
        }
      }
      if (!matchone) {
        for (int i = punches.length - 1; i >= 0; i--) {
          bool yesIn = inclusiveInorNot(previousTime, currentTime, punches[i]);
          if (yesIn) {
            matchone = true;
            takenPunches.add(punches[i]);
            punches.removeAt(i);
            break;
          }
        }
      }
      if (!matchone) {
        takenPunches.add('00:00');
      }
    }
    print('takenPunches:$takenPunches');

    return AttendanceEntry(
      empId: rulesModel.empId!,
      in1: jsonEncode(takenPunches),
      out1: "${takenPunches.length > 0 ? takenPunches.length : null}",
      in2: "",
      out2: "",
      in3: "",
      out3: "",
      date: date.toIso8601String(),
    );
  }

  DateTime parseTime(String timeString) {
    // Use a fixed date (like Jan 1, 2000) for all time comparisons
    const fixedYear = 2000;
    const fixedMonth = 1;
    const fixedDay = 1;

    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Creates a DateTime object based only on the time components
    return DateTime(fixedYear, fixedMonth, fixedDay, hour, minute);
  }

  bool isTimeGreater(String time1, String time2) {
    // Parse hours and minutes
    final parts1 = time1.split(':').map(int.parse).toList();
    final parts2 = time2.split(':').map(int.parse).toList();

    final totalMinutes1 = parts1[0] * 60 + parts1[1];
    final totalMinutes2 = parts2[0] * 60 + parts2[1];

    return totalMinutes1 > totalMinutes2;
  }

  String findMiddleTime(String startTime, String endTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1)); // Adjust for the next day
    }

    int differenceInMinutes = end.difference(start).inMinutes;

    if (differenceInMinutes < 0) {
      throw ArgumentError("End time cannot be before start time.");
    }

    DateTime middleTime = start.add(Duration(minutes: differenceInMinutes ~/ 2));
    return timeFormat.format(middleTime);
  }

  bool inclusiveInorNot(String startTime, String endTime, String punchTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);
    DateTime punch = timeFormat.parse(punchTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1));
      if (punch.isBefore(start)) {
        punch = punch.add(Duration(days: 1));
      }
    }

    return (punch.isAfter(start) || punch.isAtSameMomentAs(start)) && (punch.isBefore(end) || punch.isAtSameMomentAs(end));
  }
}
