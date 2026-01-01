import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utility/constants/colors.dart';

Widget customRow(String svgAsset, String title, {String? endingText}) {
  return Container(
    margin: EdgeInsets.only(bottom: 22.h, top: 22.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SvgPicture.asset(svgAsset, height: 18.sp,color: DColors.fBlack,),
            SizedBox(width: 10.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: DColors.fBlack,
              ),
              maxLines: 2,
            ),
          ],
        ),
        if (endingText != null)
          Row(
            children: [
              Text(
                endingText,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: DColors.black.withOpacity(0.4),
                ),
              ),
              SizedBox(width: 5.w),
              Icon(Icons.arrow_forward_ios, size: 14.sp, color: DColors.grey),
            ],
          ),
      ],
    ),
  );
}
