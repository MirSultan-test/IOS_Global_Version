import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/rule12_guide_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/rule13_guide_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/rule1_guide_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/rule25guidepage.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:excel/excel.dart' as e;
import 'package:excel/excel.dart' as ex;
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
import '../../../../provider/employee_side_leave_provider.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../services/isolate_service.dart';
import '../../../../widgets/rule10_guide_page.dart';
import '../../../../widgets/rule11_guide_page.dart';
import '../../../../widgets/rule14_guide_page.dart';
import '../../../../widgets/rule16_guide_page.dart';
import '../../../../widgets/rule17guidePage.dart';
import '../../../../widgets/rule18guidepage.dart';
import '../../../../widgets/rule19guidepage.dart';
import '../../../../widgets/rule20guidepage.dart';
import '../../../../widgets/rule21guidepage.dart';
import '../../../../widgets/rule22guidepage.dart';
import '../../../../widgets/rule23guidepage.dart';
import '../../../../widgets/rule24guidepage.dart';
import '../../../../widgets/rule2_guide_page.dart';
import '../../../../widgets/rule3_guide_page.dart';
import '../../../../widgets/rule4_guide_page.dart';
import '../../../../widgets/rule5_guide_page.dart';
import '../../../../widgets/rule6_guide_page.dart';
import '../../../../widgets/rule7_guide_page.dart';
import '../../../../widgets/rule8_guide_page.dart';
import '../../../../widgets/rule9_guide_page.dart';

class FaceRuleDetail extends StatefulWidget {
  final String rule;
  final int empId;
  final int ruleId;

  const FaceRuleDetail({super.key, required this.rule, required this.empId, required this.ruleId});

  @override
  State<FaceRuleDetail> createState() => Face_RuleDetailState();
}

class Face_RuleDetailState extends State<FaceRuleDetail> {
  final adminApiService = AdminLoginService();
  Map<String, dynamic>? employeeData;
  // File? selectedImageFile;
  String selectedImagelink = "";
  DateTime? selectDate;
  DateTime? latePunchSelectDate;
  TimeOfDay? latePunchStartTime;
  TimeOfDay? latePunchEndTime;
  bool? latePunchCutSalary;
  // File? latePunchSelectedImageFile;
  String latePunchImageLink = "";
  bool _isUploading = false;

  final TextEditingController latePunchDescriptionController = TextEditingController();
  List<Map<String, dynamic>> _selectLatePunchDocuments = [];

  // Future<void> _pickImage() async {
  //   final empSideLeaveProvider = Provider.of<EmployeeSideLeaveProvider>(context,listen:false);
  //   final ImagePicker picker = ImagePicker();
  //   final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  //
  //   if (image != null) {
  //        selectedImagelink = await empSideLeaveProvider.uploadingfile(File(image.path))??"";
  //     // setState(()  {
  //     //   selectedImageFile = File(image.path);
  //     // });
  //
  //     setState(() {
  //     });
  //   }
  // }

  Future<void> _pickImage() async {
    final empSideLeaveProvider = Provider.of<EmployeeSideLeaveProvider>(context, listen: false);
    final ImagePicker picker = ImagePicker();

    // Show dialog to choose camera or gallery
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title:  Text('${AppLocalizations.of(context)!.selectImageSource}'),
        content:  Text('${AppLocalizations.of(context)!.chooseFromWhereYouWantToPickTheImage}.'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.camera_alt),
            label:  Text(AppLocalizations.of(context)!.camera),
            onPressed: () => Navigator.pop(context, ImageSource.camera),
          ),
          TextButton.icon(
            icon: const Icon(Icons.photo),
            label:  Text(AppLocalizations.of(context)!.gallery),
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (source == null) return; // user canceled

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 70,
      );

      if (image != null) {
        // Show loader
        setState(() {
          _isUploading = true;
        });

        selectedImagelink =
            await empSideLeaveProvider.uploadingfile(File(image.path)) ?? "";

        // Hide loader
        setState(() {
          _isUploading = false;
        });

        setState(() {}); // update UI after upload
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      setState(() {
        _isUploading = false;
      });
    }
  }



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

  final List<bool> daysChecked = List<bool>.filled(7, false);
  final List<bool> calenderDaysChecked = List<bool>.filled(9, false);
  final List<bool> showCalendarList = List<bool>.filled(9, false);
  final List<bool> showExtraOptionsCalendarList = List<bool>.filled(9, false);
  final List<List<TextEditingController>> ctrls =
  List.generate(9, (_) => [TextEditingController(), TextEditingController()]);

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
  final TextEditingController workingDaysWeekController = TextEditingController();

  final TextEditingController leaveDaysController = TextEditingController();

  final TextEditingController latePenaltyPerOccurrenceController = TextEditingController();

  final TextEditingController latenessMinuteController = TextEditingController();

  final TextEditingController earlyPenaltyPerOccurrenceController = TextEditingController();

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

  final TextEditingController costPerMissedPunchAmount = TextEditingController();
  final TextEditingController deductedForOneDay = TextEditingController();
  final TextEditingController minutesLater = TextEditingController();
  final TextEditingController costOvertime = TextEditingController();
  final TextEditingController overtimeWillNotBeCountedUntil = TextEditingController();

  final TextEditingController laterTime = TextEditingController();

  final TextEditingController weekendOvertimeController = TextEditingController();
  final TextEditingController weekendWorkingTimeController = TextEditingController();
  final TextEditingController holidayOvertimeController = TextEditingController();
  final TextEditingController holidayWrokingTimeController = TextEditingController();
  final TextEditingController lateTime = TextEditingController();
  final TextEditingController hourlyLateTime = TextEditingController();

  // final TextEditingController enterLeaveDay = TextEditingController();
  // final TextEditingController enterLeaveDayCost = TextEditingController();
  // final TextEditingController enterLeaveDayOther = TextEditingController();
  // final TextEditingController enterLeaveDayCostOther = TextEditingController();
  final TextEditingController _overtimeRateController = TextEditingController();
  final TextEditingController _totalLeaveController = TextEditingController();
  bool isUpdatingFromCategories = false;

  List<DateTime> _selectedHolidays = [];
  List<DateTime> _selectGeneralDays = [];
  List<DateTime> _selectWorkingDays = [];
  List<DateTime> _newSelectWorkingDays = [];
  List<Map<String, dynamic>> _selectMissPunchDocuments = [];

  List<DateTime> _maternalLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraMaternalLeave = {};
  final materNalLeaveTextController = TextEditingController();
  List<DateTime> _paternalLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraPaternalLeave = {};
  final paternalLeaveTextController = TextEditingController();

  List<DateTime> _marriageLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraMarriageLeave = {};
  final marriageLeaveTextController = TextEditingController();

  List<DateTime> _sickLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraSickLeave = {};
  final sickLeaveTextController = TextEditingController();

  List<DateTime> _casualLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraCasualLeave = {};

  final casualLeaveTextController = TextEditingController();

  List<DateTime> _earnedLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraEarnedLeave = {};
  final earnedLeaveTextController = TextEditingController();

  List<DateTime> _otherLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraOtherLeave = {};
  final otherLeaveTextController = TextEditingController();

  List<DateTime> _withoutPayLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraWithoutPayLeave = {};
  final withoutPayLeaveTextController = TextEditingController();

  List<DateTime> _restLeave = [];
  Map<DateTime, List<TimeOfDay>> _extraRestLeave = {};
  final restLeaveTextController = TextEditingController();

  // Add these to your State class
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

// Create controllers for each category
  Map<String, TextEditingController>? categoryControllers;
  bool isManualTotal = false;

  int _remainday = 0;
  int _remainHours = 0;
  int _remainMinutes = 0;

  final faceDatabaseHelper databaseHelper = faceDatabaseHelper();

  Map<DateTime, DateTime?> _selectReplaceDays = {};
  List<MapEntry<DateTime, DateTime?>> _entries = [];

  List<bool> _isSelected = [];
  List<DateTime?> _selectedDates = [];

  // List<bool> _cannotSelectAgain = []; // if you use this flag in UI

  List<Map<String, TimeOfDay>> workingTimeSlots = [];
  List<Map<String, TimeOfDay>> overtimeSlots = [];

  List<Map<String, TimeOfDay>> updateWorkingTimeSlots = [];
  List<Map<String, TimeOfDay>> updateOvertimeSlots = [];

  String _selectedType = 'normal';
  List<Map<String, dynamic>> oneEmployeeData = [];

  @override
  void initState() {
    super.initState();
    // leaveCategories = [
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
    // weekdays = [
    //   AppLocalizations.of(context)!.monday,
    //   AppLocalizations.of(context)!.tuesday,
    //   AppLocalizations.of(context)!.wednesday,
    //   AppLocalizations.of(context)!.thursday,
    //   AppLocalizations.of(context)!.friday,
    //   AppLocalizations.of(context)!.saturday,
    //   AppLocalizations.of(context)!.sunday,
    // ];
    _initializeData().then((value) => setState(() {}));
  }

  Future<void> _initializeData() async {

    // Initialize controllers for each category
    categoryControllers = {for (var category in leaveCategories) category: TextEditingController()};

    await _loadRuleDetails();

    //insertStaticText();
    dates = generateDatesForCurrentMonth();
    print('widget.ruleId: ${widget.ruleId}');


    await _loadSelectedHolidays();



    await _loadGeneralDays();



    await _loadReplaceDays();



    await _loadMaternalDays();
    await _loadMarriageDays();
    await _loadPaternalDays();
    // await _loadCompanyHolyDays();
    await _loadCasualDays();
    await _loadSickDays();
    await _loadEarnedDays();
    await _loadOtherDays();
    await _loadWithoutPayDays();
    await _loadRestDays();

    // Update the showCalendarList based on the non-empty state of the leave lists
    showCalendarList[0] = _maternalLeave.isNotEmpty;
    showCalendarList[1] = _marriageLeave.isNotEmpty;
    showCalendarList[2] = _paternalLeave.isNotEmpty;
    showCalendarList[3] = _sickLeave.isNotEmpty;
    showCalendarList[4] = _casualLeave.isNotEmpty;
    showCalendarList[5] = _earnedLeave.isNotEmpty;
    showCalendarList[6] = _withoutPayLeave.isNotEmpty;
    showCalendarList[7] = _restLeave.isNotEmpty;
    showCalendarList[8] = _otherLeave.isNotEmpty;
    showExtraOptionsCalendarList[0] = false;
    showExtraOptionsCalendarList[1] = false;
    showExtraOptionsCalendarList[2] = false;
    showExtraOptionsCalendarList[3] = true;
    showExtraOptionsCalendarList[4] = false;
    showExtraOptionsCalendarList[5] = false;
    showExtraOptionsCalendarList[6] = true;
    showExtraOptionsCalendarList[7] = false;
    showExtraOptionsCalendarList[8] = true;
    calenderDaysChecked[0] = showCalendarList[0];
    calenderDaysChecked[1] =showCalendarList[1];
    calenderDaysChecked[2] = showCalendarList[2];
    calenderDaysChecked[3] = showCalendarList[3];
    calenderDaysChecked[4] = showCalendarList[4];
    calenderDaysChecked[5] = showCalendarList[5];
    calenderDaysChecked[6] = showCalendarList[6];
    calenderDaysChecked[7] = showCalendarList[7];
    calenderDaysChecked[8] = showCalendarList[8];
    await _loadTotalLeaves();
    // if (_sickLeave.isNotEmpty) {
    //   isSickLeaveSelected = true;
    //   showCalendar = true;
    // }
    //
    // if (_otherLeave.isNotEmpty) {
    //   isCOthersSelected = true;
    //   showCalendar2 = true;
    // }



    await _loadDocuments();
    await _loadLatePunchDocuments();

  }

  ///documents

  Future<void> _loadDocuments() async {
    _selectMissPunchDocuments =
    await databaseHelper.getPunchDocumentsByEmpId(widget.empId, macId: FaceLocalData.adminMacId);
  }

  Future<void> _loadLatePunchDocuments() async {
    _selectLatePunchDocuments =
    await databaseHelper.getLatePunchDocumentsByEmpId(widget.empId, macId: FaceLocalData.adminMacId);
  }

  ///maternal

  Future<void> _loadMaternalDays() async {
    final maternalDays = await databaseHelper.getMaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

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
        if(startParts.length>=2){
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
            minute: int.parse(startParts[1].replaceAll("AM", "").replaceAll("PM", "") ?? "0"),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _maternalLeave = tempMaternalLeave.toList();
      _extraMaternalLeave = tempExtraMaternalLeave;
    });
  }


  Future<void> _onMaternalHolyDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_maternalLeave.contains(date)) {
        _maternalLeave.remove(date);
        _extraMaternalLeave.remove(date);
      } else {
        _maternalLeave.add(date);
        _extraMaternalLeave[date] = [];
      }
    });

  }

  /// =====================
  /// Paternal Leave Methods
  /// =====================

  Future<void> _loadPaternalDays() async {
    final paternalDays = await databaseHelper.getPaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempPaternalLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraPaternalLeave = {};

    for (var row in paternalDays) {
      // decode json string stored in DB
      final data = jsonDecode(row['date']); // adjust key if different

      DateTime date = DateTime.parse(data['date']);
      tempPaternalLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _paternalLeave = tempPaternalLeave.toList();
      _extraPaternalLeave = tempExtraPaternalLeave;
    });
  }

  // Future<void> _savePaternalHolyDayToDatabase() async {
  //   await databaseHelper.deletePaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _paternalLeave) {
  //     List<TimeOfDay>? extra = _extraPaternalLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.insertPaternalLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> paternalLeaveMaps =
  //         await databaseHelper.getPaternalLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, paternityMaps: paternalLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onPaternalHolyDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_paternalLeave.contains(date)) {
        _paternalLeave.remove(date);
        _extraPaternalLeave.remove(date);
      } else {
        _paternalLeave.add(date);
        _extraPaternalLeave[date] = [];
      }
    });
    // _savePaternalHolyDayToDatabase();
  }

  /// =====================
  /// Marriage Leave Methods
  /// =====================

  Future<void> _loadMarriageDays() async {
    final marriageDays = await databaseHelper.getMarriageLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempMarriageLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraMarriageLeave = {};

    for (var row in marriageDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column name storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempMarriageLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _marriageLeave = tempMarriageLeave.toList();
      _extraMarriageLeave = tempExtraMarriageLeave;
    });
  }

  // Future<void> _saveMarriageHolyDayToDatabase() async {
  //   await databaseHelper.deleteMarriageLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _marriageLeave) {
  //     List<TimeOfDay>? extra = _extraMarriageLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.insertMarriageLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> marriageLeaveMaps =
  //         await databaseHelper.getMarriageLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, marriageMaps: marriageLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onMarriageHolyDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_marriageLeave.contains(date)) {
        _marriageLeave.remove(date);
        _extraMarriageLeave.remove(date);
      } else {
        _marriageLeave.add(date);
        _extraMarriageLeave[date] = [];
      }
    });
    // await _saveMarriageHolyDayToDatabase();
  }

  /// =====================
  /// Sick Leave Methods
  /// =====================

  Future<void> _loadSickDays() async {
    final sickDays = await databaseHelper.getSickLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempSickLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraSickLeave = {};

    for (var row in sickDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempSickLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        print('Start Data ##: ${data['start']}');
        List<String> startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        List<String> endParts = data['end'].split(':');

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
      _sickLeave = tempSickLeave.toList();
      print('_sickLeave : $_sickLeave');
      _extraSickLeave = tempExtraSickLeave;
    });
  }

  // Future<void> _saveSickDaysToDatabase() async {
  //   await databaseHelper.deleteSickLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _sickLeave) {
  //     List<TimeOfDay>? extra = _extraSickLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateSickLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> sickLeaveMaps =
  //         await databaseHelper.getSickLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //
  //     // DEBUG: print keys, values, and types
  //     for (int i = 0; i < sickLeaveMaps.length; i++) {
  //       final map = sickLeaveMaps[i];
  //       debugPrint('--- Sick Leave Record ${i + 1} ---');
  //       map.forEach((key, value) {
  //         debugPrint('$key: $value (${value.runtimeType})');
  //       });
  //     }
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, sickMaps: sickLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onSickDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_sickLeave.contains(date)) {
        _sickLeave.remove(date);
        _extraSickLeave.remove(date);
      } else {
        _sickLeave.add(date);
        _extraSickLeave[date] = [];
      }
    });
    // await _saveSickDaysToDatabase();
  }

  /// =====================
  /// Casual Leave Methods
  /// =====================

  Future<void> _loadCasualDays() async {
    final casualDays = await databaseHelper.getCasualLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempCasualLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraCasualLeave = {};

    for (var row in casualDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempCasualLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _casualLeave = tempCasualLeave.toList();
      _extraCasualLeave = tempExtraCasualLeave;
    });
  }

  // Future<void> _saveCasualDaysToDatabase() async {
  //   await databaseHelper.deleteCasualLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _casualLeave) {
  //     List<TimeOfDay>? extra = _extraCasualLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateCasualLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> casualLeaveMaps =
  //         await databaseHelper.getCasualLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, casualMaps: casualLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onCasualDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_casualLeave.contains(date)) {
        _casualLeave.remove(date);
        _extraCasualLeave.remove(date);
      } else {
        _casualLeave.add(date);
        _extraCasualLeave[date] = [];
      }
    });
    // await _saveCasualDaysToDatabase();
  }

  /// =====================
  /// Earned Leave Methods
  /// =====================

  Future<void> _loadEarnedDays() async {
    final earnedDays = await databaseHelper.getEarnedLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempEarnedLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraEarnedLeave = {};

    for (var row in earnedDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempEarnedLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _earnedLeave = tempEarnedLeave.toList();
      _extraEarnedLeave = tempExtraEarnedLeave;
    });
  }

  // Future<void> _saveEarnedDaysToDatabase() async {
  //   await databaseHelper.deleteEarnedLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _earnedLeave) {
  //     List<TimeOfDay>? extra = _extraEarnedLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateEarnedLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> earnedLeaveMaps =
  //         await databaseHelper.getEarnedLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, earnedMaps: earnedLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onEarnedDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_earnedLeave.contains(date)) {
        _earnedLeave.remove(date);
        _extraEarnedLeave.remove(date);
      } else {
        _earnedLeave.add(date);
        _extraEarnedLeave[date] = [];
      }
    });
    // await _saveEarnedDaysToDatabase();
  }

  /// =====================
  /// Other Leave Methods
  /// =====================

  Future<void> _loadOtherDays() async {
    final otherDays = await databaseHelper.getOtherLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

    Set<DateTime> tempOtherLeave = {};
    Map<DateTime, List<TimeOfDay>> tempExtraOtherLeave = {};

    for (var row in otherDays) {
      // Decode JSON stored in DB
      final data = jsonDecode(row['date']); // column storing JSON

      DateTime date = DateTime.parse(data['date']);
      tempOtherLeave.add(date);

      List<TimeOfDay> extra = [];
      if (data['start'] != null) {
        final startParts = data['start'].split(':');
        if(startParts.length>=2) {
          extra.add(TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          ));
        }
      }
      if (data['end'] != null) {
        final endParts = data['end'].split(':');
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
      _otherLeave = tempOtherLeave.toList();
      _extraOtherLeave = tempExtraOtherLeave;
    });
  }

  // Future<void> _saveOtherDaysToDatabase() async {
  //   await databaseHelper.deleteOtherLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _otherLeave) {
  //     List<TimeOfDay>? extra = _extraOtherLeave[date];
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateOtherLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> otherLeaveMaps =
  //         await databaseHelper.getOtherLeaveDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, othersMaps: otherLeaveMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onOtherDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_otherLeave.contains(date)) {
        _otherLeave.remove(date);
        _extraOtherLeave.remove(date);
      } else {
        _otherLeave.add(date);
        _extraOtherLeave[date] = [];
      }
    });
    // await _saveOtherDaysToDatabase();
  }

  /// ==============================
  /// Without Pay Leave Methods
  /// ==============================

  Future<void> _loadWithoutPayDays() async {
    final rows = await databaseHelper.getWithoutPayLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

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
      _withoutPayLeave = tempDays.toList();
      _extraWithoutPayLeave = tempExtra;
    });
  }

  // Future<void> _saveWithoutPayDaysToDatabase() async {
  //   await databaseHelper.deleteWithoutPayLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (final date in _withoutPayLeave) {
  //     final extra = _extraWithoutPayLeave[date];
  //     final map = <String, dynamic>{
  //       'date': date.toIso8601String(),
  //       'start': (extra != null && extra.length >= 1)
  //           ? '${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}'
  //           : null,
  //       'end': (extra != null && extra.length == 2)
  //           ? '${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}'
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateWithoutPayLeaveDay(widget.empId, jsonEncode(map), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   // Optional: mirror your existing rule-push behavior
  //   if (widget.empId == 999) {
  //     final rows = await databaseHelper.getWithoutPayLeaveDay(999, macId: FaceLocalData.adminMacId);
  //     final payload = await sendToApi(empId: widget.empId, othersMaps: rows);
  //     await adminApiService.SendRulesToApi(payload!);
  //   }
  // }

  Future<void> _onWithoutPayDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_withoutPayLeave.contains(date)) {
        _withoutPayLeave.remove(date);
        _extraWithoutPayLeave.remove(date);
      } else {
        _withoutPayLeave.add(date);
        _extraWithoutPayLeave[date] = [];
      }
    });
    // await _saveWithoutPayDaysToDatabase();
  }

  /// ======================
  /// Rest Leave Methods
  /// ======================

  Future<void> _loadRestDays() async {
    final rows = await databaseHelper.getRestLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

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
      _restLeave = tempDays.toList();
      _extraRestLeave = tempExtra;
    });
  }

  // Future<void> _saveRestDaysToDatabase() async {
  //   await databaseHelper.deleteRestLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (final date in _restLeave) {
  //     final extra = _extraRestLeave[date];
  //     final map = <String, dynamic>{
  //       'date': date.toIso8601String(),
  //       'start': (extra != null && extra.length >= 1)
  //           ? '${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}'
  //           : null,
  //       'end': (extra != null && extra.length == 2)
  //           ? '${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}'
  //           : null,
  //     };
  //
  //     await databaseHelper.createOrUpdateRestLeaveDay(widget.empId, jsonEncode(map), '0', '0',
  //         macId: FaceLocalData.adminMacId);
  //   }
  //
  //   // Mirror your broadcast rule (optional)
  //   if (widget.empId == 999) {
  //     final rows = await databaseHelper.getRestLeaveDay(999, macId: FaceLocalData.adminMacId);
  //     final payload = await sendToApi(empId: widget.empId, othersMaps: rows);
  //     await adminApiService.SendRulesToApi(payload!);
  //   }
  // }

  Future<void> _onRestDayPressed(DateTime date, List<Event> events) async {
    setState(() {
      if (_restLeave.contains(date)) {
        _restLeave.remove(date);
        _extraRestLeave.remove(date);
      } else {
        _restLeave.add(date);
        _extraRestLeave[date] = [];
      }
    });
    // await _saveRestDaysToDatabase();
  }

  ///holyDay

  Future<void> _loadSelectedHolidays() async {
    final holidays = await databaseHelper.getHolidays(widget.empId, macId: FaceLocalData.adminMacId);
    setState(() {
      _selectedHolidays = holidays.map((e) => DateTime.parse(e['date'])).toList();
    });
  }

  // Future<void> saveHolidaysToDatabase() async {
  //   if(!hasInternet)
  //     {
  //       return;
  //     }
  //
  //   if (widget.empId == 999) {
  //
  //
  //
  //     final List<Map<String, dynamic>> customHolidayMaps = _selectedHolidays.asMap().entries.map((entry) {
  //
  //       final DateTime date = entry.value;
  //
  //       return {
  //         'empId': widget.empId,
  //         'date': date.toIso8601String(),
  //       };
  //     }).toList();
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, holidayMaps: customHolidayMaps);
  //    bool success = await adminApiService.SendRulesToApi(map!);
  //    if(success)
  //      {
  //        await databaseHelper.deleteHolidays(widget.empId, macId: FaceLocalData.adminMacId);
  //        for (DateTime date in _selectedHolidays) {
  //          await databaseHelper.insertHoliday(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
  //        }
  //        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.rulesAddedSuccessfully);
  //        Navigator.of(context).pop();
  //        Navigator.of(context).pop();
  //      }
  //    else
  //      {
  //        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
  //
  //      }
  //   }
  //   else
  //     {
  //
  //       final List<Map<String, dynamic>> customHolidayMaps = _selectedHolidays.asMap().entries.map((entry) {
  //
  //         final DateTime date = entry.value;
  //
  //         return {
  //           'empId': widget.empId,
  //           'date': date.toIso8601String(),
  //         };
  //       }).toList();
  //
  //       Map<String, dynamic>? map = await sendToApi(empId: widget.empId, holidayMaps: customHolidayMaps);
  //
  //
  //     }
  // }

  // Future<void> _saveWorkingDaysToDatabase() async {
  //   await databaseHelper.dleteHolidays(widget.empId);
  //   for (DateTime date in _selectedHolidays) {
  //     await databaseHelper.insertHoliday(widget.empId, date.toIso8601String());
  //   }
  //   if (widget.empId == 999) {
  //     // Fetch holidays
  //     final List<Map<String, dynamic>> holidayMaps =
  //     await databaseHelper.getHolidays(999);
  //
  //     Map<String, dynamic>? map =
  //     await sendToApi(empId: widget.empId, holidayMaps: holidayMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  void _onHolyDayPressed(DateTime date, List<Event> events) {
    setState(() {
      if (_selectedHolidays.contains(date)) {
        _selectedHolidays.remove(date);
      } else {
        _selectedHolidays.add(date);
      }
    });
    // saveHolidaysToDatabase();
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
        for (Map<String, dynamic> now in oneEmployeeData) {
          print("both time  : ${now['date']} vs ${date}");
          // print('$_selectWorkingDays');
          if (now['date'] == date.toIso8601String().split('T').first) {
            print('Inside');
            List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
            List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');
            // Convert back into your slots format
            updateWorkingTimeSlots = workingDecoded
                .map((s) => {
              "start": _parseTimeOfDay(s['start']),
              "end": _parseTimeOfDay(s['end']),
            })
                .toList();
            updateOvertimeSlots = overtimeDecoded
                .map((s) => {
              "start": _parseTimeOfDay(s['start']),
              "end": _parseTimeOfDay(s['end']),
            })
                .toList();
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
                      SizedBox(
                        height: 20.h,
                      ),
                      // Dialog title
                      Text(
                        "Schedule for ${date.toIso8601String().split('T').first}",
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
                              'Working Time ${index + 1}',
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
                              'Overtime ${index + 1}',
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
                            "Close",
                            style: TextStyle(color: DColors.primary, fontSize: 14.sp),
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

  ///replaceDay

  Future<void> _loadReplaceDays() async {
    final rows = await databaseHelper.getReplaceDay(widget.empId, macId: FaceLocalData.adminMacId);

    final Map<DateTime, DateTime?> tmp = {};
    for (final r in rows) {
      final date = DateTime.parse(r['date'] as String);
      final rdate =
      (r['rdate'] == null || (r['rdate'] as String).isEmpty) ? null : DateTime.parse(r['rdate'] as String);
      tmp[date] = rdate;
    }

    // Sort by original date (then rdate)
    final sorted = tmp.entries.toList()
      ..sort((a, b) {
        final c = a.key.compareTo(b.key);
        if (c != 0) return c;
        final ar = a.value, br = b.value;
        if (ar == null && br == null) return 0;
        if (ar == null) return -1;
        if (br == null) return 1;
        return ar.compareTo(br);
      });

    setState(() {
      _selectReplaceDays = tmp;
      _entries = sorted;

      // Rebuild UI helpers based on entries
      _isSelected = List<bool>.generate(_entries.length, (i) => _entries[i].value != null);
      _selectedDates = List<DateTime?>.generate(_entries.length, (i) => _entries[i].value);
    });
  }

  ///generalDay

  Future<void> _loadGeneralDays() async {
    final holidays = await databaseHelper.getGeneralDay(widget.empId, macId: FaceLocalData.adminMacId);
    setState(() {
      _selectGeneralDays = holidays.map((e) => DateTime.parse(e['date'])).toList();
    });
  }

  // Future<void> _saveGeneralDaysToDatabase() async {
  //   await databaseHelper.deleteGeneralDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (DateTime date in _selectGeneralDays) {
  //     await databaseHelper.insertGeneralDay(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
  //   }
  //   if (widget.empId == 999) {
  //     final List<Map<String, dynamic>> generalDayMaps =
  //         await databaseHelper.getGeneralDay(999, macId: FaceLocalData.adminMacId);
  //
  //     Map<String, dynamic>? map = await sendToApi(empId: widget.empId, generalDayMaps: generalDayMaps);
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }


  // Future<void> _saveReplaceDaysToDatabase() async {
  //   await databaseHelper.deleteReplaceDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   for (final entry in _selectReplaceDays.entries) {
  //     final date = entry.key;
  //     final rdate = entry.value;
  //
  //     await databaseHelper.insertReplaceDay(widget.empId, date.toIso8601String(),
  //         rdate: rdate?.toIso8601String() ?? '', macId: FaceLocalData.adminMacId);
  //   }
  // }

  void _onGeneralDayPressed(DateTime date, List<Event> events) {
    setState(() {
      if (_selectGeneralDays.contains(date)) {
        _selectGeneralDays.remove(date);
      } else {
        _selectGeneralDays.add(date);
      }
    });
    // _saveGeneralDaysToDatabase();
  }

  void _saveGeneralFromOnReplaceDay(DateTime date, DateTime rdate) {
    if (!_selectGeneralDays.contains(rdate)) {
      _selectGeneralDays.add(rdate);
    }
    // _saveGeneralDaysToDatabase();
    // _saveReplaceDaysToDatabase();
  }

  Future<void> _handleDayPressed(DateTime date, List<Event> events, int rule) async {
    switch (rule) {
      case 0:
        await _onMaternalHolyDayPressed(date, events);
        break;
      case 1:
        await _onMarriageHolyDayPressed(date, events);
        break;
      case 2:
        await _onPaternalHolyDayPressed(date, events);
        break;
      case 3:
        await _onSickDayPressed(date, events);
        break;
      case 4:
        await _onCasualDayPressed(date, events);
        break;
      case 5:
        await _onEarnedDayPressed(date, events);
        break;
      case 6:
        await _onWithoutPayDayPressed(date, events);
        break;
      case 7:
        await _onRestDayPressed(date, events);
        break;
      case 8:
        await _onOtherDayPressed(date, events);
        break;
      default:
        break;
    }
    _loadTotalLeaves();
  }

  Future<void> _handleDayLongPressed(DateTime date, int rule) async {
    switch (rule) {
      case 0:
        await _onMaternalHolyDayLongPressed(date, rule);
        break;
      case 1:
        await _onMarriageHolyDayLongPressed(date, rule);
        break;
      case 2:
        await _onPaternalHolyDayLongPressed(date, rule);
        break;
      case 3:
        await _onSickDayLongPressed(date, rule);
        break;
      case 4:
        await _onCasualDayLongPressed(date, rule);
        break;
      case 5:
        await _onEarnedDayLongPressed(date, rule);
        break;

      case 6:
        await _onWithoutPayDayLongPressed(date, rule);
        break;
      case 7:
        await _onRestDayLongPressed(date, rule);
        break;
      case 8:
        await _onOtherDayLongPressed(date, rule);
        break;
      default:
        break;
    }
    _loadTotalLeaves();
  }

  Future<void> _loadRuleDetails() async {
    final ruleDetails =
    await databaseHelper.getRuleDetail(widget.empId, widget.ruleId, macId: FaceLocalData.adminMacId);
    oneEmployeeData = await databaseHelper.getAllSpecialForEmployee("${widget.empId}", macId: FaceLocalData.adminMacId);

    if (ruleDetails != null) {
      setState(() {
        switch (widget.ruleId) {
          case 0:
            if (ruleDetails['param3'] == 'normal') {
              _selectedType = ruleDetails['param3'];
              print('now1 : $_selectedType');

              List<dynamic> workingDecoded = jsonDecode(ruleDetails['param1'] ?? '[]');
              print('now2 : $_selectedType');

              List<dynamic> overtimeDecoded = jsonDecode(ruleDetails['param2'] ?? '[]');
              print('now3 : $_selectedType');

              // Convert back into your slots format
              workingTimeSlots = workingDecoded
                  .map((s) => {
                "start": _parseTimeOfDay(s['start']),
                "end": _parseTimeOfDay(s['end']),
              })
                  .toList();
              print('now4 : $_selectedType');

              overtimeSlots = overtimeDecoded
                  .map((s) => {
                "start": _parseTimeOfDay(s['start']),
                "end": _parseTimeOfDay(s['end']),
              })
                  .toList();
              print('now5 : $_selectedType');
            } else if (ruleDetails['param3'] == 'special') {
              _selectedType = ruleDetails['param3'];
              for (Map<String, dynamic> now in oneEmployeeData) {
                _selectWorkingDays.add(DateTime.parse(now['date']));
              }
            } else {
              workingTimeSlots.add({
                "start": _parseTimeOfDay(ruleDetails['param1'] ?? "00:00"),
                "end": _parseTimeOfDay(ruleDetails['param2'] ?? "00:00"),
              });
              workingTimeSlots.add({
                "start": _parseTimeOfDay(ruleDetails['param3'] ?? "00:00"),
                "end": _parseTimeOfDay(ruleDetails['param4'] ?? "00:00"),
              });
              overtimeSlots.add({
                "start": _parseTimeOfDay(ruleDetails['param5'] ?? "00:00"),
                "end": _parseTimeOfDay(ruleDetails['param6'] ?? "00:00"),
              });
            }

            // selectedAMStartTime =
            //     parseTimeString(ruleDetails['param1'] ?? "08:00");
            // selectedAMEndTime =
            //     parseTimeString(ruleDetails['param2'] ?? "12:00");
            // selectedPMStartTime =
            //     parseTimeString(ruleDetails['param3'] ?? "13:00");
            // selectedPMEndTime =
            //     parseTimeString(ruleDetails['param4'] ?? "17:00");
            // selectedOverStartTime =
            //     parseTimeString(ruleDetails['param5'] ?? "18:00");
            // selectedOverEndTime =
            //     parseTimeString(ruleDetails['param6'] ?? "20:00");

            break;

          case 2: // Assuming ruleId 10 is for "Select Weekend"
            String savedDays = ruleDetails['param1'] ?? '';
            List<String> savedDaysList = savedDays.split(',');
            for (int i = 0; i < weekdays.length; i++) {
              daysChecked[i] = savedDaysList.contains(weekdays[i]);
            }
            break;

          case 4:
            lastLateTimeController.text = ruleDetails['param1'] ?? '';
            // lastLateTimeAll = bool.tryParse(ruleDetails['param2'].toString())??false;
            break;

          case 5:
            minutesLater.text = ruleDetails['param1'] ?? '';
            goAfterMinutes.text = ruleDetails['param2'] ?? '';

            break;

          case 6:
            lateTime.text = ruleDetails['param1'] ?? '';
            costOvertime.text = ruleDetails['param2'] ?? '';

            break;

          case 7:
            overtimeWillNotBeCountedUntil.text = ruleDetails['param1'] ?? '';

            break;

          case 8:
            weekendOvertimeController.text = ruleDetails['param1'] ?? '';
            weekendWorkingTimeController.text = ruleDetails['param2'] ?? '';
            break;

          case 9:
            holidayOvertimeController.text = ruleDetails['param1'] ?? '';
            holidayWrokingTimeController.text = ruleDetails['param2'] ?? '';
            break;

          case 10:
            try {
              final List<dynamic> decoded = jsonDecode(ruleDetails['param1'] ?? '[]');

              for (int i = 0; i < decoded.length && i < ctrls.length; i++) {
                ctrls[i][0].text = decoded[i]["dayCount"].toString();
                ctrls[i][1].text = decoded[i]["cost"].toString();
              }
            } catch (e) {
              print("Error decoding JSON: $e");
            }
            break;

          case 13:
            workingDaysController.text = ruleDetails['param1'] ?? '';
            leaveDaysController.text = ruleDetails['param2'] ?? '';

            break;
          case 14:
            unitsProducedController.text = ruleDetails['param1'] ?? '';
            unitRateController.text = ruleDetails['param2'] ?? '';
            workingDaysWeekController.text = ruleDetails['param3'] ?? '';
            break;

          case 15:
            latePenaltyPerOccurrenceController.text = ruleDetails['param1'] ?? '';

            break;

          case 16:
            earlyPenaltyPerOccurrenceController.text = ruleDetails['param1'] ?? '';

            break;

          case 18:
            hourlyRateController.text = ruleDetails['param2'] ?? '';

            break;

          case 19:
            graceHourController.text = ruleDetails['param1'] ?? '';
            fixedPenaltyController.text = ruleDetails['param2'] ?? '';

            break;

          case 20:
            incrementalController.text = ruleDetails['param1'] ?? '';
            break;

          case 21:
            dayShiftController.text = ruleDetails['param1'] ?? '';
            nightShiftController.text = ruleDetails['param2'] ?? '';

            break;

          case 22:
            costPerMissedPunch.text = ruleDetails['param1'] ?? '';
            missAcceptableTime.text = ruleDetails['param2'] ?? '';

            break;

        // case 23:
        //   costPerMissedPunchAmount.text = ruleDetails['param1'] ?? '';
        //   deductedForOneDay.text = ruleDetails['param2'] ?? '';
        //
        //   if (costPerMissedPunchAmount.text.isNotEmpty) {
        //     selectedOption = 0;
        //     isCostPerMissedSelected = true;
        //     isDeductedDaySalarySelected = false;
        //   } else if (deductedForOneDay.text.isNotEmpty) {
        //     selectedOption = 1;
        //     isCostPerMissedSelected = false;
        //     isDeductedDaySalarySelected = true;
        //   }
        //   break;

          case 23:
            _overtime = ruleDetails['param1']?.isNotEmpty == true ? bool.parse(ruleDetails['param1']!) : false;
            _overtimeRateController.text = ruleDetails['param2'] ?? '';

            break;

          case 24:
            print('rule 24');
            _totalLeaveController.text = ruleDetails['param1'] ?? "";
            if (ruleDetails['param2'] != null && ruleDetails['param2'].toString().isNotEmpty) {
              _loadExistingData(ruleDetails['param2']);
            }
            break;

          default:
          // Handle default case if needed
            break;
        }
      });
    }
  }

  void _loadExistingData(String? p2) {
    if (p2?.isNotEmpty ?? false) {
      try {
        final decoded = jsonDecode(p2!);
        if (decoded != null) {
          final decodeCategoryData = Map<dynamic, dynamic>.from(decoded);
          Map<String, dynamic> categoryData = Map<String, dynamic>.from(decodeCategoryData);
          // print('categoryData : $categoryData');

          // Populate the category controllers
          categoryData.forEach((category, value) {
            if (categoryControllers!.containsKey(category) && value != null) {
              categoryControllers![category]!.text = value.toString();
            }
          });

          final sum = _calculateCategoriesSum();
          if (sum != 0) {
            _totalLeaveController.text = sum.toString();
            // isUpdatingFromCategories = true;
          }
        }
      } catch (e) {
        print('Error decoding JSON: $e');
      }
    }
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
      {String p1 = '', String p2 = '', String p3 = '', String p4 = '', String p5 = '', String p6 = "", Map<String,dynamic>? missPunchMap, Map<String,dynamic>? latePunchMap}) async {
    if(!hasInternet)
    {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.noInternet);
      return;
    }
    final Map<String, dynamic> insertRule = {
      'empId': widget.empId.toString(),
      'ruleId': widget.ruleId.toString(),
      'ruleStatus': 1,
      'param1': p1,
      'param2': p2,
      'param3': p3,
      'param4': p4,
      'param5': p5,
      'param6': p6,
    };
    RulesModel currentRuleModel  = RulesModel.fromMapWithOutId(insertRule);

    // await databaseHelper.insertOrUpdateRule(insertRule, macId: FaceLocalData.adminMacId);
    List<Map<String,dynamic>> allSpecials = [];

    if (widget.ruleId == 0 && _selectedType == 'special') {
      for (var date in _newSelectWorkingDays) {
        String workingJson = jsonEncode(workingTimeSlots
            .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
            .toList());

        String overtimeJson = jsonEncode(overtimeSlots
            .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
            .toList());

        final Map<String, dynamic> oneDayData = {
          'empId': widget.empId,
          'ruleId': widget.ruleId,
          'date': date.toIso8601String().split("T").first,
          'param1': workingJson,
          'param2': overtimeJson,
          'param3': "",
          'param4': "",
          'param5': "",
          'param6': "",
        };
        allSpecials.add(oneDayData);
        // await databaseHelper.insertOrUpdateSpecialOne(oneDayData, macId: FaceLocalData.adminMacId);
      }
    }

    if (widget.empId == 999) {
      // Fetch rules
      final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(999, macId: FaceLocalData.adminMacId);
      // print('rule Map : $ruleMaps');
      if (ruleMaps != null) {
        // final rules = ruleMaps.where((r) => r['ruleStatus'] == 1).map((r) => RulesModel.fromMap(r)).toList();
        // Map<String, dynamic>? map = await sendToApi(empId: 999, ruleMaps: ruleMaps);

        final filteredRuleMaps = ruleMaps.where((r) {
          return r['ruleId'] != widget.ruleId;
        }).toList();

        filteredRuleMaps.add(insertRule);

        //fetch time table
        final List<Map<String, dynamic>> timeTableMaps =
        await databaseHelper.getAllSpecialForEmployee("999", macId: FaceLocalData.adminMacId);
        // print("timeMap");
        // for (var t in timeTableMaps) {
        //   t.forEach((key, value) {
        //     debugPrint('$key: $value (${value.runtimeType})');
        //   });
        //   debugPrint('---'); // separator for each record
        // }

        final filteredTimeTableMaps = timeTableMaps
            .where((t) {
          final String timeDate = t['date'];
          return !_newSelectWorkingDays.any(
                (d) => d.toIso8601String().split('T').first == timeDate,
          );
        })
            .map((t) => t)
            .toList();

        for (final temp in allSpecials) {
          filteredTimeTableMaps.add(temp);
        }

        //holidays
        final List<Map<String, dynamic>> customHolidayMaps = _selectedHolidays.asMap().entries.map((entry) {

          final DateTime date = entry.value;

          return {
            'empId': widget.empId,
            'date': date.toIso8601String(),
          };
        }).toList();

        //general days
        final List<Map<String, dynamic>> customGeneralDayMaps = _selectGeneralDays.asMap().entries.map((entry) {

          final DateTime date = entry.value;

          return {
            'empId': widget.empId,
            'date': date.toIso8601String(),
          };
        }).toList();

        List<Map<String, dynamic>> replaceDayMaps = _selectReplaceDays.entries.map((entry) {
          return {
            'id': null,
            'empId': widget.empId,
            'date': entry.key.toIso8601String(),
            'rdate': entry.value?.toIso8601String(),
          };
        }).toList();

        //m leave table (Maternal Leave)
        List<Map<String, dynamic>> m_LeaveMaps = [];

        for (DateTime date in _maternalLeave) {
          List<TimeOfDay>? extra = _extraMaternalLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          m_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
          });
        }

        //p leave table (Paternal Leave)
        List<Map<String, dynamic>> p_LeaveMaps = [];

        for (DateTime date in _paternalLeave) {
          List<TimeOfDay>? extra = _extraPaternalLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          p_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
          });
        }

        //mar leave table (Marriage Leave)
        List<Map<String, dynamic>> mar_LeaveMaps = [];

        for (DateTime date in _marriageLeave) {
          List<TimeOfDay>? extra = _extraMarriageLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          mar_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
          });
        }

        //s leave table (Sick Leave)
        List<Map<String, dynamic>> s_LeaveMaps = [];

        for (DateTime date in _sickLeave) {
          List<TimeOfDay>? extra = _extraSickLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          s_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        //c leave table (Casual Leave)
        List<Map<String, dynamic>> c_LeaveMaps = [];

        for (DateTime date in _casualLeave) {
          List<TimeOfDay>? extra = _extraCasualLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          c_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        //e leave table (Earned Leave)
        List<Map<String, dynamic>> e_LeaveMaps = [];

        for (DateTime date in _earnedLeave) {
          List<TimeOfDay>? extra = _extraEarnedLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          e_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        //o leave table (Others Leave)
        List<Map<String, dynamic>> o_LeaveMaps = [];

        for (DateTime date in _otherLeave) {
          List<TimeOfDay>? extra = _extraOtherLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          o_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        //r leave table (Rest Leave)
        List<Map<String, dynamic>> r_LeaveMaps = [];

        for (DateTime date in _restLeave) {
          List<TimeOfDay>? extra = _extraRestLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          r_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        //w leave table (Without Pay Leave)
        List<Map<String, dynamic>> w_LeaveMaps = [];

        for (DateTime date in _withoutPayLeave) {
          List<TimeOfDay>? extra = _extraWithoutPayLeave[date];
          print('extra: $extra');

          Map<String, dynamic> extraMap = {
            'date': date.toIso8601String(),
            'start': extra != null && extra.length >= 1
                ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                : null,
            'end': extra != null && extra.length == 2
                ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                : null,
          };
          print('extraMap: $extraMap');

          w_LeaveMaps.add({
            'id': null,
            'empId': widget.empId,
            'date': jsonEncode(extraMap),
            'deductDay':'0',
            'deductMoney':'0'
          });
        }

        final List<Map<String, dynamic>> punchDocumentMaps =
        List<Map<String, dynamic>>.from(
          await databaseHelper.getPunchDocumentsByEmpId(
            999,
            macId: FaceLocalData.adminMacId,
          ),
        );

        print('length of punchDocument Start: ${punchDocumentMaps.length}');

        if (missPunchMap != null) {
          punchDocumentMaps.add(missPunchMap);
        }

        final List<Map<String, dynamic>> latePunchDocumentMaps =
        List<Map<String,dynamic>>.from( await databaseHelper.getLatePunchDocumentsByEmpId(999, macId: FaceLocalData.adminMacId));

        if(latePunchMap!=null){
          latePunchDocumentMaps.add(latePunchMap);
        }






        Map<String, dynamic>? map = await sendToApi(
            empId: 999,
            ruleMaps: filteredRuleMaps,
            timeTableMaps: filteredTimeTableMaps,
            holidayMaps: customHolidayMaps,
            generalDayMaps: customGeneralDayMaps,
            maternalMaps: m_LeaveMaps,
            paternityMaps: p_LeaveMaps,
            marriageMaps: mar_LeaveMaps,
            sickMaps: s_LeaveMaps,
            casualMaps: c_LeaveMaps,
            earnedMaps: e_LeaveMaps,
            othersMaps: o_LeaveMaps,
            restMaps: r_LeaveMaps,
            withoutPayMaps: w_LeaveMaps,
            replaceDayMaps: replaceDayMaps,
            punchMaps: punchDocumentMaps,
            latePunchMaps: latePunchDocumentMaps
        );

        if (map != null) {
          try {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return const Center(child: CircularProgressIndicator());
              },
            );
            bool success =  await adminApiService.SendRulesToApi(map);
            if(success)
            {
              //rules
              await databaseHelper.insertOrUpdateRule(insertRule, macId: FaceLocalData.adminMacId);
              for (final temp in allSpecials) {
                await databaseHelper.insertOrUpdateSpecialOne(temp, macId: FaceLocalData.adminMacId);
              }
              //holidays
              await databaseHelper.deleteHolidays(widget.empId, macId: FaceLocalData.adminMacId);
              for (DateTime date in _selectedHolidays) {
                await databaseHelper.insertHoliday(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
              }

              // general days
              await databaseHelper.deleteGeneralDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _selectGeneralDays) {
                await databaseHelper.insertGeneralDay(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
              }

              await databaseHelper.deleteReplaceDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (final entry in _selectReplaceDays.entries) {
                final date = entry.key;
                final rdate = entry.value;

                await databaseHelper.insertReplaceDay(widget.empId, date.toIso8601String(),
                    rdate: rdate?.toIso8601String() ?? '', macId: FaceLocalData.adminMacId);
              }

              // Maternal Leave
              await databaseHelper.deleteMaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _maternalLeave) {
                List<TimeOfDay>? extra = _extraMaternalLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.insertMaternalLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
              }

              // Paternal Leave
              await databaseHelper.deletePaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _paternalLeave) {
                List<TimeOfDay>? extra = _extraPaternalLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.insertPaternalLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
              }

              // Marriage Leave
              await databaseHelper.deleteMarriageLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _marriageLeave) {
                List<TimeOfDay>? extra = _extraMarriageLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.insertMarriageLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
              }

              // Sick Leave
              await databaseHelper.deleteSickLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _sickLeave) {
                List<TimeOfDay>? extra = _extraSickLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateSickLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
                    macId: FaceLocalData.adminMacId);
              }

              // Casual Leave
              await databaseHelper.deleteCasualLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _casualLeave) {
                List<TimeOfDay>? extra = _extraCasualLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateCasualLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
              }

              // Earned Leave
              await databaseHelper.deleteEarnedLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _earnedLeave) {
                List<TimeOfDay>? extra = _extraEarnedLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateEarnedLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
              }

              // Other Leave
              await databaseHelper.deleteOtherLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _otherLeave) {
                List<TimeOfDay>? extra = _extraOtherLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateOtherLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
              }

              // Rest Leave
              await databaseHelper.deleteRestLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _restLeave) {
                List<TimeOfDay>? extra = _extraRestLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateRestLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
              }

              // Without Pay Leave
              await databaseHelper.deleteWithoutPayLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

              for (DateTime date in _withoutPayLeave) {
                List<TimeOfDay>? extra = _extraWithoutPayLeave[date];
                print('extra: $extra');
                Map<String, dynamic> extraMap = {
                  'date': date.toIso8601String(),
                  'start': extra != null && extra.length >= 1
                      ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                      : null,
                  'end': extra != null && extra.length == 2
                      ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                      : null,
                };
                print('extraMap: $extraMap');
                await databaseHelper.createOrUpdateWithoutPayLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
              }


              if(missPunchMap!=null)  await databaseHelper.insertPunchDocumentFromMap(missPunchMap,macId: FaceLocalData.adminMacId);

              // Save to database
              if(latePunchMap!=null) await databaseHelper.insertLatePunchDocument(latePunchMap, macId: FaceLocalData.adminMacId);


              DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.rulesAddedSuccessfully);
              Navigator.pop(context);
            }else
            {
              DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
            }

          } catch (e) {
            DSnackBar.errorSnackBar(title: e.toString());
          } finally {
            Navigator.of(context).pop();
          }
        }
      }
    }
    else
    {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );
      final currentEmployeeMap = await userDataBase.getEmployeeByEmpIdAndMacId(empId: widget.empId.toString(), macId: FaceLocalData.adminMacId);
      final currentEmployee = Employee.fromMap(currentEmployeeMap!);

      try{
        String employeerulesconfig = "999";
        int empIdToUse = int.parse(currentEmployee.employeeId);
        String macId = currentEmployee.macAddress ?? "";
        // Fetch rules
        final List<Map<String, dynamic>>? ruleMaps = await databaseHelper.getRule(empIdToUse, macId: macId);
        if (ruleMaps != null) {
          // final rules = ruleMaps.where((r) => r['ruleStatus'] == 1).map((r) => RulesModel.fromMap(r)).toList();

          final rules = ruleMaps
              .where((r) => r['ruleStatus'] == 1 && r['ruleId'] != widget.ruleId)
              .map((r) => RulesModel.fromMap(r))
              .toList();
          rules.add(currentRuleModel);




          // Fetch holidays

          final List<Map<String, dynamic>> customHolidayMaps = _selectedHolidays.asMap().entries.map((entry) {

            final DateTime date = entry.value;

            return {
              'empId': widget.empId,
              'date': date.toIso8601String(),
            };
          }).toList();
          print('holidays : $customHolidayMaps');
          // final List<Map<String, dynamic>> holidayMaps = await databaseHelper.getHolidays(empIdToUse, macId: macId);
          final holidays = customHolidayMaps.map((h) => h['date'].toString()).toSet().toList();

          // Fetch general days
          final List<Map<String, dynamic>> customGeneralDayMaps = _selectGeneralDays.asMap().entries.map((entry) {

            final DateTime date = entry.value;

            return {
              'empId': widget.empId,
              'date': date.toIso8601String(),
            };
          }).toList();
          final generalDays = customGeneralDayMaps.map((g) => g['date'].toString()).toSet().toList();

          // Fetch replace days
          List<Map<String, dynamic>> replaceDayMaps = _selectReplaceDays.entries.map((entry) {
            return {
              'id': null,
              'empId': widget.empId,
              'date': entry.key.toIso8601String(),
              'rdate': entry.value?.toIso8601String(),
            };
          }).toList();

          final List<String> replaceDays = replaceDayMaps.map((r) => jsonEncode(r)).toList();

          final List<Map<String, dynamic>> punchDocumentMaps =
          List<Map<String, dynamic>>.from(
            await databaseHelper.getPunchDocumentsByEmpId(
              empIdToUse,
              macId: macId,
            ),
          );

          print('length of punchDocument Start: ${punchDocumentMaps.length}');

          if (missPunchMap != null) {
            punchDocumentMaps.add(missPunchMap);
          }

          print('length of punchDocument End: ${punchDocumentMaps.length}');

          final punchDocuments =
          punchDocumentMaps.map((r) => jsonEncode(r)).toList();


          // Fetch late punch document days
          final List<Map<String, dynamic>> latePunchDocumentMaps =
          List<Map<String,dynamic>>.from( await databaseHelper.getLatePunchDocumentsByEmpId(empIdToUse, macId: macId));

          if(latePunchMap!=null){
            latePunchDocumentMaps.add(latePunchMap);
          }


          final latePunchDocuments = latePunchDocumentMaps.map((r) => jsonEncode(r)).toList();

          //fetch time table
          final List<Map<String, dynamic>> timeTableMaps =
          await databaseHelper.getAllSpecialForEmployee(empIdToUse.toString(), macId: macId);
          // print("timeMap");
          // for (var t in timeTableMaps) {
          //   t.forEach((key, value) {
          //     debugPrint('$key: $value (${value.runtimeType})');
          //   });
          //   debugPrint('---'); // separator for each record
          // }

          final timeTableList = timeTableMaps
              .where((t) {
            final String timeDate = t['date'];
            return !_newSelectWorkingDays.any(
                  (d) => d.toIso8601String().split('T').first == timeDate,
            );
          })
              .map((t) => jsonEncode(t))
              .toList();

          for (final temp in allSpecials) {
            timeTableList.add(jsonEncode(temp));
          }

          //m leave table (Maternal Leave)
          List<Map<String, dynamic>> m_LeaveMaps = [];

          for (DateTime date in _maternalLeave) {
            List<TimeOfDay>? extra = _extraMaternalLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            m_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
            });
          }
          for(var test in m_LeaveMaps) {
            print('test: $test');
          }
          final m_leaveList = m_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //p leave table (Paternal Leave)
          List<Map<String, dynamic>> p_LeaveMaps = [];

          for (DateTime date in _paternalLeave) {
            List<TimeOfDay>? extra = _extraPaternalLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            p_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
            });
          }
          for(var test in p_LeaveMaps) {
            print('test: $test');
          }
          final p_leaveList = p_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //mar leave table (Marriage Leave)
          List<Map<String, dynamic>> mar_LeaveMaps = [];

          for (DateTime date in _marriageLeave) {
            List<TimeOfDay>? extra = _extraMarriageLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            mar_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
            });
          }
          for(var test in mar_LeaveMaps) {
            print('test: $test');
          }
          final mar_leaveList = mar_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //s leave table (Sick Leave)
          List<Map<String, dynamic>> s_LeaveMaps = [];

          for (DateTime date in _sickLeave) {
            List<TimeOfDay>? extra = _extraSickLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            s_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in s_LeaveMaps) {
            print('test: $test');
          }
          final s_leaveList = s_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //c leave table (Casual Leave)
          List<Map<String, dynamic>> c_LeaveMaps = [];

          for (DateTime date in _casualLeave) {
            List<TimeOfDay>? extra = _extraCasualLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            c_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in c_LeaveMaps) {
            print('test: $test');
          }
          final c_leaveList = c_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //e leave table (Earned Leave)
          List<Map<String, dynamic>> e_LeaveMaps = [];

          for (DateTime date in _earnedLeave) {
            List<TimeOfDay>? extra = _extraEarnedLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            e_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in e_LeaveMaps) {
            print('test: $test');
          }
          final e_leaveList = e_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //o leave table (Others Leave)
          List<Map<String, dynamic>> o_LeaveMaps = [];

          for (DateTime date in _otherLeave) {
            List<TimeOfDay>? extra = _extraOtherLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            o_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in o_LeaveMaps) {
            print('test: $test');
          }
          final o_leaveList = o_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //r leave table (Rest Leave)
          List<Map<String, dynamic>> r_LeaveMaps = [];

          for (DateTime date in _restLeave) {
            List<TimeOfDay>? extra = _extraRestLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            r_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in r_LeaveMaps) {
            print('test: $test');
          }
          final r_leavesList = r_LeaveMaps.map((t) => jsonEncode(t)).toList();

          //w leave table (Without Pay Leave)
          List<Map<String, dynamic>> w_LeaveMaps = [];

          for (DateTime date in _withoutPayLeave) {
            List<TimeOfDay>? extra = _extraWithoutPayLeave[date];
            print('extra: $extra');

            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');

            w_LeaveMaps.add({
              'id': null,
              'empId': widget.empId,
              'date': jsonEncode(extraMap),
              'deductDay':'0',
              'deductMoney':'0'
            });
          }
          for(var test in w_LeaveMaps) {
            print('test: $test');
          }
          final w_leavesList = w_LeaveMaps.map((t) => jsonEncode(t)).toList();

          // Store in global
          final employeeConfigRules = EmployeeConfigRules(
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
            w_leaves: w_leavesList,
            r_leaves: r_leavesList,
          );
          employeerulesconfig = jsonEncode(employeeConfigRules?.toMap());
        }
        currentEmployee.salaryRules = employeerulesconfig;
        bool success = await employeeApiService.updateEmployee(currentEmployee);
        if (success) {
          await databaseHelper.insertOrUpdateRule(insertRule, macId: FaceLocalData.adminMacId);
          for (final temp in allSpecials) {
            await databaseHelper.insertOrUpdateSpecialOne(temp, macId: FaceLocalData.adminMacId);
          }
          //holidays
          await databaseHelper.deleteHolidays(widget.empId, macId: FaceLocalData.adminMacId);
          for (DateTime date in _selectedHolidays) {
            await databaseHelper.insertHoliday(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
          }

          //save to local general days
          await databaseHelper.deleteGeneralDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _selectGeneralDays) {
            await databaseHelper.insertGeneralDay(widget.empId, date.toIso8601String(), macId: FaceLocalData.adminMacId);
          }

          // Maternal Leave
          await databaseHelper.deleteMaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _maternalLeave) {
            List<TimeOfDay>? extra = _extraMaternalLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.insertMaternalLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
          }

          // Paternal Leave
          await databaseHelper.deletePaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _paternalLeave) {
            List<TimeOfDay>? extra = _extraPaternalLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.insertPaternalLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
          }

          // Marriage Leave
          await databaseHelper.deleteMarriageLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _marriageLeave) {
            List<TimeOfDay>? extra = _extraMarriageLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.insertMarriageLeaveDay(widget.empId, jsonEncode(extraMap), macId: FaceLocalData.adminMacId);
          }

          // Sick Leave
          await databaseHelper.deleteSickLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _sickLeave) {
            List<TimeOfDay>? extra = _extraSickLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateSickLeaveDay(widget.empId, jsonEncode(extraMap), '0', '0',
                macId: FaceLocalData.adminMacId);
          }

          // Casual Leave
          await databaseHelper.deleteCasualLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _casualLeave) {
            List<TimeOfDay>? extra = _extraCasualLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateCasualLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
          }

          // Earned Leave
          await databaseHelper.deleteEarnedLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _earnedLeave) {
            List<TimeOfDay>? extra = _extraEarnedLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateEarnedLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
          }

          // Other Leave
          await databaseHelper.deleteOtherLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _otherLeave) {
            List<TimeOfDay>? extra = _extraOtherLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateOtherLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
          }

          // Rest Leave
          await databaseHelper.deleteRestLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _restLeave) {
            List<TimeOfDay>? extra = _extraRestLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateRestLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
          }

          // Without Pay Leave
          await databaseHelper.deleteWithoutPayLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (DateTime date in _withoutPayLeave) {
            List<TimeOfDay>? extra = _extraWithoutPayLeave[date];
            print('extra: $extra');
            Map<String, dynamic> extraMap = {
              'date': date.toIso8601String(),
              'start': extra != null && extra.length >= 1
                  ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
                  : null,
              'end': extra != null && extra.length == 2
                  ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
                  : null,
            };
            print('extraMap: $extraMap');
            await databaseHelper.createOrUpdateWithoutPayLeaveDay(widget.empId, jsonEncode(extraMap),'0','0', macId: FaceLocalData.adminMacId);
          }

          await databaseHelper.deleteReplaceDay(widget.empId, macId: FaceLocalData.adminMacId);

          for (final entry in _selectReplaceDays.entries) {
            final date = entry.key;
            final rdate = entry.value;

            await databaseHelper.insertReplaceDay(widget.empId, date.toIso8601String(),
                rdate: rdate?.toIso8601String() ?? '', macId: FaceLocalData.adminMacId);
          }

          if(missPunchMap!=null)  await databaseHelper.insertPunchDocumentFromMap(missPunchMap,macId: FaceLocalData.adminMacId);
          // Save to database
          if(latePunchMap!=null) await databaseHelper.insertLatePunchDocument(latePunchMap, macId: FaceLocalData.adminMacId);


          await userDataBase.insertOrUpdateUserWithoutSync(currentEmployee.toMap());
          DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.rulesAddedSuccessfully);
          Navigator.pop(context);
          Navigator.pop(context);

          return;
        } else {
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
          Navigator.pop(context);
        }
      }
      catch(e)
      {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
        print('punchError : $e');
        Navigator.pop(context);
      }
    }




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

    if (categoryControllers != null) {
      for (var controller in categoryControllers!.values) {
        controller.dispose();
      }
    }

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

  final ValueNotifier<String?> cutsalaryValueChange = ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final dTexts = Theme.of(context).textTheme;
    final List<String> askForLeave = [
      AppLocalizations.of(context)!.maternityLeave,
      AppLocalizations.of(context)!.forMarriage,
      AppLocalizations.of(context)!.paternityLeave,
      AppLocalizations.of(context)!.sickLeave,
      AppLocalizations.of(context)!.casualLeave,
      AppLocalizations.of(context)!.earnedLeave,
      AppLocalizations.of(context)!.withoutPayLeave,
      AppLocalizations.of(context)!.restLeave,
      AppLocalizations.of(context)!.others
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
              Text("${AppLocalizations.of(context)!.selectType}", style: headingTextStyle()),
              SizedBox(height: DSizes.spaceBtwItems / 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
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
                          Text("${AppLocalizations.of(context)!.special}",
                              style: normalTextStyle(
                                color: DColors.textPrimary,
                              )),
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
                    onDayLongPressed: (date) => _dialogForShowingThisDayData(date),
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
                              dot: const Icon(Icons.circle, size: 20.0, color: DColors.warning),
                            ),
                          ],
                        for (var date in _newSelectWorkingDays)
                          date: [
                            Event(
                              date: date,
                              title: '${AppLocalizations.of(context)!.workingDay}',
                              dot: const Icon(Icons.circle, size: 5.0, color: DColors.primary),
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

                    weekdayTextStyle: const TextStyle(color: DColors.primary),
                    // Customize weekday text color
                    weekendTextStyle: const TextStyle(color: Colors.black), // Customize weekend text color
                    // Customize other properties as needed
                  ),
                ),
                SizedBox(height: DSizes.spaceBtwItems),
              ],
            ],
          ),
          SizedBox(
            height: 15.h,
          ),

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
                leading: Image.asset('assets/icons/Group_259.png', width: 20.sp, height: 20.sp),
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
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: MediaQuery.of(context).size.width*0.5,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    workingTimeSlots.add({
                      'start': TimeOfDay.now(),
                      'end': TimeOfDay.now(),
                    });
                  });
                },
                icon: Icon(Icons.add, color: Colors.white),
                label: Text(
                  "${AppLocalizations.of(context)!.workingTime}",
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: DColors.primary, // 🔹 your custom color
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // rounded corners
                  ),
                ),
              ),
            ),
          ),


          SizedBox(height: DSizes.spaceBtwItems),

          // 🔹 Dynamic Overtime
          ...overtimeSlots.asMap().entries.map((entry) {
            final index = entry.key;
            final slot = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: DSizes.spaceBtwItems),
              child: ListTile(
                leading: Image.asset('assets/icons/Group_259.png', width: 20.sp, height: 20.sp),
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
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: MediaQuery.of(context).size.width*0.5,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    overtimeSlots.add({
                      'start': TimeOfDay.now(),
                      'end': TimeOfDay.now(),
                    });
                  });
                },
                icon: Icon(Icons.add, color: DColors.white),
                label: Text("${AppLocalizations.of(context)!.overtime}", style: TextStyle(fontSize: 14.sp, color: Colors.white),),

                style: TextButton.styleFrom(
                  backgroundColor: DColors.primary, // 🔹 your custom color
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // rounded corners
                  ),
                ),
              ),
            ),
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text.rich(
              textScaler: TextScaler.linear(1),
              TextSpan(
                style: normalTextStyle(color: DColors.textPrimary),
                children: [
                  TextSpan(
                    text: '${AppLocalizations.of(context)!.normalType}\n',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)!.normalDetails,
                  ),
                  TextSpan(
                    text: '${AppLocalizations.of(context)!.specialType}\n',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)!.specialDetails,
                  ),
                  TextSpan(
                    text: '• ${AppLocalizations.of(context)!.longPressASlotToDeleteQuickly}',
                  ),
                ],
              ),
              textAlign: TextAlign.start,
            ),
          ),


          SizedBox(height: DSizes.spaceBtwItems),

          // Save Button
          // Center(
          //   child: PrimaryButton(
          //     height: DSizes.buttonHeight,
          //     onPressed: () {
          //       // Encode full lists
          //       String workingJson = jsonEncode(workingTimeSlots
          //           .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
          //           .toList());
          //
          //       String overtimeJson = jsonEncode(overtimeSlots
          //           .map((s) => {"start": _formatTimeOfDay(s['start']!), "end": _formatTimeOfDay(s['end']!)})
          //           .toList());
          //
          //       // Call your save with p1, p2
          //       if (_selectedType == 'normal') {
          //         _saveRule(
          //           p1: workingJson,
          //           p2: overtimeJson,
          //           p3: _selectedType,
          //         );
          //       } else if (_selectedType == 'special') {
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
            height: 400.h, // Set your desired fixed height here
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
                        title: '${AppLocalizations.of(context)!.holiday}',
                        dot: const Icon(Icons.circle, size: 5.0, color: DColors.primary),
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
                    color: DColors.primary, // Customize the icon background color
                  ),
                  child: Center(
                    child: Text(
                      event.date.day.toString(), // Display the day of the date
                      style: const TextStyle(color: Colors.white), // Customize the text style
                    ),
                  ),
                );
              },
              weekdayTextStyle: const TextStyle(color: DColors.primary),
              // Customize weekday text color
              weekendTextStyle: const TextStyle(color: Colors.black), // Customize weekend text color
              // Customize other properties as needed
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text.rich(
              textScaler: TextScaler.linear(1),
              TextSpan(
                style: normalTextStyle(color: DColors.textPrimary),
                children: [
                  TextSpan(
                    text: '${AppLocalizations.of(context)!.details} \n\n',
                    style: headingTextStyle(),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)!.exmNationalHolidays,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)!.selectPublicHolidayDescriptions
                    ,
                  ),
                  // TextSpan(
                  //   text: 'Example 2: Company Holidays\n',
                  //   style: TextStyle(fontWeight: FontWeight.bold),
                  // ),
                  // TextSpan(
                  //   text: 'Select company-specific holidays:\n'
                  //       'Feb: 21st - Founder\'s Day\n'
                  //       'Apr: 14th - Bengali New Year\n'
                  //       'Jul: 1st - Company Anniversary\n'
                  //       'Nov: 12th-14th - Diwali & Bhai Dooj\n'
                  //       'Total: 6 company holidays\n\n',
                  // ),
                  // TextSpan(
                  //   text: 'Example 3: Custom Schedule\n',
                  //   style: TextStyle(fontWeight: FontWeight.bold),
                  // ),
                  // TextSpan(
                  //   text: 'Select holidays based on your schedule:\n'
                  //       'May: 1st - Labour Day, 23rd - Buddha Purnima\n'
                  //       'Jun: 15th - Eid-ul-Adha\n'
                  //       'Sep: 7th - Janmashtami, 19th - Ganesh Chaturthi\n'
                  //       'Total: 5 holidays\n\n',
                  // ),
                  // TextSpan(
                  //   text: 'Impact on Salary\n',
                  //   style: TextStyle(fontWeight: FontWeight.bold),
                  // ),
                  // TextSpan(
                  //   text: 'Monthly salary = 30,000\n'
                  //       'Working days = 30, Holidays = 2\n'
                  //       'Actual working days = 28\n'
                  //       'Per day rate = 1,000\n'
                  //       'Holiday days = Paid, no deduction\n'
                  //       'Total salary = 30,000 (unchanged)\n',
                  // ),
                ],
              ),
              textAlign: TextAlign.start,
            ),
          ),

          SizedBox(height: DSizes.spaceBtwItems),
          Center(
            child: PrimaryButton(
                height: DSizes.buttonHeight,
                onPressed: () async {
                  await _saveRule();
                  // await saveHolidaysToDatabase();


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
                    if (value == true && daysChecked.where((day) => day).length >= 5) {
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          Text.rich(TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.confirmThatTheCompany}\n',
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
            height: 400.h,
            child: CalendarCarousel<Event>(
              onDayPressed: _onGeneralDayPressed,
              todayBorderColor: Colors.transparent,
              // Remove today's border color
              todayButtonColor: Colors.transparent,
              // Remove today's button color
              locale: LocalData.languageCode,
              // minSelectedDate: DateTime(DateTime.now().year, DateTime.now().month, 1),
              // maxSelectedDate: DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
              iconColor: DColors.primary,
              todayTextStyle: const TextStyle(color: Colors.black),
              // Customize today's text style
              markedDatesMap: EventList<Event>(
                events: {
                  for (var date in _selectGeneralDays)
                    date: [
                      Event(
                        date: date,
                        title: '${AppLocalizations.of(context)!.holidayAsAGeneralDay}',
                        dot: const Icon(Icons.circle, size: 5.0, color: DColors.primary),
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          RichText(
            text: TextSpan(
              style: normalTextStyle(
                color: DColors.textPrimary,
                fontSize: 14.sp,
              ),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context)!.supposeAnEmployeeWorks,
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () async {
                await _saveRule();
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
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "${AppLocalizations.of(context)!.enterHowManyMinutes}",
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                  style: normalTextStyle(color: DColors.textPrimary, fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.lastTimeOfLateCountDetails,
                  style: normalTextStyle(color: DColors.textPrimary),
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: lastLateTimeController.text, p2: lastLateTimeAll.toString());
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
                    labelText: AppLocalizations.of(context)!.howManyMinutesLater,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                    labelText: AppLocalizations.of(context)!.enterHowManyMinutes,
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: DSizes.spaceBtwItems),
          Text.rich(
            style: dTexts.bodyMedium,
            TextSpan(
              text: '• ${AppLocalizations.of(context)!.comeToWork}'
                  '\n',
              style: normalTextStyle(color: DColors.textPrimary, fontWeight: FontWeight.bold),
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
                    labelText: AppLocalizations.of(context)!.howManyMinutesLater,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                    labelText: AppLocalizations.of(context)!.enterCostOverTimeMinutes,
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DSizes.spaceBtwItems),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                child: Text(AppLocalizations.of(context)!.overtimeWillNotBeCountedUntil,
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.overtimeWillNotBeCountedUntil,
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                child: Text("${AppLocalizations.of(context)!.weekendWorkingTimePercent}", style: normalTextStyle(color: DColors.textPrimary)),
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
          // SizedBox(height: 20.h),
          // Row(
          //   children: [
          //     SizedBox(
          //       width: 100.w,
          //       child: Text(AppLocalizations.of(context)!.weekendOvertimePercent,
          //           style: normalTextStyle(color: DColors.textPrimary)),
          //     ),
          //     SizedBox(width: 10.h),
          //     Expanded(
          //       child: SizedBox(
          //         width: 200.w,
          //         child: TextField(
          //           controller: weekendOvertimeController,
          //           keyboardType: TextInputType.numberWithOptions(decimal: true),
          //           style: TextStyle(fontSize: 14.sp),
          //           decoration: InputDecoration(
          //             labelText: "${AppLocalizations.of(context)!.enterOvertimePercent}",
          //             border: const OutlineInputBorder(),
          //             floatingLabelBehavior: FloatingLabelBehavior.never,
          //           ),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: '\n• ${AppLocalizations.of(context)!.weekendOvertimeTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.weekendOvertimeDetails}\n\n',
                ),

                TextSpan(
                  text:
                  '• ${AppLocalizations.of(context)!.weekendOvertimeCalculationTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.weekendOvertimeCalculationDetails}\n\n',
                ),

                TextSpan(
                  text:
                  '• ${AppLocalizations.of(context)!.weekendOvertimeExampleTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.weekendOvertimeExampleDetails}\n',
                ),
                TextSpan(
                  text:
                  AppLocalizations.of(context)!
                      .weekendOvertimeExampleCalculation,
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
                      labelText: "${AppLocalizations.of(context)!.enterWorkingTimePercent}",
                      border: const OutlineInputBorder(),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // SizedBox(height: 20.h),
          // Row(
          //   children: [
          //     SizedBox(
          //       width: 100.w,
          //       child: Text(AppLocalizations.of(context)!.holidayOvertimePercent,
          //           style: normalTextStyle(
          //             color: DColors.textPrimary,
          //           )),
          //     ),
          //     SizedBox(width: 10.h),
          //     Expanded(
          //       child: SizedBox(
          //         width: 200.w,
          //         child: TextField(
          //           controller: holidayOvertimeController,
          //           style: TextStyle(fontSize: 14.sp),
          //           keyboardType: TextInputType.numberWithOptions(decimal: true),
          //           decoration: InputDecoration(
          //             labelText: "${AppLocalizations.of(context)!.enterOvertimePercent}",
          //             border: const OutlineInputBorder(),
          //             floatingLabelBehavior: FloatingLabelBehavior.never,
          //           ),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
          // SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: '\n• ${AppLocalizations.of(context)!.holidayOvertimeTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.holidayOvertimeDetails}\n\n',
                ),

                TextSpan(
                  text:
                  '• ${AppLocalizations.of(context)!.holidayOvertimeCalculationTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.holidayOvertimeCalculationDetails}\n\n',
                ),

                TextSpan(
                  text:
                  '• ${AppLocalizations.of(context)!.holidayOvertimeExampleTitle}\n',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                  '${AppLocalizations.of(context)!.holidayOvertimeExampleDetails}\n',
                ),
                TextSpan(
                  text:
                  AppLocalizations.of(context)!
                      .holidayOvertimeExampleCalculation,
                ),
              ],
              style: TextStyle(fontSize: 14.sp),
            ),
          ),

          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule(p1: holidayOvertimeController.text, p2: holidayWrokingTimeController.text);
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
        ],
      );
    } else if (widget.ruleId == 10) {
      content = SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 10.w,
                ),
                Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 14.sp, color: Colors.black),
                    children: [
                      TextSpan(text: "${AppLocalizations.of(context)!.leaveRemains} : "),
                      TextSpan(text: "${_remainday.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: " ${AppLocalizations.of(context)!.days} "),
                      TextSpan(
                          text: "${_remainHours.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: " ${AppLocalizations.of(context)!.hours} "),
                      TextSpan(
                          text: "${_remainMinutes.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: " ${AppLocalizations.of(context)!.minutes}"),
                    ],
                  ),
                ),
                SizedBox(
                  width: 10.w,
                ),
              ],
            ),
            SizedBox(
              height: 10.h,
            ),
            Text(
              widget.rule,
              style: headingTextStyle(),
            ),

            // Ask for leave checkboxes with calendar buttons
            ...List.generate(askForLeave.length, (index) {
              return Column(
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: showCalendarList[index],
                        onChanged: (bool? value) {
                          if (value == false) {
                            if (index == 0 && _maternalLeave.isEmpty ||
                                index == 1 && _marriageLeave.isEmpty ||
                                index == 2 && _paternalLeave.isEmpty ||
                                index == 3 && _sickLeave.isEmpty ||
                                index == 4 && _casualLeave.isEmpty ||
                                index == 5 && _earnedLeave.isEmpty ||
                                index == 6 && _withoutPayLeave.isEmpty ||
                                index == 7 && _restLeave.isEmpty ||
                                index == 8 && _otherLeave.isEmpty) {
                              setState(() {
                                calenderDaysChecked[index] = value ?? false;
                                showCalendarList[index] = value!;
                              });
                              return;
                            }

                            if (index == 0 && _maternalLeave.isNotEmpty ||
                                index == 1 && _marriageLeave.isNotEmpty ||
                                index == 2 && _paternalLeave.isNotEmpty ||
                                index == 3 && _sickLeave.isNotEmpty ||
                                index == 4 && _casualLeave.isNotEmpty ||
                                index == 5 && _earnedLeave.isNotEmpty ||
                                index == 6 && _withoutPayLeave.isNotEmpty ||
                                index == 7 && _restLeave.isNotEmpty ||
                                index == 8 && _otherLeave.isNotEmpty) {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    title: Text(
                                      "${AppLocalizations.of(context)!.information}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    content: Text(
                                      "${AppLocalizations.of(context)!.youHaveToUnselect}.",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context), // closes the popup
                                        child: Text(AppLocalizations.of(context)!.oK),
                                      ),
                                    ],
                                  );
                                },
                              );

                              return;
                            }
                          }
                          setState(() {
                            calenderDaysChecked[index] = value ?? false;
                            showCalendarList[index] = value!;
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          "${askForLeave[index]} (${() {
                            if (index == 0)
                              return materNalLeaveTextController.text.isEmpty ? '0' : materNalLeaveTextController.text;
                            if (index == 1)
                              return marriageLeaveTextController.text.isEmpty ? '0' : marriageLeaveTextController.text;
                            if (index == 2)
                              return paternalLeaveTextController.text.isEmpty ? '0' : paternalLeaveTextController.text;
                            if (index == 3)
                              return sickLeaveTextController.text.isEmpty ? '0' : sickLeaveTextController.text;
                            if (index == 4)
                              return casualLeaveTextController.text.isEmpty ? '0' : casualLeaveTextController.text;
                            if (index == 5)
                              return earnedLeaveTextController.text.isEmpty ? '0' : earnedLeaveTextController.text;
                            if (index == 6)
                              return withoutPayLeaveTextController.text.isEmpty
                                  ? '0'
                                  : withoutPayLeaveTextController.text;
                            if (index == 7)
                              return restLeaveTextController.text.isEmpty ? '0' : restLeaveTextController.text;
                            if (index == 8)
                              return otherLeaveTextController.text.isEmpty ? '0' : otherLeaveTextController.text;
                            return '0';
                          }()} ${AppLocalizations.of(context)!.days})",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                      if (showCalendarList[index])
                        IconButton(
                          onPressed: () => _showOthersCalendarPopup(context, index, askForLeave[index]),
                          icon: Icon(
                            Icons.calendar_month_outlined,
                            color: DColors.primary,
                            size: 24.sp,
                          ),
                          tooltip: '${AppLocalizations.of(context)!.selectDates}',
                        ),
                    ],
                  ),
                  if (showExtraOptionsCalendarList[index] && calenderDaysChecked[index])
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row with labels
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!.leaveDay,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!.dayCost,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Second row with fields
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 40.h),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: ctrls[index][0],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: ctrls[index][1],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              );
            }),


            Text(
              AppLocalizations.of(context)!.details,
              style: headingTextStyle(),
            ),
            SizedBox(height: 10.h),
            RichText(
              text: TextSpan(
                style: normalTextStyle(
                  color: DColors.textPrimary,
                  fontSize: 14.sp,
                ),
                children: [
                  TextSpan(
                      text:AppLocalizations.of(context)!.leaveCostDetails,
                      style: TextStyle(fontSize: 12.sp,)
                  ),
                ],
              ),
            ),

            SizedBox(height: DSizes.spaceBtwItems),
            PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                final p1 = jsonEncode(
                  ctrls
                      .map((pair) => {
                    "dayCount": pair[0].text,
                    "cost": pair[1].text,
                  })
                      .toList(),
                );
                _saveRule(
                  p1: p1,
                  p2: "",
                  p3: "",
                  p4: "",
                );
              },
              tittleText: Text(AppLocalizations.of(context)!.save),
            ),
            SizedBox(height: 20.h),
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
      // content = Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     // Rule Title
      //     Text(widget.rule, style: headingTextStyle()),
      //
      //     Container(
      //       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      //       decoration: BoxDecoration(
      //         color: Colors.grey[50],
      //         borderRadius: BorderRadius.circular(8.r),
      //       ),
      //       child: ListTile(
      //         dense: true,
      //         leading: Icon(
      //           Icons.calendar_month,
      //           size: 20.sp,
      //         ),
      //         title: Text(AppLocalizations.of(context)!.selectDate,
      //             style: normalTextStyle(
      //               color: DColors.textPrimary,
      //             )),
      //         trailing: GestureDetector(
      //           onTap: () async {
      //             await _showMonthYearPickerDialog(context, setState);
      //           },
      //           child: SizedBox(
      //             width: 150.w, // Adjust width as needed
      //             child: Row(
      //               mainAxisAlignment: MainAxisAlignment.end, // Align to the right
      //               children: [
      //                 Text(
      //                   selectDate == null
      //                       ? AppLocalizations.of(context)!.selectDate
      //                       : DateFormat('yyyy-MM-dd').format(selectDate!),
      //                   style: TextStyle(fontSize: 14.sp, color: Colors.black),
      //                 ),
      //                 const Icon(Icons.keyboard_arrow_right_outlined),
      //               ],
      //             ),
      //           ),
      //         ),
      //       ),
      //     ),
      //     SizedBox(height: 10.h),
      //
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.cutSalary,
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           Row(
      //             children: [
      //               Radio<bool>(
      //                 value: true,
      //                 groupValue: cutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     cutSalary = value!;
      //                     cutsalaryValueChange.value = value.toString(); // Update value notifier
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.yes,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //               SizedBox(width: 20.w),
      //               Radio<bool>(
      //                 value: false,
      //                 groupValue: cutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     cutSalary = value!;
      //                     cutsalaryValueChange.value = value.toString(); // Update value notifier
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.no,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //     Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.selectImage,
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           Row(
      //             children: [
      //               if (selectedImageFile != null) // Show image if available
      //                 Container(
      //                   width: 50.w,
      //                   height: 50.h,
      //                   margin: EdgeInsets.only(right: 12.w),
      //                   decoration: BoxDecoration(
      //                     borderRadius: BorderRadius.circular(8.r),
      //                     image: DecorationImage(
      //                       image: FileImage(selectedImageFile!),
      //                       fit: BoxFit.cover,
      //                     ),
      //                   ),
      //                 ),
      //               IconButton(
      //                 onPressed: _pickImage,
      //                 icon: Column(
      //                   mainAxisSize: MainAxisSize.min,
      //                   children: [
      //                     Icon(Icons.upload_file_outlined),
      //                     Text(
      //                       AppLocalizations.of(context)!.signature,
      //                       style: TextStyle(fontSize: 14.sp), // Adjust font size if needed
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //     Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     if (_selectMissPunchDocuments.isNotEmpty)
      //       Padding(
      //         padding: REdgeInsets.symmetric(vertical: 10.0),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Text(
      //               AppLocalizations.of(context)!.document,
      //               style: const TextStyle(
      //                 fontSize: 20,
      //                 fontWeight: FontWeight.bold,
      //                 color: Color(0xffb004368),
      //               ),
      //             ),
      //             SizedBox(
      //               height: MediaQuery.of(context).size.height / 3.5,
      //               child: ListView.builder(
      //                 itemCount: _selectMissPunchDocuments.length,
      //                 itemBuilder: (context, index) {
      //                   final document = _selectMissPunchDocuments[index];
      //                   return Container(
      //                     decoration: BoxDecoration(
      //                       border: Border(
      //                         bottom: BorderSide(
      //                           color: Theme.of(context).primaryColor.withOpacity(0.2),
      //                           width: 2.0,
      //                         ),
      //                       ),
      //                     ),
      //                     child: ListTile(
      //                       leading: Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor),
      //                       title: Text('${AppLocalizations.of(context)!.document} ${index + 1}: ${document['date']}'),
      //                       subtitle: Text('${AppLocalizations.of(context)!.cutSalary} : '
      //                           '${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}'),
      //                       trailing: IconButton(
      //                         icon: Icon(Icons.delete, color: Theme.of(context).primaryColor.withOpacity(0.8)),
      //                         onPressed: () async {
      //                           await databaseHelper.deletePunchDocumentByDate(document['date'],
      //                               macId: FaceLocalData.adminMacId);
      //                           setState(() {
      //                             _loadDocuments();
      //                           });
      //                         },
      //                       ),
      //                     ),
      //                   );
      //                 },
      //               ),
      //             ),
      //           ],
      //         ),
      //       )
      //     else
      //       Center(
      //         child: Text(
      //           AppLocalizations.of(context)!.noDocument,
      //           style: normalTextStyle(color: DColors.textPrimary),
      //         ),
      //       ),
      //
      //     // Details Section
      //     Padding(
      //       padding: const EdgeInsets.symmetric(vertical: 10.0),
      //       child: Column(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.details,
      //             style: headingTextStyle(),
      //           ),
      //           SizedBox(height: 10),
      //           Text.rich(
      //             TextSpan(
      //               text: '\n• ${AppLocalizations.of(context)!.youCanUpload}\n\n',
      //               children: [
      //                 TextSpan(
      //                   text: AppLocalizations.of(context)!.example,
      //                   style: const TextStyle(fontWeight: FontWeight.bold),
      //                 ),
      //                 TextSpan(
      //                   text: AppLocalizations.of(context)!.ifSomeoneCameToTheInstitution,
      //                 ),
      //               ],
      //               style: TextStyle(fontSize: 14.sp),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     PrimaryButton(
      //         height: DSizes.buttonHeight,
      //         onPressed: _saveDocument,
      //         tittleText: Text(AppLocalizations.of(context)!.save))
      //   ],
      // );
      // content = Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     // Rule Title
      //     Text("Missed Punch Documents", style: headingTextStyle()),
      //     SizedBox(height: 10.h,),
      //     Container(
      //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      //       decoration: BoxDecoration(
      //         color: Colors.grey[50],
      //         borderRadius: BorderRadius.circular(8.r),
      //       ),
      //       child: ListTile(
      //         dense: true,
      //         leading: Icon(
      //           Icons.calendar_month,
      //           size: 20.sp,
      //         ),
      //         title: Text(AppLocalizations.of(context)!.selectDate,
      //             style: normalTextStyle(
      //               color: DColors.textPrimary,
      //             )),
      //         trailing: GestureDetector(
      //           onTap: () async {
      //             await _showMonthYearPickerDialog(context, setState);
      //           },
      //           child: SizedBox(
      //             width: 150.w, // Adjust width as needed
      //             child: Row(
      //               mainAxisAlignment: MainAxisAlignment.end, // Align to the right
      //               children: [
      //                 Text(
      //                   selectDate == null
      //                       ? AppLocalizations.of(context)!.selectDate
      //                       : DateFormat('yyyy-MM-dd').format(selectDate!),
      //                   style: TextStyle(fontSize: 14.sp, color: Colors.black),
      //                 ),
      //                 const Icon(Icons.keyboard_arrow_right_outlined),
      //               ],
      //             ),
      //           ),
      //         ),
      //       ),
      //     ),
      //     SizedBox(height: 10.h),
      //
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.cutSalary,
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           Row(
      //             children: [
      //               Radio<bool>(
      //                 value: true,
      //                 groupValue: cutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     cutSalary = value!;
      //                     cutsalaryValueChange.value = value.toString(); // Update value notifier
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.yes,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //               SizedBox(width: 20.w),
      //               Radio<bool>(
      //                 value: false,
      //                 groupValue: cutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     cutSalary = value!;
      //                     cutsalaryValueChange.value = value.toString(); // Update value notifier
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.no,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //     // Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.selectImage,
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           Row(
      //             children: [
      //               if (selectedImageFile != null) // Show image if available
      //                 Container(
      //                   width: 50.w,
      //                   height: 50.h,
      //                   margin: EdgeInsets.only(right: 12.w),
      //                   decoration: BoxDecoration(
      //                     borderRadius: BorderRadius.circular(8.r),
      //                     image: DecorationImage(
      //                       image: FileImage(selectedImageFile!),
      //                       fit: BoxFit.cover,
      //                     ),
      //                   ),
      //                 ),
      //               IconButton(
      //                 onPressed: _pickImage,
      //                 icon: Column(
      //                   mainAxisSize: MainAxisSize.min,
      //                   children: [
      //                     Icon(Icons.upload_file_outlined),
      //                     Text(
      //                       AppLocalizations.of(context)!.signature,
      //                       style: TextStyle(fontSize: 14.sp), // Adjust font size if needed
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //     // Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     if (_selectMissPunchDocuments.isNotEmpty)
      //       Padding(
      //         padding: REdgeInsets.symmetric(vertical: 10.0),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Text(
      //               AppLocalizations.of(context)!.document,
      //               style: const TextStyle(
      //                 fontSize: 20,
      //                 fontWeight: FontWeight.bold,
      //                 color: Color(0xffb004368),
      //               ),
      //             ),
      //             SizedBox(
      //               height: MediaQuery.of(context).size.height / 5.5,
      //               child: ListView.builder(
      //                 itemCount: _selectMissPunchDocuments.length,
      //                 itemBuilder: (context, index) {
      //                   final document = _selectMissPunchDocuments[index];
      //                   return Container(
      //                     decoration: BoxDecoration(
      //                       border: Border(
      //                         bottom: BorderSide(
      //                           color: Theme.of(context).primaryColor.withOpacity(0.2),
      //                           width: 2.0,
      //                         ),
      //                       ),
      //                     ),
      //                     child: ListTile(
      //                       leading: Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor),
      //                       title: Text('${AppLocalizations.of(context)!.document} ${index + 1}: ${document['date']}'),
      //                       subtitle: Text('${AppLocalizations.of(context)!.cutSalary} : '
      //                           '${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}'),
      //                       trailing: IconButton(
      //                         icon: Icon(Icons.delete, color: Theme.of(context).primaryColor.withOpacity(0.8)),
      //                         onPressed: () async {
      //                           await databaseHelper.deletePunchDocumentByDate(document['date'],
      //                               macId: FaceLocalData.adminMacId);
      //                           setState(() {
      //                             _loadDocuments();
      //                           });
      //                         },
      //                       ),
      //                     ),
      //                   );
      //                 },
      //               ),
      //             ),
      //           ],
      //         ),
      //       )
      //     else
      //       Center(
      //         child: Text(
      //           AppLocalizations.of(context)!.noDocument,
      //           style: normalTextStyle(color: DColors.textPrimary),
      //         ),
      //       ),
      //
      //     // Details Section
      //     Padding(
      //       padding: const EdgeInsets.symmetric(vertical: 5.0),
      //       child: ExpansionTile(
      //         title: Text(
      //           AppLocalizations.of(context)!.details,
      //           style: headingTextStyle(),
      //         ),
      //         // leading: Icon(Icons.info_outline, size: 20.sp,),
      //         initiallyExpanded: false, // Set to true if you want it expanded by default
      //         childrenPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      //         tilePadding: EdgeInsets.zero,
      //         children: [
      //           Align(
      //             alignment: Alignment.centerLeft,
      //             child: Text.rich(
      //               TextSpan(
      //                 text: '• ${AppLocalizations.of(context)!.youCanUpload}\n\n',
      //                 children: [
      //                   TextSpan(
      //                     text: AppLocalizations.of(context)!.example,
      //                     style: const TextStyle(fontWeight: FontWeight.bold),
      //                   ),
      //                   TextSpan(
      //                     text: AppLocalizations.of(context)!.ifSomeoneCameToTheInstitution,
      //                   ),
      //                 ],
      //                 style: TextStyle(fontSize: 14.sp),
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //
      //
      //     // Late Punch Document Section
      //     Divider(color: Colors.grey.shade300, thickness: 2),
      //     SizedBox(height: 10.h),
      //
      //     Text("Late Punch Documents", style: headingTextStyle()),
      //     SizedBox(height: 5.h),
      //
      //     // Date Selection for Late Punch
      //     Container(
      //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      //       decoration: BoxDecoration(
      //         color: Colors.grey[50],
      //         borderRadius: BorderRadius.circular(8.r),
      //       ),
      //       child: ListTile(
      //         dense: true,
      //         leading: Icon(
      //           Icons.calendar_month,
      //           size: 20.sp,
      //         ),
      //         title: Text(AppLocalizations.of(context)!.selectDate,
      //             style: normalTextStyle(
      //               color: DColors.textPrimary,
      //             )),
      //         trailing: GestureDetector(
      //           onTap: () async {
      //             await _showLatePunchDatePicker(context, setState);
      //           },
      //           child: SizedBox(
      //             width: 150.w,
      //             child: Row(
      //               mainAxisAlignment: MainAxisAlignment.end,
      //               children: [
      //                 Text(
      //                   latePunchSelectDate == null
      //                       ? AppLocalizations.of(context)!.selectDate
      //                       : DateFormat('yyyy-MM-dd').format(latePunchSelectDate!),
      //                   style: TextStyle(fontSize: 14.sp, color: Colors.black),
      //                 ),
      //                 const Icon(Icons.keyboard_arrow_right_outlined),
      //               ],
      //             ),
      //           ),
      //         ),
      //       ),
      //     ),
      //     SizedBox(height: 10.h),
      //
      //     // Start Time Picker
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             "Start Time",
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           GestureDetector(
      //             onTap: () async {
      //               await _showStartTimePicker(context, setState);
      //             },
      //             child: Container(
      //               padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      //               decoration: BoxDecoration(
      //                 border: Border.all(color: Colors.grey.shade400),
      //                 borderRadius: BorderRadius.circular(8.r),
      //               ),
      //               child: Row(
      //                 mainAxisSize: MainAxisSize.min,
      //                 children: [
      //                   Icon(Icons.access_time, size: 18.sp),
      //                   SizedBox(width: 8.w),
      //                   Text(
      //                     latePunchStartTime == null
      //                         ? "Select Time"
      //                         : latePunchStartTime!.format(context),
      //                     style: TextStyle(fontSize: 14.sp),
      //                   ),
      //                 ],
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //     // End Time Picker
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             "End Time",
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           GestureDetector(
      //             onTap: () async {
      //               await _showEndTimePicker(context, setState);
      //             },
      //             child: Container(
      //               padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      //               decoration: BoxDecoration(
      //                 border: Border.all(color: Colors.grey.shade400),
      //                 borderRadius: BorderRadius.circular(8.r),
      //               ),
      //               child: Row(
      //                 mainAxisSize: MainAxisSize.min,
      //                 children: [
      //                   Icon(Icons.access_time, size: 18.sp),
      //                   SizedBox(width: 8.w),
      //                   Text(
      //                     latePunchEndTime == null
      //                         ? "Select Time"
      //                         : latePunchEndTime!.format(context),
      //                     style: TextStyle(fontSize: 14.sp),
      //                   ),
      //                 ],
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //     // Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     // Cut Salary Option for Late Punch
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      //       child: Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Text(
      //             AppLocalizations.of(context)!.cutSalary,
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           Row(
      //             children: [
      //               Radio<bool>(
      //                 value: true,
      //                 groupValue: latePunchCutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     latePunchCutSalary = value!;
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.yes,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //               SizedBox(width: 20.w),
      //               Radio<bool>(
      //                 value: false,
      //                 groupValue: latePunchCutSalary,
      //                 onChanged: (value) {
      //                   setState(() {
      //                     latePunchCutSalary = value!;
      //                   });
      //                 },
      //               ),
      //               Text(AppLocalizations.of(context)!.no,
      //                   style: normalTextStyle(
      //                     color: DColors.textPrimary,
      //                   )),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //     // Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     // Image Selection for Late Punch
      //     // Image Selection OR Description for Late Punch
      //     Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      //       child: Column(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           // Image Selection Section
      //           Row(
      //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //             children: [
      //               Text(
      //                 AppLocalizations.of(context)!.selectImage,
      //                 style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //               ),
      //               Row(
      //                 children: [
      //                   if (latePunchSelectedImageFile != null) // Show image if available
      //                     Container(
      //                       width: 50.w,
      //                       height: 50.h,
      //                       margin: EdgeInsets.only(right: 12.w),
      //                       decoration: BoxDecoration(
      //                         borderRadius: BorderRadius.circular(8.r),
      //                         image: DecorationImage(
      //                           image: FileImage(latePunchSelectedImageFile!),
      //                           fit: BoxFit.cover,
      //                         ),
      //                       ),
      //                     ),
      //                   IconButton(
      //                     onPressed: _pickLatePunchImage,
      //                     icon: Column(
      //                       mainAxisSize: MainAxisSize.min,
      //                       children: [
      //                         Icon(Icons.upload_file_outlined),
      //                         Text(
      //                           AppLocalizations.of(context)!.signature,
      //                           style: TextStyle(fontSize: 14.sp),
      //                         ),
      //                       ],
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //             ],
      //           ),
      //
      //           // OR Divider
      //           SizedBox(height: 16.h),
      //           Row(
      //             children: [
      //               Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
      //               Padding(
      //                 padding: EdgeInsets.symmetric(horizontal: 16.w),
      //                 child: Text(
      //                   "or",
      //                   style: TextStyle(
      //                     fontSize: 16.sp,
      //                     fontWeight: FontWeight.bold,
      //                     color: Colors.grey.shade600,
      //                   ),
      //                 ),
      //               ),
      //               Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
      //             ],
      //           ),
      //           SizedBox(height: 16.h),
      //
      //           // Description Section
      //           Text(
      //             "Write Description",
      //             style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
      //           ),
      //           SizedBox(height: 8.h),
      //           Container(
      //             decoration: BoxDecoration(
      //               // border: Border.all(color: Colors.grey.shade400),
      //               borderRadius: BorderRadius.circular(8.r),
      //             ),
      //             child: TextField(
      //               controller: latePunchDescriptionController,
      //               maxLines: 3,
      //               maxLength: 200, // Optional character limit
      //               decoration: InputDecoration(
      //                 hintText: "Enter description for late punch (optional)",
      //                 hintStyle: TextStyle(
      //                   fontSize: 12.sp,
      //                   color: Colors.grey.shade500,
      //                 ),
      //                 border: InputBorder.none,
      //                 contentPadding: EdgeInsets.all(12.w),
      //                 counterText: "", // Hide character counter if you don't want it
      //               ),
      //               style: TextStyle(fontSize: 14.sp),
      //               onChanged: (value) {
      //                 // Optional: Clear image if user starts typing description
      //                 if (value.isNotEmpty && latePunchSelectedImageFile != null) {
      //                   showDialog(
      //                     context: context,
      //                     builder: (context) => AlertDialog(
      //                       title: Text("Choose One Option"),
      //                       content: Text("You can either upload an image or write a description. Do you want to keep the description and remove the image?"),
      //                       actions: [
      //                         TextButton(
      //                           onPressed: () => Navigator.pop(context),
      //                           child: Text("Cancel"),
      //                         ),
      //                         TextButton(
      //                           onPressed: () {
      //                             setState(() {
      //                               latePunchSelectedImageFile = null;
      //                             });
      //                             Navigator.pop(context);
      //                           },
      //                           child: Text("Keep Description"),
      //                         ),
      //                       ],
      //                     ),
      //                   );
      //                 }
      //               },
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //
      //     // Divider(color: Colors.grey.shade200, thickness: 1),
      //     SizedBox(height: 10.h),
      //
      //     // Late Punch Documents Display
      //     if (_selectLatePunchDocuments.isNotEmpty)
      //       Padding(
      //         padding: REdgeInsets.symmetric(vertical: 10.0),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Text(
      //               "Late Punch Documents",
      //               style: const TextStyle(
      //                 fontSize: 20,
      //                 fontWeight: FontWeight.bold,
      //                 color: Color(0xffb004368),
      //               ),
      //             ),
      //             SizedBox(
      //               height: MediaQuery.of(context).size.height / 5.5,
      //               child: ListView.builder(
      //                 itemCount: _selectLatePunchDocuments.length,
      //                 itemBuilder: (context, index) {
      //                   final document = _selectLatePunchDocuments[index];
      //                   return Container(
      //                     decoration: BoxDecoration(
      //                       border: Border(
      //                         bottom: BorderSide(
      //                           color: Theme.of(context).primaryColor.withOpacity(0.2),
      //                           width: 2.0,
      //                         ),
      //                       ),
      //                     ),
      //                     child: ListTile(
      //                       leading: Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor),
      //                       title: Text('Late Punch Document ${index + 1}: ${document['date']}'),
      //                       subtitle: Column(
      //                         crossAxisAlignment: CrossAxisAlignment.start,
      //                         children: [
      //                           Text('${AppLocalizations.of(context)!.cutSalary}: '
      //                               '${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}'),
      //                           Text('Time: ${document['startTime']} - ${document['endTime']}'),
      //                         ],
      //                       ),
      //                       trailing: IconButton(
      //                         icon: Icon(Icons.delete, color: Theme.of(context).primaryColor.withOpacity(0.8)),
      //                         onPressed: () async {
      //                           await databaseHelper.deleteLatePunchDocumentByDate(document['date'],
      //                               macId: FaceLocalData.adminMacId);
      //                           setState(() {
      //                             // _loadLatePunchDocuments();
      //                           });
      //                         },
      //                       ),
      //                     ),
      //                   );
      //                 },
      //               ),
      //             ),
      //           ],
      //         ),
      //       )
      //     else
      //       Center(
      //         child: Text(
      //           "No Late Punch Documents",
      //           style: normalTextStyle(color: DColors.textPrimary),
      //         ),
      //       ),
      //
      //     // Late Punch Details Section
      //     // Collapsible Late Punch Details Section using ExpansionTile
      //     Padding(
      //       padding: const EdgeInsets.symmetric(vertical: 10.0),
      //       child: ExpansionTile(
      //         title: Text(
      //           "Late Punch Details",
      //           style: headingTextStyle(),
      //         ),
      //         // leading: Icon(Icons.access_time, size: 20.sp),
      //         initiallyExpanded: false, // Set to true if you want it expanded by default
      //         childrenPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      //         tilePadding: EdgeInsets.zero,
      //         children: [
      //           Align(
      //             alignment: Alignment.centerLeft,
      //             child: Text.rich(
      //               TextSpan(
      //                 text: '• You can upload late punch documents with start and end time\n\n',
      //                 children: [
      //                   TextSpan(
      //                     text: "Example: ",
      //                     style: const TextStyle(fontWeight: FontWeight.bold),
      //                   ),
      //                   TextSpan(
      //                     text: "If someone was late to the institution, you can specify the exact time period and upload documentation.",
      //                   ),
      //                 ],
      //                 style: TextStyle(fontSize: 14.sp),
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     // PrimaryButton(
      //     //     height: DSizes.buttonHeight,
      //     //     onPressed: _saveLatePunchDocument,
      //     //     tittleText: Text("Save Late Punch Document")),
      //     PrimaryButton(
      //         height: DSizes.buttonHeight,
      //         onPressed: _saveDocument,
      //         tittleText: Text(AppLocalizations.of(context)!.save)),
      //
      //     SizedBox(height: DSizes.spaceBtwItems),
      //     SizedBox(height: DSizes.spaceBtwItems*2),
      //
      //   ],
      // );
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Tab Bar
          DefaultTabController(
            length: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabBar(
                  tabs: [
                    Tab(text: "${AppLocalizations.of(context)!.missPucnhDocuments}"),
                    Tab(text: "${AppLocalizations.of(context)!.latePunchDocuments}"),
                  ],
                  labelStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                  unselectedLabelStyle: TextStyle(fontSize: 14.sp),
                  indicatorColor: Theme.of(context).primaryColor,
                  labelColor: Theme.of(context).primaryColor,
                  unselectedLabelColor: Colors.grey,
                ),
                SizedBox(height: 10.h),

                // Tab Bar View
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8, // Adjust height as needed
                  child: TabBarView(
                    children: [
                      // Tab 1: Missed Punch Documents
                      SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Rule Title
                            Text("${AppLocalizations.of(context)!.missPucnhDocuments}", style: headingTextStyle()),
                            SizedBox(
                              height: 10.h,
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: Icon(
                                  Icons.calendar_month,
                                  size: 20.sp,
                                ),
                                title: Text(AppLocalizations.of(context)!.selectDate,
                                    style: normalTextStyle(
                                      color: DColors.textPrimary,
                                    )),
                                trailing: GestureDetector(
                                  onTap: () async {
                                    await _showMonthYearPickerDialog(context, setState);
                                  },
                                  child: SizedBox(
                                    width: 150.w, // Adjust width as needed
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end, // Align to the right
                                      children: [
                                        Text(
                                          selectDate == null
                                              ? AppLocalizations.of(context)!.selectDate
                                              : DateFormat('yyyy-MM-dd').format(selectDate!),
                                          style: TextStyle(fontSize: 14.sp, color: Colors.black),
                                        ),
                                        const Icon(Icons.keyboard_arrow_right_outlined),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.cutSalary,
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  Row(
                                    children: [
                                      Radio<bool>(
                                        value: true,
                                        groupValue: cutSalary,
                                        onChanged: (value) {
                                          setState(() {
                                            cutSalary = value!;
                                            cutsalaryValueChange.value = value.toString(); // Update value notifier
                                          });
                                        },
                                      ),
                                      Text(AppLocalizations.of(context)!.yes,
                                          style: normalTextStyle(
                                            color: DColors.textPrimary,
                                          )),
                                      SizedBox(width: 20.w),
                                      Radio<bool>(
                                        value: false,
                                        groupValue: cutSalary,
                                        onChanged: (value) {
                                          setState(() {
                                            cutSalary = value!;
                                            cutsalaryValueChange.value = value.toString(); // Update value notifier
                                          });
                                        },
                                      ),
                                      Text(AppLocalizations.of(context)!.no,
                                          style: normalTextStyle(
                                            color: DColors.textPrimary,
                                          )),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Divider(color: Colors.grey.shade200, thickness: 1),
                            SizedBox(height: 10.h),

                            if(!_isUploading) Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.selectImage,
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  Row(
                                    children: [
                                      if (selectedImagelink.isNotEmpty) // Show image if available
                                        InkWell(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) {
                                                return Dialog(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(12),
                                                    child: Image.network(
                                                      selectedImagelink,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                          child: Container(
                                            width: 50.w,
                                            height: 50.h,
                                            margin: EdgeInsets.only(right: 12.w),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(8.r),
                                              image: DecorationImage(
                                                image: NetworkImage(selectedImagelink),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ),
                                      IconButton(
                                        onPressed: _pickImage,
                                        icon: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.upload_file_outlined),
                                            Text(
                                              AppLocalizations.of(context)!.signature,
                                              style: TextStyle(fontSize: 14.sp), // Adjust font size if needed
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if(_isUploading)
                              Center(
                                child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
                                    child: CircularProgressIndicator(color: DColors.primary,)),
                              ),

                            // Divider(color: Colors.grey.shade200, thickness: 1),
                            SizedBox(height: 10.h),

                            if (_selectMissPunchDocuments.isNotEmpty)
                              Padding(
                                padding: REdgeInsets.symmetric(vertical: 10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.document,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xffb004368),
                                      ),
                                    ),
                                    SizedBox(
                                      height: MediaQuery.of(context).size.height / 5.5,
                                      child: ListView.builder(
                                        itemCount: _selectMissPunchDocuments.length,
                                        itemBuilder: (context, index) {
                                          final document = _selectMissPunchDocuments[index];
                                          print("docuement: $document");
                                          return Container(
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: Theme.of(context).primaryColor.withOpacity(0.2),
                                                  width: 2.0,
                                                ),
                                              ),
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) {
                                                    return Dialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(16.0),
                                                        child: SingleChildScrollView(
                                                          child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              // Title
                                                              Text(
                                                                "${AppLocalizations.of(context)!.documentDetails}",
                                                                style: TextStyle(
                                                                  fontSize: 18,
                                                                  fontWeight: FontWeight.bold,
                                                                  color: Theme.of(context).primaryColor,
                                                                ),
                                                              ),
                                                              SizedBox(height: 12),

                                                              // Date
                                                              Text("${AppLocalizations.of(context)!.date}: ${document['date']}"),
                                                              SizedBox(height: 8),

                                                              // Description (if you have one in your map)
                                                              if (document['description'] != null)
                                                                Text("${AppLocalizations.of(context)!.description}: ${document['description']}"),
                                                              if (document['description'] != null) SizedBox(height: 8),

                                                              // Cut Salary
                                                              Text(
                                                                "${AppLocalizations.of(context)!.cutSalary}: ${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}",
                                                              ),
                                                              SizedBox(height: 12),

                                                              // Image (if you have stored it as file path)
                                                              if (document['image_path'] != null)
                                                                SizedBox(
                                                                  height: 200.h, // fixed preview height
                                                                  width: double.infinity,
                                                                  child: ClipRRect(
                                                                    borderRadius: BorderRadius.circular(8),
                                                                    child: Image.network(
                                                                      document['image_path'],
                                                                      fit: BoxFit.cover, // fills the space better
                                                                    ),
                                                                  ),
                                                                ),

                                                              SizedBox(height: 16),

                                                              // Close button
                                                              Align(
                                                                alignment: Alignment.centerRight,
                                                                child: TextButton(
                                                                  onPressed: () => Navigator.pop(context),
                                                                  child: Text("${AppLocalizations.of(context)!.close}"),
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
                                              child: ListTile(
                                                leading:
                                                Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor),
                                                title: Text(
                                                    '${AppLocalizations.of(context)!.document} ${index + 1}: ${document['date']}'),
                                                subtitle: Text('${AppLocalizations.of(context)!.cutSalary} : '
                                                    '${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}'),
                                                trailing: IconButton(
                                                  icon: Icon(Icons.delete,
                                                      color: Theme.of(context).primaryColor.withOpacity(0.8)),
                                                  onPressed: () async {
                                                    await databaseHelper.deletePunchDocumentByDate(document['date'],
                                                        macId: FaceLocalData.adminMacId);
                                                    setState(() {
                                                      _loadDocuments();
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Center(
                                child: Text(
                                  AppLocalizations.of(context)!.noDocument,
                                  style: normalTextStyle(color: DColors.textPrimary),
                                ),
                              ),

                            // Details Section
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5.0),
                              child: ExpansionTile(
                                title: Text(
                                  AppLocalizations.of(context)!.details,
                                  style: headingTextStyle(),
                                ),
                                // leading: Icon(Icons.info_outline, size: 20.sp,),
                                initiallyExpanded: false,
                                // Set to true if you want it expanded by default
                                childrenPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                tilePadding: EdgeInsets.zero,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text.rich(
                                      TextSpan(
                                        text: '• ${AppLocalizations.of(context)!.youCanUpload}\n\n',
                                        children: [
                                          TextSpan(
                                            text: AppLocalizations.of(context)!.example,
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(
                                            text: AppLocalizations.of(context)!.ifSomeoneCameToTheInstitution,
                                          ),
                                        ],
                                        style: TextStyle(fontSize: 14.sp),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: DSizes.spaceBtwItems),

                            PrimaryButton(
                                height: DSizes.buttonHeight,
                                onPressed: _saveDocument,
                                tittleText: Text(AppLocalizations.of(context)!.save)),
                            SizedBox(
                              height: 30,
                            ),
                          ],
                        ),
                      ),

                      // Tab 2: Late Punch Documents
                      SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${AppLocalizations.of(context)!.latePunchDocuments}", style: headingTextStyle()),
                            SizedBox(height: 5.h),

                            // Date Selection for Late Punch
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: Icon(
                                  Icons.calendar_month,
                                  size: 20.sp,
                                ),
                                title: Text(AppLocalizations.of(context)!.selectDate,
                                    style: normalTextStyle(
                                      color: DColors.textPrimary,
                                    )),
                                trailing: GestureDetector(
                                  onTap: () async {
                                    await _showLatePunchDatePicker(context, setState);
                                  },
                                  child: SizedBox(
                                    width: 150.w,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          latePunchSelectDate == null
                                              ? AppLocalizations.of(context)!.selectDate
                                              : DateFormat('yyyy-MM-dd').format(latePunchSelectDate!),
                                          style: TextStyle(fontSize: 14.sp, color: Colors.black),
                                        ),
                                        const Icon(Icons.keyboard_arrow_right_outlined),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            // Start Time Picker
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${AppLocalizations.of(context)!.startTime}",
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      await _showStartTimePicker(context, setState);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey.shade400),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.access_time, size: 18.sp),
                                          SizedBox(width: 8.w),
                                          Text(
                                            latePunchStartTime == null
                                                ? "${AppLocalizations.of(context)!.selectTime}"
                                                : latePunchStartTime!.format(context),
                                            style: TextStyle(fontSize: 14.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // End Time Picker
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${AppLocalizations.of(context)!.endTime}",
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      await _showEndTimePicker(context, setState);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey.shade400),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.access_time, size: 18.sp),
                                          SizedBox(width: 8.w),
                                          Text(
                                            latePunchEndTime == null
                                                ? "${AppLocalizations.of(context)!.selectTime}"
                                                : latePunchEndTime!.format(context),
                                            style: TextStyle(fontSize: 14.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider(color: Colors.grey.shade200, thickness: 1),
                            SizedBox(height: 10.h),

                            // Cut Salary Option for Late Punch
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.cutSalary,
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  Row(
                                    children: [
                                      Radio<bool>(
                                        value: true,
                                        groupValue: latePunchCutSalary,
                                        onChanged: (value) {
                                          setState(() {
                                            latePunchCutSalary = value!;
                                          });
                                        },
                                      ),
                                      Text(AppLocalizations.of(context)!.yes,
                                          style: normalTextStyle(
                                            color: DColors.textPrimary,
                                          )),
                                      SizedBox(width: 20.w),
                                      Radio<bool>(
                                        value: false,
                                        groupValue: latePunchCutSalary,
                                        onChanged: (value) {
                                          setState(() {
                                            latePunchCutSalary = value!;
                                          });
                                        },
                                      ),
                                      Text(AppLocalizations.of(context)!.no,
                                          style: normalTextStyle(
                                            color: DColors.textPrimary,
                                          )),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Divider(color: Colors.grey.shade200, thickness: 1),
                            SizedBox(height: 10.h),

                            // Image Selection OR Description for Late Punch
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Image Selection Section
                                  if(!_isUploading)Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.selectImage,
                                        style:
                                        dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                      ),
                                      Row(
                                        children: [
                                          if (latePunchImageLink.isNotEmpty) // Show image if available
                                            InkWell(
                                              onTap: (){
                                                showDialog(
                                                  context: context,
                                                  builder: (context) {
                                                    return Dialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(12),
                                                        child: Image.network(
                                                          latePunchImageLink,
                                                          fit: BoxFit.contain,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                              child: Container(
                                                width: 50.w,
                                                height: 50.h,
                                                margin: EdgeInsets.only(right: 12.w),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8.r),
                                                  image: DecorationImage(
                                                    image: NetworkImage(latePunchImageLink),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          IconButton(
                                            onPressed: _pickLatePunchImage,
                                            icon: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.upload_file_outlined),
                                                Text(
                                                  AppLocalizations.of(context)!.signature,
                                                  style: TextStyle(fontSize: 14.sp),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (_isUploading)
                                    Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
                                        child: CircularProgressIndicator(
                                          color: DColors.primary,
                                        ),
                                      ),
                                    ),

                                  // OR Divider
                                  SizedBox(height: 16.h),
                                  Row(
                                    children: [
                                      Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                                        child: Text(
                                          "${AppLocalizations.of(context)!.or}",
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                      Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
                                    ],
                                  ),
                                  SizedBox(height: 16.h),

                                  // Description Section
                                  Text(
                                    "${AppLocalizations.of(context)!.writeDescription}",
                                    style: dTexts.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                  ),
                                  SizedBox(height: 8.h),
                                  Container(
                                    decoration: BoxDecoration(
                                      // border: Border.all(color: Colors.grey.shade400),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: TextField(
                                      controller: latePunchDescriptionController,
                                      maxLines: 3,
                                      maxLength: 200,
                                      // Optional character limit
                                      decoration: InputDecoration(
                                        hintText: "${AppLocalizations.of(context)!.enterDescriptionForLatePunch}",
                                        hintStyle: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.all(12.w),
                                        counterText: "", // Hide character counter if you don't want it
                                      ),
                                      style: TextStyle(fontSize: 14.sp),
                                      onChanged: (value) {
                                        // Optional: Clear image if user starts typing description
                                        if (value.isNotEmpty && latePunchImageLink.isNotEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: Text("${AppLocalizations.of(context)!.chooseOneOption}"),
                                              content: Text(
                                                  "${AppLocalizations.of(context)!.youCanEitherUploadImageOrDescription}?"),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context),
                                                  child: Text("${AppLocalizations.of(context)!.cancel}"),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      latePunchImageLink = "";
                                                    });
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text("${AppLocalizations.of(context)!.keepDescription}"),
                                                ),
                                              ],
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider(color: Colors.grey.shade200, thickness: 1),
                            SizedBox(height: 10.h),

                            // Late Punch Documents Display
                            if (_selectLatePunchDocuments.isNotEmpty)
                              Padding(
                                padding: REdgeInsets.symmetric(vertical: 10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${AppLocalizations.of(context)!.latePunchDocuments}",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xffb004368),
                                      ),
                                    ),
                                    SizedBox(
                                      height: MediaQuery.of(context).size.height / 5.5,
                                      child: ListView.builder(
                                        itemCount: _selectLatePunchDocuments.length,
                                        itemBuilder: (context, index) {
                                          final document = _selectLatePunchDocuments[index];
                                          print('late punch document: $document');
                                          return Container(
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: Theme.of(context).primaryColor.withOpacity(0.2),
                                                  width: 2.0,
                                                ),
                                              ),
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) {
                                                    return Dialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(16.0),
                                                        child: SingleChildScrollView(
                                                          child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              // Title
                                                              Text(
                                                                "${AppLocalizations.of(context)!.documentDetails}",
                                                                style: TextStyle(
                                                                  fontSize: 18,
                                                                  fontWeight: FontWeight.bold,
                                                                  color: Theme.of(context).primaryColor,
                                                                ),
                                                              ),
                                                              SizedBox(height: 12),

                                                              // Date
                                                              Text("${AppLocalizations.of(context)!.date}: ${document['date']}"),
                                                              SizedBox(height: 8),

                                                              // Description (if you have one in your map)
                                                              if (document['description'] != null)
                                                                Text("${AppLocalizations.of(context)!.description}: ${document['description']}"),
                                                              if (document['description'] != null) SizedBox(height: 8),

                                                              // Cut Salary
                                                              Text(
                                                                "${AppLocalizations.of(context)!.cutSalary}: ${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}",
                                                              ),

                                                              if (document['startTime'] != null) ...[
                                                                Text(
                                                                  "${AppLocalizations.of(context)!.startTime} : ${document['startTime']}\n${AppLocalizations.of(context)!.endTime} : ${document['endTime']}",
                                                                ),
                                                                SizedBox(height: 12),
                                                              ],
                                                              // Image (if you have stored it as file path)
                                                              if (document['image_path'] != null)
                                                                SizedBox(
                                                                  height: 200.h, // fixed preview height
                                                                  width: double.infinity,
                                                                  child: ClipRRect(
                                                                    borderRadius: BorderRadius.circular(8),
                                                                    child: Image.network(
                                                                      document['image_path'],
                                                                      fit: BoxFit.cover, // fills the space better
                                                                    ),
                                                                  ),
                                                                ),

                                                              SizedBox(height: 16),

                                                              // Close button
                                                              Align(
                                                                alignment: Alignment.centerRight,
                                                                child: TextButton(
                                                                  onPressed: () => Navigator.pop(context),
                                                                  child: Text("${AppLocalizations.of(context)!.close}"),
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
                                              child: ListTile(
                                                leading:
                                                Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor),
                                                title: Text(document['date'].toString().split('T').first),
                                                subtitle: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text('${AppLocalizations.of(context)!.cutSalary}: '
                                                        '${document['CutSalary'] == "Yes" ? AppLocalizations.of(context)!.yes : AppLocalizations.of(context)!.no}'),
                                                    if (document['startTime'] != null)
                                                      Text('Time: ${document['startTime']} - ${document['endTime']}'),
                                                    if (document['startTime'] == null) Text('Time: Full day'),
                                                    if (document['description'] != null)
                                                      Text('Description: ${document['description']}'),
                                                  ],
                                                ),
                                                trailing: IconButton(
                                                  icon: Icon(Icons.delete,
                                                      color: Theme.of(context).primaryColor.withOpacity(0.8)),
                                                  onPressed: () async {
                                                    await databaseHelper.deleteLatePunchDocumentByDate(document['date'],
                                                        macId: FaceLocalData.adminMacId);
                                                    setState(() {
                                                      _loadLatePunchDocuments();
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Center(
                                child: Text(
                                  "${AppLocalizations.of(context)!.noLatePunchDocument}",
                                  style: normalTextStyle(color: DColors.textPrimary),
                                ),
                              ),

                            // Late Punch Details Section
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10.0),
                              child: ExpansionTile(
                                title: Text(
                                  "${AppLocalizations.of(context)!.latePunchDetails}",
                                  style: headingTextStyle(),
                                ),
                                // leading: Icon(Icons.access_time, size: 20.sp),
                                initiallyExpanded: false,
                                // Set to true if you want it expanded by default
                                childrenPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                tilePadding: EdgeInsets.zero,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text.rich(
                                      TextSpan(
                                        text: '• ${AppLocalizations.of(context)!.youCanUpload}\n\n',
                                        children: [
                                          TextSpan(
                                            text: "${AppLocalizations.of(context)!.example}: ",
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(
                                            text:
                                            "${AppLocalizations.of(context)!.ifSomeoneWasLate}.",
                                          ),
                                        ],
                                        style: TextStyle(fontSize: 14.sp),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: DSizes.spaceBtwItems),
                            PrimaryButton(
                                height: DSizes.buttonHeight,
                                onPressed: _saveLatePunchDocument,
                                tittleText: Text("${AppLocalizations.of(context)!.save}")),

                            SizedBox(height: DSizes.spaceBtwItems),
                            SizedBox(height: DSizes.spaceBtwItems),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: DSizes.spaceBtwItems * 2),
        ],
      );
    } else if (widget.ruleId == 12) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rule,
            style: headingTextStyle(),
          ),
          // SizedBox(
          //   height: 400.h,
          //   child: CalendarCarousel<Event>(
          //     onDayPressed: _onReplaceDayPressed,
          //     todayBorderColor: Colors.transparent, // Remove today's border color
          //     todayButtonColor: Colors.transparent, // Remove today's button color
          //     locale: LocalData.languageCode,
          //     /*minSelectedDate: DateTime(DateTime.now().year, DateTime.now().month, 1),
          //     maxSelectedDate: DateTime(DateTime.now().year, DateTime.now().month + 1, 0),*/
          //     iconColor: DColors.primary,
          //     todayTextStyle: const TextStyle(color: Colors.black), // Customize today's text style
          //     markedDatesMap: EventList<Event>(
          //       events: {
          //         for (var date in _selectReplaceDays)
          //           date: [
          //             Event(
          //               date: date,
          //               title: 'As a Replace Day',
          //               dot: const Icon(Icons.circle, size: 5.0, color: DColors.primary),
          //             ),
          //           ]
          //       },
          //     ),
          //     markedDateShowIcon: true,
          //     markedDateIconBuilder: (event) {
          //       return Container(
          //         decoration: const BoxDecoration(
          //           shape: BoxShape.circle,
          //           color: DColors.primary,
          //         ),
          //         child: Center(
          //           child: Text(
          //             event.date.day.toString(),
          //             style: const TextStyle(color: Colors.white),
          //           ),
          //         ),
          //       );
          //     },
          //     weekdayTextStyle: const TextStyle(color: DColors.primary),
          //     weekendTextStyle: const TextStyle(color: Colors.black),
          //   ),
          // ),
          SizedBox(height: 20.h),
          Container(
            child: _entries.isNotEmpty
                ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns:  [
                  DataColumn(label: Text('${AppLocalizations.of(context)!.no}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  DataColumn(label: Text('${AppLocalizations.of(context)!.date}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  DataColumn(label: Text('${AppLocalizations.of(context)!.selectDate}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                ],
                rows: List<DataRow>.generate(
                  _entries.length,
                      (index) {
                    final originalDate = _entries[index].key;

                    return DataRow(
                      selected: _isSelected[index],
                      onSelectChanged: (bool? selected) async {
                        if (index < _selectedDates.length && _selectedDates[index] != null) {
                          DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}.');
                          return;
                        }
                        if (selected ?? false) {
                          final shouldProceed = await _showWarningDialog(context);
                          if (shouldProceed ?? false) {
                            setState(() => _isSelected[index] = true);
                          } else {
                            setState(() => _isSelected[index] = false);
                          }
                        } else {
                          setState(() => _isSelected[index] = false);
                        }
                      },
                      cells: [
                        DataCell(Text((index + 1).toString())),
                        DataCell(Text(_ddmmyyyy(originalDate))),
                        DataCell(
                          GestureDetector(
                            onTap: () async {
                              if (_selectedDates[index] != null) {
                                DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}');
                                return;
                              }
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDates[index] ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (picked != null && picked != _selectedDates[index]) {
                                setState(() {
                                  _isSelected[index] = true;
                                  _selectedDates[index] = picked;
                                  _selectReplaceDays[originalDate] = picked;
                                  _entries[index] = MapEntry(originalDate, picked);
                                });
                                _saveGeneralFromOnReplaceDay(originalDate, picked);
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  _selectedDates[index] != null
                                      ? _ddmmyyyy(_selectedDates[index]!)
                                      : '${AppLocalizations.of(context)!.selectDate}',
                                  style: TextStyle(
                                    color: _selectedDates[index] != null ? Colors.black : Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.calendar_today, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            )
                : Text(
              AppLocalizations.of(context)!.youDontHaveAnyReplacementDays,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),


          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.date,
            style: headingTextStyle(),
          ),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.hereYourReplacementDates}'
                  '\n',
              style: TextStyle(fontSize: 14.sp),
            ),
          ),

          SizedBox(height: DSizes.spaceBtwItems),
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                _saveRule();
              },
              tittleText: Text(AppLocalizations.of(context)!.save))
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
                _saveRule(p1: workingDaysController.text, p2: leaveDaysController.text);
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.penaltyPerOccurrence,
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                  text: ' ${AppLocalizations.of(context)!.ifAnEmployeeMonthlySalary}'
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.penaltyPerOccurrence,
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                  text: '${AppLocalizations.of(context)!.ifEarlyDepartureDeduction}'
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
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.lateHalfDayCostFull,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
          ),
          SizedBox(height: 20.h),
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.ifHeComesBeforeHalfDay}'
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
                        borderRadius: BorderRadius.all(Radius.circular(10)), // Add border radius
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.deductHourlyRateForEach}'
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.totalLatenessMinute,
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.implementNoTolerancePolicy}'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '${AppLocalizations.of(context)!.ifAnEmployeeExceedsTotal}'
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
                _saveRule(p1: graceHourController.text, p2: fixedPenaltyController.text);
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.dayShiftDeduction,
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.nightShiftDeduction,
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          SizedBox(height: 10.h),
          Text.rich(
            TextSpan(
              text: '\n\n• ${AppLocalizations.of(context)!.applyDifferentLateness}\n'
                  '\n• ',
              children: <TextSpan>[
                TextSpan(
                  text: AppLocalizations.of(context)!.example,
                  style: TextStyle(fontSize: 14.sp),
                ),
                TextSpan(
                  text: '${AppLocalizations.of(context)!.ifEmployeeMonthlySalaryIs2000}\n'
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
                _saveRule(p1: dayShiftController.text, p2: nightShiftController.text);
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.enterPerOccurrenceAmount,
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.enterHowMManyTimeAcceptable,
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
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
                _saveRule(p1: costPerMissedPunch.text, p2: missAcceptableTime.text);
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
          Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: '\n• ${AppLocalizations.of(context)!.ifYouComeAndSelectYes} \n'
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
    } else if (widget.ruleId == 24) {
      // Updated content widget
      // Updated content widget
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
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    SizedBox(width: 10.w),
                    Text("${AppLocalizations.of(context)!.days}", style: TextStyle(fontSize: 14.sp)),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                flex: 2,
                // width: MediaQuery.of(context).size.width / 2.3,
                child: TextFormField(
                  controller: _totalLeaveController,
                  style: TextStyle(fontSize: 14.sp),
                  onChanged: _onTotalLeaveChanged,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "${AppLocalizations.of(context)!.totalLeaves}",
                    labelStyle: TextStyle(fontSize: 14.sp, color: DColors.primary), // unfocused
                    floatingLabelStyle: TextStyle(fontSize: 14.sp, color: DColors.fBlack), // focused/floating
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                  ),
                ),

              ),
              SizedBox(width: 15.w),
            ],
          ),

          SizedBox(height: 20.h),

          // Leave Categories Section
          Text("${AppLocalizations.of(context)!.leaveCategory}", style: headingTextStyle()),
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
                        getLeaveCategory(context,category),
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
              text: AppLocalizations.of(context)!.leaveDetails,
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
      //               SizedBox(
      //                 width: 45.w,
      //               ),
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
      //             keyboardType: TextInputType.numberWithOptions(decimal: true),
      //             onChanged: (value) {
      //               _totalLeaveController.text = value;
      //             },
      //             decoration: InputDecoration(
      //               labelText: "Total leaves",
      //               border: const OutlineInputBorder(),
      //               floatingLabelBehavior: FloatingLabelBehavior.never,
      //               labelStyle: TextStyle(fontSize: 14.sp),
      //               contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
      //             ),
      //           ),
      //         ),
      //       ],
      //     ),
      //     SizedBox(
      //       height: 10.h,
      //     ),
      //     Text(AppLocalizations.of(context)!.details, style: headingTextStyle()),
      //     const SizedBox(height: 10),
      //     Text.rich(
      //       TextSpan(
      //         text:
      //             "Total leave count means all the days you can take off in a year. \nIt includes vacation days, public holidays, sick leave, and other special leaves. The exact number depends on your country’s laws and your company’s rules.",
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
          child: Text(AppLocalizations.of(context)!.thisRuleHasNotYetBeenConfirmedSoItWillNotBeEnforced,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: DColors.primary,
              )),
        ),
      );
    }

    return SafeArea(
      child: GestureDetector(
        onTap: ()=>FocusScope.of(context).unfocus(),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.rulesDetails,
              style: TextStyle(
                fontSize: 16.sp,
                color: DColors.black.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(
                  Icons.help_outline,
                  color: Colors.black,
                  size: 20.h,
                ),
                onPressed: () async {
                  try {
                    switch (widget.ruleId) {
                      case 0:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule1GuidePage()));
                        break;
                      case 1:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule2GuidePage()));

                        break;
                      case 2:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule3GuidePage()));

                        // await taskForRule2(context);
                        break;
                      case 3:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule4GuidePage()));

                        // await taskForRule3(context);
                        break;
                      case 4:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule5GuidePage()));

                        // await taskForRule4(context);
                        break;
                      case 5:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule6GuidePage()));

                        // await taskForRule5(context);
                        break;
                      case 6:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule7GuidePage()));

                        // await taskForRule6(context);
                        break;
                      case 7:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule8GuidePage()));

                        // await taskForRule7(context);
                        break;
                      case 8:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule9GuidePage()));

                        // await taskForRule8(context);
                        break;
                      case 9:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule10GuidePage()));

                        // await taskForRule9(context);
                        break;
                      case 10:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule11GuidePage()));

                        // Your original download task
                        //   await downloadAndShareXlfileForLeaves(context);
                        break;
                      case 11:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>PunchDocumentsGuidePage()));

                        // await taskForRule11(context);
                        break;
                      case 12:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>ReplacementDaysGuidePage()));

                        // await taskForRule12(context);
                        break;
                      case 13:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule14GuidePage()));

                        // await taskForRule13(context);
                        break;
                      case 14:

                      // await taskForRule14(context);
                        break;
                      case 15:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule16GuidePage()));

                        // await taskForRule15(context);
                        break;
                      case 16:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule17GuidePage()));


                        // await taskForRule16(context);
                        break;
                      case 17:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule18GuidePage()));

                        // await taskForRule17(context);
                        break;
                      case 18:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule19GuidePage()));

                        // await taskForRule18(context);
                        break;
                      case 19:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule20GuidePage()));

                        // await taskForRule19(context);
                        break;
                      case 20:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule21GuidePage()));

                        // await taskForRule20(context);
                        break;
                      case 21:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule22GuidePage()));

                        // await taskForRule21(context);
                        break;
                      case 22:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule23GuidePage()));

                        // await taskForRule22(context);
                        break;
                      case 23:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule24GuidePage()));

                        // await taskForRule23(context);
                        break;
                      case 24:
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Rule25GuidePage()));

                        // await taskForRule24(context);
                        break;
                      default:
                        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
                    }

                    // DSnackBar.successSnackBar(title: "Action completed successfully");
                  } catch (e) {
                    DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
                  }
                },
              ),
              SizedBox(width: 10,),
            ],

          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: REdgeInsets.all(16.0),
              child: content,
            ),
          ),
          bottomNavigationBar: (widget.ruleId == 0)
              ? Padding(
            padding: const EdgeInsets.all(8.0),
            child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                // Encode working time slots
                String workingJson = jsonEncode(
                  workingTimeSlots
                      .map((s) => {
                    "start": _formatTimeOfDay(s['start']!),
                    "end": _formatTimeOfDay(s['end']!)
                  })
                      .toList(),
                );

                // Encode overtime slots
                String overtimeJson = jsonEncode(
                  overtimeSlots
                      .map((s) => {
                    "start": _formatTimeOfDay(s['start']!),
                    "end": _formatTimeOfDay(s['end']!)
                  })
                      .toList(),
                );

                // Save rule for normal/special types
                if (_selectedType == 'normal') {
                  _saveRule(
                    p1: workingJson,
                    p2: overtimeJson,
                    p3: _selectedType,
                  );
                } else if (_selectedType == 'special') {
                  _saveRule(
                    p1: "[]",
                    p2: "[]",
                    p3: _selectedType,
                  );
                }
              },
              tittleText: Text(AppLocalizations.of(context)!.save),
            ),
          )
              : (widget.ruleId == 24)
              ? Padding(
            padding: const EdgeInsets.all(8.0),
            child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                // Collect category data
                Map<String, int> categoryData = {};
                for (var category in leaveCategories) {
                  final value = categoryControllers?[category]!.text;
                  categoryData[category] =
                  value!.isEmpty ? 0 : (int.tryParse(value) ?? 0);
                }

                _saveRule(
                  p1: _totalLeaveController.text,
                  p2: jsonEncode(categoryData),
                );
              },
              tittleText: Text(AppLocalizations.of(context)!.save),
            ),
          )
              : null,

        ),
      ),
    );
  }

  void _showWorkTimeDialog(BuildContext context, String listType, int index, {bool? fromScreen}) {
    // Decide which list to use
    final slotList = listType == "work"
        ? fromScreen == null
        ? workingTimeSlots
        : updateWorkingTimeSlots
        : fromScreen == null
        ? overtimeSlots
        : updateOvertimeSlots;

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
                initialTime: type == 'Start' ? selectedStartTime : selectedEndTime,
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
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
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
                      onTap: () => _showTimePicker('Start'),
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.endTime, style: Theme.of(context).textTheme.bodyLarge),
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
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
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

  // void _showWorkTimeDialog(BuildContext context, String workTimeType) {
  //   TimeOfDay selectedStartTime;
  //   TimeOfDay selectedEndTime;
  //
  //   switch (workTimeType) {
  //     case 'AM':
  //       selectedStartTime = selectedAMStartTime;
  //       selectedEndTime = selectedAMEndTime;
  //       break;
  //     case 'PM':
  //       selectedStartTime = selectedPMStartTime;
  //       selectedEndTime = selectedPMEndTime;
  //       break;
  //     case 'Over':
  //       selectedStartTime = selectedOverStartTime;
  //       selectedEndTime = selectedOverEndTime;
  //       break;
  //     default:
  //       selectedStartTime =
  //           const TimeOfDay(hour: 0, minute: 0); // Default value
  //       selectedEndTime = const TimeOfDay(hour: 0, minute: 0); // Default value
  //       break;
  //   }
  //
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return StatefulBuilder(
  //         builder: (BuildContext context, StateSetter setState) {
  //           Future<void> _showTimePicker(String type) async {
  //             final TimeOfDay? pickedTime = await showTimePicker(
  //               context: context,
  //               initialTime:
  //                   type == 'Start' ? selectedStartTime : selectedEndTime,
  //               builder: (context, child) {
  //                 return MediaQuery(
  //                   data: MediaQuery.of(context)
  //                       .copyWith(alwaysUse24HourFormat: true),
  //                   child: child ?? Container(),
  //                 );
  //               },
  //             );
  //             if (pickedTime != null) {
  //               setState(() {
  //                 if (type == 'Start') {
  //                   selectedStartTime = pickedTime;
  //                 } else if (type == 'End') {
  //                   selectedEndTime = pickedTime;
  //                 }
  //               });
  //             }
  //           }
  //
  //           return AlertDialog(
  //             title: Center(
  //               child: Text(
  //                 AppLocalizations.of(context)!.selectWorkTime,
  //                 style: Theme.of(context).textTheme.titleSmall,
  //               ),
  //             ),
  //             content: SizedBox(
  //               width: 350.w,
  //               height: 100.h,
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   ListTile(
  //                     title: Text(
  //                       AppLocalizations.of(context)!.startTime,
  //                       style: Theme.of(context).textTheme.bodyLarge,
  //                     ),
  //                     trailing: Container(
  //                       width: 80.w, // Set a fixed width
  //                       padding:
  //                           EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  //                       //padding:  EdgeInsets.symmetric(horizontal: 35,vertical: 8),
  //                       decoration: BoxDecoration(
  //                         borderRadius: BorderRadius.circular(4),
  //                         border: Border.all(color: DColors.primary),
  //                       ),
  //                       child: Text(
  //                         _formatTimeOfDay(selectedStartTime),
  //                         textAlign: TextAlign.center,
  //                         style: const TextStyle(
  //                             fontWeight: FontWeight.w600, fontSize: 16),
  //                       ),
  //                     ),
  //                     onTap: () {
  //                       _showTimePicker('Start');
  //                     },
  //                   ),
  //                   ListTile(
  //                     title: Text(AppLocalizations.of(context)!.endTime,
  //                         style: Theme.of(context).textTheme.bodyLarge),
  //                     trailing: Container(
  //                       width: 80.w, // Set a fixed width
  //                       padding:
  //                           EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  //                       //padding:  EdgeInsets.symmetric(horizontal: 35,vertical: 8),
  //                       decoration: BoxDecoration(
  //                         borderRadius: BorderRadius.circular(4),
  //                         border: Border.all(color: DColors.primary),
  //                       ),
  //                       child: Text(
  //                         _formatTimeOfDay(selectedEndTime),
  //                         textAlign: TextAlign.center,
  //                         style: const TextStyle(
  //                             fontWeight: FontWeight.w600, fontSize: 16),
  //                       ),
  //                     ),
  //                     onTap: () {
  //                       _showTimePicker('End');
  //                     },
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             actions: [
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 10),
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.center,
  //                   children: [
  //                     Flexible(
  //                         child: CancelButton(height: DSizes.buttonHeight)),
  //                     SizedBox(width: DSizes.spaceBtwItems),
  //                     Flexible(
  //                       child: PrimaryButton(
  //                           height: DSizes.buttonHeight,
  //                           onPressed: () {
  //                             setState(() {
  //                               switch (workTimeType) {
  //                                 case 'AM':
  //                                   selectedAMStartTime = selectedStartTime;
  //                                   selectedAMEndTime = selectedEndTime;
  //                                   break;
  //                                 case 'PM':
  //                                   selectedPMStartTime = selectedStartTime;
  //                                   selectedPMEndTime = selectedEndTime;
  //                                   break;
  //                                 case 'Over':
  //                                   selectedOverStartTime = selectedStartTime;
  //                                   selectedOverEndTime = selectedEndTime;
  //                                   break;
  //                               }
  //                             });
  //                             Navigator.of(context).pop();
  //                           },
  //                           tittleText: Text(AppLocalizations.of(context)!.oK)),
  //                     )
  //                   ],
  //                 ),
  //               )
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   ).then((_) {
  //     setState(() {});
  //   });
  // }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  Future<void> _saveSelectedDays() async {
    String selectedDays =
    daysChecked.asMap().entries.where((entry) => entry.value).map((entry) => weekdays[entry.key]).join(',');

    await _saveRule(p1: selectedDays);
  }

  Future<void> _saveDocument() async {
    print("saveDocument:Click");
    if (selectDate != null && selectedImagelink.isNotEmpty && cutSalary != null) {
      // Format the selectedDate as yyyy-MM-dd
      String formattedDate = DateFormat('yyyy-MM-dd').format(selectDate!);

      // Save the formatted date, image file path, and cutSalary
      // await databaseHelper.insertPunchDocument(
      //     widget.empId, formattedDate, selectedImagelink, cutSalary == true ? "Yes" : "No",
      //     macId: FaceLocalData.adminMacId);
      final newMap =
      {
        'id':null,
        'empId': widget.empId,
        'date': formattedDate,
        'image_path': selectedImagelink,
        'CutSalary': cutSalary == true ? "Yes" : "No",
      };

      print("making map : $newMap");
      await _saveRule(missPunchMap: newMap);


      // Show success message
      // DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.dataSavedSuccessfully);
      await _loadDocuments();


      // Reset the state
      selectDate = null;
      selectedImagelink = "";
      cutSalary = false;
      setState(() {});
    } else {
      // Show error message if any required field is missing
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseSelectADateAndImage);
    }
  }

// Save Late Punch Document Function
  Future<void> _saveLatePunchDocument() async {
    try {
      if (latePunchSelectDate == null) {
        DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.pleaseSelectADate}');
        return;
      }

      if ((latePunchStartTime != null && latePunchEndTime == null) ||
          (latePunchStartTime == null && latePunchEndTime != null)) {
        DSnackBar.informationSnackBar(
          title: "${AppLocalizations.of(context)!.pleaseSelectBothStartAndEndTime}",
        );
        return;
      }

      // Validate that end time is after start time
      if (latePunchStartTime != null) {
        final startMinutes = latePunchStartTime!.hour * 60 + latePunchStartTime!.minute;
        final endMinutes = latePunchEndTime!.hour * 60 + latePunchEndTime!.minute;

        if (endMinutes <= startMinutes) {
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
          return;
        }
      }

      if (latePunchCutSalary == null) {
        DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.pleaseSelectCurSalaryOption}');
        return;
      }

      String? description = latePunchDescriptionController.text.trim();

      if ((latePunchImageLink.isEmpty) && (description == null || description.isEmpty)) {
        DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.eitherImageOrDescription}');
        return;
      }

      // Prepare data for saving
      Map<String, dynamic> latePunchData = {
        'id' :null,
        'empId': widget.empId,
        'date': latePunchSelectDate!.toIso8601String(),
        'startTime': latePunchStartTime != null ? _formatTimeOfDay(latePunchStartTime!) : null,
        'endTime': latePunchEndTime != null ? _formatTimeOfDay(latePunchEndTime!) : null,
        'CutSalary': latePunchCutSalary! ? 'Yes' : 'No',
        'image_path': latePunchImageLink,
        'description': description ?? "",
      };
      _saveRule(latePunchMap: latePunchData);


      // DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.dataSavedSuccessfully}');

      _clearLatePunchForm();

      setState(() {
        _loadLatePunchDocuments();
      });
    } catch (e) {
      print("error saving document: $e");
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
    }
  }

// Helper function to clear the form
  Future<void> _clearLatePunchForm() async {
    setState(() {
      latePunchSelectDate = null;
      latePunchStartTime = null;
      latePunchEndTime = null;
      latePunchCutSalary = null;
      latePunchImageLink = "";
      latePunchDescriptionController.clear();
    });
  }

  Widget showMonthYearPicker(BuildContext context, DateTime tempDate, ValueChanged<DateTime> onDateChanged) {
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

  Future<void> _showMonthYearPickerDialog(BuildContext context, StateSetter setState) async {
    // Initialize temporary date with the current date or existing selectDate
    DateTime tempDate = selectDate ?? DateTime.now();

    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.0),
          topRight: Radius.circular(10.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        final appLocalizations = AppLocalizations.of(context)!;

        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close, size: 20),
                    ),
                    Text(
                      appLocalizations.selectMonth,
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectDate = tempDate;
                        });
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.done, size: 20),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: showMonthYearPicker(
                  context,
                  tempDate,
                      (DateTime newDateTime) {
                    // Update the temporary date
                    setState(() {
                      tempDate = newDateTime;
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showLatePunchDatePicker(BuildContext context, StateSetter setState) async {
    // Initialize temporary date with the current date or existing selectDate
    DateTime tempDate = latePunchSelectDate ?? DateTime.now();

    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.0),
          topRight: Radius.circular(10.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        final appLocalizations = AppLocalizations.of(context)!;

        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close, size: 20),
                    ),
                    Text(
                      appLocalizations.selectMonth,
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          latePunchSelectDate = tempDate;
                        });
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.done, size: 20),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: showMonthYearPicker(
                  context,
                  tempDate,
                      (DateTime newDateTime) {
                    // Update the temporary date
                    setState(() {
                      tempDate = newDateTime;
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Warning Dialog Function
  Future<bool?> _showWarningDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "${AppLocalizations.of(context)!.warning}",
            style: TextStyle(
              fontSize: 16.sp,
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            "${AppLocalizations.of(context)!.areYouSureCannotBeUndone}",
            style: TextStyle(fontSize: 12.sp),
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: TextStyle(fontSize: 12.sp),
              ),
              onPressed: () {
                Navigator.of(context).pop(false); // User canceled
              },
            ),
            TextButton(
              child: Text(
                "${AppLocalizations.of(context)!.confirm}",
                style: TextStyle(fontSize: 12.sp),
              ),
              onPressed: () {
                Navigator.of(context).pop(true); // User confirmed
              },
            ),
          ],
        );
      },
    );
  }

  //format
  // | Type     | Start | End   |
  // | -------- | ----- | ----- |
  // | working  | 09:00 | 12:00 |
  // | working  | 13:00 | 17:00 |
  // | overtime | 17:30 | 20:00 |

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


  String _ddmmyyyy(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _showOthersCalendarPopup(BuildContext context, int index, String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, DState) {
            // Get the appropriate leave list based on index
            List<DateTime> currentLeaveList = index == 0
                ? _maternalLeave
                : index == 1
                ? _marriageLeave
                : index == 2
                ? _paternalLeave
                : index == 3
                ? _sickLeave
                : index == 4
                ? _casualLeave
                : index == 5
                ? _earnedLeave
                : index == 6
                ? _withoutPayLeave
                : index == 7
                ? _restLeave
                : _otherLeave;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: EdgeInsets.all(16.w),
                height: 600.h,
                width: MediaQuery.of(context).size.width * 0.9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ---- Header Row ----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),

                    // ---- Calendar ----
                    SizedBox(
                      height: 350.h,
                      child: CalendarCarousel<Event>(
                        pageScrollPhysics: const AlwaysScrollableScrollPhysics(),
                        onDayPressed: (date, events) async {
                          _handleDayPressed(date, events, index);
                          print('PressedFunctionComplete');
                          DState(() {});
                        },
                        onDayLongPressed: (date) async {
                          _handleDayLongPressed(date, index);
                          DState(() {});
                        },
                        todayBorderColor: Colors.transparent,
                        todayButtonColor: Colors.transparent,
                        minSelectedDate: DateTime(2000),
                        maxSelectedDate: DateTime(2030),
                        locale: LocalData.languageCode,
                        todayTextStyle: TextStyle(color: Colors.black),

                        // ---- Marked Dates ----
                        markedDatesMap: getMarkedDates(
                            currentLeaveList,
                            index == 0
                                ? 'Maternal Leave'
                                : index == 1
                                ? 'Marriage Leave'
                                : index == 2
                                ? 'Paternal Leave'
                                : index == 3
                                ? 'Sick Leave'
                                : index == 4
                                ? 'Casual Leave'
                                : index == 5
                                ? 'Eerned Leave'
                                : index == 6
                                ? 'WithoutPay Leave'
                                : index == 7
                                ? 'Rest Leave'
                                : 'Other Leave'),
                        markedDateShowIcon: true,
                        markedDateIconBuilder: (event) {
                          final e = event as Event;
                          bool customTime = index == 0
                              ? _extraMaternalLeave.containsKey(e.date) && _extraMaternalLeave[e.date]!.isNotEmpty
                              : index == 1
                              ? _extraMarriageLeave.containsKey(e.date) && _extraMarriageLeave[e.date]!.isNotEmpty
                              : index == 2
                              ? _extraPaternalLeave.containsKey(e.date) &&
                              _extraPaternalLeave[e.date]!.isNotEmpty
                              : index == 3
                              ? _extraSickLeave.containsKey(e.date) && _extraSickLeave[e.date]!.isNotEmpty
                              : index == 4
                              ? _extraCasualLeave.containsKey(e.date) &&
                              _extraCasualLeave[e.date]!.isNotEmpty
                              : index == 5
                              ? _extraEarnedLeave.containsKey(e.date) &&
                              _extraEarnedLeave[e.date]!.isNotEmpty
                              : index == 6
                              ? _extraWithoutPayLeave.containsKey(e.date) &&
                              _extraWithoutPayLeave[e.date]!.isNotEmpty
                              : index == 7
                              ? _extraRestLeave.containsKey(e.date) &&
                              _extraRestLeave[e.date]!.isNotEmpty
                              : _extraOtherLeave.containsKey(e.date) &&
                              _extraOtherLeave[e.date]!.isNotEmpty;
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: !customTime ? DColors.primary : DColors.warning,
                            ),
                            child: Center(
                              child: Text(
                                e.date.day.toString(),
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },

                        // ---- Text Styles ----
                        weekdayTextStyle: const TextStyle(color: DColors.primary),
                        weekendTextStyle: const TextStyle(color: Colors.black),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // ---- Selected Dates List ----
                    if (currentLeaveList.isNotEmpty) ...[
                      Divider(thickness: 1),
                      SizedBox(height: 8.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${AppLocalizations.of(context)!.selectDate}:',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Expanded(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: currentLeaveList.length,
                          itemBuilder: (context, idx) {
                            final date = currentLeaveList[idx];
                            final isCustomTime = index == 0
                                ? _extraMaternalLeave.containsKey(date) && _extraMaternalLeave[date]!.isNotEmpty
                                : index == 1
                                ? _extraMarriageLeave.containsKey(date) && _extraMarriageLeave[date]!.isNotEmpty
                                : index == 2
                                ? _extraPaternalLeave.containsKey(date) && _extraPaternalLeave[date]!.isNotEmpty
                                : index == 3
                                ? _extraSickLeave.containsKey(date) && _extraSickLeave[date]!.isNotEmpty
                                : index == 4
                                ? _extraCasualLeave.containsKey(date) &&
                                _extraCasualLeave[date]!.isNotEmpty
                                : index == 5
                                ? _extraEarnedLeave.containsKey(date) &&
                                _extraEarnedLeave[date]!.isNotEmpty
                                : index == 6
                                ? _extraWithoutPayLeave.containsKey(date) &&
                                _extraWithoutPayLeave[date]!.isNotEmpty
                                : index == 7
                                ? _extraRestLeave.containsKey(date) &&
                                _extraRestLeave[date]!.isNotEmpty
                                : _extraOtherLeave.containsKey(date) &&
                                _extraOtherLeave[date]!.isNotEmpty;

                            return Container(
                              margin: EdgeInsets.only(bottom: 8.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: isCustomTime ? DColors.warning.withOpacity(0.1) : DColors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isCustomTime ? DColors.warning : DColors.primary,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  // Container(
                                  //   width: 8.w,
                                  //   height: 8.w,
                                  //   decoration: BoxDecoration(
                                  //     shape: BoxShape.circle,
                                  //     color: isCustomTime
                                  //         ? DColors.warning
                                  //         : DColors.primary,
                                  //   ),
                                  // ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onMaternalHolyDayLongPressed(DateTime date, int rule) async {
    print('extraMaternalLeave 5: $_extraMaternalLeave $date');
    // print('pop Up : ${_extraMaternalLeave[date]![0]}');
    TimeOfDay? startTime = _extraMaternalLeave[date]?.isNotEmpty == true ? _extraMaternalLeave[date]![0] : null;
    TimeOfDay? endTime = _extraMaternalLeave[date]?.length == 2 ? _extraMaternalLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title: Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.startTime),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.endTime),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraMaternalLeave[date] = times;
                    });

                    // _saveMaternalHolyDayToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  // Future<void> _saveMaternalHolyDayToDatabase() async {
  //   await databaseHelper.deleteMaternalLeaveDay(widget.empId, macId: FaceLocalData.adminMacId);
  //
  //   // Create the list directly from _maternalLeave
  //   List<Map<String, dynamic>> maternalLeaveMaps = [];
  //
  //   for (DateTime date in _maternalLeave) {
  //     List<TimeOfDay>? extra = _extraMaternalLeave[date];
  //     print('extra: $extra');
  //
  //     Map<String, dynamic> extraMap = {
  //       'date': date.toIso8601String(),
  //       'start': extra != null && extra.length >= 1
  //           ? "${extra[0].hour.toString().padLeft(2, '0')}:${extra[0].minute.toString().padLeft(2, '0')}"
  //           : null,
  //       'end': extra != null && extra.length == 2
  //           ? "${extra[1].hour.toString().padLeft(2, '0')}:${extra[1].minute.toString().padLeft(2, '0')}"
  //           : null,
  //     };
  //     print('extraMap: $extraMap');
  //
  //     // Insert to database
  //     await databaseHelper.insertMaternalLeaveDay(
  //         widget.empId,
  //         jsonEncode(extraMap),
  //         macId: FaceLocalData.adminMacId
  //     );
  //
  //     // Add to the list (matching database structure)
  //     maternalLeaveMaps.add({
  //       'id': null,  // Added id as null
  //       'empId': widget.empId,
  //       'date': jsonEncode(extraMap),
  //     });
  //   }
  //
  //   if (widget.empId == 999) {
  //     // DEBUG: print the created list
  //     for (int i = 0; i < maternalLeaveMaps.length; i++) {
  //       final map = maternalLeaveMaps[i];
  //       debugPrint('--- Maternal Leave Record ${i + 1} ---');
  //       map.forEach((key, value) {
  //         debugPrint('$key: $value (${value.runtimeType})');
  //       });
  //     }
  //
  //     Map<String, dynamic>? map = await sendToApi(
  //         empId: widget.empId,
  //         maternalMaps: maternalLeaveMaps
  //     );
  //     await adminApiService.SendRulesToApi(map!);
  //   }
  // }

  Future<void> _onMarriageHolyDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraMarriageLeave[date]?.isNotEmpty == true ? _extraMarriageLeave[date]![0] : null;
    TimeOfDay? endTime = _extraMarriageLeave[date]?.length == 2 ? _extraMarriageLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.startTime),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.endTime),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraMarriageLeave[date] = times;
                    });

                    // _saveMarriageHolyDayToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onPaternalHolyDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraPaternalLeave[date]?.isNotEmpty == true ? _extraPaternalLeave[date]![0] : null;
    TimeOfDay? endTime = _extraPaternalLeave[date]?.length == 2 ? _extraPaternalLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title: Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.startTime),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.endTime),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraPaternalLeave[date] = times;
                    });

                    // _savePaternalHolyDayToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onSickDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraSickLeave[date]?.isNotEmpty == true ? _extraSickLeave[date]![0] : null;
    TimeOfDay? endTime = _extraSickLeave[date]?.length == 2 ? _extraSickLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title: Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.startTime),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text(AppLocalizations.of(context)!.endTime),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraSickLeave[date] = times;
                    });

                    // _saveSickDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onCasualDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraCasualLeave[date]?.isNotEmpty == true ? _extraCasualLeave[date]![0] : null;
    TimeOfDay? endTime = _extraCasualLeave[date]?.length == 2 ? _extraCasualLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:  Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.startTime}'),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) DDState(() => startTime = picked);
                    },
                  ),
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.endTime}'),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) DDState(() => endTime = picked);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraCasualLeave[date] = times;
                    });

                    // _saveCasualDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onEarnedDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraEarnedLeave[date]?.isNotEmpty == true ? _extraEarnedLeave[date]![0] : null;
    TimeOfDay? endTime = _extraEarnedLeave[date]?.length == 2 ? _extraEarnedLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:  Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.startTime}'),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) DDState(() => startTime = picked);
                    },
                  ),
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.endTime}'),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) DDState(() => endTime = picked);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraEarnedLeave[date] = times;
                    });

                    // _saveEarnedDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onOtherDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraOtherLeave[date]?.isNotEmpty == true ? _extraOtherLeave[date]![0] : null;
    TimeOfDay? endTime = _extraOtherLeave[date]?.length == 2 ? _extraOtherLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:  Text('${AppLocalizations.of(context)?.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.startTime}'),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.endTime}'),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraOtherLeave[date] = times;
                    });

                    // _saveOtherDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _fmt24(TimeOfDay? t) =>
      t == null ? '--:--' : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _onWithoutPayDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraWithoutPayLeave[date]?.isNotEmpty == true ? _extraWithoutPayLeave[date]![0] : null;
    TimeOfDay? endTime = _extraWithoutPayLeave[date]?.length == 2 ? _extraWithoutPayLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:  Text('${AppLocalizations.of(context)!.startTime}/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.startTime}'),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) {
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.endTime}'),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) {
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraWithoutPayLeave[date] = times;
                    });

                    // _saveWithoutPayDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _onRestDayLongPressed(DateTime date, int rule) async {
    TimeOfDay? startTime = _extraRestLeave[date]?.isNotEmpty == true ? _extraRestLeave[date]![0] : null;
    TimeOfDay? endTime = _extraRestLeave[date]?.length == 2 ? _extraRestLeave[date]![1] : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, DDState) {
            return AlertDialog(
              title:  Text('${AppLocalizations.of(context)!.startTime }/${AppLocalizations.of(context)!.endTime}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.startTime}'),
                    trailing: Text(_fmt24(startTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        builder: (context, child) {
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        DDState(() => startTime = picked);
                      }
                    },
                  ),
                  ListTile(
                    title:  Text('${AppLocalizations.of(context)!.endTime}'),
                    trailing: Text(_fmt24(endTime)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: endTime ?? const TimeOfDay(hour: 17, minute: 0),
                        builder: (context, child) {
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        DDState(() => endTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text('${AppLocalizations.of(context)!.cancel}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final times = <TimeOfDay>[];
                    if (startTime != null) times.add(startTime!);
                    if (endTime != null) times.add(endTime!);

                    setState(() {
                      _extraRestLeave[date] = times;
                    });

                    // _saveRestDaysToDatabase();
                    Navigator.pop(context);
                  },
                  child:  Text('${AppLocalizations.of(context)!.save}'),
                ),
              ],
            );
          },
        );
      },
    );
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
                // color: DColors.primary,
              ),
            ),
          ]
      },
    );
  }

  Future<void> _loadTotalLeaves() async {
    final ruleDetails = await databaseHelper.getRuleDetail(widget.empId, 24, macId: FaceLocalData.adminMacId);
    final payPeriod = await databaseHelper.getEmployeeById(widget.empId, macId: FaceLocalData.adminMacId);
    double perDayWorkingHours = 8.0;
    if (payPeriod != null) {
      perDayWorkingHours = double.tryParse(payPeriod?['name']) ?? 8.0;
    }

    _totalLeaveController.text = ruleDetails?['param1'] ?? "20";
    Map<String, dynamic> now = jsonDecode(ruleDetails?['param2'] ?? "{}");

    int materNalLeaveHave = 0;
    int marriageLeaveHave = 0;
    int paternityLeaveHave = 0;
    int sickLeaveHave = 0;
    int casualLeaveHave = 0;
    int earnedLeaveHave = 0;
    int withoutPayLeaveHave = 0;
    int restLeaveHave = 0;
    int othersLeaveHave = 0;

    if (now.isNotEmpty) {
      materNalLeaveHave = int.parse(now['Maternity Leave'].toString() ?? '0');
      marriageLeaveHave = int.parse(now['Marriage Leave'].toString() ?? '0');
      paternityLeaveHave = int.parse(now['Paternity Leave'].toString() ?? '0');
      sickLeaveHave = int.parse(now['Sick Leave'].toString() ?? '0');
      casualLeaveHave = int.parse(now['Casual Leave'].toString() ?? '0');
      earnedLeaveHave = int.parse(now['Earned leave'].toString() ?? '0');
      withoutPayLeaveHave = int.parse(now['Without Pay Leave'].toString() ?? '0');
      restLeaveHave = int.parse(now['Rest Leave'].toString() ?? '0');
      othersLeaveHave = int.parse(now['Others'].toString() ?? '0');
    }

    int total = int.parse(_totalLeaveController.text);
    double totalMinutes = total * perDayWorkingHours * 60;

    // Count current year leaves for each category
    int maternalLeaveCurrentYear = 0;
    int marriageLeaveCurrentYear = 0;
    int paternalLeaveCurrentYear = 0;
    int sickLeaveCurrentYear = 0;
    int casualLeaveCurrentYear = 0;
    int earnedLeaveCurrentYear = 0;
    int otherLeaveCurrentYear = 0;
    int withoutPayLeaveCurrentYear = 0;
    int restLeaveCurrentYear = 0;

    // Maternal Leave
    if (_maternalLeave.isNotEmpty) {
      for (DateTime date in _maternalLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        maternalLeaveCurrentYear++;
        if (_extraMaternalLeave.containsKey(date) && _extraMaternalLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraMaternalLeave[date]![0], _extraMaternalLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    materNalLeaveTextController.text =
    (materNalLeaveHave - maternalLeaveCurrentYear) > 0 ? (materNalLeaveHave - maternalLeaveCurrentYear).toString() : "";

    // Marriage Leave
    if (_marriageLeave.isNotEmpty) {
      for (DateTime date in _marriageLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        marriageLeaveCurrentYear++;
        if (_extraMarriageLeave.containsKey(date) && _extraMarriageLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraMarriageLeave[date]![0], _extraMarriageLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    marriageLeaveTextController.text =
    (marriageLeaveHave - marriageLeaveCurrentYear) > 0 ? (marriageLeaveHave - marriageLeaveCurrentYear).toString() : "";

    // Paternal Leave
    if (_paternalLeave.isNotEmpty) {
      for (DateTime date in _paternalLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        paternalLeaveCurrentYear++;
        if (_extraPaternalLeave.containsKey(date) && _extraPaternalLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraPaternalLeave[date]![0], _extraPaternalLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    paternalLeaveTextController.text =
    (paternityLeaveHave - paternalLeaveCurrentYear) > 0 ? (paternityLeaveHave - paternalLeaveCurrentYear).toString() : "";

    // Sick Leave
    if (_sickLeave.isNotEmpty) {
      for (DateTime date in _sickLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        sickLeaveCurrentYear++;
        if (_extraSickLeave.containsKey(date) && _extraSickLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraSickLeave[date]![0], _extraSickLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    sickLeaveTextController.text =
    (sickLeaveHave - sickLeaveCurrentYear) > 0 ? (sickLeaveHave - sickLeaveCurrentYear).toString() : "";

    // Casual Leave
    if (_casualLeave.isNotEmpty) {
      for (DateTime date in _casualLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        casualLeaveCurrentYear++;
        if (_extraCasualLeave.containsKey(date) && _extraCasualLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraCasualLeave[date]![0], _extraCasualLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    casualLeaveTextController.text =
    (casualLeaveHave - casualLeaveCurrentYear) > 0 ? (casualLeaveHave - casualLeaveCurrentYear).toString() : "";

    // Earned Leave
    if (_earnedLeave.isNotEmpty) {
      for (DateTime date in _earnedLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        earnedLeaveCurrentYear++;
        if (_extraEarnedLeave.containsKey(date) && _extraEarnedLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraEarnedLeave[date]![0], _extraEarnedLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    earnedLeaveTextController.text =
    (earnedLeaveHave - earnedLeaveCurrentYear) > 0 ? (earnedLeaveHave - earnedLeaveCurrentYear).toString() : "";

    // Other Leave
    if (_otherLeave.isNotEmpty) {
      for (DateTime date in _otherLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        otherLeaveCurrentYear++;
        if (_extraOtherLeave.containsKey(date) && _extraOtherLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraOtherLeave[date]![0], _extraOtherLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    otherLeaveTextController.text =
    (othersLeaveHave - otherLeaveCurrentYear) > 0 ? (othersLeaveHave - otherLeaveCurrentYear).toString() : "";

    // Without Pay Leave
    if (_withoutPayLeave.isNotEmpty) {
      for (DateTime date in _withoutPayLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        withoutPayLeaveCurrentYear++;
        if (_extraWithoutPayLeave.containsKey(date) && _extraWithoutPayLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraWithoutPayLeave[date]![0], _extraWithoutPayLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    withoutPayLeaveTextController.text = (withoutPayLeaveHave - withoutPayLeaveCurrentYear) > 0
        ? (withoutPayLeaveHave - withoutPayLeaveCurrentYear).toString()
        : "";

    // Rest Leave
    if (_restLeave.isNotEmpty) {
      for (DateTime date in _restLeave) {
        if (!isCurrentYear(date)) {
          continue;
        }
        restLeaveCurrentYear++;
        if (_extraRestLeave.containsKey(date) && _extraRestLeave[date]!.length > 1) {
          totalMinutes -= differenceInMinutes(_extraRestLeave[date]![0], _extraRestLeave[date]![1]);
        } else {
          totalMinutes -= (perDayWorkingHours * 60);
        }
      }
    }
    restLeaveTextController.text =
    (restLeaveHave - restLeaveCurrentYear) > 0 ? (restLeaveHave - restLeaveCurrentYear).toString() : "";

    if (totalMinutes >= 0) {
      _remainday = ((totalMinutes / 60) / perDayWorkingHours).toInt();
      _remainHours = (totalMinutes / 60).toInt() % perDayWorkingHours.toInt();
      _remainMinutes = (totalMinutes % 60).toInt();
    } else {
      DSnackBar.informationSnackBar(title: "Please set rule 25.");
    }
  }

  bool isCurrentYear(DateTime date) {
    final int currentYear = DateTime.now().year;
    return date.year == currentYear;
  }


  int differenceInMinutes(TimeOfDay start, TimeOfDay end) {
    int startMinutes = start.hour * 60 + start.minute;
    int endMinutes = end.hour * 60 + end.minute;
    return (endMinutes - startMinutes) >= 0 ? (endMinutes - startMinutes) : 0;
  }

  // Future<void> downloadAndShareXlfileForLeaves(BuildContext context) async {
  //   final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
  //   Employee? employee = empProvider.profiles.firstWhere((e) => int.parse(e.employeeId) == widget.empId);
  //   if (employee == null) {
  //     DSnackBar.informationSnackBar(title: 'Something Went Wrong');
  //     return;
  //   }
  //   try {
  //     var excel = ex.Excel.createExcel();
  //     var defaultSheetName = excel.sheets.keys.first;
  //     // excel.rename(defaultSheetName, "PunchData");
  //     var sheet = excel[defaultSheetName];
  //
  //     // first row is name
  //     String? name = employee.name?.split("<").first;
  //     //second row is id
  //     String id = employee.employeeId;
  //     String customId = employee.contactEmail.split('|').length > 1 ? employee.contactEmail.split('|').last : "";
  //     //third row is from and right side to date
  //     sheet.appendRow(["Name:", name]);
  //     sheet.appendRow(["Id :", id]);
  //     sheet.appendRow(["Employee Id :", customId]);
  //     sheet.appendRow([""]);
  //
  //     if (_maternalLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Maternal Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _maternalLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]!.first));
  //         }
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_marriageLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Marriage Leave", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _marriageLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraMarriageLeave[date] != null && _extraMarriageLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMarriageLeave[date]!.first));
  //         }
  //         if (_extraMarriageLeave[date] != null && _extraMarriageLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMarriageLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_paternalLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Paternity Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _paternalLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraPaternalLeave[date] != null && _extraPaternalLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraPaternalLeave[date]!.first));
  //         }
  //         if (_extraPaternalLeave[date] != null && _extraPaternalLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraPaternalLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_sickLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Sick Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _sickLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraSickLeave[date] != null && _extraSickLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraSickLeave[date]!.first));
  //         }
  //         if (_extraSickLeave[date] != null && _extraSickLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraSickLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_casualLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Casual Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _casualLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraCasualLeave[date] != null && _extraCasualLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraCasualLeave[date]!.first));
  //         }
  //         if (_extraCasualLeave[date] != null && _extraCasualLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraCasualLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     // 'Without Pay Leave',
  //     // 'Rest Leave',
  //     // 'Others'
  //     if (_earnedLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Earned Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       // for(var date in _ex)
  //       // {
  //       //
  //       //   nextOneStringList.add(date.toIso8601String().split("T").first);
  //       //   if(_extraMaternalLeave[date]!=null&&_extraMaternalLeave[date]?.length==1) {
  //       //     nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]!.first));
  //       //   }
  //       //   if(_extraMaternalLeave[date]!=null&&_extraMaternalLeave[date]?.length==2) {
  //       //     nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]![1]));
  //       //   }
  //       // }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_maternalLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "Maternal Leaves", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["Date", "S-Time", "E-Time"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _maternalLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]!.first));
  //         }
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_maternalLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "${AppLocalizations.of(context)!.maternityLeave}", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["${AppLocalizations.of(context)!.date}", "${AppLocalizations.of(context)!.startTime}", "${AppLocalizations.of(context)!.endTime}"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _maternalLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]!.first));
  //         }
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     if (_maternalLeave.isNotEmpty) {
  //       List<String> headers = ["", "", "", "${AppLocalizations.of(context)!.maternityLeave}", "", "", ""];
  //       sheet.appendRow(headers);
  //       List<String> nowStringList = ["${AppLocalizations.of(context)!.date}", "${AppLocalizations.of(context)!.startTime}", "${AppLocalizations.of(context)!.endTime}"];
  //       List<String> nextOneStringList = [];
  //       for (var date in _maternalLeave) {
  //         nextOneStringList.add(date.toIso8601String().split("T").first);
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 1) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]!.first));
  //         }
  //         if (_extraMaternalLeave[date] != null && _extraMaternalLeave[date]?.length == 2) {
  //           nextOneStringList.add(_formatTimeOfDay(_extraMaternalLeave[date]![1]));
  //         }
  //       }
  //       sheet.appendRow(nowStringList);
  //       sheet.appendRow(nextOneStringList);
  //
  //       sheet.appendRow([]);
  //     }
  //
  //     final storageStatus = await Permission.storage.request();
  //     final manageStorageStatus = await Permission.manageExternalStorage.request();
  //
  //     if (storageStatus.isGranted || manageStorageStatus.isGranted) {
  //       try {
  //         Directory? downloadsDir = Directory('/storage/emulated/0/Download');
  //         if (Platform.isIOS) {
  //           downloadsDir = await getApplicationDocumentsDirectory();
  //         }
  //
  //         // Generate dynamic file name
  //         String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
  //         String outputPath = '${downloadsDir.path}/${name}_Leaves_${timestamp}.xlsx';
  //
  //         File(outputPath)
  //           ..createSync(recursive: true)
  //           ..writeAsBytesSync(excel.encode()!);
  //
  //         final box = context.findRenderObject() as RenderBox?;
  //         await Future.delayed(Duration(milliseconds: 20));
  //         // Share the file using ShareParams and SharePlus.instance
  //         final params = ShareParams(
  //           text: '${AppLocalizations.of(context)!.allData}',
  //           subject: '${AppLocalizations.of(context)!.allData}',
  //           files: [XFile(outputPath)],
  //           sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
  //         );
  //
  //         final result = await SharePlus.instance.share(params);
  //
  //         if (result.status == ShareResultStatus.success) {
  //           print('Pre-Punch Data successfully shared');
  //         } else if (result.status == ShareResultStatus.dismissed) {
  //           print('Pre-Punch Data was dismissed');
  //         }
  //
  //         DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.downloadSuccessful}");
  //       } catch (e) {
  //         DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.downloadFailed}", message: e.toString());
  //       }
  //     } else {
  //       DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.permissionDenied);
  //     }
  //   } catch (e) {
  //     DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
  //   }
  // }

  // Start Time Picker Function
  _showStartTimePicker(BuildContext context, StateSetter setState) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: latePunchStartTime ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        latePunchStartTime = pickedTime;
      });
    }
  }

// End Time Picker Function
  _showEndTimePicker(BuildContext context, StateSetter setState) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: latePunchEndTime ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        latePunchEndTime = pickedTime;

        // Optional: Validate that end time is after start time
        if (latePunchStartTime != null && latePunchEndTime != null) {
          final startMinutes = latePunchStartTime!.hour * 60 + latePunchStartTime!.minute;
          final endMinutes = latePunchEndTime!.hour * 60 + latePunchEndTime!.minute;

          if (endMinutes <= startMinutes) {
            // Show warning or reset end time if it's before or equal to start time
            DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.somethingWentWrong}');
          }
        }
      });
    }
  }

  // Late Punch Image Picker Function
  Future<void> _pickLatePunchImage() async {
    try {
      final empLeaveProvider = Provider.of<EmployeeSideLeaveProvider>(context, listen: false);

      // Ask user: Camera or Gallery
      final ImageSource? source = await showDialog<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.selectImage),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title:  Text('${AppLocalizations.of(context)!.camera}'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title:  Text('${AppLocalizations.of(context)!.gallery}'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          );
        },
      );

      if (source == null) return; // User cancelled

      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        // Show loader
        setState(() => _isUploading = true);

        final String? uploadedUrl =
        await empLeaveProvider.uploadingfile(File(pickedFile.path));

        // Hide loader
        setState(() => _isUploading = false);

        if (uploadedUrl != null) {
          latePunchImageLink = uploadedUrl;
          DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.addedSuccessfully}");
          setState(() {});
        } else {
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.updatefailed);
        }
      }
    } catch (e) {
      setState(() => _isUploading = false);
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseSelectAnImage);
    }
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

  String getLeaveCategory(BuildContext context, String ct) {
    // Map the internal leave keys to localized names
    final leaveMap = {
      'Maternity Leave': AppLocalizations.of(context)!.maternityLeave,
      'Marriage Leave': AppLocalizations.of(context)!.marriageLeave,
      'Paternity Leave': AppLocalizations.of(context)!.paternityLeave,
      'Sick Leave': AppLocalizations.of(context)!.sickLeave,
      'Casual Leave': AppLocalizations.of(context)!.casualLeave,
      'Earned leave': AppLocalizations.of(context)!.earnedLeave,
      'Without Pay Leave': AppLocalizations.of(context)!.withoutPayLeave,
      'Rest Leave': AppLocalizations.of(context)!.restLeave,
      'Others': AppLocalizations.of(context)!.others,
    };

    // Return localized name if exists, else return original
    return leaveMap[ct] ?? ct;
  }

  Future<void> gatherEmployeeOthersThingsAndThenSendToServer()async {

  }
}
