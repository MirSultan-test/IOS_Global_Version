import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utility/app_style.dart';

class DAppBar {
  static PreferredSizeWidget baseAppBar() => AppBar(
    toolbarHeight: 50,
    elevation: 0,
    backgroundColor: const Color(0xffFFFFFF),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
    automaticallyImplyLeading: false,
    title: Image.asset(appIcon, height: 50.h, width: 100.w),
  );

  static PreferredSizeWidget appBar(BuildContext context, String title, {VoidCallback? onPress, Widget? child}) =>
      AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: DColors.primary),
            onPressed: onPress ?? () => Navigator.pop(context),
          ),
        ),
        leadingWidth: 30,
        title: child ?? Center(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
      );


  static PreferredSizeWidget widgetAppBar(BuildContext context, Widget widget,[VoidCallback? onPress]) => AppBar(
    toolbarHeight: 50,
    elevation: 0,
    backgroundColor: DColors.primary,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
    leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: DColors.white),
        onPressed: onPress ?? () => Navigator.pop(context)
    ),
    title: widget,
  );
}