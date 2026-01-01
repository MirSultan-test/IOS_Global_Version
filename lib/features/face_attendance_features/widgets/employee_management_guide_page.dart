import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EmployeeManagementGuidePage extends StatelessWidget {
  const EmployeeManagementGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.employeeManagementGuide}',
          style: TextStyle(
              fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideItem(
              number: '1',
              title: '${AppLocalizations.of(context)?.viewEmployees}',
              description: '${AppLocalizations.of(context)?.viewEmployeesDescription}',
              highlightText: '${AppLocalizations.of(context)?.viewEmployeesTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '2',
              title: '${AppLocalizations.of(context)?.selectEmployees}',
              description: '${AppLocalizations.of(context)?.selectEmployeesDescription}',
              highlightText: '${AppLocalizations.of(context)?.selectEmployeesTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '3',
              title: '${AppLocalizations.of(context)?.chooseWorkType}',
              description: '${AppLocalizations.of(context)?.chooseWorkTypeDescription}',
              highlightText: '${AppLocalizations.of(context)?.chooseWorkTypeTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '4',
              title: '${AppLocalizations.of(context)?.chooseAttendanceMethod}',
              description: '${AppLocalizations.of(context)?.chooseAttendanceMethodDescription}',
              highlightText: '${AppLocalizations.of(context)?.chooseAttendanceMethodTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '5',
              title: '${AppLocalizations.of(context)?.controlEmployeeAccess}',
              description: '${AppLocalizations.of(context)?.controlEmployeeAccessDescription}',
              highlightText: '${AppLocalizations.of(context)?.controlEmployeeAccessTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '6',
              title: '${AppLocalizations.of(context)?.manageOvertime}',
              description: '${AppLocalizations.of(context)?.manageOvertimeDescription}',
              highlightText: '${AppLocalizations.of(context)?.manageOvertimeTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '7',
              title: '${AppLocalizations.of(context)?.moveEmployeeDevice}',
              description: '${AppLocalizations.of(context)?.moveEmployeeDeviceDescription}',
              highlightText: '${AppLocalizations.of(context)?.moveEmployeeDeviceTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '8',
              title: '${AppLocalizations.of(context)?.modifyPayPeriod}',
              description: '${AppLocalizations.of(context)?.modifyPayPeriodDescription}',
              highlightText: '${AppLocalizations.of(context)?.modifyPayPeriodTip}',
            ),
          ],
        ),
      ),
    );
  }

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
