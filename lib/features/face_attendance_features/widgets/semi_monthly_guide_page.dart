import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SemiMonthlyGuidePage extends StatelessWidget {
  const SemiMonthlyGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.semiMonthlyGuideTitle,
          style: TextStyle(
            fontSize: 20.sp,
            color: DColors.black.withOpacity(0.6),
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          // Intro section
          // _buildIntroSection(t),

          SizedBox(height: 20.h),

          _buildGuideItem(
            context: context,
            number: '1',
            title: t.semiMonthlyItem1Title,
            description: t.semiMonthlyItem1Desc,
            highlightText: t.semiMonthlyItem1High,
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            context: context,
            number: '2',
            title: t.semiMonthlyItem2Title,
            description: t.semiMonthlyItem2Desc,
            highlightText: t.semiMonthlyItem2High,
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            context: context,
            number: '3',
            title: t.semiMonthlyItem3Title,
            description: t.semiMonthlyItem3Desc,
            highlightText: t.semiMonthlyItem3High,
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            context: context,
            number: '4',
            title: t.semiMonthlyItem4Title,
            description: t.semiMonthlyItem4Desc,
            highlightText: t.semiMonthlyItem4High,
          ),
          SizedBox(height: 16.h),

          _buildGuideItem(
            context: context,
            number: '5',
            title: t.semiMonthlyItem5Title,
            description: t.semiMonthlyItem5Desc,
            highlightText: t.semiMonthlyItem5High,
          ),
          SizedBox(height: 24.h),

          // Tips card
          _buildTipsCard(t),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  // Widget _buildIntroSection(AppLocalization t) {
  //   return Container(
  //     padding: EdgeInsets.all(16.w),
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [DColors.primary.withOpacity(0.6), DColors.primary],
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //       ),
  //       borderRadius: BorderRadius.circular(12.r),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             Icon(Icons.info_outline, color: Colors.white, size: 28.sp),
  //             SizedBox(width: 12.w),
  //             Expanded(
  //               child: Text(
  //                 t.semiMonthlyIntroTitle,
  //                 style: TextStyle(
  //                   fontSize: 20.sp,
  //                   fontWeight: FontWeight.bold,
  //                   color: Colors.white,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //         SizedBox(height: 12.h),
  //         Text(
  //           t.semiMonthlyIntroDesc,
  //           style: TextStyle(
  //             fontSize: 14.sp,
  //             color: Colors.white.withOpacity(0.95),
  //             height: 1.5,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildGuideItem({
    required BuildContext context,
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

  Widget _buildTipsCard(AppLocalizations t) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: DColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: DColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: DColors.primary, size: 24.sp),
              SizedBox(width: 10.w),
              Text(
                t.semiMonthlyTipsTitle,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: DColors.fBlack,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildTipItem(t.semiMonthlyTip1),
          _buildTipItem(t.semiMonthlyTip2),
          _buildTipItem(t.semiMonthlyTip3),
          _buildTipItem(t.semiMonthlyTip4),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 4.h),
            width: 6.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: DColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                color: DColors.fBlack.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
