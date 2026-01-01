import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Rule18GuidePage extends StatelessWidget {
  const Rule18GuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final Map<int, Map<String, String>> guideContent = {
      1: {
        'title': loc.step18_1Title,
        'description': loc.step18_1Content,
        'highlight': loc.step18_1Highlight,
      },
      2: {
        'title': loc.step18_2Title,
        'description': loc.step18_2Content,
        'highlight': loc.step18_2Highlight,
      },
      3: {
        'title': loc.step18_3Title,
        'description': loc.step18_3Content,
        'highlight': loc.step18_3Highlight,
      },
      4: {
        'title': loc.step18_4Title,
        'description': loc.step18_4Content,
        'highlight': loc.step18_4Highlight,
      },
      5: {
        'title': loc.step18_5Title,
        'description': loc.step18_5Content,
        'highlight': loc.step18_5Highlight,
      },
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.rule18GuideTitle,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ...List.generate(5, (index) {
            final step = index + 1;
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: _buildGuideItem(guideContent[step]!, step),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGuideItem(Map<String, String> content, int number) {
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
                    '$number',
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
                  content['title']!,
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
            content['description']!,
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
                    content['highlight']!,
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
