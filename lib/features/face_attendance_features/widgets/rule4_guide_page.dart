import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Rule4GuidePage extends StatelessWidget {
  const Rule4GuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.rule4GuideTitle,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildGuideItem(
            number: '1',
            title: loc.rule4purposeTitle,
            description: loc.rule4purposeContent,
            highlightText: loc.rule4purposeHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '2',
            title: loc.rule4markReplacementDaysTitle,
            description: loc.rule4markReplacementDaysContent,
            highlightText: loc.rule4markReplacementDaysHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '3',
            title: loc.rule4visualIndicatorsTitle,
            description: loc.rule4visualIndicatorsContent,
            highlightText: loc.rule4visualIndicatorsHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '4',
            title: loc.rule4navigateMonthsTitle,
            description: loc.rule4navigateMonthsContent,
            highlightText: loc.rule4navigateMonthsHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '5',
            title: loc.rule4removeSelectionTitle,
            description: loc.rule4removeSelectionContent,
            highlightText: loc.rule4removeSelectionHighlight,
          ),
          SizedBox(height: 16.h),
          _buildGuideItem(
            number: '6',
            title: loc.rule4saveConfigurationTitle,
            description: loc.rule4saveConfigurationContent,
            highlightText: loc.rule4saveConfigurationHighlight,
          ),
          SizedBox(height: 24.h),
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
