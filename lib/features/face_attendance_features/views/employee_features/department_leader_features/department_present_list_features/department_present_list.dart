import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/datePicker_employee.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../widgets/date_picker.dart';

class DepartmentPresentList extends StatefulWidget {
  final bool? fromHome;

  const DepartmentPresentList({super.key, this.fromHome});

  @override
  State<DepartmentPresentList> createState() => _DepartmentPresentListState();
}

class _DepartmentPresentListState extends State<DepartmentPresentList> {
  final loginService = AdminLoginService();
  final databaseHelper = faceDatabaseHelper();
  List<Map<String, TimeOfDay>> workingTimeSlots = [];
  List<Map<String, TimeOfDay>> overtimeSlots = [];
  String? _selectedType ;
  List<Map<String,dynamic>> oneEmployeeData=[];
  bool _isSending = false;
  bool _isLoading = false;

  // bool hasInternet = false;
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  bool isSelectionMode = false;
  Set<int> selectedIndexes = {};

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ifComeFromHomeForlatePunches();
  }
  // void startInternetListener() {
  //   // Initial check
  //   InternetManager.instance.isConnected().then((connected) {
  //     hasInternet = connected;
  //   });
  //
  //   // Listen to connectivity changes
  //   InternetManager.instance.connectivityStream.listen((_) async {
  //     final connected = await InternetManager.instance.isConnected();
  //     if (connected != hasInternet) {
  //       hasInternet = connected;
  //       final empAttenProvider = Provider.of<EmployeeAttendanceProvider>(context,listen: false);
  //       empAttenProvider.pushDoneAttendancesToApi(context);
  //       print('Internet status changedE: $hasInternet');
  //
  //     }
  //   });
  // }

  Future<void> ifComeFromHomeForlatePunches() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final employeeAttendanceProvider =
      Provider.of<EmployeeAttendanceProvider>(context, listen: false);
      if (widget.fromHome != null) {
        employeeAttendanceProvider.setSelectedLateFilter(true);
        employeeAttendanceProvider.getFilteredPresentList(context,macID: FaceLocalData.employeeMacId);
      } else {
        employeeAttendanceProvider.setSelectedLateFilter(false);
        employeeAttendanceProvider.getFilteredPresentList(context,macID: FaceLocalData.employeeMacId);
      }
    });
  }

  void clearEverything() {
    subjectController.clear();
    bodyController.clear();
    isSelectionMode = false;
    selectedIndexes.clear();
    setState(() {});
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    subjectController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeAttendanceProvider>(
      builder: (BuildContext context, EmployeeAttendanceProvider provider,
          Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text("${AppLocalizations.of(context)?.presentList} ",style:
            TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
          backgroundColor: Colors.white,
          body: _isLoading
              ? Center(
            child: CircularProgressIndicator(),
          )
              : Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                DatePickerEmployee(),
                // Time Filter Section
                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      SizedBox(height: 20.h,),
                      Text(
                        '${AppLocalizations.of(context)?.filterByRulesPunchedTime}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: DColors.primary,
                        ),
                      ),
                      SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // All filter chip
                            FilterChip(
                              label: Text('${AppLocalizations.of(context)?.all}'),
                              selected:
                              provider.selectedTimeFilter == null,
                              onSelected: (selected) async {
                                provider.setTimeFilter(null);
                                await provider.getFilteredPresentList(context,macID: FaceLocalData.employeeMacId);
                              },
                              selectedColor:
                              DColors.primary.withOpacity(0.2),
                              checkmarkColor: DColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 11.sp,
                                color: provider.selectedTimeFilter == null
                                    ? DColors.primary
                                    : Colors.grey[600],
                              ),
                            ),
                            // All filter chip
                            SizedBox(width: 8),
                            FilterChip(
                              label: Text('${AppLocalizations.of(context)?.late}'),
                              selected: provider.selectedLateFilter,
                              onSelected: (selected) async {
                                print('select value :$selected');
                                provider.setSelectedLateFilter(selected);
                                await provider.getFilteredPresentList(context,macID: FaceLocalData.employeeMacId);
                              },
                              selectedColor:
                              DColors.primary.withOpacity(0.2),
                              checkmarkColor: DColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 11.sp,
                                color: provider.selectedLateFilter
                                    ? DColors.primary
                                    : Colors.grey[600],
                              ),
                              side: BorderSide(
                                color: provider.selectedLateFilter
                                    ? DColors
                                    .primary // border for selected
                                    : DColors.primary.withOpacity(
                                    0.3), // border for unselected
                              ),
                            ),
                            SizedBox(width: 8),

                            // Time filter chips
                            ...['8:00', '9:00', '10:00', '11:00', '12:00']
                                .map(
                                  (time) => Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text('$time AM'),
                                  selected:
                                  provider.selectedTimeFilter ==
                                      time,
                                  onSelected: (selected) async {
                                    print('selected time: $selected');
                                    provider.setTimeFilter(
                                        selected ? time : null);

                                    await provider
                                        .getFilteredPresentList(context,macID: FaceLocalData.employeeMacId);
                                    setState(() {});
                                  },
                                  selectedColor: DColors.primary
                                      .withOpacity(0.2),
                                  checkmarkColor: DColors.primary,
                                  side: BorderSide(
                                    color: provider
                                        .selectedTimeFilter ==
                                        time
                                        ? DColors
                                        .primary // border for selected
                                        : DColors.primary.withOpacity(
                                        0.3), // border for unselected
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 11.sp,
                                    color:
                                    provider.selectedTimeFilter ==
                                        time
                                        ? DColors.primary
                                        : Colors.grey[600],
                                  ),
                                ),
                              ),
                            )
                                .toList(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelectionMode)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            if (selectedIndexes.length ==
                                provider.filteredPresentList.length) {
                              // All selected → Deselect all
                              selectedIndexes.clear();
                              isSelectionMode = false;
                            } else {
                              // Select all
                              selectedIndexes = Set<int>.from(
                                  List.generate(
                                      provider.filteredPresentList.length,
                                          (i) => i));
                            }
                          });
                        },
                        icon: Icon(
                          selectedIndexes.length ==
                              provider.filteredPresentList.length
                              ? Icons.clear
                              : Icons.check_box,
                          color: DColors.primary,
                          size: 20,
                        ),
                        label: Text(
                          selectedIndexes.length ==
                              provider.filteredPresentList.length
                              ? "${AppLocalizations.of(context)?.deselectAll}"
                              : "${AppLocalizations.of(context)?.selectAll}",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: DColors.primary.withOpacity(0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await provider.loadAttendance(
                        context,macId: FaceLocalData.employeeMacId
                      );
                      _isLoading = false;
                      setState(() {

                      });
                    },
                    child: provider.filteredPresentList.isEmpty
                        ? ListView(
                      physics: AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 100.h),
                        Center(
                          child: Column(
                            children: [
                              SvgPicture.asset(
                                DIcons.empty_employee,
                                height: 150.h,
                                width: 150.w,
                              ),
                              SizedBox(
                                height: 20.h,
                              ),
                              Text(
                                '${AppLocalizations.of(context)?.noEmployeePresent}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                        : ListView.builder(
                      physics: AlwaysScrollableScrollPhysics(),
                      itemCount:
                      provider.filteredPresentList.length,
                      itemBuilder: (context, index) {
                        final employeeStatus =
                        provider.filteredPresentList[index];
                        final isSelected =
                        selectedIndexes.contains(index);

                        return InkWell(
                          onLongPress: () {
                            setState(() {
                              isSelectionMode = true;
                              selectedIndexes.add(index);
                            });
                          },
                          onTap: () async {
                            if (isSelectionMode) {
                              setState(() {
                                if (isSelected) {
                                  selectedIndexes.remove(index);
                                  if (selectedIndexes.isEmpty) {
                                    isSelectionMode = false;
                                  }
                                } else {
                                  selectedIndexes.add(index);
                                }
                              });
                              return;
                            }

                            Map<String, dynamic>?
                            timesOnlyForthisEmployee;
                            if (employeeStatus
                                .employee.salaryRules ==
                                '999') {
                              timesOnlyForthisEmployee =
                              await databaseHelper
                                  .getRuleDetail(999, 0,macId: FaceLocalData.employeeMacId);
                            } else {
                              timesOnlyForthisEmployee =
                              await databaseHelper
                                  .getRuleDetail(
                                  int.parse(employeeStatus
                                      .employee.employeeId),
                                  0,macId: FaceLocalData.employeeMacId);
                            }
                            List<String> hisRuleTime =
                            List.generate(6, (index) {
                              return timesOnlyForthisEmployee?[
                              'param${index + 1}'] ??
                                  "";
                            });

                            List<String> hisOverTime = [];
                            if(timesOnlyForthisEmployee!=null)
                            {
                              if(timesOnlyForthisEmployee['param3']=='normal')
                              {

                                _selectedType = timesOnlyForthisEmployee['param3'];
                                print('now1 : $_selectedType');

                                List<dynamic> workingDecoded = jsonDecode(timesOnlyForthisEmployee['param1'] ?? '[]');
                                print('now2 : $_selectedType');

                                List<dynamic> overtimeDecoded = jsonDecode(timesOnlyForthisEmployee['param2'] ?? '[]');
                                print('now3 : $_selectedType');


                                // // Convert back into your slots format
                                // workingTimeSlots = workingDecoded.map((s) => {
                                //   "start": _parseTimeOfDay(s['start']),
                                //   "end": _parseTimeOfDay(s['end']),
                                // }).toList();
                                // print('now4 : $_selectedType');
                                //
                                //
                                // overtimeSlots = overtimeDecoded.map((s) => {
                                //   "start": _parseTimeOfDay(s['start']),
                                //   "end": _parseTimeOfDay(s['end']),
                                // }).toList();
                                print('now5 : $_selectedType');

                                hisRuleTime =[];
                                hisOverTime=[];

                                for (var s in workingDecoded) {
                                  String startTime = s['start'];
                                  String endTime = s['end'];

                                  hisRuleTime.add(startTime);
                                  hisRuleTime.add(endTime);
                                }
                                for( var s in overtimeDecoded)
                                {
                                  String startTime = s['start'];
                                  String endTime = s['end'];

                                  hisOverTime.add(startTime);
                                  hisOverTime.add(endTime);
                                }

                              }
                              else if(timesOnlyForthisEmployee['param3']=='special'){
                                oneEmployeeData= await databaseHelper.getAllSpecialForEmployee(employeeStatus
                                    .employee.employeeId,macId: FaceLocalData.employeeMacId);
                                _selectedType = timesOnlyForthisEmployee['param3'];
                                for(Map<String,dynamic> now in oneEmployeeData)
                                {
                                  print("both time  : ${now['date']} vs ${provider.selectedDate?.toIso8601String().split('T').first}");
                                  // print('$_selectWorkingDays');
                                  if(now['date']==provider.selectedDate?.toIso8601String().split('T').first)
                                  {
                                    print('Inside');
                                    List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
                                    List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');
                                    // Convert back into your slots format
                                    // workingTimeSlots = workingDecoded.map((s) => {
                                    //   "start": _parseTimeOfDay(s['start']),
                                    //   "end": _parseTimeOfDay(s['end']),
                                    // }).toList();
                                    // overtimeSlots = overtimeDecoded.map((s) => {
                                    //   "start": _parseTimeOfDay(s['start']),
                                    //   "end": _parseTimeOfDay(s['end']),
                                    // }).toList();

                                    hisRuleTime=[];
                                    hisOverTime=[];
                                    for (var s in workingDecoded) {
                                      String startTime = s['start'];
                                      String endTime = s['end'];

                                      hisRuleTime.add(startTime);
                                      hisRuleTime.add(endTime);
                                    }
                                    for( var s in overtimeDecoded)
                                    {
                                      String startTime = s['start'];
                                      String endTime = s['end'];

                                      hisOverTime.add(startTime);
                                      hisOverTime.add(endTime);
                                    }
                                    break;
                                  }
                                }

                              }

                            }

                            showPunchDetailsDialog(
                              context,
                              empId: employeeStatus
                                  .employee.employeeId,
                              date: formatDateToYMD(
                                  provider.selectedDate!),
                              checkIns: provider.getThePunchedTimes(
                                  employeeStatus
                                      .employee.employeeId,employeeStatus.employee.macAddress!),
                              checkOuts: provider.getThePunchedOutTimes(employeeStatus
                                  .employee.employeeId,employeeStatus.employee.macAddress!),
                              hisRuleTime: hisRuleTime,
                              hisOvertime: hisOverTime,
                            );
                          },
                          child:Container(
                            height: 60.h,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.blue.shade50 : Colors.white,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: const Color(0x1A004368)),
                            ),
                            child: Row(
                              children: [
                                if (isSelectionMode)
                                  Checkbox(
                                    activeColor: DColors.primary,
                                    value: isSelected,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value!) {
                                          selectedIndexes.add(index);
                                        } else {
                                          selectedIndexes.remove(index);
                                          if (selectedIndexes.isEmpty) isSelectionMode = false;
                                        }
                                      });
                                    },
                                  ),
                                CircleAvatar(
                                  radius: 20.h,
                                  backgroundImage: MemoryImage(employeeStatus.employee.imageFile!),
                                ),
                                SizedBox(width: 12.w),
                                // Flexible text area
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final name =
                                          employeeStatus.employee.name?.split("<").first ?? '${AppLocalizations.of(context)?.unknown}';
                                      final emailPart = employeeStatus.employee.contactEmail
                                          .split("|")
                                          .length >
                                          1
                                          ? " (${employeeStatus.employee.contactEmail.split("|").last})"
                                          : "";

                                      return Text(
                                        "$name$emailPart",
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: DColors.primary,
                                        ),
                                        maxLines: 2, // Allow second line if needed
                                        overflow: TextOverflow.visible,
                                      );
                                    },
                                  ),
                                ),
                                if (employeeStatus.isLate)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        color: DColors.warning.withOpacity(0.4),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${AppLocalizations.of(context)?.late}",
                                        style: TextStyle(
                                          color: DColors.warning.withOpacity(0.4),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),

                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.all(20.h),
            child: SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (provider.filteredPresentList.isEmpty) {
                    DSnackBar.informationSnackBar(
                        title: "${AppLocalizations.of(context)?.noEmployeePresent}");
                    return;
                  }

                  if (selectedIndexes.isEmpty) {
                    //all present employees
                    selectedIndexes = Set<int>.from(List.generate(
                        provider.filteredPresentList.length, (i) => i));
                  }
                  showMessagePopup(context, "${AppLocalizations.of(context)?.send}", provider);
                },
                icon: Icon(Icons.send, color: Colors.white),
                label: Text(
                  isSelectionMode
                      ? "${AppLocalizations.of(context)?.send} (${selectedIndexes.length})"
                      : "${AppLocalizations.of(context)?.sendMessageToAll}",
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void showPunchDetailsDialog(
      BuildContext context, {
        required String empId,
        required String date,
        required List<String> checkIns,
        required List<String> checkOuts,
        required List<String> hisRuleTime,
        required List<String> hisOvertime
      }) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              title: Text(
                '${AppLocalizations.of(context)?.punchDetails}',
                style: TextStyle(
                    color: Colors.black.withOpacity(0.6),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // EMP ID
                    Row(
                      children: [
                        Text("${AppLocalizations.of(context)?.employeeId}: ",
                            style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: DColors.popUpBody)),
                        Expanded(
                            child: Text(
                              empId,
                              style: TextStyle(
                                  fontSize: 12.sp, color: DColors.popUpBody),
                            )),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          "${AppLocalizations.of(context)?.wShift}${_selectedType!=null? "(${_selectedType?[0].toUpperCase()})" :""}:",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: DColors.popUpBody,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            formatShiftTimes(hisRuleTime),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: DColors.popUpBody,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if(hisOvertime.isNotEmpty)...[
                      Row(
                        children: [
                          Text(
                            "${AppLocalizations.of(context)?.oShift}${_selectedType!=null? "(${_selectedType?[0].toUpperCase()})" :""}:",
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: DColors.popUpBody,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              formatShiftTimes(hisOvertime),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: DColors.popUpBody,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    SizedBox(height: 8),

                    // DATE
                    Row(
                      children: [
                        Text("${AppLocalizations.of(context)?.date}: ",
                            style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: DColors.popUpBody)),
                        Expanded(
                            child: Text(
                              date,
                              style: TextStyle(
                                  fontSize: 12.sp, color: DColors.popUpBody),
                            )),
                      ],
                    ),
                    SizedBox(height: 16),

                    // PUNCHES TITLE
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text("${AppLocalizations.of(context)?.punchTimes}:",
                          style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: DColors.popUpBody)),
                    ),
                    SizedBox(height: 8),

                    // Scrollable punch list
                    SizedBox(
                      height: 150.h, // adjust height as needed
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: checkIns.length,
                        itemBuilder: (context, index) {
                          int reverseIndex = checkIns.length - index - 1; // Reverse index
                          return Row(
                            children: [
                              Text("${AppLocalizations.of(context)?.punch} ${reverseIndex + 1}: ", // Increment punch number starting from 1
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: !checkOuts.contains(checkIns[reverseIndex])
                                          ? DColors.popUpBody
                                          : DColors.grey)),
                              Text(
                                checkIns[reverseIndex], // Use the reversed index here
                                style: TextStyle(
                                    fontSize: 11.sp,
                                    color: !checkOuts.contains(checkIns[reverseIndex])
                                        ? DColors.popUpBody
                                        : DColors.grey),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text('${AppLocalizations.of(context)?.close}'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String formatShiftTimes(List<String> times) {
    String result = '';
    print('times : $times');

    for (int i = 0; i < times.length; i += 2) {
      String startTime = times[i];
      String endTime = (i + 1 < times.length) ? times[i + 1] : '';

      if (startTime.isEmpty && endTime.isEmpty) {
        result += '(--:--, --:--) ';
      } else if (startTime.isEmpty) {
        result += '(--:--, $endTime) ';
      } else if (endTime.isEmpty) {
        result += '($startTime, --:--) ';
      } else {
        result += '($startTime, $endTime) ';
      }
    }

    if(!result.contains(RegExp(r'\d')))
      {
        return "${AppLocalizations.of(context)?.nA}";
      }

    return result.trim();  // Remove trailing space
  }

  void showMessagePopup(BuildContext context, String message,
      EmployeeAttendanceProvider provider) {
    // Reset the sending state before showing the dialog
    _isSending = false;
    final presentList = provider.filteredPresentList;
    final List<String> employeeIdList =
    selectedIndexes.map((i) => presentList[i].employee.employeeId).toList();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext dialogContext, StateSetter dialogSetState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              content: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)?.employeeIDs}:",
                        style: TextStyle(
                            fontSize: 14.sp, color: DColors.popUpBody),
                      ),
                      // here i want to display Employee Ids  give me a design
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: SizedBox(
                          height: 100.h,
                          child: SingleChildScrollView(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: selectedIndexes.map((index) {
                                if (index >= presentList.length)
                                  return SizedBox();
                                final employeeStatus = presentList[index];

                                return Chip(
                                  label: Text(
                                    employeeStatus.employee.employeeId,
                                    style: TextStyle(color: DColors.popUpBody),
                                  ),
                                  backgroundColor:
                                  DColors.primary.withOpacity(0.1),
                                  labelStyle: TextStyle(
                                    color: DColors.popUpBody,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  deleteIcon: Icon(Icons.close, size: 16),
                                  onDeleted: () {
                                    dialogSetState(() {
                                      selectedIndexes.remove(index);
                                      if (employeeIdList.contains(
                                          employeeStatus.employee.employeeId)) {
                                        employeeIdList.remove(
                                            employeeStatus.employee.employeeId);
                                        print(
                                            'remove: ${employeeStatus.employee.employeeId}');
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                      TextField(
                        controller: bodyController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: '${AppLocalizations.of(context)?.writeYourMessage}',
                          filled: true,
                          fillColor: DColors.primary.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSending
                                  ? null
                                  : () {
                                clearEverything();
                                Navigator.pop(context);
                              },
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
                                  color: _isSending
                                      ? Colors.grey
                                      : DColors.primary,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSending
                                  ? null
                                  : () async {
                                if (bodyController.text.isEmpty) {
                                  Navigator.pop(context);
                                  DSnackBar.informationSnackBar(
                                      title:
                                      "${AppLocalizations.of(context)?.pleaseFillOutMessage}");
                                  return;
                                }
                                if (employeeIdList.isEmpty) {
                                  Navigator.pop(context);
                                  DSnackBar.informationSnackBar(
                                      title: "${AppLocalizations.of(context)?.noEmployeesSelected}");
                                  return;
                                }

                                dialogSetState(() {
                                  _isSending = true;
                                });

                                await loginService.notifyLateEmployees(
                                  employeeIds: employeeIdList,
                                  deviceMAC: FaceLocalData.employeeMacId
                                      .toString(),
                                  title: "${AppLocalizations.of(context)?.lateAttendance}",
                                  messageBody:
                                  bodyController.text.toString(),
                                );

                                if (context.mounted) {
                                  Navigator.pop(context);
                                  showSuccessPopup(
                                      context, employeeIdList);
                                }

                                clearEverything();
                                _isSending = false;
                                if (!mounted) {
                                  return;
                                }
                                dialogSetState(() {});
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: DColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                disabledBackgroundColor:
                                DColors.primary.withOpacity(0.7),
                              ),
                              child: _isSending
                                  ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : Text(
                                "${AppLocalizations.of(context)?.send}(${employeeIdList.length})",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      )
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

  void showSuccessPopup(BuildContext context, List<String> employeeIds) {
    print("employeeIds: $employeeIds");
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text("${AppLocalizations.of(context)?.messageSent}"),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${AppLocalizations.of(context)?.messageSentSuccessfully}:",
                ),
                SizedBox(height: 12),
                ...employeeIds.map(
                      (id) => Row(
                    children: [
                      Icon(Icons.person, color: Colors.grey, size: 18),
                      SizedBox(width: 6),
                      Text(id, style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("${AppLocalizations.of(context)?.oK}", style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }

  void remove_specific_employee(
      List<String> employeeIdList, String employeeId) {
    if (employeeIdList.contains(employeeId)) {
      employeeIdList.remove(employeeId);
      setState(() {
        // Update the UI if necessary
      });
    } else {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.employeeNotFound}");
    }
  }
}
