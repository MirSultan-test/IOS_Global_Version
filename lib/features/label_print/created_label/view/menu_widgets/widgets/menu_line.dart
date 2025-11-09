import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';

class MenuLine extends StatelessWidget {
  const MenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menu: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.lineType, style: context.bodyLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => context.lineProvider.setIsDottedLineUpdateFlag(false),
                  child: SizedBox(
                    width: 44.w,
                    height: 24.h,
                    child: ((isDottedLineUpdate.isNotEmpty && selectedLineIndex < isDottedLineUpdate.length)
                            ? isDottedLineUpdate[selectedLineIndex]
                            : false)
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                            child: Image.asset('assets/icons/g_line.png'),
                          )
                        : ColorFiltered(
                            colorFilter: const ColorFilter.mode(DColors.black, BlendMode.srcATop),
                            child: Image.asset('assets/icons/g_line.png'),
                          ),
                  ),
                ),
                const SizedBox(width: DSizes.spaceBtwItems),
                InkWell(
                  onTap: () => context.lineProvider.setIsDottedLineUpdateFlag(true),
                  child: SizedBox(
                    height: 20.h,
                    width: 50.w,
                    child: (isDottedLineUpdate.isNotEmpty &&
                            selectedLineIndex < isDottedLineUpdate.length &&
                            isDottedLineUpdate[selectedLineIndex])
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                            child: Image.asset('assets/icons/dot_line.png'),
                          )
                        : ColorFiltered(
                            colorFilter: const ColorFilter.mode(DColors.black, BlendMode.srcATop),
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
          initialValue: (selectedLineIndex >= 0 && selectedLineIndex < updateSliderLineWidth.length)
              ? updateSliderLineWidth[selectedLineIndex]
              : 1,
          onChanged: (value) {
            context.lineProvider.setSliderValue(value);
          },
          onChangeEnd: (value) => context.lineProvider.saveCurrentLineWidgetState(),
        ),

        /// Text position
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.alignment, style: Theme.of(context).textTheme.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.alignmentLeft(
                index: selectedLineIndex,
                currentOffset: lineOffsets,
                saveCurrentWidgetState: () => context.lineProvider.saveCurrentLineWidgetState(),
              ),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.alignmentRight(
                index: selectedLineIndex,
                currentOffset: lineOffsets,
                saveCurrentWidgetState: () => context.lineProvider.saveCurrentLineWidgetState(),
              ),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.alignmentTop(
                index: selectedLineIndex,
                currentOffset: lineOffsets,
                saveCurrentWidgetState: () => context.lineProvider.saveCurrentLineWidgetState(),
              ),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () => context.commonProvider.alignmentBottom(
                index: selectedLineIndex,
                currentOffset: lineOffsets,
                saveCurrentWidgetState: () => context.lineProvider.saveCurrentLineWidgetState(),
              ),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
