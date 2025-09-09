import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/widget/custom_pick_sheet.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrimaryBottomSheet {

  static void showBottomSheet({
    required BuildContext context,
    double height = 300,
    Text? bottomTitle,
    bool isDismissible = true,
    required Widget widget,
  }) {
    showModalBottomSheet(
      context: context,
      isDismissible: isDismissible,
      builder: (context) {
        return SizedBox(
          height: height,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bottomTitle != null) ...[
                bottomTitle,
                SizedBox(height: 10.h),
              ],
              Padding(
                padding: const EdgeInsets.all(DSizes.paddingMd),
                child: widget,
              ),
            ],
          ),
        );
      },
    );
  }

  static void pickerBottomSheet({required BuildContext context, required Function(bool allowMultiple) onPressed}) {
    showModalBottomSheet(
      context: context,

      builder: (context) {
        return SizedBox(
            height: 400,
            child: CustomPickSheet(onPressed: onPressed));
      },
    );
  }
}
