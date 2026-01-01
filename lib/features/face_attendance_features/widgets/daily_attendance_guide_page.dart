import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class DailyAttendanceGuidePage extends StatelessWidget {
  const DailyAttendanceGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.dailyAttendanceGuide}',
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
        padding: EdgeInsets.symmetric(horizontal: 16.w,),
        child: ListView(
          children: [
            Text(
              '${AppLocalizations.of(context)?.dailyOverview}',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: DColors.fBlack,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '${AppLocalizations.of(context)?.dailyOverviewDesc}',
              style: TextStyle(fontSize: 14.sp, color: DColors.fBlack.withOpacity(0.7)),
            ),

            SizedBox(height: 20.h),
            _buildStep(
              step: '1',
              title: '${AppLocalizations.of(context)?.dailyStep1Title}',
              description: '${AppLocalizations.of(context)?.dailyStep1Desc}',
            ),
            SizedBox(height: 20.h),

            _buildStep(
              step: '2',
              title: '${AppLocalizations.of(context)?.dailyStep2Title}',
              description: '${AppLocalizations.of(context)?.dailyStep2Desc}',
            ),
            SizedBox(height: 20.h),

            _buildStep(
              step: '3',
              title: '${AppLocalizations.of(context)?.dailyStep3Title}',
              description: '${AppLocalizations.of(context)?.dailyStep3Desc}',
            ),
            SizedBox(height: 20.h),

            _buildStep(
              step: '4',
              title: '${AppLocalizations.of(context)?.dailyStep4Title}',
              description: '${AppLocalizations.of(context)?.dailyStep4Desc}',
            ),
            SizedBox(height: 20.h),

            _buildStep(
              step: '5',
              title: '${AppLocalizations.of(context)?.dailyStep5Title}',
              description: '${AppLocalizations.of(context)?.dailyStep5Desc}',
            ),
            SizedBox(height: 20.h),

          ],
        ),
      ),
    );
  }

  Widget _buildStep({required String step, required String title, required String description}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16.r,
            backgroundColor: DColors.primary,
            child: Text(
              step,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: DColors.fBlack,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: DColors.fBlack.withOpacity(0.7),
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
