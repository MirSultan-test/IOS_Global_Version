import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../models/overtimeemployee.dart';
import '../../../widgets/date_picker.dart';

class EditOvertimeEmployee extends StatefulWidget {
  int index;

  EditOvertimeEmployee({required this.index, super.key});

  @override
  State<EditOvertimeEmployee> createState() => _EditOvertimeEmployeeState();
}

class _EditOvertimeEmployeeState extends State<EditOvertimeEmployee> {
  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _empIdController = TextEditingController();

  final TextEditingController _departmentController = TextEditingController();

  TimeOfDay _fselectedTime = TimeOfDay.now();

  TimeOfDay _sselectedTime = TimeOfDay.now();

  @override
  void dispose() {
    // TODO: implement dispose

    _nameController.dispose();
    _empIdController.dispose();
    _departmentController.dispose();

    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final provider =
        Provider.of<DailyAttendanceProvider>(context, listen: false);
    initializeAll(provider);
  }

  void initializeAll(DailyAttendanceProvider provider) {
    final employeeProvider =
        Provider.of<EmployeeProvider>(context, listen: false);
    final nowEmployee = employeeProvider.profiles.firstWhere(
        (e) => e.employeeId == provider.overtimeList[widget.index].employee_id);
    _nameController.text = nowEmployee.name!.split("<").first;

    _empIdController.text =
        provider.overtimeList[widget.index].employee_id.toString();
    _departmentController.text =
        nowEmployee.department!; // Assuming department is a field in Employee
    _fselectedTime =
        parseTimeOfDay(provider.overtimeList[widget.index].start_time);
    _sselectedTime =
        parseTimeOfDay(provider.overtimeList[widget.index].end_time);
  }

  TimeOfDay parseTimeOfDay(String timeStr) {
    final format = DateFormat.jm(); // Example: '6:00 PM'
    final dateTime = format.parse(timeStr);
    return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
  }

  void updateOvertimeList() async {
    fullScreenBlurLoadingDialog();

    DailyAttendanceProvider provider =
        Provider.of<DailyAttendanceProvider>(context, listen: false);

    final overtimeEmployee = OvertimeEmployee(
      id: provider.overtimeList[widget.index].id,
      name: _nameController.text,
      employee_id: _empIdController.text,
      department: _departmentController.text,
      start_time: _fselectedTime.format(context),
      end_time: _sselectedTime.format(context),
      date: provider.selectedDate?.toIso8601String(),
      deviceMAC: provider.overtimeList[widget.index].deviceMAC,
      approved_by: LocalData.userName,
      status: provider.overtimeList[widget.index].status,
      reason: provider.overtimeList[widget.index].reason,
    );

    await provider.updateOvertimeData(
        oEmployee: overtimeEmployee, macID: FaceLocalData.adminMacId);
    provider.resetOvertimeLoaded();
    await Future.delayed(Duration(milliseconds: 100));

    Navigator.pop(context);
    Navigator.pop(context);
  }

  void fullScreenBlurLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DailyAttendanceProvider>(
      builder:
          (BuildContext context, DailyAttendanceProvider value, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)!.edit}',
              style: TextStyle(color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  DatePicker(),
                  SizedBox(
                    height: 8.h,
                  ),
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.employeeName,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: DColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        TextField(
                          enabled: false,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.name,
                            hintStyle:
                                TextStyle(fontSize: 12.sp, color: Colors.grey),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),

                            // When TextField is not focused
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFFD6E6F0),
                              ), // light blue border
                            ),

                            // When TextField is focused
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: DColors.primary,
                                width: 1,
                              ), // dark blue border
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        Text(
                          AppLocalizations.of(context)!.employeeID,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: DColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        TextField(
                          enabled: false,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          controller: _empIdController,
                          decoration: InputDecoration(
                            hintText: '${AppLocalizations.of(context)!.tg}-5450',
                            hintStyle:
                                TextStyle(fontSize: 12.sp, color: Colors.grey),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),

                            // When TextField is not focused
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFFD6E6F0),
                              ), // light blue border
                            ),

                            // When TextField is focused
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: DColors.primary,
                                width: 1,
                              ), // dark blue border
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        Text(
                          AppLocalizations.of(context)!.department,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: DColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        TextField(
                          enabled: false,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          controller: _departmentController,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.software,
                            hintStyle:
                                TextStyle(fontSize: 12.sp, color: Colors.grey),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),

                            // When TextField is not focused
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFFD6E6F0),
                              ), // light blue border
                            ),

                            // When TextField is focused
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: DColors.primary,
                                width: 1,
                              ), // dark blue border
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.startTime,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: DColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildTimeField(
                                    context,
                                    _fselectedTime,
                                    (pickedTime) {
                                      setState(() {
                                        _fselectedTime = pickedTime;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.endTime,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: DColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildTimeField(
                                    context,
                                    _sselectedTime,
                                    (pickedTime) {
                                      setState(() {
                                        _sselectedTime = pickedTime;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Reject Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      final provider = Provider.of<DailyAttendanceProvider>(
                          context,
                          listen: false);
                      provider.deleteOvertimeData(
                          oEmployee: provider.overtimeList[widget.index],
                          macId: FaceLocalData.adminMacId);
                      provider.resetOvertimeLoaded();
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: DColors.white,
                      side: BorderSide(color: DColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.delete,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: DColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 18.w),
                // Approve Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      updateOvertimeList();
                    },
                    label: Text(
                      AppLocalizations.of(context)!.save,
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      backgroundColor: const Color(0xFF004368),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.w),
                      ),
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

  Widget _buildTimeField(
      BuildContext context, TimeOfDay time, Function(TimeOfDay) onTimeChanged) {
    final formattedTime = time.format(context); // e.g., 2:30 PM

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFD6E6F0)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ListTile(
        leading: const Icon(Icons.access_time, color: Colors.grey),
        title: Text(
          formattedTime,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        onTap: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (picked != null) {
            onTimeChanged(picked);
          }
        },
        dense: true,
      ),
    );
  }
}
