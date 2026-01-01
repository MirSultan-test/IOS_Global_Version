import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Rule10GuidePage extends StatelessWidget {
  const Rule10GuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.rule10GuideTitle,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildGuideItem(
            number: '1',
            title: loc.rule10purposeTitle,
            description: loc.rule10purposeContent,
            highlightText: loc.rule10purposeHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '2',
            title: loc.rule10holidayWorkPercentTitle,
            description: loc.rule10holidayWorkPercentContent,
            highlightText: loc.rule10holidayWorkPercentHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '3',
            title: loc.rule10holidayOtPercentTitle,
            description: loc.rule10holidayOtPercentContent,
            highlightText: loc.rule10holidayOtPercentHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '4',
            title: loc.rule10saveConfigTitle,
            description: loc.rule10saveConfigContent,
            highlightText: loc.rule10saveConfigHighlight,
          ),
          // Uncomment if you want example section
          // SizedBox(height: 24.h),
          // _buildExampleSection(loc),
          // SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildExampleSection(AppLocalizations loc) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [DColors.primary.withOpacity(0.6), DColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.white, size: 28.sp),
              SizedBox(width: 12.w),
              Text(
                loc.rule10examplesSectionTitle,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            loc.rule10examplesContent,
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white.withOpacity(0.95),
              height: 1.5,
              fontFamily: 'monospace',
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
