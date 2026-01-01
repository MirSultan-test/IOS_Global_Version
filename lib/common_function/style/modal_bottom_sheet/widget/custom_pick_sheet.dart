import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CustomPickSheet extends StatelessWidget {
  final Function(bool allowMultiple) onPressed;

  const CustomPickSheet({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context)!.selectDocument, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: 20.h),

          PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () {
              Navigator.pop(context);
              onPressed(false);
            },
            tittleText:
            Text(AppLocalizations.of(context)!.singleDocument, style: Theme.of(context).textTheme.labelLarge),
          ),
          SizedBox(height: DSizes.spaceBtwItems.h),

            // Multiple Document Button
          PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () {
                Navigator.pop(context);
                onPressed(true);
              },
              tittleText:
                  Text(AppLocalizations.of(context)!.multipleDocument, style: Theme.of(context).textTheme.labelLarge)),
          SizedBox(height: DSizes.spaceBtwItems.h),

          // Cancel Button
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: TextStyle(fontSize: 16.sp, color: DColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
