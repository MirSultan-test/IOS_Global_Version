import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';

class MenuLine extends StatelessWidget {
  const MenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.symmetric(vertical: DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        LabelMenuButton(
          imagePath: 'assets/icons/rotated_icon.png',
          title: AppLocalizations.of(context)!.rotate,
          onPressed: () => context.commonProvider.rotateFunction(lineCodesContainerRotations, selectedLineCodeIndex),
        ),
        LabelMenuButton(
          svgPath: DIcons.delete,
          // imagePath: 'assets/icons/delete_icon.png',
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.lineProvider.deleteLineCode(selectedLineCodeIndex),
        ),
      ],
      menu: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.lineType, style: Theme.of(context).textTheme.bodyLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => context.lineProvider.setIsDottedLineUpdateFlag(false),
                  child: SizedBox(
                    width: 44.w,
                    height: 24.h,
                    child: !isDottedLineUpdate[selectedLineCodeIndex]
                        ? ColorFiltered(
                            colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                            child: Image.asset('assets/icons/g_line.png'),
                          )
                        : ColorFiltered(
                            colorFilter: ColorFilter.mode(DColors.black, BlendMode.srcATop),
                            child: Image.asset('assets/icons/g_line.png'),
                          ),
                  ),
                ),
                SizedBox(width: DSizes.spaceBtwItems),
                InkWell(
                  onTap: () => context.lineProvider.setIsDottedLineUpdateFlag(true),
                  child: SizedBox(
                    height: 20.h,
                    width: 50.w,
                    child: isDottedLineUpdate[selectedLineCodeIndex]
                        ? ColorFiltered(
                            colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                            child: Image.asset('assets/icons/dot_line.png'),
                          )
                        : ColorFiltered(
                            colorFilter: ColorFilter.mode(DColors.black, BlendMode.srcATop),
                            child: Image.asset('assets/icons/dot_line.png'),
                          ),
                  ),
                )
              ],
            )
          ],
        ),
        LabelSlider(
          titleText: AppLocalizations.of(context)!.lineWidth,
          minValue: 0.1,
          maxValue: 10,
          initialValue: updateSliderLineWidth[selectedLineCodeIndex],
          onChanged: (value) {
            context.lineProvider.setSliderValue(value);
          },
        ),

        /// Text position
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.textPosition, style: Theme.of(context).textTheme.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.textPositionLeft(index: selectedLineCodeIndex, currentOffset: lineOffsets),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.textPositionRight(index: selectedLineCodeIndex, currentOffset: lineOffsets),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.textPositionTop(index: selectedLineCodeIndex, currentOffset: lineOffsets),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () =>
                  context.commonProvider.textPositionBottom(index: selectedLineCodeIndex, currentOffset: lineOffsets),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
