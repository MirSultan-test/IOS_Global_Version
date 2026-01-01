import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/features/authentication/signing/provider/signing_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/sub_admin_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/add_employee_features/add_employee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/employee_list_guide_page.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/admin_navigation_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../database/all_attendance_database.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../models/alphabet_sort_order.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee.dart';
import '../../../provider/addemployeeprovider.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/employee_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/profile_row.dart';

class EmployeeList extends StatefulWidget {
  @override
  State<EmployeeList> createState() => _EmployeeListState();
}

class _EmployeeListState extends State<EmployeeList> {
  final allAttendanceLocalStorage = AllAttendanceDatabase();
  final employeApiService  = EmployeeApiService();
  Timer? _syncTimer;
  Timer? _timer;
  // bool alreadySyncing = false;
  // bool alreadyGetting = false;
  final ScrollController scrollController = ScrollController();
  DateTime? _lastNoInternetToast;

  bool _selectionMode = false;
  final Set<String> _selectedIds = {}; // use String/ int to match your employee id type


  // List<Employee> _filteredEmployees = [];
  // List<Employee> _allEmployees = [];
  final GlobalKey _start = GlobalKey();
  final GlobalKey _end = GlobalKey();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // startTimer();
    // pushDoneAttendancesToApifromAdmin();
    _clearPreviousFilter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _startSyncTimer();
      _checkAndStartShowcase();
    });
  }

  Future<void> _checkAndStartShowcase() async {
    final needtoShow = FaceLocalData.employeeList_showcase;

    if (needtoShow) {
      print('showing:showCase');


      // ShowCaseWidget.of(context).startShowCase([_one, _two, _three, _four]);

      // showcase.startShowCase([_one, _two, _three, _four]);
      final showcase = ShowCaseWidget.of(context);
      if(showcase==null)
      {
        DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.contextNotGet}');
        return;
      }
      showcase.startShowCase([_start, _end]);

      FaceLocalData.employeeList_showcase = false;
      await FaceLocalData.saveAllShowcase();
    }
  }

  Future<bool> pushDoneAttendancesToApifromAdmin() async {

    List<AttendanceModel> allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);
    final doneList = allEmployeeAttendances.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      // debugPrint('ClickFaceAdmin:No update punch');
      return false;
    }

    // debugPrint('Total complete records to sync: ${doneList.length}');

    for (var attendance in doneList) {
      try {
        final empId = attendance.empId;
        final date = dateToString(attendance.date);
        final macId = attendance.macId!;

        int code =await employeApiService.punchAttendancetoAPI(
          empId: empId,
          date: date,
          macId: macId,
          checkIn: attendance.checkIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        );
        if(code!=200)
        {
          return false;
        }
        // await Future.delayed(Duration(milliseconds: 100));

        await allAttendanceLocalStorage.changethestatustoSynced(empId: empId, macId: macId,date:  date);


      } catch (e) {
        return false;
        print('ClickFaceAdmin:No update punch');
      }

    }



    // debugPrint('ClickFaceAdmin:Pushed');
    return true;
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }

  Future<void> _clearPreviousFilter() async
  {
    final employeeProvider = Provider.of<EmployeeProvider>(context,listen: false);
    employeeProvider.activeFilters.clear();
    // print("_clearPreviousFilter : ${employeeProvider.activeFilters}");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      employeeProvider.clearAscendingAndDescending();
      employeeProvider.clearSearchController();
    });
  }


  // void _startSyncTimer() {
  //   _syncTimer?.cancel();
  //
  //   _syncTimer = Timer.periodic(Duration(seconds: 5), (timer) {
  //     startSyncIfNeeded();
  //   });
  // }

  void _showNoInternetToast() {
    final now = DateTime.now();
    if (_lastNoInternetToast == null ||
        now.difference(_lastNoInternetToast!).inMinutes >= 10) {
      DSnackBar.errorSnackBar(
          title: "${AppLocalizations.of(context)!.noInternetConnectionChangesSavedLocally}.");
      _lastNoInternetToast = now;
    }
  }


  // void startSyncIfNeeded() async {
  //   if (alreadySyncing) return;
  //
  //   alreadySyncing = true;
  //
  //   final provider = Provider.of<EmployeeProvider>(context, listen: false);
  //
  //   await Future.delayed(Duration(seconds: 1)); // Optional delay for app setup
  //
  //   final hasPendingSync = await provider.hasPendingSync();
  //
  //   // print('hasPending: $hasPendingSync');
  //
  //   if (hasPendingSync) {
  //     // final result = await InternetConnectionChecker.instance
  //     //     .hasConnection;
  //
  //     // final List<InternetAddress> result;
  //     // try {
  //     //   result = await InternetAddress.lookup('www.google.com');
  //     // } catch (e) {
  //     //   DSnackBar.errorSnackBar(
  //     //       title: "No internet connection. Changes saved locally.");
  //     //   return;
  //     // }
  //
  //     bool hasInternet =await  checkInternet();
  //     if (hasInternet) {
  //       // Network available, sync now
  //       await provider.syncing();
  //     } else {
  //       // No network, notify user
  //       _showNoInternetToast();
  //     }
  //
  //     // // Set a one-time timer to run after 5 seconds
  //     // Timer(Duration(seconds: 2), () async {
  //     //   print("Timer tick at ${DateTime.now().second}");
  //     //   await provider.syncing();
  //     // });
  //   }
  //
  //   alreadySyncing = false;
  // }

  Future<bool> haveInternetConnect() async {
    final List<InternetAddress> result;
    try {
      result = await InternetAddress.lookup('www.google.com');
    } catch (e) {
      _showNoInternetToast();
      return false;
    }
    return true;
  }

  Future<bool> checkInternet({Duration cacheDuration = const Duration(minutes: 30)}) async {
    bool hasConnection = await haveInternetConnect();
    if (!hasConnection) {
      print('No base internet connection.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final lastCheckMillis = prefs.getInt('last_successful_api_check_el');

    final now = DateTime.now();
    if (lastCheckMillis != null) {
      final lastCheckTime = DateTime.fromMillisecondsSinceEpoch(lastCheckMillis);
      final elapsed = now.difference(lastCheckTime);

      if (elapsed < cacheDuration) {
        print('Using cached success. Last checked: $lastCheckTime');
        return true;
      }
    }

    // Make the real server call
    final url = Uri.parse('${FaceLocalData.apiBase}/payPeriod/all');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        print('API success. Data: ${response.body}');
        await prefs.setInt('last_successful_api_check_el', now.millisecondsSinceEpoch);
        return true;
      } else {
        print('API failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('API error: $e');
      return false;
    }
  }

  void _showFilterDialog(EmployeeProvider employeeProvider,List<Employee> validList) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildFilterBottomSheet(employeeProvider,validList),
    );
  }

  Widget _buildFilterBottomSheet(EmployeeProvider employeeProvider,List<Employee> validList) {
    final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
    final designations = validList.map((e)=>e.department).toSet().toList();
    // final leaderAndSubAdmins = ['leader','subAdmin'];
    final Map<String, String> leaderAndSubAdmins = {
      'leaderTitle': 'leader',
      'leaderShow': '${AppLocalizations.of(context)!.leader}',
      'subAdminTitle': 'subAdmin',
      'subAdminShow': '${AppLocalizations.of(context)!.subAdmins}',
    };

    final List<Map<String, String>> roleFilters = [
      {
        "title": leaderAndSubAdmins["leaderTitle"]!,
        "show": leaderAndSubAdmins["leaderShow"]!,
      },
      {
        "title": leaderAndSubAdmins["subAdminTitle"]!,
        "show": leaderAndSubAdmins["subAdminShow"]!,
      },
    ];



    final employeeTypes = provider.employeeTypes;

    // final addedByOptions = ['All', 'Admin', 'HR Manager', 'System'];
    final addedByOptions =
    validList.map((e) => e.addedBy).toSet().toList();

    // final addresses = ['All', 'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi'];
    final List<String> addresses = validList
        .map((e) {
      try {
        // Try to decode JSON and get the "des" value
        final decoded = jsonDecode(e.address ?? "{}");
        return (decoded["des"] ?? "").toString().trim().toLowerCase();
      } catch (err) {
        // If not JSON, use the raw string
        return (e.address ?? "").trim().toLowerCase();
      }
    })
        .where((address) => address.toString().isNotEmpty) // filter out empty ones
        .toSet() // remove duplicates
        .toList();



    return StatefulBuilder(
      builder: (context, setSheetState) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollController) {
            return Container(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppLocalizations.of(context)!.filterOptions}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.primary,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.orange),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Divider(height: 1.h, color: DColors.primary.withOpacity(0.1)),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        // here need the buttons or something that is user friendly for accending or decending widget
                        alphabeticalFilterWidget(
                          context,
                          employeeProvider.selectedOrder,
                              (newOrder) {
                            setSheetState(() {
                              employeeProvider.selectedOrder = newOrder;
                            });
                            employeeProvider.filterEmployees();
                          },
                        ),
                        SizedBox(height:16 ,),

                        employeeIdsFilterWidget(
                          context,
                          employeeProvider.selectedEmployeeIdsOrder,
                              (newOrder) {
                            setSheetState(() {
                              employeeProvider.selectedEmployeeIdsOrder = newOrder;
                            });
                            employeeProvider.filterEmployees();
                          },
                        ),
                        SizedBox(height:16 ,),

                        // Department filter
                        Text('${AppLocalizations.of(context)!.userRoleFilter}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: roleFilters.map((role) {
                            final String value = role["title"]!; // 'leader' or 'subAdmin'
                            final String label = role["show"]!;  // 'Leader' or 'Sub Admin'

                            final isSelected =
                                employeeProvider.activeFilters['adminOrSubAdmin'] == value;

                            return FilterChip(
                              label: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  employeeProvider.activeFilters['adminOrSubAdmin'] =
                                  selected ? value : null;
                                });
                                employeeProvider.filterEmployees();
                              },
                              side: BorderSide(
                                color: isSelected ? DColors.primary : Colors.grey,
                                width: 1.5,
                              ),
                            );
                          }).toList(),
                        ),



                        SizedBox(height:16 ,),

                        // Department filter
                        Text('${AppLocalizations.of(context)!.departments}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: designations.map((designation) {
                            final isSelected =
                                employeeProvider.activeFilters['designation'] == designation;
                            return FilterChip(
                              label: Text(
                                designation??"${AppLocalizations.of(context)!.noDepartment}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color:
                                  isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  employeeProvider.activeFilters['designation'] =
                                  selected ? designation : null;
                                });
                                employeeProvider.filterEmployees();
                              },
                              side: BorderSide(
                                color:
                                isSelected ? DColors.primary : Colors.grey,
                                width: 1.5,
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),

                        // Employee Type filter
                        Text('${AppLocalizations.of(context)!.employeeType}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8.h,
                          children: employeeTypes.map((type) {
                            final isSelected =
                                employeeProvider.activeFilters['employeeType'] == type;
                            return FilterChip(
                              label: Text(
                                getEmployeeType(context,type),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color:
                                  isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  employeeProvider.activeFilters['employeeType'] =
                                  selected ? type : 'All';
                                });
                                employeeProvider.filterEmployees();
                              },
                              side: BorderSide(
                                color:
                                isSelected ? DColors.primary : Colors.grey,
                                width: 1.5,
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),

                        // // Added By filter
                        // Text('Added By',
                        //     style: TextStyle(
                        //         fontSize: 14.sp,
                        //         fontWeight: FontWeight.w500,
                        //         color: DColors.primary)),
                        // const SizedBox(height: 8),
                        // Wrap(
                        //   spacing: 8,
                        //   children: addedByOptions.map((option) {
                        //     final isSelected =
                        //         _activeFilters['addedBy'] == option;
                        //     return FilterChip(
                        //       label: Text(
                        //         option,
                        //         style: TextStyle(
                        //           fontSize: 12.sp,
                        //           color:
                        //               isSelected ? Colors.white : Colors.grey,
                        //         ),
                        //       ),
                        //       selected: isSelected,
                        //       onSelected: (selected) {
                        //         setSheetState(() {
                        //           _activeFilters['addedBy'] =
                        //               selected ? option : 'All';
                        //         });
                        //         _filterEmployees();
                        //       },
                        //       side: BorderSide(
                        //         color:
                        //             isSelected ? DColors.primary : Colors.grey,
                        //         width: 1.5,
                        //       ),
                        //     );
                        //   }).toList(),
                        // ),
                        //
                        // const SizedBox(height: 16),

                        // Address filter
                        Text('${AppLocalizations.of(context)!.address}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: addresses.map((location) {
                            final isSelected =
                                employeeProvider.activeFilters['address'] == location;
                            return FilterChip(
                              label: Text(
                                location ?? "No address",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color:
                                  isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  employeeProvider.activeFilters['address'] =
                                  selected ? location : 'All';
                                });
                                employeeProvider.filterEmployees();
                              },
                              side: BorderSide(
                                color:
                                isSelected ? DColors.primary : Colors.grey,
                                width: 1.5,
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),

                        // Hire Date Range
                        Text('${AppLocalizations.of(context)!.startDateRange}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateButton(
                                label: '${AppLocalizations.of(context)!.fromDate}',
                                date: employeeProvider.activeFilters['hireDateFrom'],
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                    employeeProvider.activeFilters['hireDateFrom'] ??
                                        DateTime.now(),
                                    firstDate: DateTime(2010),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setSheetState(() {
                                      employeeProvider.activeFilters['hireDateFrom'] = picked;
                                    });
                                    employeeProvider.filterEmployees();
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: _buildDateButton(
                                label: '${AppLocalizations.of(context)!.toDate}',
                                date: employeeProvider.activeFilters['hireDateTo'],
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: employeeProvider.activeFilters['hireDateTo'] ??
                                        DateTime.now(),
                                    firstDate: DateTime(2010),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setSheetState(() {
                                      employeeProvider.activeFilters['hireDateTo'] = picked;
                                    });
                                    employeeProvider.filterEmployees();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 48.h),

                        // Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  backgroundColor: Colors.white,
                                  foregroundColor: DColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () async {
                                  setSheetState(() {
                                    employeeProvider.activeFilters.clear();
                                    employeeProvider.selectedOrder = AlphabetSortOrder.none;
                                  });
                                  await Future.delayed(Duration(milliseconds: 20));
                                  employeeProvider.filterEmployees();
                                  setState(() {
                                  });
                                  Navigator.pop(context);
                                },
                                child: Text('${AppLocalizations.of(context)!.clearAll}',
                                    style: TextStyle(fontSize: 16.sp)),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  backgroundColor: DColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: Text('${AppLocalizations.of(context)!.applyFilters}',
                                    style: TextStyle(fontSize: 16.sp)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget alphabeticalFilterWidget(
      BuildContext context,
      AlphabetSortOrder selectedOrder,
      void Function(AlphabetSortOrder) onChanged,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppLocalizations.of(context)!.alphabeticalFiltering}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: DColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        ToggleButtons(
          isSelected: [
            selectedOrder == AlphabetSortOrder.none,
            selectedOrder == AlphabetSortOrder.ascending,
            selectedOrder == AlphabetSortOrder.descending,
          ],
          onPressed: (index) {
            switch (index) {
              case 0:
                onChanged(AlphabetSortOrder.none);
                break;
              case 1:
                onChanged(AlphabetSortOrder.ascending);
                break;
              case 2:
                onChanged(AlphabetSortOrder.descending);
                break;
            }
          },
          borderRadius: BorderRadius.circular(8),
          selectedColor: Colors.white,
          textStyle: TextStyle(fontWeight: FontWeight.w400),
          color: DColors.fBlack.withOpacity(0.4),
          fillColor: DColors.primary,
          children:  [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.normal}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.aToZ}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.zToA}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
          ],
        ),
      ],
    );
  }

  Widget employeeIdsFilterWidget(
      BuildContext context,
      EmployeeIdSortOrder selectedOrder,
      void Function(EmployeeIdSortOrder) onChanged,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppLocalizations.of(context)!.employeeIdFiltering}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: DColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        ToggleButtons(
          isSelected: [
            selectedOrder == EmployeeIdSortOrder.none,
            selectedOrder == EmployeeIdSortOrder.ascending,
            selectedOrder == EmployeeIdSortOrder.descending,
          ],
          onPressed: (index) {
            switch (index) {
              case 0:
                onChanged( EmployeeIdSortOrder.none);
                break;
              case 1:
                onChanged(EmployeeIdSortOrder.ascending);
                break;
              case 2:
                onChanged(EmployeeIdSortOrder.descending);
                break;
            }
          },
          borderRadius: BorderRadius.circular(8),
          selectedColor: Colors.white,
          textStyle: TextStyle(fontWeight: FontWeight.w400),
          color: DColors.fBlack.withOpacity(0.4),
          fillColor: DColors.primary,
          children:  [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.normal}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.aToZ}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)!.zToA}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
          ],
        ),
      ],
    );
  }


  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onPressed,
  }) {
    final ThemeData theme = Theme.of(context);

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
                      : label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: date != null
                        ? theme.textTheme.bodyLarge?.color
                        : theme.hintColor,
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16.sp,
                  color: theme.primaryColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _deleteSelectedAdmins(EmployeeProvider employeeProvider) {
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
                  '${AppLocalizations.of(context)!.areYouSure}?',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)!.areYouSureYouWantToDelete} ${_selectedIds.length} ${AppLocalizations.of(context)!.employee}?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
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
                    // Delete button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final dailyAttendanceProvider =
                          Provider.of<DailyAttendanceProvider>(context,
                              listen: false);
                          final faceDatabaseHelper databaseHelper =
                          faceDatabaseHelper();
                          // if (widget.employee.addedBy!.contains("@")) {
                          //   await FaceLocalData.resetEmployee();
                          // }
                          for(var empId in _selectedIds)
                          {
                            await employeeProvider.deleteEmployee(empId, FaceLocalData.adminMacId);
                            await databaseHelper.deleteEmployee(int.parse(empId),macId: FaceLocalData.adminMacId);
                          }

                          dailyAttendanceProvider.resetOvertimeLoaded();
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
                        child: Text('${AppLocalizations.of(context)!.remove}'),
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
                        child:  Text('${AppLocalizations.of(context)!.cancel}'),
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

  @override
  void dispose() {
    // TODO: implement dispose
    _syncTimer?.cancel();
    _syncTimer = null;
    if(_timer!=null)
    {
      _timer?.cancel();
      _timer = null;

    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // print('EmployeeList build called');
    return Consumer<EmployeeProvider>(
      builder: (context, employeeProvider, _) {
        return Scaffold(
          appBar: AppBar(
            // leading: IconButton(
            //   icon: Icon(Icons.arrow_back),
            //   onPressed: () {
            //     Navigator.pop(context);
            //   },
            // ),
            actions:_selectionMode
                ? [
              Center(
                child: Text(
                  '${_selectedIds.length} ${AppLocalizations.of(context)!.selected}',
                  style: const TextStyle(color: Colors.black87, fontSize: 12),
                ),
              ),
              SizedBox(width: 20.w,),

              // ⤵️ Select all / Deselect all toggle
              IconButton(
                tooltip: _selectedIds.length ==
                    employeeProvider.filteredProfiles.length
                    ? '${AppLocalizations.of(context)!.deselectAll}'
                    : '${AppLocalizations.of(context)!.selectAll}',
                icon: Icon(
                  _selectedIds.length ==
                      employeeProvider.filteredProfiles.length
                      ? Icons.select_all_outlined // indicates "all selected" (tap to clear)
                      : Icons.done_all,          // indicates "select all"
                ),
                onPressed: () {
                  print('click');
                  setState(() {
                    final allIds = employeeProvider.filteredProfiles
                        .map((e) => e.employeeId.toString()) // adjust if your id type differs
                        .toList();

                    final isAllSelected =
                        _selectedIds.length == allIds.length && allIds.isNotEmpty;

                    if (isAllSelected) {
                      print('clear Select ones');
                      _selectedIds.clear();           // deselect all
                      _selectionMode = false;         // optionally exit selection mode
                    } else {
                      _selectedIds.addAll(allIds);             // select all
                    }
                    print('select all ${allIds} $_selectedIds');
                  });

                },
              ),
              SizedBox(width: 20.w,),

              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _selectedIds.isEmpty
                    ? null
                    : () async {
                  print('id: ${_selectedIds}');
                  _deleteSelectedAdmins(employeeProvider);
                },
              ),
              SizedBox(width: 20.w,),

              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _selectionMode = false;
                    _selectedIds.clear();
                  });
                },
              ),
              SizedBox(width: 10.w,),

            ]
                : [


              IconButton(
                // icon: Icon(Icons.download),
                icon: SvgPicture.asset(
                  DIcons.xls_download,
                  color: Colors.black,
                  width: 20.h,
                ),
                onPressed: () async {
                  if (employeeProvider.filteredProfiles.isEmpty) {
                    DSnackBar.informationSnackBar(
                        title: "${AppLocalizations.of(context)!.pleaseAddEmployeeFirst}");
                    return;
                  }

                  try {
                    await CreateExcelFileAndSaveToDownload(employeeProvider,employeeProvider.filteredProfiles);

                    // DSnackBar.successSnackBar(
                    //     title: "File Downloaded & Share Successfully");
                  } catch (e) {
                    DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.errorDownloadingFile}");
                  }
                },
              ),
              IconButton(
                // icon: Icon(Icons.download),
                icon: Icon(
                  Icons.help_outline,
                  color: Colors.black,
                  size: 20.h,
                ),
                onPressed: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EmployeeListGuidePage(),));
                },
              ),
              // IconButton(
              //   icon: Icon(
              //     Icons.refresh,
              //     size: 20.h,
              //   ),
              //
              // ),
              SizedBox(
                width: 10.w,
              ),
            ],
            title: !_selectionMode?Text(
              "${AppLocalizations.of(context)!.employeeList}",
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ):null,
            centerTitle: true,
          ),
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Showcase(
                        key: _end,
                        title: "${AppLocalizations.of(context)!.searchButton}",
                        description: "${AppLocalizations.of(context)!.youCanSearchAllEmployees}",
                        titleTextStyle: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.primary,
                        ),
                        tooltipBackgroundColor: Colors.white, // <-- This keeps box visible
                        // tooltipBorderRadius: BorderRadius.circular(18),
                        targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                        // targetPadding: EdgeInsets.symmetric(horizontal: 1,vertical: 1),
                        descTextStyle: TextStyle(
                          fontSize: 14.sp,
                          color: DColors.primary.withOpacity(0.7),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: TextField(
                            controller: employeeProvider.searchController,
                            decoration: InputDecoration(
                              hintText: '${AppLocalizations.of(context)!.searchEmployee}',
                              hintStyle: TextStyle(fontSize: 11.sp),
                              suffixIcon: (employeeProvider.searchController.text.isEmpty)
                                  ? IconButton(
                                icon: Icon(Icons.search,
                                    color: Colors.grey[400]),
                                onPressed: () {
                                  //hide keyboard
                                  FocusScope.of(context).unfocus();
                                },
                              )
                                  : IconButton(
                                icon: Icon(Icons.clear,
                                    color: Colors.grey[400]),
                                onPressed: () {
                                  employeeProvider.clearSearchController();
                                },
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Showcase(
                      key: _start,
                      title: "${AppLocalizations.of(context)!.filterButton}",
                      description: "${AppLocalizations.of(context)!.youCanFilterAccordingly}",
                      titleTextStyle: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: DColors.primary,
                      ),
                      tooltipBackgroundColor: Colors.white, // <-- This keeps box visible
                      // tooltipBorderRadius: BorderRadius.circular(18),
                      targetShapeBorder: Border.all(width: 3,color: DColors.primary),
                      // targetPadding: EdgeInsets.symmetric(horizontal: 1,vertical: 1),
                      descTextStyle: TextStyle(
                        fontSize: 14.sp,
                        color: DColors.primary.withOpacity(0.7),
                      ),
                      child: Container(
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: DColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          icon: SvgPicture.asset(
                            DIcons.filter,
                            height: 30.h,
                          ),
                          onPressed: () {
                            _showFilterDialog(employeeProvider,employeeProvider.filteredProfiles);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20.h,
                ),Expanded(
                  child: Builder(
                    builder: (context) {
                      if (employeeProvider.isLoading) {
                        return Center(child: CircularProgressIndicator());
                      }

                      return RefreshIndicator(
                        onRefresh: () async {

                          // if (alreadyGetting || alreadySyncing) {
                          //   DSnackBar.informationSnackBar(
                          //       title: "${AppLocalizations.of(context)!.pleaseWait} ...",duration: 1);
                          //   return;
                          // }
                          employeeProvider.setLoading(true);

                          bool hasInternet = await checkInternet();
                          if (!hasInternet) {
                            DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.noInternet}. ");
                            employeeProvider.setLoading(false);
                            return;
                          }


                          await employeeProvider.GetAllEmployeeFromApi(context,fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
                          employeeProvider.clearSearchController();
                          employeeProvider.activeFilters = {};

                          if(mounted) {
                            setState(() {
                            });
                          }

                        },
                        child: employeeProvider.filteredProfiles.isEmpty
                            ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(

                            constraints: BoxConstraints(
                              minHeight: MediaQuery.of(context).size.height -

                                  kToolbarHeight -
                                  MediaQuery.of(context).padding.top,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    DIcons.empty_employee,
                                    height: 200.h,
                                    width: 200.w,
                                  ),
                                  SizedBox(height: 40.h),
                                  Text('${AppLocalizations.of(context)!.noEmployeeFound}'),
                                ],
                              ),
                            ),
                          ),
                        )
                        // when not empty: regular ListView.builder with AlwaysScrollableScrollPhysics
                            : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: employeeProvider.filteredProfiles.length,
                          itemBuilder: (context, index) {
                            List<dynamic> decoded = jsonDecode(employeeProvider.filteredProfiles[index].asAdmin!);
                            String adminEmail = decoded[0].toString();
                            Map<dynamic, dynamic> Mapdecoded = decoded[1];

                            // Convert entire map with possible nested map
                            Map<String, dynamic> nowMap = Map<String, dynamic>.from(Mapdecoded);

                            // Safely extract and cast Management map
                            final managementMap = Map<String, bool>.from(nowMap['Management'] ?? {});

                            // Determine if isSubAdmin
                            bool isSubAdmin =
                                (nowMap['Home'] as bool? ?? false) ||
                                    (nowMap['Attendance'] as bool? ?? false) ||
                                    (nowMap['Add Employee'] as bool? ?? false) ||
                                    (nowMap['Employee List'] as bool? ?? false) ||
                                    managementMap.values.any((v) => v == true);
                            final bool isSelected = _selectedIds.contains(employeeProvider.filteredProfiles[index].employeeId);

                            return InkWell(
                              onLongPress: () {
                                setState(() => _selectionMode = true);
                                setState(() {
                                  _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                                });
                              },
                              onTap: () {
                                if (_selectionMode) {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedIds.remove(employeeProvider.filteredProfiles[index].employeeId);
                                      if (_selectedIds.isEmpty) _selectionMode = false;
                                    } else {
                                      _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                                    }
                                  });
                                } else {
                                  // normal tap behavior (e.g., open details)
                                }
                              },
                              child: ProfileRow(
                                employee: employeeProvider.filteredProfiles[index],
                                subAdmin: isSubAdmin,
                                selectionMode: _selectionMode,
                                selected: isSelected,
                                onSelectChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                                    } else {
                                      _selectedIds.remove(employeeProvider.filteredProfiles[index].employeeId);
                                      if (_selectedIds.isEmpty) _selectionMode = false;
                                    }
                                  });
                                },
                                onLongPressRow: () {
                                  setState(() {
                                    _selectionMode = true;
                                    _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),


                // Expanded(
                //   child: Builder(
                //     builder: (context) {
                //       if (employeeProvider.isLoading) {
                //         return Center(child: CircularProgressIndicator());
                //       }
                //
                //       if (employeeProvider.profiles.isEmpty) {
                //         return Center(
                //             child: Column(
                //               mainAxisAlignment: MainAxisAlignment.center,
                //               crossAxisAlignment: CrossAxisAlignment.center,
                //               children: [
                //                 SvgPicture.asset(
                //                   DIcons.empty_employee,
                //                   height: 200.h,
                //                   width: 200.w,
                //                 ),
                //                 SizedBox(height: 40.h),
                //                 Text('No Employees Found'),
                //               ],
                //             ));
                //       }
                //
                //       return ListView.builder(
                //         itemCount: employeeProvider.filteredProfiles.length,
                //         itemBuilder: (context, index) {
                //           List<dynamic> decoded = jsonDecode(employeeProvider.filteredProfiles[index].asAdmin!);
                //           String adminEmail = decoded[0].toString();
                //           Map<dynamic, dynamic> Mapdecoded = decoded[1];
                //
                //           // Convert entire map with possible nested map
                //           Map<String, dynamic> nowMap = Map<String, dynamic>.from(Mapdecoded);
                //
                //           // Safely extract and cast Management map
                //           final managementMap = Map<String, bool>.from(nowMap['Management'] ?? {});
                //
                //           // Determine if isSubAdmin
                //           bool isSubAdmin =
                //               (nowMap['Home'] as bool? ?? false) ||
                //                   (nowMap['Attendance'] as bool? ?? false) ||
                //                   (nowMap['Add Employee'] as bool? ?? false) ||
                //                   (nowMap['Employee List'] as bool? ?? false) ||
                //                   managementMap.values.any((v) => v == true);
                //           final bool isSelected = _selectedIds.contains(employeeProvider.filteredProfiles[index].employeeId);
                //
                //           return InkWell(
                //             onLongPress:  () {
                //               setState(() => _selectionMode = true);
                //               setState(() {
                //                 _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                //               });
                //             },
                //             onTap: () {
                //               if (_selectionMode) {
                //                 setState(() {
                //                   if (isSelected) {
                //                     _selectedIds.remove(employeeProvider.filteredProfiles[index].employeeId);
                //                     if (_selectedIds.isEmpty) _selectionMode = false;
                //                   } else {
                //                     _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                //                   }
                //                 });
                //               } else {
                //                 // normal tap behavior (e.g., open details)
                //               }
                //             },
                //             child: ProfileRow(
                //               // employee: employeeProvider.filteredProfiles[index],
                //               // subAdmin: isSubAdmin,
                //               employee: employeeProvider.filteredProfiles[index],
                //               subAdmin: isSubAdmin,
                //               selectionMode: _selectionMode,
                //               selected: isSelected,
                //               onSelectChanged: (checked) {
                //                 setState(() {
                //                   if (checked == true) {
                //                     _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                //                   } else {
                //                     _selectedIds.remove(employeeProvider.filteredProfiles[index].employeeId);
                //                     if (_selectedIds.isEmpty) _selectionMode = false;
                //                   }
                //                 });
                //               },
                //               onLongPressRow: () {
                //                 setState(() {
                //                   _selectionMode = true;
                //                   _selectedIds.add(employeeProvider.filteredProfiles[index].employeeId);
                //                 });
                //               },
                //             ),
                //           );
                //         },
                //       );
                //     },
                //   ),
                // ),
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
                  await Navigator.push(context, MaterialPageRoute(builder: (context)=>AddEmployee()));
                },
                icon: Icon(Icons.add),
                label: Text(
                  "${AppLocalizations.of(context)!.addEmployee}",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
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

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String formatTimeToHM(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }



  Future<void> CreateExcelFileAndSaveToDownload(EmployeeProvider employeeProvider,List<Employee> validEmployees) async {
    CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.generatingExcelFile}...');
    try {
      var excel = ex.Excel.createExcel();
      var sheet = excel[excel.sheets.keys.first];

      print('test1');

      // Add title/metadata rows
      sheet.appendRow(["${AppLocalizations.of(context)!.employeeDataExport}"]);
      sheet.appendRow(["${AppLocalizations.of(context)!.exportDateAndTime}:", formatDateToYMD(DateTime.now()), formatTimeToHM(DateTime.now())]);
      sheet.appendRow(["${AppLocalizations.of(context)!.totalEmployees}:", validEmployees.length.toString()]);
      sheet.appendRow([]); // Empty row for spacing

      List<String> headers = [
        "${AppLocalizations.of(context)!.id}",
        "${AppLocalizations.of(context)!.name}",
        "${AppLocalizations.of(context)!.empId}",
        "${AppLocalizations.of(context)!.designation}",
        "${AppLocalizations.of(context)!.address}",
        "${AppLocalizations.of(context)!.contactEmail}",
        "${AppLocalizations.of(context)!.contactNumber}",
        "${AppLocalizations.of(context)!.deviceName}",
        "${AppLocalizations.of(context)!.salary}",
        "${AppLocalizations.of(context)!.overtimeRate}",
        "${AppLocalizations.of(context)!.startDate}",
        "${AppLocalizations.of(context)!.startTime}",
        "${AppLocalizations.of(context)!.macAddress}",
        "${AppLocalizations.of(context)!.employeeType}",
        "${AppLocalizations.of(context)!.department}",
        "${AppLocalizations.of(context)!.isLeader}"
      ];
      print('test2');

      sheet.appendRow(headers);

      print('test3');

      // Add rows from your displayed column
      for (var profile in validEmployees) {
        double totalSalary = 0;
        double totalOvertimeRate = 0;

        try {
          Map<String, double> totals = await calculateTotals(
              empId: profile.employeeId,
              macId: profile.macAddress ?? FaceLocalData.adminMacId,
              payPeriod: profile.payPeriod ?? "999"
          );
          totalSalary = totals['totalSalary'] ?? 0;
          totalOvertimeRate = totals['totalOvertimeRate'] ?? 0;
        } catch (e) {
          print('Error calculating totals for ${profile.employeeId}: $e');
          totalSalary = 0;
          totalOvertimeRate = 0;
        }

        // Extract email properly
        String contactEmail = profile.contactEmail?.toString() ?? "";
        String empId = "";
        if (contactEmail.contains('|')) {
          List<String> emailParts = contactEmail.split('|');
          empId = emailParts.length > 1 ? emailParts.last : "";
          contactEmail = emailParts.first;
        }

        String addressText = "";
        try {
          // Try to decode JSON if possible
          final decoded = jsonDecode(profile.address ?? "{}");
          addressText = decoded["des"] ?? "";
        } catch (e) {
          // If it's not valid JSON, use raw value
          addressText = profile.address ?? "";
        }

        List<String> row = [
          profile.id?.toString() ?? "",
          profile.name?.toString().split("<").first ?? "",
          empId.isNotEmpty ? empId : profile.employeeId?.toString() ?? "",
          profile.designation?.toString() ?? "",
          addressText ?? "",
          contactEmail,
          profile.contactNumber?.toString() ?? "",
          profile.deviceName?.toString() ?? "",
          totalSalary.toStringAsFixed(2),
          totalOvertimeRate.toStringAsFixed(2),
          profile.startDate?.toString() ?? "",
          profile.startTime?.toString() ?? "",
          profile.macAddress?.toString() ?? "",
          profile.employeeType?.toString() ?? "",
          profile.department?.toString() ?? "",
          profile.isLeader == 0 ? "No" : "Yes",
        ];

        sheet.appendRow(row);
        print('for loop ${profile.employeeId}');
      }
      print('all added $sheet');




      Directory? downloadsDir = Directory('/storage/emulated/0/Download');
      if (Platform.isIOS) {
        downloadsDir = await getApplicationSupportDirectory();
      }
      print('test4');

      // Generate dynamic file name
      String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      String outputPath = '${downloadsDir.path}/${FaceLocalData.adminMacId}_employees_${DateTime.now().toIso8601String().split('T').first}_${timestamp}.xlsx';

      print('test5');

      File(outputPath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);
      print('test6');

      final box = context.findRenderObject() as RenderBox?;
      await Future.delayed(Duration(milliseconds: 20));
      Navigator.pop(context);

      // Share the file using ShareParams and SharePlus.instance
      final params = ShareParams(
        text: 'All Employee Data Export',
        subject: 'Employee Data',
        files: [XFile(outputPath)],
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        print('All employee data successfully shared');
        DSnackBar.successSnackBar(
          title: "${AppLocalizations.of(context)!.share}",
        );
      } else if (result.status == ShareResultStatus.dismissed) {
        print('All employee data share was dismissed');
        DSnackBar.successSnackBar(
          title: "${AppLocalizations.of(context)!.fileSavedInDownloadsFolder}",
        );
      }

    } catch (e) {
      Navigator.pop(context);
      print('Error in CreateExcelFileAndSaveToDownload: $e');
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
    }
  }

  Future<Map<String, double>> calculateTotals({required String empId,required String macId, required String payPeriod}) async {
    final databaseHelper = faceDatabaseHelper();
    double totalSalary = 0;
    double totalOvertimeRate = 0;
    Map<String,dynamic>? map ;
    if(payPeriod=='999')
    {
      map = await databaseHelper.getEmployeeById(999,macId: macId);
    }
    else
    {
      map = jsonDecode(payPeriod);
    }
    try{
      PayPeriodModel payPeriodModel = PayPeriodModel.fromMap(map!);
      totalSalary = double.tryParse(payPeriodModel.salary??"0")??0;

      try {
        final List<dynamic> decoded = jsonDecode(payPeriodModel.otherSalary??"[]");
        final List<Map<String, dynamic>> list = decoded.cast<Map<String, dynamic>>();

        for (var now in list) {
          totalSalary += double.tryParse(now['amount']) ?? 0.0;
        }
      } catch (e) {
        print("noMap");
        try {
          totalSalary += double.tryParse(payPeriodModel.otherSalary??"0") ?? 0.0;
        } catch (e) {
          print('still error: $e');
        }
      }
      try{
        if(payPeriodModel.selectedOvertimeOption=='1')
        {
          double fullDay = double.tryParse(payPeriodModel.overtimeSalary??"0")??0;
          if(fullDay!=0)
          {
            totalOvertimeRate = fullDay/(double.tryParse(payPeriodModel.name??"8")??8);

          }
        }
        else
        {
          totalOvertimeRate = double.tryParse(payPeriodModel.overtimeFixed??"0")??0;
        }
      }catch(e)
      {
        print('problem with overtime salary');
      }

    }catch(e)
    {
      print('Error Decoding PayPeriod: $e');
    }



    return {
      'totalSalary': totalSalary,
      'totalOvertimeRate': totalOvertimeRate,
    };
  }

  String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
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
        return type; // fallback if unknown
    }
  }


}
