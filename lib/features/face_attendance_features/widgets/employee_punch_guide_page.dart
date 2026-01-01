import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EmployeePunchGuidePage extends StatelessWidget {
  const EmployeePunchGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.employeePunchGuide,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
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
            _buildGuideItem(number: '1', title: loc.topBarSwitchSubAdmin, description: loc.topBarSwitchSubAdminDescription, highlightText: loc.topBarSwitchSubAdminTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '2', title: loc.topBarNotificationIcon, description: loc.topBarNotificationIconDescription, highlightText: loc.topBarNotificationIconTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '3', title: loc.departmentPunchButton, description: loc.departmentPunchButtonDescription, highlightText: loc.departmentPunchButtonTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '4', title: loc.workTypeSelection1, description: loc.workTypeSelectionDescription, highlightText: loc.workTypeSelectionTipAdmin),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '5', title: loc.personalPunchButton, description: loc.personalPunchButtonDescription, highlightText: loc.personalPunchButtonTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '6', title: loc.refreshButton, description: loc.refreshButtonDescription, highlightText: loc.refreshButtonTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '7', title: loc.todaysPunchDisplay, description: loc.todaysPunchDisplayDescription, highlightText: loc.todaysPunchDisplayTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '8', title: loc.buttonsHierarchy, description: loc.buttonsHierarchyDescription, highlightText: loc.buttonsHierarchyTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '9', title: loc.deviceConnectionIndicators, description: loc.deviceConnectionIndicatorsDescription, highlightText: loc.deviceConnectionIndicatorsTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '10', title: loc.faceRecognitionBest, description: loc.faceRecognitionBestDescription, highlightText: loc.faceRecognitionBestTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '11', title: loc.offlineMode1, description: loc.offlineModeDescription, highlightText: loc.offlineModeTipAdmin),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '12', title: loc.troubleshootingIssues, description: loc.troubleshootingIssuesDescription, highlightText: loc.troubleshootingIssuesTip),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.h,
                decoration: BoxDecoration(color: DColors.primary, shape: BoxShape.circle),
                child: Center(child: Text(number, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white))),
              ),
              SizedBox(width: 12.w),
              Expanded(child: Text(title, style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: DColors.fBlack))),
            ],
          ),
          SizedBox(height: 14.h),
          Text(description, style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade700, height: 1.6)),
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
                Icon(Icons.lightbulb_outline, color: DColors.primary, size: 18.sp),
                SizedBox(width: 8.w),
                Expanded(child: Text(highlightText, style: TextStyle(fontSize: 13.sp, color: DColors.primary, fontWeight: FontWeight.w500))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
