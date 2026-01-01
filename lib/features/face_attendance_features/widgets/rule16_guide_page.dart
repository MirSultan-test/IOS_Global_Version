import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Rule16GuidePage extends StatelessWidget {
  const Rule16GuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final Map<int, Map<String, String>> guideContent = {
      1: {'title': loc.step16_1Title, 'description': loc.step16_1Content},
      2: {'title': loc.step16_2Title, 'description': loc.step16_2Content},
      3: {'title': loc.step16_3Title, 'description': loc.step16_3Content},
      4: {'title': loc.step16_4Title, 'description': loc.step16_4Content},
      5: {'title': loc.step16_5Title, 'description': loc.step16_5Content},
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.rule16GuideTitle,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ...List.generate(5, (index) {
            final step = index + 1;
            return _buildGuideStep(guideContent[step]!, step);
          }),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildGuideStep(Map<String, String> content, int step) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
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
                      '$step',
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
            SizedBox(height: 12.h),
            Text(
              content['description']!,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade700, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
