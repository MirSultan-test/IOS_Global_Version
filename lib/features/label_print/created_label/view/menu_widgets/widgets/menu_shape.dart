import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/global_variable.dart';

class MenuShape extends StatelessWidget {
  const MenuShape({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.symmetric(vertical: DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        LabelMenuButton(
          svgPath: DIcons.delete,
          // imagePath: 'assets/icons/delete_icon.png',
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.shapeProvider.deleteShapeCode(selectedShapeIndex),
        ),
      ],
      menu: [
        /// Figure type
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.figureType, style: Theme.of(context).textTheme.bodyLarge),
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
          minValue: 1,
          maxValue: 10,
          initialValue: updateShapeLineWidthSize[selectedShapeIndex],
          onChanged: (value) => context.shapeProvider.setSliderValue(value),
        ),

        ///fixed shape size
        SizedBox(
          height: 44.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.fixedFigureSize, style: Theme.of(context).textTheme.bodyLarge),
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
      ],
    );
  }
}
