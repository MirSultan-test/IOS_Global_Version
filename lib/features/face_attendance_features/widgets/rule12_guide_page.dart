import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PunchDocumentsGuidePage extends StatelessWidget {
  const PunchDocumentsGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final Map<int, Map<String, String>> guideContent = {
      1: {'title': loc.punchDocumentstep1Title, 'description': loc.punchDocumentstep1Content},
      2: {'title': loc.punchDocumentstep2Title, 'description': loc.punchDocumentstep2Content},
      3: {'title': loc.punchDocumentstep3Title, 'description': loc.punchDocumentstep3Content},
      4: {'title': loc.punchDocumentstep4Title, 'description': loc.punchDocumentstep4Content},
      5: {'title': loc.punchDocumentstep5Title, 'description': loc.punchDocumentstep5Content},
      6: {'title': loc.punchDocumentstep6Title, 'description': loc.punchDocumentstep6Content},
      7: {'title': loc.punchDocumentstep7Title, 'description': loc.punchDocumentstep7Content},
      8: {'title': loc.punchDocumentstep8Title, 'description': loc.punchDocumentstep8Content},
      9: {'title': loc.punchDocumentstep9Title, 'description': loc.punchDocumentstep9Content},
      10: {'title': loc.punchDocumentstep10Title, 'description': loc.punchDocumentstep10Content},
      11: {'title': loc.punchDocumentstep11Title, 'description': loc.punchDocumentstep11Content},
      12: {'title': loc.punchDocumentstep12Title, 'description': loc.punchDocumentstep12Content},
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.punchDocumentsGuideTitle,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ...List.generate(12, (index) {
            final step = index + 1;
            return _buildGuideItem(step, guideContent[step]!);
          }),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildGuideItem(int step, Map<String, String> content) {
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
