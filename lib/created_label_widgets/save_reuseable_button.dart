import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utility/app_style.dart';

/*class SaveReusableButton extends StatelessWidget {
  final String text;
  final String? iconPath;
  final IconData? iconData;
  final Color? iconColor;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;


  const SaveReusableButton({
    Key? key,
    required this.text,
    this.iconPath,
    this.iconData,
    this.iconColor = Colors.black,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Icon(iconData, color: iconColor),
            Image.asset(iconPath),
            SizedBox(width: 25.w),
            Text(
              text,
              style: bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}*/


class SaveReusableButton extends StatelessWidget {
  final String text;
  final String? iconPath;
  final IconData? iconData;
  final Color? iconColor;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  const SaveReusableButton({
    Key? key,
    required this.text,
    this.iconPath,
    this.iconData,
    this.iconColor = Colors.black,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<Widget> rowChildren = [];

    // Only add the Icon if iconData is not null
    if (iconData != null) {
      rowChildren.add(Icon(iconData, color: iconColor));
      rowChildren.add(SizedBox(width: 25.w));
    }

    // Only add the Image if iconPath is not null
    if (iconPath != null) {
      rowChildren.add(Image.asset(iconPath!,height: 25.h,width: 25.w,));
      rowChildren.add(SizedBox(width: 25.w));
    }

    // Add the text to the row
    rowChildren.add(Text(
      text,
      style: TextStyle(
        fontFamily: pBold,
        fontWeight: FontWeight.w700,
        color: kTextColor,
        fontSize: 20.sp,
        letterSpacing: -0.26,
      ),
    ));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: rowChildren,
        ),
      ),
    );
  }
}

