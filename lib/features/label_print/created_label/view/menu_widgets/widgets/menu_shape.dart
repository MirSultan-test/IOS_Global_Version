import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';

class MenuShape extends StatelessWidget {
  const MenuShape({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menu: [
        /// Figure type
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.figureType, style: context.bodyLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => context.shapeProvider.onCallFunction("Square"),
                  child: ColorFiltered(
                      colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                      child: Image.asset('assets/icons/rectangle_button.png', width: 44.w, height: 24.h)),
                ),
                InkWell(
                  onTap: () => context.shapeProvider.onCallFunction('Round Shape'),
                  child: ColorFiltered(
                      colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                      child: Image.asset('assets/icons/round_rectangle.png', width: 44.w, height: 24.h)),
                ),
                InkWell(
                  onTap: () => context.shapeProvider.onCallFunction('Circular'),
                  child: ColorFiltered(
                      colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                      child: Image.asset('assets/icons/circle_button.png', width: 44.w, height: 24.h)),
                ),
                InkWell(
                  onTap: () => context.shapeProvider.onCallFunction('Oval Circular'),
                  child: ColorFiltered(
                      colorFilter: ColorFilter.mode(DColors.primary, BlendMode.srcATop),
                      child: Image.asset('assets/icons/egg_circle_button.png', width: 44.w, height: 44.h)),
                )
              ],
            )
          ],
        ),

        /// width slider
        LabelSlider(
          titleText: AppLocalizations.of(context)!.figureWidth,
          minValue: 0.1,
          maxValue: 10,
          initialValue: (selectedShapeIndex >= 0 && selectedShapeIndex < updateShapeLineWidthSize.length)
              ? updateShapeLineWidthSize[selectedShapeIndex]
              : 1,
          onChanged: (value) => context.shapeProvider.setSliderValue(value),
          onChangeEnd: (value) => context.shapeProvider.saveCurrentShapeState(),
        ),

        ///fixed shape size
        SizedBox(
          height: 44.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.fixedFigureSize, style: context.bodyLarge),
              ToggleButtons(
                borderRadius: BorderRadius.circular(10),
                borderColor: DColors.primary,
                selectedBorderColor: DColors.primary,
                fillColor: DColors.primary,
                selectedColor: Colors.white,
                color: Colors.black,
                textStyle: Theme.of(context).textTheme.bodyLarge,
                isSelected: context.shapeProvider.isSelected,
                onPressed: (int index) {
                  context.shapeProvider.fixedFigureSizeSwitch(index);
                },
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text("ON"),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text("OFF"),
                  ),
                ],
              ),
            ],
          ),
        ),

        /// Shape position
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.alignmentLeft(
                  index: selectedShapeIndex,
                  currentOffset: shapeOffsets,
                  saveCurrentWidgetState: () => context.shapeProvider.saveCurrentShapeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.alignmentRight(
                  index: selectedShapeIndex,
                  currentOffset: shapeOffsets,
                  saveCurrentWidgetState: () => context.shapeProvider.saveCurrentShapeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.alignmentTop(
                  index: selectedShapeIndex,
                  currentOffset: shapeOffsets,
                  saveCurrentWidgetState: () => context.shapeProvider.saveCurrentShapeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () => context.commonProvider.alignmentBottom(
                  index: selectedShapeIndex,
                  currentOffset: shapeOffsets,
                  saveCurrentWidgetState: () => context.shapeProvider.saveCurrentShapeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
