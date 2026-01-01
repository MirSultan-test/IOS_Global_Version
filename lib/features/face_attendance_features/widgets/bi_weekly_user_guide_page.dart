import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/constants/colors.dart';

class BiWeeklyGuidePage extends StatelessWidget {
  const BiWeeklyGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.biWeeklyGuide}',
          style: TextStyle(
              fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildGuideItem(
            number: '1',
            title: '${AppLocalizations.of(context)?.biWeeklyStartDay}',
            description: '${AppLocalizations.of(context)?.biWeeklyStartDayExample}',
            highlightText: '${AppLocalizations.of(context)?.biWeeklyStartDayTip}',
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            number: '2',
            title: '${AppLocalizations.of(context)?.inputWeek}',
            description: '${AppLocalizations.of(context)?.inputWeekExample}',
            highlightText: '${AppLocalizations.of(context)?.inputWeekTip}',
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            number: '3',
            title: '${AppLocalizations.of(context)?.basicSalary}',
            description: '${AppLocalizations.of(context)?.basicSalaryExample}',
            highlightText: '${AppLocalizations.of(context)?.basicSalaryTip}',
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            number: '4',
            title: '${AppLocalizations.of(context)?.otherSalary}',
            description: '${AppLocalizations.of(context)?.otherSalaryExample}',
            highlightText: '${AppLocalizations.of(context)?.otherSalaryTip}',
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            number: '5',
            title: '${AppLocalizations.of(context)?.workingHours}',
            description: '${AppLocalizations.of(context)?.workingHoursExample}',
            highlightText: '${AppLocalizations.of(context)?.workingHoursTip}',
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            number: '6',
            title: '${AppLocalizations.of(context)?.selectOvertimeRate}',
            description: '${AppLocalizations.of(context)?.selectOvertimeRateExample}',
            highlightText: '${AppLocalizations.of(context)?.selectOvertimeRateTip}',
          ),
          SizedBox(height: 24.h),

        ],
      ),
    );
  }

  // Widget _buildExampleSection() {
  //   return Container(
  //     padding: EdgeInsets.all(16.w),
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [DColors.primary.withOpacity(0.6), DColors.primary],
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //       ),
  //       borderRadius: BorderRadius.circular(12.r),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             Icon(Icons.calculate_outlined, color: Colors.white, size: 28.sp),
  //             SizedBox(width: 12.w),
  //             Text(
  //               'Calculation Example',
  //               style: TextStyle(
  //                 fontSize: 18.sp,
  //                 fontWeight: FontWeight.bold,
  //                 color: Colors.white,
  //               ),
  //             ),
  //           ],
  //         ),
  //         // SizedBox(height: 16.h),
  //         // Text(
  //         //   'Your bi-weekly period starts on Tuesday (14th). Basic Salary is 18,000. You get House Rent 3,000 and Transport 1,500. You work 10 days per cycle, 8 hours daily. Calculate your bi-weekly salary.\n\n'
  //         //       'Here:\n'
  //         //       'Start Day: Tuesday (14th)\n'
  //         //       'Salary Period: Every 2 weeks starting from Tuesday 14th\n\n'
  //         //       'Basic Salary: 18,000 ✓\n'
  //         //       'House Rent: 3,000 ✓\n'
  //         //       'Transport: 1,500 ✓\n\n'
  //         //       'Total Bi-Weekly Salary = 18,000 + 3,000 + 1,500 = 22,500\n\n'
  //         //       'Working Days: 10 days (per 2-week cycle)\n'
  //         //       'Per Day Rate = 22,500 ÷ 10 = 2,250\n\n'
  //         //       'Working Hours: 8 hours\n'
  //         //       'Per Hour Rate = 2,250 ÷ 8 = 281.25\n\n'
  //         //       'Overtime Calculation:\n'
  //         //       'If you work 5 hours overtime in the cycle:\n'
  //         //       'Overtime Pay = 5 × 281.25 = 1,406.25\n\n'
  //         //       'Total Earnings = 22,500 + 1,406.25 = 23,906.25',
  //         //   style: TextStyle(
  //         //     fontSize: 13.sp,
  //         //     color: Colors.white.withOpacity(0.95),
  //         //     height: 1.6,
  //         //     fontFamily: 'monospace',
  //         //   ),
  //         // ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildGuideItem({
    required String number,
    required String title,
    required String description,
    required String highlightText,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.h,
                decoration: BoxDecoration(
                  color: DColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    number,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: DColors.fBlack,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            description,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade700,
              height: 1.6,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: DColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: DColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: DColors.primary,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    highlightText,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: DColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}