import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LabelMenuButton extends StatelessWidget {
  final String? svgPath;
  final String? imagePath;
  final String title;
  final VoidCallback onPressed;
  const LabelMenuButton({super.key, this.svgPath, this.imagePath, required this.title, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64.w,
      height: 60.h,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              imagePath != null
                  ? Image(
                      image: AssetImage(imagePath!),
                      width: 30.w,
                      height: 30.h,
                    )
                  : SvgPicture.asset(
                      svgPath!,
                      width: 30.w,
                      height: 30.h,
                    ),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
