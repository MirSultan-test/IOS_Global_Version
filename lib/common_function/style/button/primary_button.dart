import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utility/constants/colors.dart';

class PrimaryButton extends StatelessWidget {
  final double width;
  final double height;
  final Text tittleText;
  final VoidCallback onPressed;
  final bool isLoading;
  final String? icon;

  const PrimaryButton({
    super.key,
    this.width = double.infinity,
    required this.height,
    required this.onPressed,
    required this.tittleText,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(

        onPressed: onPressed,
        child: Row(
          mainAxisAlignment:icon==null? MainAxisAlignment.center:MainAxisAlignment.spaceAround,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              // Icon(icon, color: Colors.white),
              SvgPicture.asset(icon!,height: 20.sp,color: DColors.white,),

            ],
            isLoading
                ? const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            )
                : tittleText,
          ],
        ),
      ),
    );
  }
}
