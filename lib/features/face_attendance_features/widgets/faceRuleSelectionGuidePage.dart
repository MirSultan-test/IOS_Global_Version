import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FaceRuleSelectionGuidePage extends StatelessWidget {
  const FaceRuleSelectionGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.faceRuleGuide,
          style: TextStyle(fontSize: 20.sp, color: DColors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideItem(number: '1', title: loc.mainRuleActivation, description: loc.mainRuleActivationDescription, highlightText: loc.mainRuleActivationTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '2', title: loc.lateOvertimeConditions, description: loc.lateOvertimeConditionsDescription, highlightText: loc.lateOvertimeConditionsTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '3', title: loc.specialRuleDependencies, description: loc.specialRuleDependenciesDescription, highlightText: loc.specialRuleDependenciesTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '4', title: loc.exclusiveOptions, description: loc.exclusiveOptionsDescription, highlightText: loc.exclusiveOptionsTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '5', title: loc.ruleValidation, description: loc.ruleValidationDescription, highlightText: loc.ruleValidationTip),
            SizedBox(height: 16.h),
            _buildGuideItem(number: '6', title: loc.viewRuleDetails, description: loc.viewRuleDetailsDescription, highlightText: loc.viewRuleDetailsTip),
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
