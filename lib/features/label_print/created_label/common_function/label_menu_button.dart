import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import '../../../../utility/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';

class LabelMenuButton extends StatelessWidget {
  final String? svgPath;
  final String? imagePath;
  final String title;
  final ColorFilter? colorFilter;
  final VoidCallback? onPressed;

  const LabelMenuButton({
    super.key,
    this.svgPath,
    this.imagePath,
    required this.title,
    this.colorFilter,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64.w,
      height: 60.h,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          highlightColor: DColors.primary,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2.h,
              children: [
                imagePath != null
                    ? Image.asset(imagePath!, width: 30.w, height: 30.h)
                    : SvgPicture.asset(svgPath!, colorFilter: colorFilter, width: 30.w, height: 30.h),
                Flexible(
                  child: Text(title,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: context.labelSmall),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
