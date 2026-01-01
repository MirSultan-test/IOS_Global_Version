import 'dart:typed_data';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/overtimeemployee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/OvertimeEmployeeDatabase.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/employee.dart';
import '../../../provider/daily_attendance_provider.dart';
import 'edit_overtime_employee.dart';

class OvertimeListScreen extends StatefulWidget {
  const OvertimeListScreen({super.key});

  @override
  State<OvertimeListScreen> createState() => _OvertimeListScreenState();
}

class _OvertimeListScreenState extends State<OvertimeListScreen> {
  @override
  void initState() {
    // print('i am overtimelist screen');
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<DailyAttendanceProvider>(context, listen: false);
      provider.loadOvertimeDataOffline(context,provider.selectedDate!.toIso8601String().split('T').first,
          macID: FaceLocalData.adminMacId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DailyAttendanceProvider>(
      builder: (context, attendanceProvider, child) {
        // final List<OvertimeEmployee> data =
        //     attendanceProvider.filterdOvertimeList;

        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(children: [
            attendanceProvider.isOvertimeLoading
                ? Center(child: CircularProgressIndicator())
                : Padding(
              padding: EdgeInsets.only(top: 45.h, left: 25.w, right: 25.w),
              child: RefreshIndicator(
                onRefresh: () async {
                  attendanceProvider.resetOvertimeLoaded();
                  await attendanceProvider.loadOvertimeData(
                      context,attendanceProvider.selectedDate!.toIso8601String().split('T').first,
                      macID: FaceLocalData.adminMacId); // Replace with your actual refresh method
                },
                child: attendanceProvider.filterdOvertimeList.isEmpty
                    ? ListView(
                  physics: AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 200.h),
                    Center(
                      child: Column(
                        children: [
                          SvgPicture.asset(
                            DIcons.no_overtime,
                            height: 150.h,
                            width: 150.w,
                          ),
                          SizedBox(
                            height: 20.h,
                          ),
                          Text(
                            AppLocalizations.of(context)!.noOvertimeFound,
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
                  itemCount: attendanceProvider.filterdOvertimeList.length,
                  itemBuilder: (context, index) {
                    final GlobalKey _key = GlobalKey();
                    return InkWell(
                      onTap: () => showMessagePopup(context, attendanceProvider.filterdOvertimeList[index]),
                      child: Container(
                        height: 60.h,
                        margin: EdgeInsets.symmetric(vertical: 6),
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: Color(0x1A004368)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 20.h,
                              backgroundImage: MemoryImage(attendanceProvider.filterdOvertimeList[index].values.first.imageFile!),
                            ),
                            SizedBox(width: 20.w),
                            // Name and ID wrapped in an Expanded widget to prevent overflow
                            Text(
                              "${attendanceProvider.filterdOvertimeList[index].values.first.name?.split("<").first}${attendanceProvider.filterdOvertimeList[index].values.first.contactEmail.split('|').length>1?"(${attendanceProvider.filterdOvertimeList[index].values.first.contactEmail.split('|').last})":""}" ,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: DColors.primary,
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              key: _key,
                              onTap: () {
                                _showPopupMenu(context, _key, index, attendanceProvider);
                              },
                              child: SvgPicture.asset(
                                DIcons.row_icon,
                                height: 24.h,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            Positioned(
              right: 20,
              top:0,
              child: FloatingActionButton(
                mini: true,
                elevation: 0,
                highlightElevation: 0,
                backgroundColor: DColors.primary,
                onPressed: () => _showSearchDialog(context, attendanceProvider),
                child: Icon(
                  Icons.search,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ]),
        );
      },
    );
  }

  void _showSearchDialog(BuildContext context, DailyAttendanceProvider provider) {
    String searchQuery = '';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              Icon(Icons.search, color: DColors.primary),
              SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.searchEmployee,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: DColors.primary,
                ),
              ),
            ],
          ),
          content: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            child: TextField(
              autofocus: true,
              onChanged: (value) {
                searchQuery = value;
              },
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.enterEmployeeID,
                prefixIcon: Icon(Icons.person_search, color: DColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: DColors.primary.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: DColors.primary),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (searchQuery.isNotEmpty) {
                  _searchAndHighlightEmployee(searchQuery, provider);
                  Navigator.of(context).pop();
                }

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: DColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.search,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _searchAndHighlightEmployee(String employeeId, DailyAttendanceProvider provider) {
    // Find the employee in the filtered list
    int foundIndex = -1;
    List<Map<OvertimeEmployee,Employee>> newOvertimeList = [];
    for (int i = 0; i < provider.filterdOvertimeList.length; i++) {
      if (provider.filterdOvertimeList[i].values.first.name!.toLowerCase().contains(employeeId.toLowerCase())||provider.filterdOvertimeList[i].values.first.contactEmail.toLowerCase().split("|").last.contains(employeeId.toLowerCase())) {
        newOvertimeList.add(provider.filterdOvertimeList[i]);
        break;
      }
    }
    if(newOvertimeList.isNotEmpty)
    {
      provider.setfilterOvertimeList(newOvertimeList);
      // provider.filterdOvertimeList = newOvertimeList;
      if(!mounted)
      {
        return;
      }
      setState(() {
      });
    }
  }

  void showMessagePopup(BuildContext context, Map<OvertimeEmployee,Employee> empMap) {
    Employee employee = empMap.values.first;
    OvertimeEmployee overtimeEmployee = empMap.keys.first;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow(' ${AppLocalizations.of(context)!.id}', employee.employeeId.toString() ?? 'Not specified'),
                _buildInfoRow(AppLocalizations.of(context)!.employeeID, employee.contactEmail.split("|").length>1?employee.contactEmail.split("|").last:""),
                if (employee.name != null) _buildInfoRow(AppLocalizations.of(context)!.name, employee.name!.split('<').first!),
                if (employee.department != null) _buildInfoRow(AppLocalizations.of(context)!.department, employee.department!),
                SizedBox(height: 16),
                _buildInfoRow(AppLocalizations.of(context)!.date, overtimeEmployee.date?.split('T').first ?? AppLocalizations.of(context)!.notSet),
                _buildInfoRow(AppLocalizations.of(context)!.startTime, overtimeEmployee.start_time.toString()),
                _buildInfoRow(AppLocalizations.of(context)!.endTime, overtimeEmployee.end_time),
                // if (employee.duration != null)
                //   _buildInfoRow('Duration', '${employee.duration} minutes'),
                SizedBox(height: 16),
                if (overtimeEmployee.reason != null) _buildInfoRow(AppLocalizations.of(context)!.reason, overtimeEmployee.reason!),
                if (overtimeEmployee.approved_by != null) _buildInfoRow(AppLocalizations.of(context)!.approvedBy, overtimeEmployee.approved_by!),
                // if (employee.status != null)
                //   _buildInfoRow('Status', employee.approved_by!),
                // if (employee.paid != null)
                //   _buildInfoRow('Paid', employee.approved_by!),
                // if (employee.deviceMAC != null) ...[
                //   SizedBox(height: 16),
                //   _buildInfoRow('Device MAC', employee.deviceMAC!),
                // ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showPopupMenu(BuildContext context, GlobalKey key, int index, DailyAttendanceProvider provider) async {
    final RenderBox renderBox = key.currentContext?.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero); // Get the position of the widget
    final size = renderBox.size; // Get the size of the widget
    print("${size.height},${size.width}");
    final selection = await showMenu(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      context: context,
      position: RelativeRect.fromLTRB(
        (MediaQuery.of(context).size.width / 2), // X position, centered
        offset.dy - 10 + 2 * size.height, // Y position, just below the widget
        (MediaQuery.of(context).size.width / 2),
        offset.dy + size.height + 100,
      ),
      items: [
        PopupMenuItem(
          value: 'edit',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: SvgPicture.asset(DIcons.edit_overtime, height: 20.sp),
                minLeadingWidth: 20,
                dense: true,
                title: Text(
                  AppLocalizations.of(context)!.edit,
                  style: TextStyle(fontSize: 12.sp),
                ),
                titleTextStyle: TextStyle(
                  fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                  fontWeight: FontWeight.w500,
                  color: DColors.primary,
                ),
              ),
              // Bottom border for the first item
              Divider(height: 1, thickness: 1, color: Colors.grey.withOpacity(0.2)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: SvgPicture.asset(DIcons.remove_overtime, height: 20.sp),
            minLeadingWidth: 20,
            dense: true,
            title: Text(AppLocalizations.of(context)!.remove, style: TextStyle(fontSize: 12.sp)),
            titleTextStyle: TextStyle(
              fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ),
      ],
      elevation: 8.0,
    );

    if (selection == 'edit') {
      await Navigator.push(context, MaterialPageRoute(builder: (context) => EditOvertimeEmployee(index: index)));
      await provider.loadOvertimeData(context,provider.selectedDate!.toIso8601String().split('T').first,
          macID: FaceLocalData.adminMacId);
      // Edit functionality (you can pass new name/image to onEdit)
    } else if (selection == 'delete') {
      // Close menu before opening the delete dialog
      _showDeleteDialog(context, index);
    }
  }

  void _showDeleteDialog(BuildContext context, int index) {
    // final employeeProvider = Provider.of<EmployeeProvider>(
    //   context,
    //   listen: false,
    // );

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
                    fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)!.doYouWantToDeleteThisEmployeeFromOvertime} ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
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
                          // print('id : ${widget.employee.employeeId}');
                          //
                          // employeeProvider.deleteEmployee(widget.employee.employeeId);
                          final provider = Provider.of<DailyAttendanceProvider>(context, listen: false);
                          // await Future.delayed(Duration(seconds: 1));
                          await provider.deleteOvertimeData(
                              oEmployee: provider.filterdOvertimeList[index].keys.first, macId: FaceLocalData.adminMacId);
                          provider.resetOvertimeLoaded();

                          provider.loadOvertimeData(context,provider.selectedDate!.toIso8601String().split('T').first,
                              macID: FaceLocalData.adminMacId);

                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.warning,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(width: 1, color: DColors.warning),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: DColors.warning),
                          ),
                        ),
                        child: Text(AppLocalizations.of(context)!.remove),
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
                        child:  Text(AppLocalizations.of(context)!.cancel),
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

  Future<Uint8List?> LoadImageBytes(String employeeId) async {
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    bool haveOrNot = employeeProvider.profiles.any((e) => e.employeeId == employeeId.toString());
    if (haveOrNot) {
      return employeeProvider.profiles.firstWhere((e) => e.employeeId == employeeId).imageFile;
    }

    return null;
  }

  Future<String?> LoadNames(String employeeId) async {
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    bool haveOrNot = employeeProvider.profiles.any((e) => e.employeeId == employeeId.toString());
    if (haveOrNot) {
      return employeeProvider.profiles.firstWhere((e) => e.employeeId == employeeId).name?.split("<").first;
    }

    return null;
  }

  Future<String?> LoadCustomId(String employeeId) async {
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

    // Check if the employeeId exists in the profiles list
    bool haveOrNot = employeeProvider.profiles.any((e) => e.employeeId == employeeId.toString());

    if (haveOrNot) {
      // Find the employee with the matching employeeId
      var employee = employeeProvider.profiles.firstWhere((e) => e.employeeId == employeeId);

      // Check if contactEmail exists and contains the delimiter '|'
      if (employee.contactEmail != null && employee.contactEmail.split("|").length > 1) {
        return employee.contactEmail!.split("|").last; // Return the last part after splitting
      }
    }

    return null;
  }
}
