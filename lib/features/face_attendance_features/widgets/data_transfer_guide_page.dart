import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DataTransferGuidePage extends StatelessWidget {
  const DataTransferGuidePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.dataTransferGuide}',
          style: TextStyle(
            fontSize: 20.sp,
            color: DColors.black.withOpacity(0.6),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideItem(
              number: '1',
              title: '${AppLocalizations.of(context)?.openDataTransferDialog}',
              description: '${AppLocalizations.of(context)?.openDataTransferDialogDescription}',
              highlightText: '${AppLocalizations.of(context)?.openDataTransferDialogHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '2',
              title: '${AppLocalizations.of(context)?.selectDestinationDevice}',
              description: '${AppLocalizations.of(context)?.selectDestinationDeviceDescription}',
              highlightText: '${AppLocalizations.of(context)?.selectDestinationDeviceHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '3',
              title: '${AppLocalizations.of(context)?.selectDataToTransfer}',
              description: '${AppLocalizations.of(context)?.selectDataToTransferDescription}',
              highlightText: '${AppLocalizations.of(context)?.selectDataToTransferHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '4',
              title: '${AppLocalizations.of(context)?.dialogLocalState}',
              description: '${AppLocalizations.of(context)?.dialogLocalStateDescription}',
              highlightText: '${AppLocalizations.of(context)?.dialogLocalStateHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '5',
              title: '${AppLocalizations.of(context)?.validationChecks}',
              description: '${AppLocalizations.of(context)?.validationChecksDescription}',
              highlightText: '${AppLocalizations.of(context)?.validationChecksHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '6',
              title: '${AppLocalizations.of(context)?.sendData}',
              description: '${AppLocalizations.of(context)?.sendDataDescription}',
              highlightText: '${AppLocalizations.of(context)?.sendDataHighlight}',
            ),
            SizedBox(height: 16.h),
            _buildGuideItem(
              number: '7',
              title: '${AppLocalizations.of(context)?.cancelOption}',
              description: '${AppLocalizations.of(context)?.cancelOptionDescription}',
              highlightText: '${AppLocalizations.of(context)?.cancelOptionHighlight}',
            ),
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
