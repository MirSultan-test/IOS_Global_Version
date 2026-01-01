import 'package:com.grozziie.printer/features/face_attendance_features/models/employee.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../services/admin_login_service.dart';


class DepartmentAbsentList extends StatefulWidget {
  @override
  State<DepartmentAbsentList> createState() => _DepartmentAbsentListState();
}

class _DepartmentAbsentListState extends State<DepartmentAbsentList> {
  final loginService = AdminLoginService();
  bool _isSending = false;
  bool _isLoading = false;
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  bool isSelectionMode = false;
  Set<int> selectedIndexes = {};

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  void clearEverything() {
    subjectController.clear();
    bodyController.clear();
    isSelectionMode = false;
    selectedIndexes.clear();
    setState(() {});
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
          appBar:AppBar(
            title: Text('${AppLocalizations.of(context)?.absentList}',style: TextStyle(fontSize: 16.sp,color: DColors.black.withOpacity(0.5)),),
            centerTitle: true,
          ),
          backgroundColor: Colors.white,
          body: Stack(children:[_isLoading
              ? Center(
            child: CircularProgressIndicator(),
          )
              : Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (isSelectionMode)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            if (selectedIndexes.length ==
                                provider.absentList.length) {
                              // All are selected → Deselect All
                              selectedIndexes.clear();
                              isSelectionMode = false;
                            } else {
                              // Not all selected → Select All
                              selectedIndexes = Set<int>.from(
                                  List.generate(
                                      provider.absentList.length,
                                          (i) => i));
                            }
                          });
                        },
                        icon: Icon(
                          selectedIndexes.length ==
                              provider.absentList.length
                              ? Icons.clear
                              : Icons.check_box,
                          color: DColors.primary,
                          size: 20,
                        ),
                        label: Text(
                          selectedIndexes.length ==
                              provider.absentList.length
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
                // SizedBox(height: 25.h,),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await provider.loadAttendance(context,macId: FaceLocalData.employeeMacId);
                    },
                    child: provider.absentList.isEmpty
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
                              SizedBox(height: 20.h,),
                              Text(
                                '${AppLocalizations.of(context)?.noEmployeeAbsent}',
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
                      itemCount: provider.absentList.length,
                      itemBuilder: (context, index) {
                        final GlobalKey _key = GlobalKey();
                        final isSelected =
                        selectedIndexes.contains(index);

                        return InkWell(
                          // onLongPress: () {
                          //   setState(() {
                          //     isSelectionMode = true;
                          //     selectedIndexes.add(index);
                          //   });
                          // },
                          // onTap: () {
                          //   if (isSelectionMode) {
                          //     setState(() {
                          //       if (isSelected) {
                          //         selectedIndexes.remove(index);
                          //         if (selectedIndexes.isEmpty)
                          //           isSelectionMode = false;
                          //       } else {
                          //         selectedIndexes.add(index);
                          //       }
                          //     });
                          //   }
                          //
                          // },
                          child: Container(
                            height: 60.h,
                            margin:
                            EdgeInsets.symmetric(vertical: 6),
                            padding: EdgeInsets.symmetric(
                                horizontal: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blue.shade50
                                  : Colors.white,
                              borderRadius:
                              BorderRadius.circular(9),
                              border: Border.all(
                                  color: Color(0x1A004368)),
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
                                          selectedIndexes
                                              .add(index);
                                        } else {
                                          selectedIndexes
                                              .remove(index);
                                          if (selectedIndexes
                                              .isEmpty)
                                            isSelectionMode = false;
                                        }
                                      });
                                    },
                                  ),
                                CircleAvatar(
                                  radius: 20.h,
                                  backgroundImage: MemoryImage(
                                      provider.absentList[index]
                                          .imageFile!),
                                ),
                                SizedBox(width: 20.w),
                                Text(
                                  provider
                                      .absentList[index].name!.split("<").first,
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: DColors.primary),
                                ),

                                Text(
                                  provider
                                      .absentList[index].contactEmail.split("|").length>1? "(${provider.absentList[index].contactEmail.split("|").last})"
                                      :"",
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: DColors.primary),
                                ),

                                Spacer(),
                                // if (!isSelectionMode)
                                //   GestureDetector(
                                //     key: _key,
                                //     onTap: () {
                                //       selectedIndexes.add(index);
                                //       showMessagePopup(context,
                                //           "Send",provider );
                                //     },
                                //     child: SvgPicture.asset(
                                //       DIcons.message,
                                //       height: 24.h,
                                //     ),
                                //   ),

                                SizedBox(width: 5.w,),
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
            // Floating Search Button
            // Positioned(
            //   right: 20,
            //   top:0,
            //   child: FloatingActionButton(
            //     mini: true,
            //     elevation: 0,
            //     highlightElevation: 0,
            //     backgroundColor: DColors.primary,
            //     onPressed: () => _showSearchDialog(context, provider),
            //     child: Icon(
            //       Icons.search,
            //       color: Colors.white,
            //       size: 20,
            //     ),
            //   ),
            // ),

          ]),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.all(20.h),
            child: SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (isSelectionMode && selectedIndexes.isNotEmpty) {
                    showMessagePopup(
                        context, "${AppLocalizations.of(context)?.send} (${selectedIndexes.length})", provider);
                  } else {
                    selectedIndexes = Set<int>.from(
                        List.generate(provider.absentList.length, (i) => i));
                    showMessagePopup(context, "${AppLocalizations.of(context)?.sendToAll}", provider);
                  }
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
                '${AppLocalizations.of(context)?.searchEmployee}',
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
                hintText: '${AppLocalizations.of(context)?.enterEmployeeID}',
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
                '${AppLocalizations.of(context)?.cancel}',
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
                '${AppLocalizations.of(context)?.search}',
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
    List<Employee> newAbsentList = [];
    for (int i = 0; i < provider.absentList.length; i++) {
      if (provider.absentList[i].name!.toLowerCase().contains(employeeId.toLowerCase())||provider.absentList[i].employeeId.toLowerCase().contains(employeeId.toLowerCase())||provider.absentList[i].contactEmail.split("|").last.contains(employeeId.toLowerCase())) {
        newAbsentList.add(provider.absentList[i]);
        break;
      }
    }
    if(newAbsentList.isNotEmpty)
    {
      provider.absentList = newAbsentList;
      if(!mounted)
      {
        return;
      }
      setState(() {
      });
    }
  }

  void showMessagePopup(BuildContext context, String message,
      EmployeeAttendanceProvider provider) {
    // Reset the sending state before showing the dialog
    _isSending = false;
    final absentList = provider.absentList;
    final List<String> employeeIdList =
    selectedIndexes.map((i) => absentList[i].employeeId).toList();

    print('Selected Employee IDs: $employeeIdList');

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
                width: MediaQuery
                    .of(context)
                    .size
                    .width,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)?.employeeIDs}:",
                        style: TextStyle(fontSize: 14.sp,color: DColors.popUpBody),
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
                              children: absentList
                                  .where((e) => employeeIdList.contains(e.employeeId))
                                  .map((employee) {
                                return Chip(
                                  label: Text(
                                    employee.employeeId,
                                    style: TextStyle(fontSize: 10.sp,color: DColors.popUpBody),
                                  ),
                                  backgroundColor: DColors.primary.withOpacity(0.1),
                                  labelStyle: TextStyle(
                                    color: DColors.popUpBody,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  deleteIcon: Icon(Icons.close, size: 10.sp, color: DColors.primary),
                                  onDeleted: () {
                                    dialogSetState(() {
                                      employeeIdList.remove(employee.employeeId);
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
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
                                  color:
                                  _isSending ? Colors.grey : DColors.primary,
                                  fontSize: Theme
                                      .of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.fontSize,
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
                                      title: "${AppLocalizations.of(context)?.pleaseFillOutMessage}");
                                  return;
                                }
                                if (employeeIdList.isEmpty) {
                                  Navigator.pop(context);
                                  DSnackBar.informationSnackBar(
                                      title: "${AppLocalizations.of(context)?.noEmployeesSelected}");
                                  return;
                                }
                                print('before sending: $employeeIdList');

                                dialogSetState(() {
                                  _isSending = true;
                                });

                                await loginService.notifyLateEmployees(
                                    employeeIds: employeeIdList,
                                    deviceMAC:
                                    FaceLocalData.employeeMacId.toString(),
                                    title: "${AppLocalizations.of(context)?.absentNotification}",
                                    messageBody:
                                    bodyController.text.toString());

                                if (context.mounted) {
                                  Navigator.pop(context);
                                  showSuccessPopup(context, employeeIdList);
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
                                  fontSize: Theme
                                      .of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.fontSize,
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
    print('Employee IDs: $employeeIds');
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
              Text("${AppLocalizations.of(context)?.messageSent}",style: TextStyle(color: Colors.black.withOpacity(0.6),fontSize: 20.sp),textAlign: TextAlign.center,),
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
                  style: TextStyle(
                      color: DColors.popUpBody
                  ),
                ),
                SizedBox(height: 12),
                ...employeeIds.map(
                      (id) =>
                      Row(
                        children: [
                          Icon(Icons.person, color: Colors.grey, size: 18),
                          SizedBox(width: 6),
                          Text(id, style: TextStyle(fontWeight: FontWeight
                              .w500,color: DColors.popUpBody)),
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

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

}