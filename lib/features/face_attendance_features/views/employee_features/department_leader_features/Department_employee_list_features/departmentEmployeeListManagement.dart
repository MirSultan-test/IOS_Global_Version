import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/utility/internet_manager/network_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../models/alphabet_sort_order.dart';
import '../../../../provider/addemployeeprovider.dart';
import 'faceProfileRow.dart';

class Departmentemployeelistmanagement extends StatefulWidget {
  final Map<String,dynamic> permissions;
  Departmentemployeelistmanagement({super.key,required this.permissions});

  @override
  State<Departmentemployeelistmanagement> createState() =>
      _DepartmentemployeelistmanagementState();
}

class _DepartmentemployeelistmanagementState
    extends State<Departmentemployeelistmanagement> {
  // bool alreadyGetting = false;
  DateTime? _lastNoInternetToast;

  Future<bool> checkInternet({Duration cacheDuration = const Duration(minutes: 30)}) async {
    bool hasConnection = await haveInternetConnect();
    if (!hasConnection) {
      print('No base internet connection.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final lastCheckMillis = prefs.getInt('last_successful_api_check_el');
    print('lastCheckMillis : $lastCheckMillis');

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

  Future<bool> haveInternetConnect() async {
    return InternetManager.instance.isConnected();
  }

  Future<void> _clearPreviousFilter() async
  {
    final employeeProvider = Provider.of<EmployeeProvider>(context,listen: false);
    employeeProvider.activeFilters.clear();
    employeeProvider.clearAscendingAndDescending();
    employeeProvider.clearSearchController();
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      final empProvider = Provider.of<EmployeeProvider>(context,listen: false);
      empProvider.getOnlyOneDepartment(FaceLocalData.employeeDepartment);

      _clearPreviousFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
      builder:
          (BuildContext context, EmployeeProvider provider, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            // actions: [
            //   IconButton(
            //     icon: Icon(Icons.refresh),
            //     onPressed: () async {
            //       if (alreadyGetting) {
            //         DSnackBar.informationSnackBar(
            //             title: "Please wait ...");
            //         return;
            //       }
            //       provider.setLoading(true);
            //
            //
            //       alreadyGetting = true;
            //       bool hasInternet = await checkInternet();
            //       if (!hasInternet) {
            //         DSnackBar.errorSnackBar(title: "No internet connection. ");
            //         alreadyGetting = false;
            //         provider.setLoading(false);
            //         return;
            //       }
            //
            //
            //
            //       await provider.GetAllEmployeeFromApi(context,fromAdminNavigation: false,macId: FaceLocalData.employeeMacId);
            //       print('FaceLocalData department : ${FaceLocalData.employeeDepartment}');
            //       provider.getOnlyOneDepartment(FaceLocalData.employeeDepartment);
            //       setState(() {
            //       });
            //       alreadyGetting = false;
            //
            //     },
            //   ),
            // ],
            title: Text(
              "${AppLocalizations.of(context)?.employeeList}",
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child:  Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: TextField(
                          controller: provider.searchController,
                          decoration: InputDecoration(
                            hintText: '${AppLocalizations.of(context)?.searchEmployee}',
                            hintStyle: TextStyle(fontSize: 11.sp),
                            suffixIcon: (provider.searchController.text.isEmpty)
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
                                provider.clearSearchController();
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
                    const SizedBox(width: 10),
                    Container(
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
                          _showFilterDialog(provider);
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20.h,
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      // if (alreadyGetting) {
                      //   DSnackBar.informationSnackBar(
                      //       title: "${AppLocalizations.of(context)?.pleaseWait} ...");
                      //   return;
                      // }
                      provider.setLoading(true);


                      // alreadyGetting = true;
                      bool hasInternet = await checkInternet();
                      if (!hasInternet) {
                        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.noInternet}. ");
                        // alreadyGetting = false;
                        provider.setLoading(false);
                        return;
                      }



                      await provider.GetAllEmployeeFromApi(context,fromAdminNavigation: false,macId: FaceLocalData.employeeMacId);
                      // print('FaceLocalData department : ${FaceLocalData.employeeDepartment}');
                      provider.getOnlyOneDepartment(FaceLocalData.employeeDepartment);
                      provider.activeFilters = {};
                      setState(() {
                      });
                      // alreadyGetting = false;

                    },
                    child: provider.filterDepartment.isEmpty?SingleChildScrollView(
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
                              Text('${AppLocalizations.of(context)?.noEmployeeFound}'),
                            ],
                          ),
                        ),
                      ),
                    ):Column(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (provider.isLoading) {
                                return Center(child: CircularProgressIndicator());
                              }

                              if (provider.filterDepartment.isEmpty) {
                                return Center(child: Text('${AppLocalizations.of(context)?.noEmployeeFound}'));
                              }

                              return ListView.builder(
                                itemCount: provider.filterDepartment.length,
                                itemBuilder: (context, index) {
                                  // print(
                                  //     "payPeriodhere:${provider.department[index].payPeriod}");
                                  return FaceProfileRow(
                                    employee: provider.filterDepartment[index],
                                    index: index,
                                    permissions: widget.permissions,

                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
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

  void _showFilterDialog(EmployeeProvider employeeProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildFilterBottomSheet(employeeProvider),
    );
  }

  Widget _buildFilterBottomSheet(EmployeeProvider employeeProvider) {
    final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
    final designations = employeeProvider.department.map((e)=>e.department).toSet().toList();

    final employeeTypes = provider.employeeTypes;

    // final addedByOptions = ['All', 'Admin', 'HR Manager', 'System'];
    final addedByOptions =
    employeeProvider.department.map((e) => e.addedBy).toSet().toList();

    // final addresses = ['All', 'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi'];
    final List<String> addresses = employeeProvider.department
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
                        '${AppLocalizations.of(context)?.filterOptions}',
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
                            employeeProvider.filterDeptEmployees();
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
                            employeeProvider.filterDeptEmployees();
                          },
                        ),
                        SizedBox(height:16 ,),

                        // Department filter
                        Text('${AppLocalizations.of(context)?.departments}',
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
                                designation??"${AppLocalizations.of(context)?.noDepartment}",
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
                                employeeProvider.filterDeptEmployees();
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
                        Text('${AppLocalizations.of(context)?.employeeType}',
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
                                employeeProvider.filterDeptEmployees();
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
                        Text('${AppLocalizations.of(context)?.address}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: addresses.map((location) {
                            final isSelected =
                                employeeProvider.activeFilters['address'].toString().toLowerCase() == location;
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
                                employeeProvider.filterDeptEmployees();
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
                        Text('${AppLocalizations.of(context)?.startDateRange}',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateButton(
                                label: '${AppLocalizations.of(context)?.fromDate}',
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
                                    employeeProvider.filterDeptEmployees();
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: _buildDateButton(
                                label: '${AppLocalizations.of(context)?.toDate}',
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
                                    employeeProvider.filterDeptEmployees();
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
                                  employeeProvider.filterDeptEmployees();
                                  setState(() {
                                  });
                                  Navigator.pop(context);
                                },
                                child: Text('${AppLocalizations.of(context)?.clearAll}',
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
                                child: Text('${AppLocalizations.of(context)?.applyFilters}',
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
          '${AppLocalizations.of(context)?.alphabeticalFiltering}',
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
              child: Text("${AppLocalizations.of(context)?.normal}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)?.aToZ}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)?.zToA}",style: TextStyle(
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

  Widget employeeIdsFilterWidget(
      BuildContext context,
      EmployeeIdSortOrder selectedOrder,
      void Function(EmployeeIdSortOrder) onChanged,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppLocalizations.of(context)?.employeeIdFiltering}',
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
              child: Text("${AppLocalizations.of(context)?.normal}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)?.aToZ}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0,vertical: 12.0),
              child: Text("${AppLocalizations.of(context)?.zToA}",style: TextStyle(
                fontSize: 12.sp,
              ),),
            ),
          ],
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
        return type; // fallback if unknown
    }
  }

}
