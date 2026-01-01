import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/facedatabasehelper.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/employee.dart';
import '../../../models/rules.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../provider/employee_payperiod_and_rule_provider.dart';
import '../employee_details_features/employee_details.dart';

class Shiftwisescreen extends StatefulWidget {
  const Shiftwisescreen({super.key});

  @override
  State<Shiftwisescreen> createState() => _ShiftwisescreenState();
}

class _ShiftwisescreenState extends State<Shiftwisescreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<DailyAttendanceProvider>(
        builder: (context, attendanceProvider, child) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            body: RefreshIndicator(
              onRefresh: () async {
                await attendanceProvider.fetchAttendanceByDateAndDevice(
                  context,
                  macId: FaceLocalData.adminMacId,
                  date: formatDateToYMD(attendanceProvider.selectedDate!),
                );

              },
              child:  _buildShiftWiseContent(attendanceProvider),
            ),
          );
        });
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }


  Widget _buildShiftWiseContent(DailyAttendanceProvider provider) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            // Shift Cards
            _buildShiftCard(
              title: AppLocalizations.of(context)!.regularDayShift,
              // subtitle: 'Starts at 8:00 AM',
              icon: Icons.wb_sunny,
              iconColor: DColors.primary,
              totalEmployees: provider.regularDayAllEmployees.length,
              presentCount: provider.regularDayPresentEmployees.length,
              absentCount: provider.regularDayAbsentEmployees.length,
              onTap: () => _showEmployeeList(context, AppLocalizations.of(context)!.regularDayShift, all:provider.regularDayAllEmployees,p:provider.regularDayPresentEmployees,a:provider.regularDayAbsentEmployees),
            ),



            _buildShiftCard(
              title: AppLocalizations.of(context)!.regularNightShift,
              // subtitle: 'Starts at 8:00 PM',
              icon: Icons.nightlight_round,
              iconColor: DColors.primary,
              totalEmployees: provider.regularNightAllEmployees.length ,
              presentCount: provider.regularNightPresentEmployees.length ,
              absentCount: provider.regularNightAbsentEmployees.length ,
              onTap: () => _showEmployeeList(context, AppLocalizations.of(context)!.regularNightShift, all:provider.regularNightAllEmployees,p:provider.regularNightPresentEmployees,a:provider.regularNightAbsentEmployees),
            ),

            // SizedBox(height: 16.h),

            _buildShiftCard(
              title: AppLocalizations.of(context)!.customTimeShifts,
              // subtitle: 'Various custom timings',
              icon: Icons.access_time,
              iconColor: DColors.primary,
              totalEmployees: provider.customShiftAllEmployees.length,
              presentCount: provider.customShiftPresentEmployees.length,
              absentCount: provider.customShiftAbsentEmployees.length,
              onTap: () => _showEmployeeList(context, AppLocalizations.of(context)!.customTimeShifts, all:provider.customShiftAllEmployees,p:provider.customShiftPresentEmployees,a: provider.customShiftAbsentEmployees),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildShiftCard({
    required String title,
    // required String subtitle,
    required IconData icon,
    required Color iconColor,
    required int totalEmployees,
    required int presentCount,
    required int absentCount,
    required VoidCallback onTap,
  }) {


    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        // Text(
                        //   subtitle,
                        //   style: TextStyle(
                        //     fontSize: 12.sp,
                        //     fontWeight: FontWeight.w400,
                        //     color: Colors.grey[600],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Stats Row
              Row(
                children: [
                  _buildStatItem(
                    AppLocalizations.of(context)!.total,
                    totalEmployees.toString(),
                    DColors.primary,
                  ),
                  SizedBox(width: 20.w),
                  _buildStatItem(
                    AppLocalizations.of(context)!.present,
                    presentCount.toString(),
                    DColors.primary.withOpacity(0.5),
                  ),
                  SizedBox(width: 20.w),
                  _buildStatItem(
                    AppLocalizations.of(context)!.absent,
                    absentCount.toString(),
                    DColors.warning,
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }


  Widget _buildSummaryItem(String label, int value, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            value.toString(),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  void _showEmployeeList(
      BuildContext context,
      String shiftTitle, {
        required List<Employee> all,
        required List<Employee> p,
        required List<Employee> a,
      }) {
    List<String> pIds = p.map((e) => e.employeeId).toList();
    List<String> aIds = a.map((e) => e.employeeId).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.of(context).pop();
          },
          child: SafeArea(
            child: Container(
              color: Colors.transparent,
              child: DraggableScrollableSheet(
                initialChildSize: 0.7,
                maxChildSize: 0.9,
                minChildSize: 0.5,
                expand: false,
                builder: (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                  ),
                  child: Column(
                    children: [
                      // Handle
                      Container(
                        margin: EdgeInsets.only(top: 12.h),
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),

                      // Header
                      Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                shiftTitle,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(Icons.close, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),

                      // Employee List
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          itemCount: all.length,
                          itemBuilder: (context, index) {
                            final employee = all[index];
                            String sts = aIds.contains(employee.employeeId) ? 'a' : 'p';
                            return _buildEmployeeItem(employee, status: sts);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleNavigate(BuildContext context,Employee employee) async {
    final empPay_Rule = Provider.of<EmployeePayperiodAndRuleProvider>(
        context, listen: false);

    Map<String, dynamic>? payPeriodForThisEmployee;
    if (employee.payPeriod == '999') {
      payPeriodForThisEmployee = await faceDatabaseHelper().getEmployeeById(999,macId: FaceLocalData.adminMacId);
    } else {
      payPeriodForThisEmployee =
      await faceDatabaseHelper().getEmployeeById(int.parse(employee.employeeId),macId: FaceLocalData.adminMacId);
    }

    List<Map<String, dynamic>>? rulesEmployee;
    if (employee.payPeriod == '999') {
      rulesEmployee = await faceDatabaseHelper().getRule(999,macId: FaceLocalData.adminMacId);
    } else {
      rulesEmployee = await faceDatabaseHelper().getRule(int.parse(employee.employeeId),macId: FaceLocalData.adminMacId);
    }
    final now = rulesEmployee?.map((e) => RulesModel.fromMap(e)).toList();

    if (payPeriodForThisEmployee != null) {
      empPay_Rule.setEmpPayPeriodMap(payPeriodForThisEmployee);
    }
    if (now != null) {
      empPay_Rule.setEmpRules(now);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EmployeeDetails(employee: employee)),
    );
  }

  Widget _buildEmployeeItem(Employee employee,{required String status}) {

    String name = employee.name!.split("<").first;
    String eId = employee.contactEmail.split("|").last ;
    bool isPresent = status=='p'?true:false;

    return InkWell(
      onTap: (){
        _handleNavigate(context,employee);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 5.h),
        padding: EdgeInsets.symmetric(vertical: 10.h,horizontal: 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: isPresent ? DColors.primary : DColors.warning,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: Image.memory(
                  employee.imageFile!,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${name} (${eId})",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),


                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isPresent ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                isPresent ? AppLocalizations.of(context)!.present : AppLocalizations.of(context)!.absent,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isPresent ? DColors.primary : DColors.warning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}