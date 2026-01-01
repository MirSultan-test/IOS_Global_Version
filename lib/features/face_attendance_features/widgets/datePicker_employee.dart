
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/constants/icon_string.dart';
import '../localData/face_localdata.dart';
import '../provider/daily_attendance_provider.dart';
import '../provider/employee_attendance_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class DatePickerEmployee extends StatefulWidget {
  const DatePickerEmployee({super.key});

  @override
  State<DatePickerEmployee> createState() => _DatePickerEmployeeState();
}

class _DatePickerEmployeeState extends State<DatePickerEmployee> {
  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeAttendanceProvider>(
      builder: (context, employeeAttendanceProvider, child) {
        return Padding(
          padding: const EdgeInsets.only(
            bottom: 0,
            left: 25,
            right: 25,
          ),
          child: InkWell(
            onTap: () async {
              DateTime? newdate =
              await datePicker(employeeAttendanceProvider.selectedDate!);
              if (newdate != null) {
                employeeAttendanceProvider.updateSelectedDate(newdate);

                employeeAttendanceProvider.resetOvertimeLoaded();

                await Future.wait([
                  employeeAttendanceProvider.loadAttendance(
                    context,macId: FaceLocalData.employeeMacId,
                  ),
                ]);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 17.0,
                vertical: 10.0,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: DColors.primary.withOpacity(0.1)),
                borderRadius: BorderRadius.circular(9.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SvgPicture.asset(
                    DIcons.calender_attendance,
                    height: 20.h,
                  ),
                  Spacer(),
                  Text(
                    formatDate(employeeAttendanceProvider.selectedDate!),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: DColors.primary,
                    ),
                  ),
                  Spacer(),
                  Icon(
                    Icons.arrow_drop_down,
                    color: DColors.primary.withOpacity(0.6),
                  ),
                ],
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

  String formatDate(DateTime selectedDate) {
    return "${selectedDate.day.toString().padLeft(2, '0')} ${getMonthName(context,selectedDate.month)} ${selectedDate.year}";
  }

  Future<DateTime?> datePicker(DateTime datetime) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: datetime,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    return newDate;
  }


  String getMonthName(BuildContext context, int month) {
    switch (month) {
      case 1:
        return '${AppLocalizations.of(context)?.january}';
      case 2:
        return '${AppLocalizations.of(context)?.february}';
      case 3:
        return '${AppLocalizations.of(context)?.march}';
      case 4:
        return '${AppLocalizations.of(context)?.april}';
      case 5:
        return '${AppLocalizations.of(context)?.may}';
      case 6:
        return '${AppLocalizations.of(context)?.june}';
      case 7:
        return '${AppLocalizations.of(context)?.july}';
      case 8:
        return '${AppLocalizations.of(context)?.august}';
      case 9:
        return '${AppLocalizations.of(context)?.september}';
      case 10:
        return '${AppLocalizations.of(context)?.october}';
      case 11:
        return '${AppLocalizations.of(context)?.november}';
      case 12:
        return '${AppLocalizations.of(context)?.december}';
      default:
        return '';
    }
  }
}
