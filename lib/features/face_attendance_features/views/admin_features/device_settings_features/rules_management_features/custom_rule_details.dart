import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:excel/excel.dart' as e;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_calendar_carousel/classes/event.dart';
import 'package:flutter_calendar_carousel/flutter_calendar_carousel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../models/employeeConfigRules.dart';
import '../../../../models/rules.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../services/admin_login_service.dart';

class CustomRuleDetail extends StatefulWidget {
  final String rule;
  final List<int> empIds;
  final int ruleId;


  const CustomRuleDetail(
      {super.key,
        required this.rule,
        required this.empIds,
        required this.ruleId,});

  @override
  State<CustomRuleDetail> createState() => Face_RuleDetailState();
}

class Face_RuleDetailState extends State<CustomRuleDetail> {
  final adminApiService = AdminLoginService();
  Map<String, dynamic>? employeeData;
  File? selectedImageFile;

  DateTime? selectDate;

  // String? selectedDate;
  bool cutSalary = false; // Define the state variable

  List<String> dates = [];

  bool showCalendar = false;
  bool showCalendar2 = false;
  bool isCostPerMissedSelected = false;
  bool isSickLeaveSelected = false;
  bool isCOthersSelected = false;
  bool isDeductedDaySalarySelected = false;

  int selectedOption = -1;
  int selectedRadioIndex = -1;
  int selectedRadioIndex2 = -1;

  final List<bool> daysChecked = List<bool>.filled (7, false);
  final List<bool> calenderDaysChecked = List<bool>.filled (9, false);
  final List<bool> showCalendarList = List<bool>.filled(9, false);

  List<String> generateDatesForCurrentMonth() {
    List<String> dateList = [];
    DateTime now = DateTime.now();
    int daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    DateFormat formatter = DateFormat('yyyy-MM-dd');

    for (int i = 1; i <= daysInMonth; i++) {
      dateList.add(formatter.format(DateTime(now.year, now.month, i)));
    }

    return dateList;
  }

  //final dbHelper = DatabaseHelper2.instance;
  String staticText = '';
  bool _overtime = false;

  // void insertStaticText() async {
  //   await dbHelper.insertStaticText();
  //   final allRows = await dbHelper.queryAllRows();
  //   setState(() {
  //     staticText = allRows.isNotEmpty ? allRows[4]['english'] : 'No data found';
  //   });
  // }

  TimeOfDay selectedAMStartTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay selectedAMEndTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay selectedPMStartTime = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay selectedPMEndTime = const TimeOfDay(hour: 17, minute: 0);
  TimeOfDay selectedOverStartTime = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay selectedOverEndTime = const TimeOfDay(hour: 20, minute: 0);

  final TextEditingController workingDaysController = TextEditingController();
  final TextEditingController workingDaysWeekController =
  TextEditingController();

  final TextEditingController leaveDaysController = TextEditingController();

  final TextEditingController latePenaltyPerOccurrenceController =
  TextEditingController();

  final TextEditingController latenessMinuteController =
  TextEditingController();

  final TextEditingController earlyPenaltyPerOccurrenceController =
  TextEditingController();

  final TextEditingController unitRateController = TextEditingController();
  final TextEditingController incrementalController = TextEditingController();

  final TextEditingController unitsProducedController = TextEditingController();

  final TextEditingController hourlyRateController = TextEditingController();

  final TextEditingController fixedPenaltyController = TextEditingController();
  final TextEditingController graceHourController = TextEditingController();

  final TextEditingController dayShiftController = TextEditingController();
  final TextEditingController nightShiftController = TextEditingController();

  final TextEditingController lastLateTimeController = TextEditingController();
  bool lastLateTimeAll = false;
  final TextEditingController costPerMissedPunch = TextEditingController();
  final TextEditingController missAcceptableTime = TextEditingController();

  final TextEditingController goAfterMinutes = TextEditingController();

  final TextEditingController costPerMissedPunchAmount =
  TextEditingController();
  final TextEditingController deductedForOneDay = TextEditingController();
  final TextEditingController minutesLater = TextEditingController();
  final TextEditingController costOvertime = TextEditingController();
  final TextEditingController overtimeWillNotBeCountedUntil =
  TextEditingController();

  final TextEditingController laterTime = TextEditingController();

  final TextEditingController weekendOvertimeController = TextEditingController();
  final TextEditingController weekendWorkingTimeController = TextEditingController();
  final TextEditingController holidayOvertimeController = TextEditingController();
  final TextEditingController holidayWrokingTimeController = TextEditingController();
  final TextEditingController lateTime = TextEditingController();
  final TextEditingController hourlyLateTime = TextEditingController();
  final TextEditingController enterLeaveDay = TextEditingController();
  final TextEditingController enterLeaveDayCost = TextEditingController();
  final TextEditingController enterLeaveDayOther = TextEditingController();
  final TextEditingController enterLeaveDayCostOther = TextEditingController();
  final TextEditingController _overtimeRateController = TextEditingController();
  final TextEditingController _totalLeaveController = TextEditingController();
  bool isUpdatingFromCategories = false;


  List<String> leaveCategories = [
    'Maternity Leave',
    'Marriage Leave',
    'Paternity Leave',
    'Sick Leave',
    'Casual Leave',
    'Earned leave',
    'Without Pay Leave',
    'Rest Leave',
    'Others'
  ];
  Map<String, TextEditingController>? categoryControllers;

  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectGeneralDays = [];
  List<DateTime> _selectWorkingDays = [];
  List<DateTime> _newSelectWorkingDays = [];
  List<Map<String, dynamic>> _selectMissPunchDocuments = [];

  List<DateTime> _maternalLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraMaternalLeave = {};
  List<DateTime> _paternalLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraPaternalLeave = {};
  List<DateTime> _marriageLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraMarriageLeave ={};
  List<DateTime> _sickLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraSickLeave = {};

  List<DateTime> _casualLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraCasualLeave = {};

  List<DateTime> _earnedLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraEarnedLeave = {};

  List<DateTime> _otherLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraOtherLeave = {};

  List<DateTime> _withoutPayLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraWithoutPayLeave = {};

  List<DateTime> _restLeave = [];
  Map<DateTime,List<TimeOfDay>> _extraRestLeave = {};

  int _remain= 0;


  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();

  Map<DateTime, DateTime?> _selectReplaceDays = {};
  List<MapEntry<DateTime, DateTime?>> _entries = [];


  List<Map<String, TimeOfDay>> workingTimeSlots = [];
  List<Map<String, TimeOfDay>> overtimeSlots = [];

  List<Map<String, TimeOfDay>> updateWorkingTimeSlots =[];
  List<Map<String, TimeOfDay>> updateOvertimeSlots =[];

  String _selectedType = 'normal';
  List<Map<String,dynamic>> oneEmployeeData=[];



  @override
  void initState() {
    super.initState();
    //  leaveCategories = [
    //   AppLocalizations.of(context)!.maternityLeave,
    //   AppLocalizations.of(context)!.marriageLeave,
    //   AppLocalizations.of(context)!.paternityLeave,
    //   AppLocalizations.of(context)!.sickLeave,
    //   AppLocalizations.of(context)!.casualLeave,
    //   AppLocalizations.of(context)!.earnedLeave,
    //   AppLocalizations.of(context)!.withoutPayLeave,
    //   AppLocalizations.of(context)!.restLeave,
    //   AppLocalizations.of(context)!.others,
    // ];
    //  weekdays = [
    //   AppLocalizations.of(context)!.monday,
    //   AppLocalizations.of(context)!.tuesday,
    //   AppLocalizations.of(context)!.wednesday,
    //   AppLocalizations.of(context)!.thursday,
    //   AppLocalizations.of(context)!.friday,
    //   AppLocalizations.of(context)!.saturday,
    //   AppLocalizations.of(context)!.sunday,
    // ];


    // _initializeData().then((value) => setState(() {}));
    // _loadSelectedHolidays();
    if (widget.ruleId == 24) {
      // Initialize controllers for each category
      categoryControllers = {for (var category in leaveCategories) category: TextEditingController()};
    }
  }

  Future<void> _loadSelectedHolidays() async {
    final holidays = await databaseHelper.getHolidays(widget.empIds[0], macId: FaceLocalData.adminMacId);
    setState(() {
      _selectedHolidays = holidays.map((e) => DateTime.parse(e['date'])).toList();
    });
  }


  // Function to convert a time string to TimeOfDay
  TimeOfDay parseTimeString(String time) {
    // Regular expression to match the time string (e.g., 09:00 or 15:30)
    final RegExp timeRegExp = RegExp(r'^(\d{1,2}):(\d{2})$');
    final Match? match = timeRegExp.firstMatch(time);

    if (match != null) {
      // Extract the hour and minute
      int hour = int.parse(match.group(1)!);
      int minute = int.parse(match.group(2)!);

      // Ensure hour is within valid range
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        throw FormatException("Invalid time value: $time");
      }

      return TimeOfDay(hour: hour, minute: minute);
    } else {
      // Handle invalid input: you can throw an error, return a default value, or null
      throw FormatException("Invalid time format: $time");
    }
  }

  List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  Future<Map<String, dynamic>?> sendToApi({
    required int empId,
    List<Map<String, dynamic>>? ruleMaps,
    List<Map<String, dynamic>>? holidayMaps,
    List<Map<String, dynamic>>? generalDayMaps,
    List<Map<String, dynamic>>? replaceDayMaps,
    List<Map<String, dynamic>>? timeTableMaps,
    List<Map<String, dynamic>>? maternalMaps,
    List<Map<String, dynamic>>? marriageMaps,
    List<Map<String, dynamic>>? paternityMaps,
    List<Map<String, dynamic>>? sickMaps,
    List<Map<String, dynamic>>? casualMaps,
    List<Map<String, dynamic>>? earnedMaps,
    List<Map<String, dynamic>>? withoutPayMaps,
    List<Map<String, dynamic>>? restMaps,
    List<Map<String, dynamic>>? othersMaps,
    List<Map<String, dynamic>>? punchMaps,
    List<Map<String, dynamic>>? latePunchMaps,
  }) async {
    ruleMaps ??= await databaseHelper.getRule(empId,macId: FaceLocalData.adminMacId);
    holidayMaps ??= await databaseHelper.getHolidays(empId,macId: FaceLocalData.adminMacId);
    generalDayMaps ??= await databaseHelper.getGeneralDay(empId,macId: FaceLocalData.adminMacId);
    replaceDayMaps ??= await databaseHelper.getReplaceDay(empId,macId: FaceLocalData.adminMacId);
    timeTableMaps ??= await databaseHelper.getAllSpecialForEmployee(empId.toString(),macId: FaceLocalData.adminMacId);
    maternalMaps ??= await databaseHelper.getMaternalLeaveDay(empId,macId: FaceLocalData.adminMacId);
    marriageMaps ??= await databaseHelper.getMarriageLeaveDay(empId,macId: FaceLocalData.adminMacId);
    paternityMaps ??= await databaseHelper.getPaternalLeaveDay(empId,macId: FaceLocalData.adminMacId);
    sickMaps ??= await databaseHelper.getSickLeaveDay(empId,macId: FaceLocalData.adminMacId);
    casualMaps ??= await databaseHelper.getCasualLeaveDay(empId,macId: FaceLocalData.adminMacId);
    earnedMaps ??= await databaseHelper.getEarnedLeaveDay(empId,macId: FaceLocalData.adminMacId);
    withoutPayMaps ??= await databaseHelper.getWithoutPayLeaveDay(empId,macId: FaceLocalData.adminMacId);
    restMaps ??= await databaseHelper.getRestLeaveDay(empId,macId: FaceLocalData.adminMacId);
    othersMaps ??= await databaseHelper.getOtherLeaveDay(empId,macId: FaceLocalData.adminMacId);
    punchMaps ??= await databaseHelper.getPunchDocumentsByEmpId(empId,macId: FaceLocalData.adminMacId);
    latePunchMaps ??= await databaseHelper.getLatePunchDocumentsByEmpId(empId,macId: FaceLocalData.adminMacId);


    // Convert to model fields
    final rules = ruleMaps
        ?.where((r) => r['ruleStatus'] == 1)
        .map((r) => RulesModel.fromMap(r))
        .toList();

    final holidays = holidayMaps?.map((h) => h['date'].toString()).toList();
    final generalDays =
    generalDayMaps?.map((g) => g['date'].toString()).toList();
    final replaceDays =
    replaceDayMaps?.map((r) => jsonEncode(r)).toList();
    final timeTableList = timeTableMaps.map((e)=>jsonEncode(e)).toList();
    // Additional leave types
    final maternalDays = maternalMaps?.map((m) => jsonEncode(m)).toList();
    final marriageDays = marriageMaps?.map((m) => jsonEncode(m)).toList();
    final paternityDays = paternityMaps?.map((p) => jsonEncode(p)).toList();
    final sickDays = sickMaps?.map((s) => jsonEncode(s)).toList();
    final casualDays = casualMaps?.map((c) => jsonEncode(c)).toList();
    final earnedDays = earnedMaps?.map((e) => jsonEncode(e)).toList();
    final withOutpayDays = withoutPayMaps?.map((e) => jsonEncode(e)).toList();
    final restDays = restMaps?.map((e) => jsonEncode(e)).toList();
    final otherDays = othersMaps?.map((o) => jsonEncode(o)).toList();
    final punchList = punchMaps?.map((p) => jsonEncode(p)).toList();
    final latePunchList = latePunchMaps?.map((p) => jsonEncode(p)).toList();


    // Construct config
    final config = EmployeeConfigRules(
        empId: empId,
        rules: rules,
        holidays: holidays,
        generalDays: generalDays,
        replaceDays: replaceDays,
        timeTables: timeTableList,
        m_leaves: maternalDays,
        mar_leaves: marriageDays,
        p_leaves: paternityDays,
        s_leaves: sickDays,
        c_leaves: casualDays,
        e_leaves: earnedDays,
        w_leaves: withOutpayDays,
        r_leaves: restDays,
        o_leaves: otherDays,
        punchDocuments: punchList,
        latePunchDocuments: latePunchList
    );

    return config.toMap();
  }

  Future<void> _saveRule(
      {String p1 = '',
        String p2 = '',
        String p3 = '',
        String p4 = '',
        String p5 = '',
        String p6 = ""}) async {


    for(var empId in widget.empIds)
    {
      // print('Rules details empId : $empId');
      final Map<String, dynamic> insertRule = {
        'empId': empId,
        'ruleId': widget.ruleId, // Use the index as the rule ID
        // 'ruleStatus': 0, // Replace with actual status if needed
        'param1': p1, // Replace with actual value
        'param2': p2, // Replace with actual value
        'param3': p3, // Replace with actual value
        'param4': p4, // Replace with actual value
        'param5': p5, // Replace with actual value
        'param6': p6, // Replace with actual value
      };

      await databaseHelper.insertOrUpdateRule(insertRule,macId: FaceLocalData.adminMacId);
    }

    if (widget.ruleId == 0 && _selectedType == 'special') {
      for (var date in _newSelectWorkingDays) {
        String workingJson = jsonEncode(workingTimeSlots
            .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
            .toList());

        String overtimeJson = jsonEncode(overtimeSlots
            .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
            .toList());

        for(var empId in widget.empIds){
          final Map<String, dynamic> oneDayData = {
            'empId': empId,
            'ruleId': widget.ruleId,
            'date': date.toIso8601String().split("T").first,
            'param1': workingJson,
            'param2': overtimeJson,
            'param3': "",
            'param4': "",
            'param5': "",
            'param6': "",
          };
          databaseHelper.insertOrUpdateSpecialOne(oneDayData, macId: FaceLocalData.adminMacId);
        }
      }
    }



    // DSnackBar.successSnackBar(
    //     title: AppLocalizations.of(context)!.rulesAddedSuccessfully);

    Navigator.pop(context);
  }

  TextStyle headingTextStyle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    Color color = DColors.fBlack,
  }) {
    return TextStyle(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
    );
  }

  TextStyle normalTextStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = DColors.fBlack,
  }) {
    return TextStyle(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
    );
  }

  @override
  void dispose() {
    workingDaysController.dispose();
    leaveDaysController.dispose();
    latePenaltyPerOccurrenceController.dispose();
    earlyPenaltyPerOccurrenceController.dispose();
    unitRateController.dispose();
    unitsProducedController.dispose();
    hourlyRateController.dispose();
    fixedPenaltyController.dispose();
    dayShiftController.dispose();
    nightShiftController.dispose();
    lastLateTimeController.dispose();
    costPerMissedPunch.dispose();
    missAcceptableTime.dispose();
    costPerMissedPunchAmount.dispose();
    deductedForOneDay.dispose();
    minutesLater.dispose();
    laterTime.dispose();
    costOvertime.dispose();
    overtimeWillNotBeCountedUntil.dispose();
    lateTime.dispose();
    enterLeaveDay.dispose();
    enterLeaveDayCost.dispose();

    super.dispose();
  }

  List<String> _getLocalizedWeekdays() {
    return [
      AppLocalizations.of(context)!.monday,
      AppLocalizations.of(context)!.tuesday,
      AppLocalizations.of(context)!.wednesday,
      AppLocalizations.of(context)!.thursday,
      AppLocalizations.of(context)!.friday,
      AppLocalizations.of(context)!.saturday,
      AppLocalizations.of(context)!.sunday,
    ];
  }

  final ValueNotifier<String?> cutsalaryValueChange =
  ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final dTexts = Theme.of(context).textTheme;
    final List<String> askForLeave = [
      AppLocalizations.of(context)!.maternityLeave,
      AppLocalizations.of(context)!.forMarriage,
      AppLocalizations.of(context)!.paternityLeave,
      // 'Sick Leave',
      AppLocalizations.of(context)!.casualLeave,
      AppLocalizations.of(context)!.earnedLeave,
      AppLocalizations.of(context)!.withoutPayLeave,
      AppLocalizations.of(context)!.restLeave,
      // 'Others'
      // AppLocalizations.of(context)!.holidayByCompany,
    ];
    final localizedWeekdays = _getLocalizedWeekdays();

    Widget content;

    if (widget.ruleId == 0) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
// Radio selection: Normal / Special
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${AppLocalizations.of(context)!.type}", style: headingTextStyle()),
              SizedBox(height: DSizes.spaceBtwItems / 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Normal Radio
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedType = 'normal';
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Radio<String>(
                            value: 'normal',
                            groupValue: _selectedType,
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value!;
                              });
                            },
                            activeColor: DColors.primary,
                          ),
                          Text("${AppLocalizations.of(context)!.normal}", style: normalTextStyle(color: DColors.textPrimary)),
                        ],
                      ),
                    ),
                  ),

                  // Special Radio
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedType = 'special';
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Radio<String>(
                            value: 'special',
                            groupValue: _selectedType,
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value!;
                              });
                            },
                            activeColor: DColors.primary,
                          ),
                          Text("Special", style: normalTextStyle(color: DColors.textPrimary,)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              // Show your widget only when 'Special' is selected
              if (_selectedType == 'special') ...[

                SizedBox(
                  height: 400.h, // Set your desired fixed height here
                  child: CalendarCarousel<Event>(
                    iconColor: DColors.primary,
                    disableDayPressed: false,
                    onDayPressed: (date, events) => _onWorkingDayPressed(date, events),
                    onDayLongPressed: (date)=> _dialogForShowingThisDayData(date),
                    //todayBorderColor:  DColors.primary,
                    todayButtonColor: Colors.transparent,
                    locale: LocalData.languageCode,
                    todayTextStyle: const TextStyle(color: Colors.black),
                    markedDatesMap: EventList<Event>(
                      events: {
                        for (var date in _selectWorkingDays)
                          date: [
                            Event(
                              date: date,
                              title: '${AppLocalizations.of(context)!.workingDay}',
                              dot: const Icon(Icons.circle,
                                  size: 20.0, color: DColors.warning),
                            ),
                          ],
                        for (var date in _newSelectWorkingDays)
                          date: [
                            Event(
                              date: date,
                              title: '${AppLocalizations.of(context)!.workingDay}',
                              dot: const Icon(Icons.circle,
                                  size: 5.0, color: DColors.primary),
                            ),
                          ]
                      },
                    ),
                    markedDateShowIcon: true,
                    // minSelectedDate:
                    // DateTime(DateTime.now().year, DateTime.now().month, 1),
                    // maxSelectedDate:
                    // DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
                    markedDateIconBuilder: (event) {
                      Color bgColor;

                      // Choose color based on your event list
                      if (_newSelectWorkingDays.contains(event.date)) {
                        bgColor = DColors.primary; // old selections
                      } else if (_selectWorkingDays.contains(event.date)) {
                        bgColor = DColors.primary.withOpacity(0.5); // recent
                      } else {
                        bgColor = DColors.success; // new
                      }

                      return Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: bgColor,
                        ),
                        child: Center(
                          child: Text(
                            event.date.day.toString(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    },

                    weekdayTextStyle: const TextStyle(
                        color: DColors.primary), // Customize weekday text color
                    weekendTextStyle: const TextStyle(
                        color: Colors.black), // Customize weekend text color
                    // Customize other properties as needed
                  ),
                ),
                SizedBox(height: DSizes.spaceBtwItems),
              ],
            ],
          ),
          SizedBox(height: 15.h,),


          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),

          // Add this inside your Column where you want the radio buttons to appear
          SizedBox(height: DSizes.spaceBtwItems),

          // 🔹 Dynamic Working Times
          ...workingTimeSlots.asMap().entries.map((entry) {
            final index = entry.key;
            final slot = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: DSizes.spaceBtwItems),
              child: ListTile(
                leading: Image.asset('assets/icons/Group_259.png',
                    width: 20.sp, height: 20.sp),
                title: Text(
                  '${AppLocalizations.of(context)!.workingTime} ${index + 1}',
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatTimeOfDay(slot['start']!)} - ${_formatTimeOfDay(slot['end']!)}',
                      style: normalTextStyle(color: DColors.textPrimary),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20.sp),
                  ],
                ),
                onTap: () => _showWorkTimeDialog(context, "work", index),
                onLongPress: () {
                  setState(() {
                    workingTimeSlots.removeAt(index);
                  });
                },
              ),
            );
          }),

          SizedBox(height: DSizes.spaceBtwItems),

          // Button to add new working time
          TextButton.icon(
            onPressed: () {
              setState(() {
                workingTimeSlots.add({
                  'start': TimeOfDay.now(),
                  'end': TimeOfDay.now(),
                });
              });
            },
            icon: Icon(Icons.add, color: DColors.primary),
            label: Text("${AppLocalizations.of(context)!.workingTime}",style: TextStyle(fontSize: 14.sp),),

          ),

          SizedBox(height: DSizes.spaceBtwItems),

          // 🔹 Dynamic Overtime
          ...overtimeSlots.asMap().entries.map((entry) {
            final index = entry.key;
            final slot = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: DSizes.spaceBtwItems),
              child: ListTile(
                leading: Image.asset('assets/icons/Group_259.png',
                    width: 20.sp, height: 20.sp),
                title: Text(
                  '${AppLocalizations.of(context)!.overtime} ${index + 1}',
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatTimeOfDay(slot['start']!)} - ${_formatTimeOfDay(slot['end']!)}',
                      style: normalTextStyle(color: DColors.textPrimary),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20.sp),
                  ],
                ),
                onTap: () => _showWorkTimeDialog(context, "overtime", index),
                onLongPress: () {
                  setState(() {
                    overtimeSlots.removeAt(index);
                  });
                },
              ),
            );
          }),

          SizedBox(height: DSizes.spaceBtwItems),

          // Button to add new overtime
          TextButton.icon(
            onPressed: () {
              setState(() {
                overtimeSlots.add({
                  'start': TimeOfDay.now(),
                  'end': TimeOfDay.now(),
                });
              });
            },
            icon: Icon(Icons.add, color: DColors.primary),
            label: Text("${AppLocalizations.of(context)!.overtime}",style: TextStyle(fontSize: 14.sp)),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text("${AppLocalizations.of(context)!.setTimeByImportingExcel}", style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),

          // ListTile(
          //   title: Text(
          //     "Import from Excel",
          //     style:  TextStyle(fontSize: 14.sp),
          //   ),
          //   leading: const Icon(Icons.file_upload_outlined, color: DColors.primary),
          //   onTap: () async {
          //     await _importFromExcel();
          //   },
          // ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Text(
                "${AppLocalizations.of(context)!.importFromExcel}",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              subtitle: Text(
                "${AppLocalizations.of(context)!.upload} .xlsx, .xls ${AppLocalizations.of(context)!.files}",
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.file_upload_outlined,
                  color: DColors.primary,
                  size: 24,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
                size: 20,
              ),
              onTap: () async {

                await _importFromExcel();
              },
            ),
          ),


          SizedBox(height: DSizes.spaceBtwItems),


          // Demo Format Example
          Card(
            color: Colors.grey.shade100,
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${AppLocalizations.of(context)!.excelFormatExample}:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Table(
                    border: TableBorder.all(color: Colors.grey.shade400),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                    },
                    children:  [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.grey),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Text("${AppLocalizations.of(context)!.type}", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Text("${AppLocalizations.of(context)!.startTime}", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Text("${AppLocalizations.of(context)!.endTime}", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      TableRow(children: [
                        Padding(padding: EdgeInsets.all(6.0), child: Text("working")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("09:00")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("12:00")),
                      ]),
                      TableRow(children: [
                        Padding(padding: EdgeInsets.all(6.0), child: Text("working")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("13:00")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("17:00")),
                      ]),
                      TableRow(children: [
                        Padding(padding: EdgeInsets.all(6.0), child: Text("overtime")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("17:30")),
                        Padding(padding: EdgeInsets.all(6.0), child: Text("20:00")),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          Text.rich(
            textScaler: TextScaler.linear(1),
            TextSpan(
              text: '\n${AppLocalizations.of(context)!.timeFromTheStart}\n'
                  '\n${AppLocalizations.of(context)!.fromAfterTeaBreak}\n'
                  '\n${AppLocalizations.of(context)!.overtimeFromTheEndOfOffice}',
            ),
            style: normalTextStyle(color: DColors.textPrimary),
            textAlign: TextAlign.start,
          ),
          SizedBox(height: DSizes.spaceBtwItems),

          // // Save Button
          // Center(
          //   child: PrimaryButton(
          //     height: DSizes.buttonHeight,
          //     onPressed: () {
          //       // Encode full lists
          //       String workingJson = jsonEncode(workingTimeSlots.map((s) => {
          //         "start": _formatTimeOfDay(s['start']!),
          //         "end": _formatTimeOfDay(s['end']!)
          //       }).toList());
          //
          //       String overtimeJson = jsonEncode(overtimeSlots.map((s) => {
          //         "start": _formatTimeOfDay(s['start']!),
          //         "end": _formatTimeOfDay(s['end']!)
          //       }).toList());
          //
          //       // Call your save with p1, p2
          //       if(_selectedType=='normal'){
          //         _saveRule(
          //           p1: workingJson,
          //           p2: overtimeJson,
          //           p3: _selectedType,
          //         );
          //       }
          //       else if(_selectedType=='special')
          //       {
          //
          //         _saveRule(
          //           p1: "[]",
          //           p2: "[]",
          //           p3: _selectedType,
          //         );
          //       }
          //     },
          //     tittleText: Text(AppLocalizations.of(context)!.save),
          //   ),
          // ),
        ],
      );

      // content = Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     Text(
      //       widget.rule,
      //       style: headingTextStyle(),
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     ListTile(
      //       leading: Image.asset('assets/icons/Group_259.png',
      //           width: 20.sp, height: 20.sp),
      //       title: Text(
      //         AppLocalizations.of(context)!.aMWorkingTime,
      //         style: normalTextStyle(color: DColors.textPrimary),
      //       ),
      //       trailing: Row(
      //         mainAxisSize: MainAxisSize.min,
      //         children: [
      //           Text(
      //               '${_formatTimeOfDay(selectedAMStartTime)} - ${_formatTimeOfDay(selectedAMEndTime)}',
      //               style: normalTextStyle(color: DColors.textPrimary)),
      //           Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20.sp),
      //         ],
      //       ),
      //       onTap: () {
      //         _showWorkTimeDialog(context, 'AM');
      //       },
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     ListTile(
      //       leading: Image.asset('assets/icons/Group_259.png',
      //           width: 20.sp, height: 20.sp),
      //       title: Text(AppLocalizations.of(context)!.pMWorkingTime,
      //           style: normalTextStyle(color: DColors.textPrimary)),
      //       trailing: Row(
      //         mainAxisSize: MainAxisSize.min,
      //         children: [
      //           Text(
      //               '${_formatTimeOfDay(selectedPMStartTime)} - ${_formatTimeOfDay(selectedPMEndTime)}',
      //               style: normalTextStyle(color: DColors.textPrimary)),
      //           Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20.sp),
      //         ],
      //       ),
      //       onTap: () {
      //         _showWorkTimeDialog(context, 'PM');
      //       },
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     ListTile(
      //       leading: Image.asset('assets/icons/Group_259.png',
      //           width: 20.sp, height: 20.sp),
      //       title: Text(AppLocalizations.of(context)!.overWorkingTime,
      //           style: normalTextStyle(color: DColors.textPrimary)),
      //       trailing: Row(
      //         mainAxisSize: MainAxisSize.min,
      //         children: [
      //           Text(
      //             '${_formatTimeOfDay(selectedOverStartTime)} - ${_formatTimeOfDay(selectedOverEndTime)}',
      //             style: normalTextStyle(color: DColors.textPrimary),
      //           ),
      //           Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20.sp),
      //         ],
      //       ),
      //       onTap: () {
      //         _showWorkTimeDialog(context, 'Over');
      //       },
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     Text(AppLocalizations.of(context)!.details,
      //         style: headingTextStyle()),
      //     Text.rich(
      //       textScaler: TextScaler.linear(1),
      //       TextSpan(
      //         text: '\n${AppLocalizations.of(context)!.timeFromTheStart}\n'
      //             '\n${AppLocalizations.of(context)!.fromAfterTeaBreak}\n'
      //             '\n${AppLocalizations.of(context)!.overtimeFromTheEndOfOffice}',
      //       ),
      //       style: normalTextStyle(color: DColors.textPrimary),
      //       textAlign: TextAlign.start,
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     Center(
      //       child: PrimaryButton(
      //           height: DSizes.buttonHeight,
      //           onPressed: () {
      //             _saveRule(
      //               p1: _formatTimeOfDay(selectedAMStartTime),
      //               p2: _formatTimeOfDay(selectedAMEndTime),
      //               p3: _formatTimeOfDay(selectedPMStartTime),
      //               p4: _formatTimeOfDay(selectedPMEndTime),
      //               p5: _formatTimeOfDay(selectedOverStartTime),
      //               p6: _formatTimeOfDay(selectedOverEndTime),
      //             );
      //           },
      //           tittleText: Text(AppLocalizations.of(context)!.save)),
      //     ),
      //   ],
      // );
    } else if (widget.ruleId == 1) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          SizedBox(
            height: 450.h, // Set your desired fixed height here
            child: CalendarCarousel<Event>(
              iconColor: DColors.primary,
              disableDayPressed: false,
              onDayPressed: (date, events) => _onHolyDayPressed(date, events),
              //todayBorderColor:  DColors.primary,
              todayButtonColor: Colors.transparent,
              locale: LocalData.languageCode,
              todayTextStyle: const TextStyle(color: Colors.black),
              markedDatesMap: EventList<Event>(
                events: {
                  for (var date in _selectedHolidays)
                    date: [
                      Event(
                        date: date,
                        title: AppLocalizations.of(context)!.holiday,
                        dot: const Icon(Icons.circle,
                            size: 5.0, color: DColors.primary),
                      ),
                    ]
                },
              ),
              markedDateShowIcon: true,
              // minSelectedDate:
              // DateTime(DateTime.now().year, DateTime.now().month, 1),
              // maxSelectedDate:
              // DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
              markedDateIconBuilder: (event) {
                return Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                    DColors.primary, // Customize the icon background color
                  ),
                  child: Center(
                    child: Text(
                      event.date.day.toString(), // Display the day of the date
                      style: const TextStyle(
                          color: Colors.white), // Customize the text style
                    ),
                  ),
                );
              },
              weekdayTextStyle: const TextStyle(
                  color: DColors.primary), // Customize weekday text color
              weekendTextStyle: const TextStyle(
                  color: Colors.black), // Customize weekend text color
              // Customize other properties as needed
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text.rich(
            TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: '${AppLocalizations.of(context)!.details} \n\n',
                  style: headingTextStyle(),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.hereYouCanSelectHolidays,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Center(
            child: PrimaryButton(
                height: DSizes.buttonHeight,
                onPressed: () {
                  DSnackBar.successSnackBar(
                      title:
                      AppLocalizations.of(context)!.rulesAddedSuccessfully);
                  Navigator.of(context).pop();
                },
                tittleText: Text(AppLocalizations.of(context)!.save)),
          ),
        ],
      );
    } else if (widget.ruleId == 2) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          ...List.generate(weekdays.length, (index) {
            return Row(
              children: [
                Checkbox(
                  value: daysChecked[index],
                  onChanged: (bool? value) {
                    if (value == true &&
                        daysChecked.where((day) => day).length >= 5) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)!.youCanSelect,
                          ),
                        ),
                      );
                      return;
                    }
                    setState(() {
                      daysChecked[index] = value ?? false;
                    });
                  },
                ),
                Text(
                  localizedWeekdays[index],
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ],
            );
          }),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          Text.rich(TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.confirmThatTheCompany}\n',
              style: normalTextStyle(color: DColors.textPrimary))),
          SizedBox(height: DSizes.spaceBtwItems),
          Center(
              child: PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: () => _saveSelectedDays(),
                  tittleText: Text(AppLocalizations.of(context)!.save))),
        ],
      );
    } else if (widget.ruleId == 3) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          SizedBox(
            height: 500.h,
            child: CalendarCarousel<Event>(
              onDayPressed: _onGeneralDayPressed,
              todayBorderColor:
              Colors.transparent, // Remove today's border color
              todayButtonColor:
              Colors.transparent, // Remove today's button color
              locale: LocalData.languageCode,
              minSelectedDate:
              DateTime(DateTime.now().year, DateTime.now().month, 1),
              maxSelectedDate:
              DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
              iconColor: DColors.primary,
              todayTextStyle: const TextStyle(
                  color: Colors.black), // Customize today's text style
              markedDatesMap: EventList<Event>(
                events: {
                  for (var date in _selectGeneralDays)
                    date: [
                      Event(
                        date: date,
                        title: '${AppLocalizations.of(context)!.holidayAsGeneralDay}',
                        dot: const Icon(Icons.circle,
                            size: 5.0, color: DColors.primary),
                      ),
                    ]
                },
              ),
              markedDateShowIcon: true,
              markedDateIconBuilder: (event) {
                return Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: DColors.primary,
                  ),
                  child: Center(
                    child: Text(
                      event.date.day.toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
              weekdayTextStyle: const TextStyle(color: DColors.primary),
              weekendTextStyle: const TextStyle(color: Colors.black),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.hereIfYouHaveWorkedOnWeekends,
              style: normalTextStyle(color: DColors.textPrimary)),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveSelectedDays();
              },
              tittleText: Text(AppLocalizations.of(context)!.save)),
        ],
      );
    } else if (widget.ruleId == 4) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 100.h,
                child: Text(
                  AppLocalizations.of(context)!.lastTimeOfCountLet,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(
                width: 200.h,
                child: TextField(
                  controller: lastLateTimeController,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context)!.enterLastTimeOfLetCount,
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          // SizedBox(height: DSizes.spaceBtwItems),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.start, // Align items to the left
          //   children: [
          //     Checkbox(
          //       value: lastLateTimeAll,
          //       onChanged: (bool? value) {
          //         setState(() {
          //           lastLateTimeAll = value ?? false;
          //         });
          //       },
          //     ),
          //     Expanded(
          //       child: Text(
          //         "Apply this time to all working slots",
          //         style: normalTextStyle(color: DColors.textPrimary),
          //       ),
          //     ),
          //     // You can add an icon or other widgets here if needed
          //     // Icon(Icons.arrow_forward_ios, size: 20.sp),
          //   ],
          // ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          Text.rich(
            style: dTexts.bodyMedium,
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.latenessWarningSystem}'
                  '\n\n ',
              style: normalTextStyle(color: DColors.textPrimary),
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  // style:  TextStyle(fontWeight: FontWeight.bold,color: DColors.textPrimary),
                  style: normalTextStyle(
                      color: DColors.textPrimary, fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.latenessWillBeCounted,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: lastLateTimeController.text,p2: lastLateTimeAll.toString());
              },
              tittleText: Text(AppLocalizations.of(context)!.save)),
        ],
      );
    } else if (widget.ruleId == 5) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: 100.w,
                  child: Text(
                    AppLocalizations.of(context)!.minutesLater,
                    style: normalTextStyle(color: DColors.textPrimary),
                  )),
              SizedBox(width: 10.h),
              SizedBox(
                width: 200.h,
                child: TextField(
                  controller: minutesLater,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context)!.howManyMinutesLater,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: 100.w,
                  child: Text(
                    AppLocalizations.of(context)!.goAfterMinutes,
                    style: normalTextStyle(color: DColors.textPrimary),
                  )),
              SizedBox(width: 10.h),
              SizedBox(
                width: 200.h,
                child: TextField(
                  controller: goAfterMinutes,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context)!.enterHowManyMinutes,
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Text.rich(
            style: dTexts.bodyMedium,
            TextSpan(
              text: '• ${AppLocalizations.of(context)!.comeToWork}'
                  '\n',
              style: normalTextStyle(
                  color: DColors.textPrimary, fontWeight: FontWeight.bold),
              children: <TextSpan>[
                TextSpan(
                  text: "\n${AppLocalizations.of(context)!.example}",
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.arrive5MinutesLate,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: minutesLater.text, p2: goAfterMinutes.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 6) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.rule, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: 100.w,
                  child: Text(AppLocalizations.of(context)!.laterTime,
                      style: normalTextStyle(color: DColors.textPrimary))),
              SizedBox(width: 10.h),
              SizedBox(
                width: 200.w,
                child: TextField(
                  controller: lateTime,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context)!.howManyMinutesLater,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                  AppLocalizations.of(context)!.costOverTime,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(width: 10.h),
              SizedBox(
                width: 200.w,
                child: TextField(
                  controller: costOvertime,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context)!.enterCostOverTimeMinutes,
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.ifYouArriveLate}'
                  '\n'
                  '\n',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.firstYourHoliday,
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: lateTime.text, p2: costOvertime.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 7) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                    AppLocalizations.of(context)!.overtimeWillNotBeCountedUntil,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: overtimeWillNotBeCountedUntil,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!
                          .overtimeWillNotBeCountedUntil,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.howLongAfterOvertime}'
                  '\n'
                  '\n',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.asYouHaveFixed,
                ),
              ],
            ),
            style: TextStyle(fontSize: 14.sp),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: overtimeWillNotBeCountedUntil.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 8) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text("${AppLocalizations.of(context)!.weekendWorkingTimePercent}",
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: weekendWorkingTimeController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: "${AppLocalizations.of(context)!.enterWorkingTimePercent}",
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                    AppLocalizations.of(context)!.weekendOvertimePercent,
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: weekendOvertimeController,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: "${AppLocalizations.of(context)!.enterOvertimePercent}",
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:AppLocalizations.of(context)!.workingTimePercentTitle,
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                    text:
                    AppLocalizations.of(context)!.workingTimeHolidayPercentDetails),
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                    text:
                    AppLocalizations.of(context)!.overtimePercentHolidayDetails),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                  p1: weekendOvertimeController.text,
                  p2: weekendWorkingTimeController.text,
                );
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 9) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text("${AppLocalizations.of(context)!.holidayWorkingTimePercent}",
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: holidayWrokingTimeController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:AppLocalizations.of(context)!.enterWorkingTimePercent,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child:
                Text(AppLocalizations.of(context)!.holidayOvertimePercent,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: holidayOvertimeController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!
                          .enterHolidayOverTimePercent,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.hoursWorkedOnRecognized}'
                  '\n\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.anEmployeeWorks8Hours} \n ${AppLocalizations.of(context)!.overtimePayEx2}',
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                  p1: holidayOvertimeController.text,
                  p2: holidayWrokingTimeController.text,
                );
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 10) {
      content = SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${AppLocalizations.of(context)!.notPossibleForMultipleEmployees}",
                style: normalTextStyle(
                  color: DColors.textPrimary,
                )),
          ],
        ),
      );
      // content = SingleChildScrollView(
      //   child: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       Text(
      //         widget.rule,
      //         style: headingTextStyle(),
      //       ),
      //       ...List.generate(askForLeave.length, (index) {
      //         return Row(
      //           children: [
      //             Checkbox(
      //               value: showCalendarList[index],
      //               onChanged: (bool? value) {
      //                 setState(() {
      //                   daysChecked[index] = value ?? false;
      //                   showCalendarList[index] = value!;
      //                 });
      //               },
      //             ),
      //             Text(
      //               askForLeave[index],
      //               style: TextStyle(fontSize: 14.sp),
      //             ),
      //           ],
      //         );
      //       }),
      //       Row(
      //         children: [
      //           Checkbox(
      //             value: isSickLeaveSelected,
      //             onChanged: (bool? value) {
      //               setState(() {
      //                 isSickLeaveSelected = value!;
      //                 showCalendar = value; // Toggle calendar visibility
      //               });
      //             },
      //           ),
      //           Text(
      //             AppLocalizations.of(context)!.sickLeave,
      //             style: TextStyle(fontSize: 14.sp),
      //           ),
      //         ],
      //       ),
      //       if (isSickLeaveSelected) ...[
      //         SizedBox(width: 10.h),
      //         Row(
      //           children: [
      //             Radio(
      //               value: 0,
      //               groupValue: selectedRadioIndex2,
      //               onChanged: (int? value) {
      //                 setState(() {
      //                   selectedRadioIndex2 = value!;
      //                 });
      //               },
      //             ),
      //             SizedBox(
      //               width: MediaQuery.of(context).size.width / 3.2,
      //               child: TextField(
      //                 controller: enterLeaveDay,
      //                 keyboardType:
      //                 TextInputType.numberWithOptions(decimal: true),
      //                 decoration: InputDecoration(
      //                   labelText: AppLocalizations.of(context)!.leaveDay,
      //                   border: const OutlineInputBorder(),
      //                   floatingLabelBehavior: FloatingLabelBehavior.never,
      //                 ),
      //               ),
      //             ),
      //             Radio(
      //               value: 1,
      //               groupValue: selectedRadioIndex2,
      //               onChanged: (int? value) {
      //                 setState(() {
      //                   selectedRadioIndex2 = value!;
      //                 });
      //               },
      //             ),
      //             SizedBox(
      //               width: MediaQuery.of(context).size.width / 3.2,
      //               child: TextField(
      //                 controller: enterLeaveDayCost,
      //                 keyboardType:
      //                 TextInputType.numberWithOptions(decimal: true),
      //                 decoration: InputDecoration(
      //                   labelText: AppLocalizations.of(context)!.dayCost,
      //                   border: const OutlineInputBorder(),
      //                   floatingLabelBehavior: FloatingLabelBehavior.never,
      //                 ),
      //               ),
      //             ),
      //           ],
      //         ),
      //       ],
      //       Row(
      //         children: [
      //           Checkbox(
      //             value: isCOthersSelected,
      //             onChanged: (bool? value) {
      //               setState(() {
      //                 isCOthersSelected = value!;
      //                 showCalendar2 = value; // Toggle calendar visibility
      //               });
      //             },
      //           ),
      //           Text(AppLocalizations.of(context)!.others),
      //         ],
      //       ),
      //       if (isCOthersSelected) ...[
      //         SizedBox(width: 10.h),
      //         Row(
      //           children: [
      //             Radio(
      //               value: 0,
      //               groupValue: selectedRadioIndex,
      //               onChanged: (int? value) {
      //                 setState(() {
      //                   selectedRadioIndex = value!;
      //                 });
      //               },
      //             ),
      //             SizedBox(
      //               width: MediaQuery.of(context).size.width / 3.2,
      //               child: TextField(
      //                 controller: enterLeaveDayOther,
      //                 keyboardType:
      //                 TextInputType.numberWithOptions(decimal: true),
      //                 decoration: InputDecoration(
      //                   labelText: AppLocalizations.of(context)!.leaveDay,
      //                   border: const OutlineInputBorder(),
      //                   floatingLabelBehavior: FloatingLabelBehavior.never,
      //                 ),
      //               ),
      //             ),
      //             Radio(
      //               value: 1,
      //               groupValue: selectedRadioIndex,
      //               onChanged: (int? value) {
      //                 setState(() {
      //                   selectedRadioIndex = value!;
      //                 });
      //               },
      //             ),
      //             SizedBox(
      //               width: MediaQuery.of(context).size.width / 3.2,
      //               child: TextField(
      //                 controller: enterLeaveDayCostOther,
      //                 keyboardType:
      //                 TextInputType.numberWithOptions(decimal: true),
      //                 decoration: InputDecoration(
      //                   labelText: AppLocalizations.of(context)!.dayCost,
      //                   border: const OutlineInputBorder(),
      //                   floatingLabelBehavior: FloatingLabelBehavior.never,
      //                 ),
      //               ),
      //             ),
      //           ],
      //         ),
      //       ],
      //       SizedBox(height: 30.h),
      //       Text(AppLocalizations.of(context)!.details,
      //           style: headingTextStyle()),
      //       SizedBox(height: 10.h),
      //       Text.rich(
      //         TextSpan(
      //             text:
      //             '\n• ${AppLocalizations.of(context)!.hereIfYouApplyForLeave} \n'
      //                 '\n• ${AppLocalizations.of(context)!.butThereAreSick} \n'),
      //         style: TextStyle(fontSize: 14.sp),
      //       ),
      //       SizedBox(height: DSizes.spaceBtwItems),
      //       PrimaryButton(
      //           height: DSizes.buttonHeight,
      //           onPressed: () {
      //             _saveRule(
      //               p1: enterLeaveDay.text.isNotEmpty
      //                   ? enterLeaveDay.text
      //                   : '0',
      //               p2: enterLeaveDayCost.text.isNotEmpty
      //                   ? enterLeaveDayCost.text
      //                   : '0',
      //               p3: enterLeaveDayOther.text.isNotEmpty
      //                   ? enterLeaveDayOther.text
      //                   : '0',
      //               p4: enterLeaveDayCostOther.text.isNotEmpty
      //                   ? enterLeaveDayCostOther.text
      //                   : '0',
      //             );
      //           },
      //           tittleText: Text(AppLocalizations.of(context)!.save)),
      //       SizedBox(width: 10.h),
      //       for (var index = 0; index < askForLeave.length; index++)
      //         if (showCalendarList[index])
      //           Column(
      //             children: [
      //               SizedBox(
      //                 height: 20.h,
      //                 child: Text(askForLeave[index].toString()),
      //               ),
      //               SizedBox(
      //                 height: 500.h,
      //                 child: CalendarCarousel<Event>(
      //                   onDayPressed: (date, events) =>
      //                       _handleDayPressed(date, events, index),
      //                   // pageScrollPhysics:  NeverScrollableScrollPhysics(),
      //                   todayBorderColor: Colors.transparent,
      //                   todayButtonColor: Colors.transparent,
      //                   locale: LocalData.languageCode,
      //                   iconColor: DColors.primary,
      //                   minSelectedDate: DateTime(
      //                       DateTime.now().year, DateTime.now().month, 1),
      //                   maxSelectedDate: DateTime(
      //                       DateTime.now().year, DateTime.now().month + 1, 0),
      //                   todayTextStyle: const TextStyle(color: Colors.black),
      //                   markedDatesMap:
      //                   _buildMarkedDatesMap(askForLeave[index].toString()),
      //                   markedDateShowIcon: true,
      //                   markedDateIconBuilder: (event) {
      //                     return Container(
      //                       decoration: const BoxDecoration(
      //                         shape: BoxShape.circle,
      //                         color: DColors.primary,
      //                       ),
      //                       child: Center(
      //                         child: Text(
      //                           event.date.day.toString(),
      //                           style: const TextStyle(color: Colors.white),
      //                         ),
      //                       ),
      //                     );
      //                   },
      //                   weekdayTextStyle:
      //                   const TextStyle(color: DColors.primary),
      //                   weekendTextStyle: const TextStyle(color: Colors.black),
      //                 ),
      //               ),
      //               SizedBox(height: 20.h),
      //             ],
      //           ),
      //       if (showCalendar) ...[
      //         SizedBox(
      //           height: 400.0.h,
      //           child: CalendarCarousel<Event>(
      //             onDayPressed: (date, events) =>
      //                 _onSickDayPressed(date, events),
      //             pageScrollPhysics: const NeverScrollableScrollPhysics(),
      //             todayBorderColor: Colors.transparent,
      //             todayButtonColor: Colors.transparent,
      //             locale: LocalData.languageCode,
      //             minSelectedDate:
      //             DateTime(DateTime.now().year, DateTime.now().month, 1),
      //             maxSelectedDate: DateTime(
      //                 DateTime.now().year, DateTime.now().month + 1, 0),
      //             iconColor: DColors.primary,
      //             todayTextStyle: const TextStyle(color: Colors.black),
      //             markedDatesMap: EventList<Event>(
      //               events: {
      //                 for (var date in _sickLeave)
      //                   date: [
      //                     Event(
      //                       date: date,
      //                       title: 'Selected Holiday',
      //                       dot: const Icon(Icons.circle,
      //                           size: 5.0, color: DColors.primary),
      //                     ),
      //                   ]
      //               },
      //             ),
      //             markedDateShowIcon: true,
      //             markedDateIconBuilder: (event) {
      //               return Container(
      //                 decoration: const BoxDecoration(
      //                   shape: BoxShape.circle,
      //                   color: DColors.primary,
      //                 ),
      //                 child: Center(
      //                   child: Text(
      //                     event.date.day.toString(),
      //                     style: const TextStyle(color: Colors.white),
      //                   ),
      //                 ),
      //               );
      //             },
      //             weekdayTextStyle: const TextStyle(color: DColors.primary),
      //             weekendTextStyle: const TextStyle(color: Colors.black),
      //           ),
      //         ),
      //       ],
      //       if (showCalendar2) ...[
      //         SizedBox(
      //           height: 500.0.h,
      //           child: CalendarCarousel<Event>(
      //             pageScrollPhysics: const NeverScrollableScrollPhysics(),
      //             onDayPressed: (date, events) =>
      //                 _onOtherDayPressed(date, events),
      //             todayBorderColor: Colors.transparent,
      //             todayButtonColor: Colors.transparent,
      //             minSelectedDate:
      //             DateTime(DateTime.now().year, DateTime.now().month, 1),
      //             maxSelectedDate: DateTime(
      //                 DateTime.now().year, DateTime.now().month + 1, 0),
      //             locale: LocalData.languageCode,
      //             todayTextStyle: const TextStyle(color: Colors.black),
      //             markedDatesMap: EventList<Event>(
      //               events: {
      //                 for (var date in _otherLeave)
      //                   date: [
      //                     Event(
      //                       date: date,
      //                       title: 'Selected Others Holiday',
      //                       dot: const Icon(Icons.circle,
      //                           size: 5.0, color: DColors.primary),
      //                     ),
      //                   ]
      //               },
      //             ),
      //             markedDateShowIcon: true,
      //             markedDateIconBuilder: (event) {
      //               return Container(
      //                 decoration: const BoxDecoration(
      //                   shape: BoxShape.circle,
      //                   color: DColors.primary,
      //                 ),
      //                 child: Center(
      //                   child: Text(
      //                     event.date.day.toString(),
      //                     style: const TextStyle(color: Colors.white),
      //                   ),
      //                 ),
      //               );
      //             },
      //             weekdayTextStyle: const TextStyle(color: DColors.primary),
      //             weekendTextStyle: const TextStyle(color: Colors.black),
      //           ),
      //         ),
      //       ],
      //     ],
      //   ),
      // );
    } else if (widget.ruleId == 11) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rule Title
          Text("${AppLocalizations.of(context)!.notPossibleForMultipleEmployees}",
              style: normalTextStyle(
                color: DColors.textPrimary,
              )),
        ],
      );
    } else if (widget.ruleId == 12) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.notPossibleForMultipleEmployees,
              style: normalTextStyle(
                color: DColors.textPrimary,
              )),
        ],
      );
    } else if (widget.ruleId == 13) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                  AppLocalizations.of(context)!.leaveDay,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: TextField(
                  controller: leaveDaysController,
                  style: TextStyle(fontSize: 14.sp),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.enterLeaveDays,
                    labelStyle: TextStyle(fontSize: 14.sp),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.details,
            style: headingTextStyle(),
          ),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.calculateTheDailyRate}'
                  '\n• ${AppLocalizations.of(context)!.deductDaysPayFor}'
                  '\n ',
              children: <TextSpan>[],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                    p1: workingDaysController.text,
                    p2: leaveDaysController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    }
    //ruleId 14 is missing

    else if (widget.ruleId == 15) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.latePenalty,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: latePenaltyPerOccurrenceController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                      AppLocalizations.of(context)!.penaltyPerOccurrence,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.deductPenaltyForLate}'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  ' ${AppLocalizations.of(context)!.ifAnEmployeeMonthlySalary}'
                      '\n\n ${AppLocalizations.of(context)!.totalPenaltyEx}'
                      '\n\n ${AppLocalizations.of(context)!.totalPayEx}',
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: latePenaltyPerOccurrenceController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 16) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.earlyDeparturePenalty,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: earlyPenaltyPerOccurrenceController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                      AppLocalizations.of(context)!.penaltyPerOccurrence,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.deductFixedAmount}'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.ifEarlyDepartureDeduction}'
                      '\n\n ${AppLocalizations.of(context)!.totalPenaltyEx2}'
                      '\n\n ${AppLocalizations.of(context)!.totalPayEx2}',
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: earlyPenaltyPerOccurrenceController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 17) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.lateHalfDayCostHalf,
            style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Color(0xffb004368)),
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.lateHalfDayCostFull,
            style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Color(0xffb004368)),
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.ifHeComesBeforeHalfDay}'
                  '\n ${AppLocalizations.of(context)!.ifHeComesAfterHalfDay}'
                  '\n'
                  '\n',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.supposeYourCompanyRuns,
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: lateTime.text, p2: costOvertime.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 18) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.lateTime,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.h,
                  child: TextField(
                    // controller: hourlyLateTime,
                    enabled: false,
                    //keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: '1',
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                            Radius.circular(10)), // Add border radius
                      ),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.hourlyLateRate,
                    style: normalTextStyle(
                      color: DColors.textPrimary,
                    )),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: hourlyRateController,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.everyHourlyRate,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.deductHourlyRateForEach}'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.ifHourlyRateIs10,
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: '1', p2: hourlyRateController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 19) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                  AppLocalizations.of(context)!.latenessHours,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: graceHourController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                      AppLocalizations.of(context)!.totalLatenessMinute,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.fixedPenalty,
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: fixedPenaltyController,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.fixedPenalty,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.implementNoTolerancePolicy}'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.ifAnEmployeeExceedsTotal}'
                      '\n\n ${AppLocalizations.of(context)!.totalPenaltyEx3}'
                      '\n\n ${AppLocalizations.of(context)!.totalPayEx3}',
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                    p1: graceHourController.text,
                    p2: fixedPenaltyController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 20) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.incrementalValue,
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: incrementalController,
                    style: TextStyle(fontSize: 14.sp),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.incrementPerLate,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: AppLocalizations.of(context)!.rule20Details1,
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                    text:
                    AppLocalizations.of(context)!.rule20Details2),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: incrementalController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 21) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                  AppLocalizations.of(context)!.dayShift,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: dayShiftController,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                      AppLocalizations.of(context)!.dayShiftDeduction,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(
                  AppLocalizations.of(context)!.nightShift,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: nightShiftController,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                      AppLocalizations.of(context)!.nightShiftDeduction,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text:
              '\n\n• ${AppLocalizations.of(context)!.applyDifferentLateness}\n'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: TextStyle(fontSize: 14.sp),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.ifEmployeeMonthlySalaryIs2000}\n'
                      '\n ${AppLocalizations.of(context)!.totalPenaltyEx4}\n'
                      '\n ${AppLocalizations.of(context)!.totalPenaltyEx5}\n'
                      '\n ${AppLocalizations.of(context)!.totalPayEx4}\n'
                      '\n ${AppLocalizations.of(context)!.totalPayEx5}',
                  style: TextStyle(fontSize: 14.sp),
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                    p1: dayShiftController.text, p2: nightShiftController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save)),
        ],
      );
    } else if (widget.ruleId == 22) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.costPerMissedPunch,
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: costPerMissedPunch,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!
                          .enterPerOccurrenceAmount,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              SizedBox(
                width: 100.w,
                child: Text(AppLocalizations.of(context)!.missAcceptableTime,
                    style: normalTextStyle(color: DColors.textPrimary)),
              ),
              SizedBox(width: 10.h),
              Expanded(
                child: SizedBox(
                  width: 200.w,
                  child: TextField(
                    controller: missAcceptableTime,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!
                          .enterHowMManyTimeAcceptable,
                      labelStyle: TextStyle(fontSize: 14.sp),
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.ifYouMissPunchCertain}'
                  '\n• ${AppLocalizations.of(context)!.aFewTimesYouMayBe}'
                  '\n',
              children: <TextSpan>[
                TextSpan(
                  // text: AppLocalizations.of(context)!.example,

                ),
                const TextSpan(
                  text: '',
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                    p1: costPerMissedPunch.text, p2: missAcceptableTime.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 23) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Radio<bool>(
                value: true,
                groupValue: _overtime,
                onChanged: (bool? value) {
                  setState(() {
                    _overtime = value!;
                  });
                },
              ),
              Text(
                AppLocalizations.of(context)!.yes,
                style: normalTextStyle(color: DColors.textPrimary),
              ),
              Radio<bool>(
                value: false,
                groupValue: _overtime,
                onChanged: (bool? value) {
                  setState(() {
                    _overtime = value!;
                  });
                },
              ),
              Text(
                AppLocalizations.of(context)!.no,
                style: normalTextStyle(color: DColors.textPrimary),
              ),
            ],
          ),
          if (_overtime)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: TextFormField(
                controller: _overtimeRateController,
                style: TextStyle(fontSize: 14.sp),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.overtimeRate,
                  labelStyle: TextStyle(fontSize: 14.sp),
                  border: const OutlineInputBorder(),
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          Text(AppLocalizations.of(context)!.details,
              style: headingTextStyle()),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text:
              '\n• ${AppLocalizations.of(context)!.ifYouComeAndSelectYes} \n'
                  '\n• ${AppLocalizations.of(context)!.andIfYouSelectNoThen} \n',
              style: normalTextStyle(),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(
                  p1: _overtime.toString(),
                  p2: _overtime ? _overtimeRateController.text : '',
                );
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    }else if (widget.ruleId == 24) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          SizedBox(height: 20.h),

          // Total Leaves Field
          Row(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width / 2.1,
                child: Row(
                  children: [
                    SizedBox(width: 45.w),
                    Text("${AppLocalizations.of(context)!.days}", style: TextStyle(fontSize: 14.sp)),
                  ],
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2.3,
                child: TextFormField(
                  controller: _totalLeaveController,
                  style: TextStyle(fontSize: 14.sp),
                  onChanged: _onTotalLeaveChanged,
                  keyboardType: TextInputType.number,
                  // Changed to integer only
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Only allows digits
                  ],
                  decoration: InputDecoration(
                    labelText: "${AppLocalizations.of(context)!.totalLeaves}",
                    border: const OutlineInputBorder(),
                    // floatingLabelBehavior: FloatingLabelBehavior.never,
                    labelStyle: TextStyle(fontSize: 14.sp),
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // Leave Categories Section
          Text("${AppLocalizations.of(context)!.leaveCategories}", style: headingTextStyle()),
          SizedBox(height: 10.h),

          // Category Input Fields
          ...leaveCategories.map((category) {
            return Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: EdgeInsets.only(left: 15.w),
                      child: Text(
                        category,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: categoryControllers?[category],
                      style: TextStyle(fontSize: 14.sp),
                      keyboardType: TextInputType.number,
                      // Changed to integer only
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // Only allows digits
                      ],
                      onChanged: _onCategoryChanged,
                      decoration: InputDecoration(
                        hintText: "0",
                        border: const OutlineInputBorder(),
                        labelStyle: TextStyle(fontSize: 14.sp),
                        hintStyle: TextStyle(fontSize: 14.sp),
                        contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                      ),
                    ),
                  ),
                  SizedBox(width: 15.w),
                ],
              ),
            );
          }).toList(),

          SizedBox(height: 10.h),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: AppLocalizations.of(context)?.leaveDetails,
              style: normalTextStyle(),
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          // PrimaryButton(
          //   height: DSizes.buttonHeight,
          //   onPressed: () {
          //     // Collect category data
          //     Map<String, int> categoryData = {};
          //     for (var category in leaveCategories) {
          //       final value = categoryControllers?[category]!.text;
          //       categoryData[category] = value!.isEmpty ? 0 : (int.tryParse(value!) ?? 0);
          //     }
          //
          //     _saveRule(
          //       p1: _totalLeaveController.text,
          //       p2: jsonEncode(categoryData),
          //     );
          //   },
          //   tittleText: Text(AppLocalizations.of(context)!.save),
          // ),
        ],
      );
      // content = Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     Text(
      //       widget.rule,
      //       style: headingTextStyle(),
      //     ),
      //     SizedBox(height: 20.h),
      //
      //     // SizedBox(
      //     //   height: MediaQuery.of(context).size.height / 30,
      //     // ),
      //     // Padding(
      //     //   padding: const EdgeInsets.symmetric(
      //     //     horizontal: 15,
      //     //   ),
      //     //   child: Text(
      //     //     "Total Leaves",
      //     //     style: TextStyle(
      //     //         fontSize: 16.sp,
      //     //         fontWeight: FontWeight.bold,
      //     //         color: Color(0xffb004368)),
      //     //   ),
      //     // ),
      //
      //     Row(
      //       children: [
      //         SizedBox(
      //           width: MediaQuery.of(context).size.width / 2.1,
      //           child: Row(
      //             children: [
      //               SizedBox(width: 45.w,),
      //               Text(
      //                 "Days",
      //                 style: TextStyle(fontSize: 14.sp),
      //               ),
      //             ],
      //           ),
      //         ),
      //         SizedBox(
      //           width: MediaQuery.of(context).size.width / 2.3,
      //           child: TextFormField(
      //             controller: _totalLeaveController,
      //             style: TextStyle(fontSize: 14.sp),
      //             keyboardType:
      //             TextInputType.numberWithOptions(decimal: true),
      //             onChanged: (value) {
      //               _totalLeaveController.text  = value;
      //             },
      //             decoration: InputDecoration(
      //               labelText: "Total leaves",
      //               border: const OutlineInputBorder(),
      //               floatingLabelBehavior: FloatingLabelBehavior.never,
      //               labelStyle: TextStyle(fontSize: 14.sp),
      //               contentPadding: EdgeInsets.symmetric(
      //                   vertical: 10.h, horizontal: 10.w),
      //             ),
      //           ),
      //         ),
      //       ],
      //     ),
      //     SizedBox(
      //       height: 10.h,
      //     ),
      //     Text(AppLocalizations.of(context)!.details,
      //         style: headingTextStyle()),
      //     const SizedBox(height: 10),
      //     Text.rich(
      //       TextSpan(
      //         text:
      //         "Total leave count is the sum of your vacation days, public holidays, sick days, and any other special days off you are entitled to in a year. The exact number is determined by your country\'s labor laws and your employer\'s specific rules.",
      //         style: normalTextStyle(),
      //       ),
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     PrimaryButton(
      //         height: DSizes.buttonHeight,
      //         onPressed: () {
      //           _saveRule(
      //             p1: _totalLeaveController.text,
      //           );
      //         },
      //         tittleText: Text(AppLocalizations.of(context)!.save))
      //   ],
      // );
    } else {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
              AppLocalizations.of(context)!
                  .thisRuleHasNotYetBeenConfirmedSoItWillNotBeEnforced,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: DColors.primary,
              )),
        ),
      );
    }

    return GestureDetector(
      onTap: ()=>FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.rulesDetails,style: TextStyle(fontSize: 16.sp,color: DColors.black.withOpacity(0.6)),textAlign: TextAlign.center,),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.all(16.0),
            child: content,
          ),
        ),
        bottomNavigationBar: widget.ruleId==0? Padding(
          padding: const EdgeInsets.all(8.0),
          child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () {
              // Encode full lists
              String workingJson = jsonEncode(workingTimeSlots.map((s) => {
                "start": _formatTimeOfDay(s['start']!),
                "end": _formatTimeOfDay(s['end']!)
              }).toList());

              String overtimeJson = jsonEncode(overtimeSlots.map((s) => {
                "start": _formatTimeOfDay(s['start']!),
                "end": _formatTimeOfDay(s['end']!)
              }).toList());

              // Call your save with p1, p2
              if(_selectedType=='normal'){
                _saveRule(
                  p1: workingJson,
                  p2: overtimeJson,
                  p3: _selectedType,
                );
              }
              else if(_selectedType=='special')
              {

                _saveRule(
                  p1: "[]",
                  p2: "[]",
                  p3: _selectedType,
                );
              }
            },
            tittleText: Text(AppLocalizations.of(context)!.save),
          ),
        ):widget.ruleId==24?Padding(
          padding: const EdgeInsets.all(8.0),
          child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () {
              // Collect category data
              Map<String, int> categoryData = {};
              for (var category in leaveCategories) {
                final value = categoryControllers?[category]!.text;
                categoryData[category] = value!.isEmpty ? 0 : (int.tryParse(value!) ?? 0);
              }

              _saveRule(
                p1: _totalLeaveController.text,
                p2: jsonEncode(categoryData),
              );
            },
            tittleText: Text(AppLocalizations.of(context)!.save),
          ),
        ):null,
      ),
    );
  }

  void _showWorkTimeDialog(BuildContext context, String listType, int index,{bool? fromScreen}) {
    // Decide which list to use
    final slotList = listType == "work" ? fromScreen==null?workingTimeSlots:updateWorkingTimeSlots : fromScreen==null?overtimeSlots:updateOvertimeSlots;


    // Take current values
    TimeOfDay selectedStartTime = slotList[index]['start']!;
    TimeOfDay selectedEndTime = slotList[index]['end']!;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            Future<void> _showTimePicker(String type) async {
              final TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime:
                type == 'Start' ? selectedStartTime : selectedEndTime,
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(alwaysUse24HourFormat: true),
                    child: child ?? Container(),
                  );
                },
              );
              if (pickedTime != null) {
                setDialogState(() {
                  if (type == 'Start') {
                    selectedStartTime = pickedTime;
                  } else {
                    selectedEndTime = pickedTime;
                  }
                });
              }
            }

            return AlertDialog(
              title: Center(
                child: Text(
                  AppLocalizations.of(context)!.selectWorkTime,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: SizedBox(
                width: 350.w,
                height: 115.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: Text(
                        AppLocalizations.of(context)!.startTime,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      trailing: Container(
                        width: 80.w,
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: DColors.primary),
                        ),
                        child: Text(
                          _formatTimeOfDay(selectedStartTime),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
                      onTap: () => _showTimePicker('Start'),
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.endTime,
                          style: Theme.of(context).textTheme.bodyLarge),
                      trailing: Container(
                        width: 80.w,
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: DColors.primary),
                        ),
                        child: Text(
                          _formatTimeOfDay(selectedEndTime),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
                      onTap: () => _showTimePicker('End'),
                    ),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: CancelButton(height: DSizes.buttonHeight)),
                      SizedBox(width: DSizes.spaceBtwItems),
                      Flexible(
                        child: PrimaryButton(
                          height: DSizes.buttonHeight,
                          onPressed: () {
                            setState(() {
                              slotList[index]['start'] = selectedStartTime;
                              slotList[index]['end'] = selectedEndTime;
                            });
                            Navigator.of(context).pop();
                          },
                          tittleText: Text(AppLocalizations.of(context)!.oK),
                        ),
                      )
                    ],
                  ),
                )
              ],
            );
          },
        );
      },
    ).then((_) {
      setState(() {});
    });
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _saveSelectedDays() async {
    String selectedDays = daysChecked
        .asMap()
        .entries
        .where((entry) => entry.value)
        .map((entry) => weekdays[entry.key])
        .join(',');

    await _saveRule(p1: selectedDays);
  }

  // Future<void> _saveDocument() async {
  //   if (selectDate != null && selectedImageFile != null && cutSalary != null) {
  //     // Format the selectedDate as yyyy-MM-dd
  //     String formattedDate = DateFormat('yyyy-MM-dd').format(selectDate!);
  //
  //     // Save the formatted date, image file path, and cutSalary
  //       for(var empId in widget.empIds)  {
  //       await databaseHelper.insertOrUpdatePunchDocument(
  //         empId,
  //         formattedDate,
  //         selectedImageFile!.path,
  //         cutSalary == true ? "Yes" : "No",
  //       );
  //     }
  //
  //     // Show success message
  //     DSnackBar.successSnackBar(
  //         title: AppLocalizations.of(context)!.dataSavedSuccessfully);
  //     await _loadDocuments();
  //
  //     // Reset the state
  //     selectDate = null;
  //     selectedImageFile = null;
  //     cutSalary = false;
  //     setState(() {});
  //   } else {
  //     // Show error message if any required field is missing
  //     DSnackBar.errorSnackBar(
  //         title: AppLocalizations.of(context)!.pleaseSelectADateAndImage);
  //   }
  // }

  Widget showMonthYearPicker(BuildContext context, DateTime tempDate,
      ValueChanged<DateTime> onDateChanged) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: tempDate,
        minimumYear: 2000,
        maximumYear: 2100,
        onDateTimeChanged: (DateTime newDateTime) {
          onDateChanged(newDateTime);
        },
        dateOrder: DatePickerDateOrder.ymd,
      ),
    );
  }

  void _onWorkingDayPressed(DateTime date, List<Event> events) {
    setState(() {
      if (_newSelectWorkingDays.contains(date)) {
        _newSelectWorkingDays.remove(date);
      } else {
        _newSelectWorkingDays.add(date);
      }
    });

  }

  void _dialogForShowingThisDayData(DateTime date) {
    showDialog(
      context: context,
      builder: (context) {

        for(Map<String,dynamic> now in oneEmployeeData)
        {
          print("both time  : ${now['date']} vs ${date}");
          // print('$_selectWorkingDays');
          if(now['date']==date.toIso8601String().split('T').first)
          {
            print('Inside');
            List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
            List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');
            // Convert back into your slots format
            updateWorkingTimeSlots = workingDecoded.map((s) => {
              "start": _parseTimeOfDay(s['start']),
              "end": _parseTimeOfDay(s['end']),
            }).toList();
            updateOvertimeSlots = overtimeDecoded.map((s) => {
              "start": _parseTimeOfDay(s['start']),
              "end": _parseTimeOfDay(s['end']),
            }).toList();
            // print('$workingTimeSlots');
            // print('$overtimeSlots');
            break;
          }
        }



        return StatefulBuilder(
          builder: (context, DsetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.sp),
              ),
              child: Container(
                padding: EdgeInsets.all(16.sp),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 20.h,),
                      // Dialog title
                      Text(
                        "${AppLocalizations.of(context)!.scheduleFor} ${date.toIso8601String().split('T').first}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems),

                      // 🔹 Dynamic Working Times
                      ...updateWorkingTimeSlots.asMap().entries.map((entry) {
                        final index = entry.key;
                        final slot = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: DSizes.spaceBtwItems),
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/Group_259.png',
                              width: 20.sp,
                              height: 20.sp,
                            ),
                            title: Text(
                              '${AppLocalizations.of(context)!.workingTime} ${index + 1}',
                              style: normalTextStyle(color: DColors.textPrimary),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_formatTimeOfDay(slot['start']!)} - ${_formatTimeOfDay(slot['end']!)}',
                                  style: normalTextStyle(color: DColors.textPrimary),
                                ),
                                Icon(Icons.arrow_forward_ios,
                                    color: Colors.black, size: 20.sp),
                              ],
                            ),
                            // onTap: () =>
                            //     _showWorkTimeDialog(context, "work", index,fromScreen: false),
                            // onLongPress: () {
                            //   DsetState(() {
                            //     updateWorkingTimeSlots.removeAt(index);
                            //   });
                            // },
                          ),
                        );
                      }),

                      // SizedBox(height: DSizes.spaceBtwItems),
                      //
                      // // Button to add new working time
                      // TextButton.icon(
                      //   onPressed: () {
                      //     DsetState(() {
                      //       workingTimeSlots.add({
                      //         'start': TimeOfDay.now(),
                      //         'end': TimeOfDay.now(),
                      //       });
                      //     });
                      //   },
                      //   icon: Icon(Icons.add, color: DColors.primary),
                      //   label: Text(
                      //     "Add Working Time",
                      //     style: TextStyle(fontSize: 14.sp),
                      //   ),
                      // ),

                      SizedBox(height: DSizes.spaceBtwItems),

                      // 🔹 Dynamic Overtime
                      ...updateOvertimeSlots.asMap().entries.map((entry) {
                        final index = entry.key;
                        final slot = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: DSizes.spaceBtwItems),
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/Group_259.png',
                              width: 20.sp,
                              height: 20.sp,
                            ),
                            title: Text(
                              '${AppLocalizations.of(context)!.overtime} ${index + 1}',
                              style: normalTextStyle(color: DColors.textPrimary),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_formatTimeOfDay(slot['start']!)} - ${_formatTimeOfDay(slot['end']!)}',
                                  style: normalTextStyle(color: DColors.textPrimary),
                                ),
                                Icon(Icons.arrow_forward_ios,
                                    color: Colors.black, size: 20.sp),
                              ],
                            ),
                            // onTap: () =>
                            //     _showWorkTimeDialog(context, "overtime", index,fromScreen: false),
                            // onLongPress: () {
                            //   DsetState(() {
                            //     updateWorkingTimeSlots.removeAt(index);
                            //   });
                            // },
                          ),
                        );
                      }),

                      SizedBox(height: DSizes.spaceBtwItems),

                      // // Button to add new overtime
                      // TextButton.icon(
                      //   onPressed: () {
                      //     DsetState(() {
                      //       overtimeSlots.add({
                      //         'start': TimeOfDay.now(),
                      //         'end': TimeOfDay.now(),
                      //       });
                      //     });
                      //   },
                      //   icon: Icon(Icons.add, color: DColors.primary),
                      //   label: Text(
                      //     "Add Overtime",
                      //     style: TextStyle(fontSize: 14.sp),
                      //   ),
                      // ),
                      //
                      // SizedBox(height: DSizes.spaceBtwItems),

                      // Close button
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            "${AppLocalizations.of(context)!.close}",
                            style: TextStyle(color: DColors.primary,fontSize: 14.sp),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onHolyDayPressed(DateTime date, List<Event> events) {
    setState(() {
      if (_selectedHolidays.contains(date)) {
        _selectedHolidays.remove(date);
      } else {
        _selectedHolidays.add(date);
      }
    });
    _saveHolidaysToDatabase();
  }

  Future<void> _saveHolidaysToDatabase() async {

    // for (var empId in widget.empIds) {
    //   await databaseHelper.deleteHolidays(empId,macId: FaceLocalData.adminMacId);
    // }

    for(var empId in widget.empIds){
      for (DateTime date in _selectedHolidays) {
        await databaseHelper.insertHoliday(
            empId, date.toIso8601String(),macId: FaceLocalData.adminMacId);
      }
    }
  }

  Future<void> _saveGeneralDaysToDatabase() async {
    // for (var empId in widget.empIds) {
    //   await databaseHelper.deleteGeneralDay(empId,macId: FaceLocalData.adminMacId);
    // }

    for(var empId in widget.empIds){
      for (DateTime date in _selectGeneralDays) {
        await databaseHelper.insertGeneralDay(
            empId, date.toIso8601String(),macId: FaceLocalData.adminMacId);
      }
    }
  }

  Future<void> _importFromExcel() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );
      if (result == null) return;

      Uint8List bytes = await File(result.files.single.path!).readAsBytes();
      var excel = e.Excel.decodeBytes(bytes);
      e.Sheet sheet = excel.tables[excel.tables.keys.first]!;

      setState(() {
        workingTimeSlots.clear();
        overtimeSlots.clear();
      });

      for (var row in sheet.rows.skip(1)) {
        if (row.length < 3) continue;

        String type = (row[0]?.value.toString() ?? '').trim().toLowerCase();

        TimeOfDay? startTime = _parseTime(row[1]?.value);
        TimeOfDay? endTime = _parseTime(row[2]?.value);

        if (startTime != null && endTime != null) {
          setState(() {
            if (type == "working") {
              workingTimeSlots.add({"start": startTime, "end": endTime});
            } else if (type == "overtime") {
              overtimeSlots.add({"start": startTime, "end": endTime});
            }
          });
        }
      }

      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.excelImportedSuccessfully}!");
    } catch (e) {
      print('Error importing Excel: $e');
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.errorImportingExcel}");
    }
  }

  TimeOfDay? _parseTime(dynamic input) {
    if (input == null) return null;

    try {
      // 1️⃣ DateTime objects
      if (input is DateTime) {
        return _fixRoundingBug(TimeOfDay(hour: input.hour, minute: input.minute));
      }

      // 2️⃣ Numeric values (Excel decimal format)
      if (input is num) {
        double decimal = input.toDouble();

        if (decimal <= 1.0) {
          int totalMinutes = (decimal * 1440).round();
          int hour = totalMinutes ~/ 60;
          int minute = totalMinutes % 60;
          return TimeOfDay(hour: hour % 24, minute: minute);
        } else if (decimal <= 24.0) {
          int totalMinutes = (decimal * 60).round();
          int hour = totalMinutes ~/ 60;
          int minute = totalMinutes % 60;
          return TimeOfDay(hour: hour % 24, minute: minute);
        }
      }

      // 3️⃣ String formats
      String timeStr = input.toString().trim().toLowerCase();
      if (timeStr.isEmpty) return null;

      // Match HH:MM or HH:MM:SS format
      final regex = RegExp(r'^(\d{1,2})[\s:.,](\d{1,2})(?:[\s:.,]\d{1,2})?\s*(am|pm)?$');
      final match = regex.firstMatch(timeStr);

      if (match != null) {
        int hour = int.parse(match.group(1)!);
        int minute = int.parse(match.group(2)!);
        String? period = match.group(3);

        if (period == 'pm' && hour < 12) hour += 12;
        if (period == 'am' && hour == 12) hour = 0;

        // 🔥 Apply rounding bug fix
        return _fixRoundingBug(TimeOfDay(hour: hour % 24, minute: minute));
      }

      // Match H or H AM/PM format
      final simpleRegex = RegExp(r'^(\d{1,2})\s*(am|pm)?$');
      final simpleMatch = simpleRegex.firstMatch(timeStr);

      if (simpleMatch != null) {
        int hour = int.parse(simpleMatch.group(1)!);
        String? period = simpleMatch.group(2);

        if (period == 'pm' && hour < 12) hour += 12;
        if (period == 'am' && hour == 12) hour = 0;

        return TimeOfDay(hour: hour % 24, minute: 0);
      }

    } catch (e) {
      print('Parse error: $e');
    }

    return null;
  }

// 🔥 FIX: Correct Excel's rounding bug where X:00 becomes X:01
  TimeOfDay _fixRoundingBug(TimeOfDay time) {
    // If minutes are exactly 01, it's likely a rounding error from 00
    if (time.minute == 1) {
      print('  🔧 Fixed rounding: ${time.hour}:01 → ${time.hour}:00');
      return TimeOfDay(hour: time.hour, minute: 0);
    }
    return time;
  }


  EventList<Event> getMarkedDates(List<DateTime> dates, String title) {
    return EventList<Event>(
      events: {
        for (var date in dates)
          date: [
            Event(
              date: date,
              title: title,
              dot: const Icon(
                Icons.circle,
                size: 5.0,
                color: DColors.primary,
              ),
            ),
          ]
      },
    );
  }


  TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }


  void _onGeneralDayPressed(DateTime date, List<Event> events) {
    setState(() {
      if (_selectGeneralDays.contains(date)) {
        _selectGeneralDays.remove(date);
      } else {
        _selectGeneralDays.add(date);
      }
    });
    _saveGeneralDaysToDatabase();
  }

  void _onTotalLeaveChanged(String value) {
    // When total leave is manually changed, clear all category fields
    if (!isUpdatingFromCategories && value.isNotEmpty) {
      for (var controller in categoryControllers!.values) {
        if (controller.text.isNotEmpty) {
          controller.clear();
        }
      }
    }
  }

  void _onCategoryChanged(String value) {
    // When any category changes, calculate sum and update total
    isUpdatingFromCategories = true;
    final sum = _calculateCategoriesSum();
    _totalLeaveController.text = sum > 0 ? sum.toString() : '';
    isUpdatingFromCategories = false;
  }

  int _calculateCategoriesSum() {
    int sum = 0;
    for (var controller in categoryControllers!.values) {
      if (controller.text.isNotEmpty) {
        sum += int.tryParse(controller.text) ?? 0;
      }
    }
    return sum;
  }

}
