import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EmployeeListGuidePage extends StatelessWidget {
  const EmployeeListGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.employeeListGuide}',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        centerTitle: true,
        backgroundColor: DColors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: DColors.black),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        child: ListView(
          children: [
            _buildGuideItem(
              number: '1',
              title: '${AppLocalizations.of(context)?.searchEmployee}',
              description: '${AppLocalizations.of(context)?.searchEmployeeDescription}',
              highlightText: '${AppLocalizations.of(context)?.searchEmployeeTip}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '2',
              title: '${AppLocalizations.of(context)?.filterOptions}',
              description: '${AppLocalizations.of(context)?.filterOptionsDescription}',
              highlightText: '${AppLocalizations.of(context)?.filterOptionsTip}',
            ),
            SizedBox(height: 16.h),
            _buildMenuScreenshotItem(
              number: '3',
              title: '${AppLocalizations.of(context)?.threeDotMenuItems}',
              description: '${AppLocalizations.of(context)?.threeDotMenuItemsDescription}',
              assetPath: DIcons.emp_three_dot,
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '3.1',
              title: '${AppLocalizations.of(context)?.markAsAdmin}',
              description: '${AppLocalizations.of(context)?.markAsAdminDescription}',
              highlightText: '${AppLocalizations.of(context)?.markAsAdminTip}',
            ),
            _buildGuideItem(
              number: '3.2',
              title: '${AppLocalizations.of(context)?.shareQrPage}',
              description: '${AppLocalizations.of(context)?.shareQrPageDescription}',
              highlightText: '${AppLocalizations.of(context)?.shareQrPageTip}',
            ),
            _buildGuideItem(
              number: '3.3',
              title: '${AppLocalizations.of(context)?.applyEmployeeLeave}',
              description: '${AppLocalizations.of(context)?.applyEmployeeLeaveDescription}',
              highlightText: '${AppLocalizations.of(context)?.applyEmployeeLeaveTip}',
            ),
            _buildGuideItem(
              number: '3.4',
              title: '${AppLocalizations.of(context)?.downloadShareExcel}',
              description: '${AppLocalizations.of(context)?.downloadShareExcelDescription}',
              highlightText: '${AppLocalizations.of(context)?.downloadShareExcelTip}',
            ),
            _buildGuideItem(
              number: '3.5',
              title: '${AppLocalizations.of(context)?.removeEmployee}',
              description: '${AppLocalizations.of(context)?.removeEmployeeDescription}',
              highlightText: '${AppLocalizations.of(context)?.removeEmployeeTip}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuScreenshotItem({
    required String number,
    required String title,
    required String description,
    required String assetPath,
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
          SizedBox(height: 12.h),
          Text(
            description,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade700,
              height: 1.6,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 200.h,
            width: 150.w,
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ],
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
