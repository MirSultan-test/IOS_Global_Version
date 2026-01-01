import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class NoticeCreateGuidePage extends StatelessWidget {
  const NoticeCreateGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: DColors.white,
          iconTheme: IconThemeData(color: DColors.primary),
          title: Text(
            loc.noticeGuideTitle,
            style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black.withOpacity(0.7)),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(16.w),
          child: ListView(
            children: [
              // Overview messages
              _buildOverviewMessage(loc.overview1),
              SizedBox(height: 8.h),
              _buildOverviewMessage(loc.overview2),
              SizedBox(height: 8.h),
              _buildOverviewMessage(loc.overview3),
              SizedBox(height: 8.h),
              _buildOverviewMessage(loc.overview4),
              SizedBox(height: 8.h),
              _buildOverviewMessage(loc.overview5),
              SizedBox(height: 16.h),

              // Step-by-step guide
              _buildGuideItem(
                number: "1",
                title: loc.selectEmployeesTitle,
                description: loc.selectEmployeesContent,
                highlightText: loc.selectEmployeesHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "2",
                title: loc.addTitleDescriptionTitle,
                description: loc.addTitleDescriptionContent,
                highlightText: loc.addTitleDescriptionHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "3",
                title: loc.attachDocumentTitle,
                description: loc.attachDocumentContent,
                highlightText: loc.attachDocumentHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "4",
                title: loc.previewZoomTitle,
                description: loc.previewZoomContent,
                highlightText: loc.previewZoomHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "5",
                title: loc.sendEditTaskTitle,
                description: loc.sendEditTaskContent,
                highlightText: loc.sendEditTaskHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "6",
                title: loc.removeCancelTitle,
                description: loc.removeCancelContent,
                highlightText: loc.removeCancelHighlight,
              ),
              SizedBox(height: 16.h),
              _buildGuideItem(
                number: "7",
                title: loc.fileCompressionTitle,
                description: loc.fileCompressionContent,
                highlightText: loc.fileCompressionHighlight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewMessage(String message) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: DColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: DColors.primary.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: DColors.primary, size: 18.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 13.sp, color: DColors.primary, height: 1.5),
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
                decoration: BoxDecoration(color: DColors.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text(number, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(title, style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: DColors.fBlack)),
              ),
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
                Expanded(
                  child: Text(highlightText, style: TextStyle(fontSize: 13.sp, color: DColors.primary, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
