import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LeaveApplicationGuidePage extends StatelessWidget {
  const LeaveApplicationGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            loc.leaveGuideTitle,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black.withOpacity(0.7),
            ),
          ),
          backgroundColor: DColors.white,
          iconTheme: IconThemeData(color: DColors.primary),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(loc.leaveTypesTitle),
              _buildSectionContent(loc.leaveTypesContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.howToApplyTitle),
              _buildSectionContent(loc.howToApplyContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.approvalProcessTitle),
              _buildSectionContent(loc.approvalProcessContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.leaveCategoriesTitle),
              _buildSectionContent(loc.leaveCategoriesContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.documentAttachmentTitle),
              _buildSectionContent(loc.documentAttachmentContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.notificationsTitle),
              _buildSectionContent(loc.notificationsContent),
              SizedBox(height: 20.h),
              _buildSectionTitle(loc.notesTitle),
              _buildSectionContent(loc.notesContent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
        color: DColors.primary,
      ),
    );
  }

  Widget _buildSectionContent(String content) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Text(
        content,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
          color: Colors.black87,
          height: 1.4,
        ),
      ),
    );
  }
}
