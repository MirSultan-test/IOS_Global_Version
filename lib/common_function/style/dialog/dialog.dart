import 'package:flutter_svg/svg.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../button/cancel_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';

class PrimaryDialog {
  static void warningDialog({
    required BuildContext context,
    required String tittle,
    required String message,
    String? buttonTittle,
    required void Function() onPressedDiscard,
  }) {
    showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsPadding: EdgeInsets.only(bottom: 30),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Column(
            children: [
              Icon(Icons.warning_rounded,
                  size: 60, color: const Color(0xff004368).withAlpha(20)),
              Text(tittle, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          content: Text(message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
          actions: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: DSizes.spaceBtwItems,
                children: [
                  PrimaryButton(
                      width: 114.w,
                      height: DSizes.buttonHeight,
                      onPressed: onPressedDiscard,
                      tittleText: Text(buttonTittle ??
                          AppLocalizations.of(context)!.discard)),
                  CancelButton(width: 114.w, height: DSizes.buttonHeight),
                ],
              ),
            )
          ],
        );
      },
    );
  }

  static void basicDialog({
    required BuildContext context,
    String? imageIcon,
    required String tittle,
    required String message,
    String? buttonTittle,
    bool? barrierDismissible,
    required void Function() onPressedDiscard,
  }) {
    showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible ?? true,
      builder: (BuildContext context) {
        return AlertDialog(
            actionsPadding: EdgeInsets.only(bottom: 30),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Column(
              children: [
                imageIcon != null
                    ? SvgPicture.asset(
                        imageIcon,
                        width: 80.w,
                        height: 80.h,
                        color: DColors.primary,
                      )
                    : Icon(Icons.warning_rounded,
                        size: 60, color: const Color(0xff004368).withAlpha(20)),
                SizedBox(
                  height: DSizes.spaceBtwItems,
                ),
                Text(tittle,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          color: DColors.primary,
                        )),
              ],
            ),
            content: Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
            actions: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  // Wrap with Row or Column
                  children: [
                    Expanded(
                      // Use Expanded instead of Flexible for full width
                      child: PrimaryButton(
                        height: DSizes.buttonHeight,
                        onPressed: onPressedDiscard,
                        tittleText: Text(buttonTittle ??
                            AppLocalizations.of(context)!.discard),
                      ),
                    ),
                  ],
                ),
              )
            ]);
      },
    );
  }
}
