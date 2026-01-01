import 'dart:async';
import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../models/employee.dart';
import '../../../../provider/addemployeeprovider.dart';
import '../../../../widgets/employee_management_guide_page.dart';
import 'employee_management_screen.dart';

class EmployeeListManagement extends StatefulWidget {
  EmployeeListManagement({Key? key}) : super(key: key);

  @override
  _EmployeeManagementScreenState createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeListManagement> {
  final TextEditingController _searchController = TextEditingController();
  List<Employee> _allEmployees = [];
  List<Employee> _filteredEmployees = [];
  Set<String> _selectedEmployeeIds = {};
  bool _isMultiSelectMode = false;
  Map<String, dynamic> _activeFilters = {};
  bool _isLoading = true;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _searchController.addListener(_onSearchChanged);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _startSyncTimer();
    // });
  }

  // void _startSyncTimer() {
  //   // Cancel any existing timer first
  //   _syncTimer?.cancel();
  //
  //   if (mounted) {
  //     _syncTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
  //       await Provider.of<EmployeeProvider>(context, listen: false)
  //           .startSyncIfNeeded();
  //     });
  //   }
  // }

  @override
  void dispose() {
    _searchController.dispose();
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadEmployees() async {

    final provider =
    await Provider.of<EmployeeProvider>(context, listen: false);
    await Future.delayed(Duration(milliseconds: 200));
    provider.clearSearchController();

    _allEmployees = provider.filteredProfiles;
    _filteredEmployees = List.from(_allEmployees);

    setState(() {
      _isLoading = false;
    });
  }

  void _onSearchChanged() {
    _filterEmployees();
  }

  void _filterEmployees() {
    final String query = _searchController.text.toLowerCase();
    print('query: $query');

    setState(() {
      if (query.isEmpty && _activeFilters.isEmpty) {
        print('ifQuery');
        _filteredEmployees = List<Employee>.from(_allEmployees);
        // print('length: ${_filteredEmployees.length}');
      } else {
        print('elseQuery');
        _filteredEmployees = _allEmployees.where((employee) {
          print('name: ${employee.name!.split("<").first.toLowerCase()}');
          bool matchesSearch =
              query.isEmpty || employee.name!.split("<").first.toLowerCase().contains(query)||employee.contactEmail.toString().toLowerCase().split('|').last.contains(query);
          print('matchesSearch : $matchesSearch');

          bool matchesFilters = true;

          print('before department filter');
          // Apply designation filter
          if (_activeFilters.containsKey('designation') &&
              _activeFilters['designation'] != null) {
            print('designation : ${employee.designation} and activeFilters: ${_activeFilters['designation']}');
            matchesFilters = matchesFilters &&
                employee.department?.toLowerCase() == _activeFilters['designation'].toLowerCase();
          }

// Apply employee type filter
          if (_activeFilters.containsKey('employeeType') &&
              _activeFilters['employeeType'] != null) {
            matchesFilters = matchesFilters &&
                employee.employeeType?.toLowerCase() == _activeFilters['employeeType'].toLowerCase();
          }

// Apply address filter
          if (_activeFilters.containsKey('address') &&
              _activeFilters['address'] != null &&
              _activeFilters['address'] != 'All') {

            String onlyAddress = "";
            try{
              Map<String, dynamic> tempAddress = jsonDecode(employee.address ?? "{}");
              onlyAddress = tempAddress['des']??"";
            }
            catch(e)
            {
              onlyAddress = employee.address ??"";
              print('error address parsing');
            }
            matchesFilters =
                matchesFilters && onlyAddress.toLowerCase().trim() == _activeFilters['address'].toString().toLowerCase().trim();
          }

// // Apply addedBy filter
//           if (_activeFilters.containsKey('addedBy') &&
//               _activeFilters['addedBy'] != null &&
//               _activeFilters['addedBy'] != 'All') {
//             matchesFilters =
//                 matchesFilters && employee.addedBy == _activeFilters['addedBy'];
//           }

          // Apply start date (from) filter
          if (_activeFilters.containsKey('hireDateFrom') &&
              _activeFilters['hireDateFrom'] != null &&
              employee.startDate != null) {
            final employeeDate = DateTime.tryParse(employee.startDate!);
            print('startDate : ${employee.startDate} employeeDate: $employeeDate and activeFilters: ${_activeFilters['hireDateFrom']}');
            if (employeeDate != null) {
              matchesFilters = matchesFilters &&
                  employeeDate.isAfter(_activeFilters['hireDateFrom']);
            } else {
              matchesFilters = false; // Invalid date, exclude
            }
          }

// Apply start date (to) filter
          if (_activeFilters.containsKey('hireDateTo') &&
              _activeFilters['hireDateTo'] != null &&
              employee.startDate != null) {
            final employeeDate = DateTime.tryParse(employee.startDate!);
            if (employeeDate != null) {
              matchesFilters = matchesFilters &&
                  employeeDate.isBefore(_activeFilters['hireDateTo']);
            } else {
              matchesFilters = false; // Invalid date, exclude
            }
          }

          return matchesSearch && matchesFilters;
        }).toList();
      }
    });
  }

  void _toggleEmployeeSelection(String employeeId) {
    setState(() {
      if (_selectedEmployeeIds.contains(employeeId)) {
        _selectedEmployeeIds.remove(employeeId);
        if (_selectedEmployeeIds.isEmpty) {
          _isMultiSelectMode = false;
        }
      } else {
        _selectedEmployeeIds.add(employeeId);
      }
    });
  }

  void _onEmployeeTap(String employeeId) {
    if (_isMultiSelectMode) {
      _toggleEmployeeSelection(employeeId);
    } else {
      // Navigate to employee details or perform single selection action
      _selectedEmployeeIds = {employeeId};
      _navigateToRulesPage();
    }
  }

  void _onEmployeeLongPress(String employeeId) {
    setState(() {
      _isMultiSelectMode = true;
      _toggleEmployeeSelection(employeeId);
    });
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildFilterBottomSheet(),
    );
  }

  Widget _buildFilterBottomSheet() {
    final provider = Provider.of<AddEmployeeProvider>(context, listen: false);
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final designations = employeeProvider.profiles.map((e)=>e.department).toSet().toList();

    final employeeTypes = provider.employeeTypes;

    // final addedByOptions = ['All', 'Admin', 'HR Manager', 'System'];
    final addedByOptions = employeeProvider.profiles.map((e) => e.addedBy).toSet().toList();

    // final addresses = ['All', 'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi'];
    // final addresses = employeeProvider.profiles.map((e)=>e.address?.toLowerCase()).toSet().toList();
    final addresses = employeeProvider.profiles
        .map((e) {
      try {
        final tempAddress = jsonDecode(e.address ?? "{}");
        return (tempAddress['des'] ?? '').toString().toLowerCase();
      } catch (err) {

        return (e.address ?? '').toLowerCase();
      }
    })
        .where((addr) => addr.toString().isNotEmpty)
        .toSet()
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
                        AppLocalizations.of(context)!.filterOptions,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.primary,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: DColors.primary),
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
                        // Department filter
                        Text(AppLocalizations.of(context)!.departments,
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
                                _activeFilters['designation'] == designation;
                            return FilterChip(
                              label: Text(
                                designation??"${AppLocalizations.of(context)!.noDesignation}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color:
                                  isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  _activeFilters['designation'] =
                                  selected ? designation : null;
                                });
                                _filterEmployees();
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
                                _activeFilters['employeeType'] == type;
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
                                  _activeFilters['employeeType'] =
                                  selected ? type : 'All';
                                });
                                _filterEmployees();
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
                                _activeFilters['address'] == location;
                            return FilterChip(
                              label: Text(
                                location.toString()??"No address",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color:
                                  isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  _activeFilters['address'] =
                                  selected ? location : 'All';
                                });
                                _filterEmployees();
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
                        Text(AppLocalizations.of(context)!.startDateRange,
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: DColors.primary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateButton(
                                label: AppLocalizations.of(context)!.fromDate,
                                date: _activeFilters['hireDateFrom'] ??
                                    DateTime.now(),
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                    _activeFilters['hireDateFrom'] ??
                                        DateTime.now(),
                                    firstDate: DateTime(2010),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setSheetState(() {
                                      _activeFilters['hireDateFrom'] = picked;
                                    });
                                    _filterEmployees();
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: _buildDateButton(
                                label: AppLocalizations.of(context)!.toDate,
                                date: _activeFilters['hireDateTo'] ??
                                    DateTime.now(),
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: _activeFilters['hireDateTo'] ??
                                        DateTime.now(),
                                    firstDate: DateTime(2010),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setSheetState(() {
                                      _activeFilters['hireDateTo'] = picked;
                                    });
                                    _filterEmployees();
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
                                onPressed: () {
                                  setSheetState(() {
                                    _activeFilters = {};
                                  });
                                  _filterEmployees();
                                  Navigator.pop(context);
                                },
                                child: Text(AppLocalizations.of(context)!.clearAll,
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
                                  _filterEmployees();
                                },
                                child: Text(AppLocalizations.of(context)!.applyFilters,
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

  Future<void> _navigateToRulesPage() async {
    // Get the selected employees
    List<Employee> selectedEmployees = _allEmployees
        .where((employee) => _selectedEmployeeIds.contains(employee.employeeId))
        .toList();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EmployeeManagementScreen(selectedEmployees: selectedEmployees),
      ),
    );
    print('clearIds');
    _selectedEmployeeIds.clear();
    _isMultiSelectMode = false;
    _loadEmployees();


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.employeeManagement,
          style:
          TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        actions: _isMultiSelectMode
            ? [
          IconButton(
            icon: Icon(Icons.check, color: DColors.primary),
            onPressed: _selectedEmployeeIds.isNotEmpty
                ? _navigateToRulesPage
                : null,
          ),
          SizedBox(
            width: 10.h,
          )
          // IconButton(
          //   icon: Icon(Icons.close, color: Colors.red),
          //   onPressed: () {
          //     setState(() {
          //       _isMultiSelectMode = false;
          //       _selectedEmployeeIds.clear();
          //     });
          //   },
          // ),
        ]
            : [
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
                    builder: (context) => EmployeeManagementGuidePage(),));
            },
          ),
          SizedBox(width: 10,)
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '${AppLocalizations.of(context)!.selectEmployeeForWorkType}',
              style: TextStyle(color: DColors.fBlack, fontSize: 14.sp),
              textAlign: TextAlign.left,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.searchEmployee,
                        hintStyle: TextStyle(fontSize: 11.sp),
                        suffixIcon: Icon(Icons.search, color: Colors.grey[400]),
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
                    onPressed: _showFilterDialog,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          if (_isMultiSelectMode)
            Container(
              padding: EdgeInsets.only(right: 25.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    AppLocalizations.of(context)!.selectAll,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: DColors.primary,
                    ),
                  ),
                  SizedBox(
                    width: 10.w,
                  ),
                  Checkbox(
                    value: _selectedEmployeeIds.length ==
                        _filteredEmployees.length,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          // Select all
                          _selectedEmployeeIds = _filteredEmployees
                              .map((e) => e.employeeId)
                              .toSet();
                        } else {
                          // Deselect all
                          _selectedEmployeeIds.clear();
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          SizedBox(height: 5.h),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.separated(
              itemCount: _filteredEmployees.length,
              itemBuilder: (context, index) {
                final employee = _filteredEmployees[index];
                final isSelected =
                _selectedEmployeeIds.contains(employee.employeeId);

                return ListTile(
                  contentPadding:
                  EdgeInsets.only(left: 30.sp, right: 25.sp),
                  leading:CircleAvatar(
                    radius: 20.h,
                    backgroundImage: (employee.imageFile != null &&
                        employee.imageFile!.isNotEmpty)
                        ? MemoryImage(employee.imageFile!) as ImageProvider
                        : AssetImage(DIcons.profile_image),
                  ),
                  title: Text(
                    "${employee.name!.split("<").first} ${employee.contactEmail.toString().split('|').length>1?"(${employee.contactEmail.toString().split('|').last})":""}",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12.sp,
                      color: DColors.primary,
                    ),
                  ),
                  trailing: _isMultiSelectMode
                      ? Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      _toggleEmployeeSelection(employee.employeeId);
                    },
                  )
                      : null,
                  selected: isSelected,
                  onTap: () => _onEmployeeTap(employee.employeeId),
                  onLongPress: () =>
                      _onEmployeeLongPress(employee.employeeId),
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return SizedBox(
                  height: 10.h,
                );
              },
            ),
          ),
        ],
      ),
      // floatingActionButton: _isMultiSelectMode && _selectedEmployeeIds.isNotEmpty
      //     ? FloatingActionButton.extended(
      //   onPressed: _navigateToRulesPage,
      //   label: const Text('Continue'),
      //   icon: const Icon(Icons.arrow_forward),
      // )
      //     : null,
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
