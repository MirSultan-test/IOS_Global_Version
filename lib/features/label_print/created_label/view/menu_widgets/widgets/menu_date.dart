import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_slider.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../common_function/label_primary_menu.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';

class MenuDate extends StatelessWidget {
  const MenuDate({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      verticalPadding: 8,
      menu: context.timeProvider.timeTextStyle
          ? [
              /// Text style
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textStyle, style: Theme.of(context).textTheme.bodyLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.commonProvider.toggleBold(
                            selectListTextBold: updateTextBold,
                            selectedIndex: selectedTextIndex,
                            saveCurrentWidgetState: () {}),
                        icon: Icon(
                          updateTextBold[selectedTextIndex] ? Icons.format_bold : Icons.format_bold,
                          color: updateTextBold[selectedTextIndex] ? Colors.black : Colors.grey,
                        ),
                      ),
                      IconButton(
                          onPressed: () => context.commonProvider.toggleItalic(
                              selectListTextItalic: updateTextItalic,
                              selectedIndex: selectedTextIndex,
                              saveCurrentWidgetState: () {}),
                          icon: Icon(
                            updateTextItalic[selectedTextIndex] ? Icons.format_italic : Icons.format_italic,
                            color: updateTextItalic[selectedTextIndex] ? Colors.black : Colors.grey,
                          )),
                      IconButton(
                        onPressed: () {
                          context.commonProvider.toggleTextUnderline(
                              selectListTestUnderline: updateTextUnderline,
                              selectedIndex: selectedTextIndex,
                              saveCurrentWidgetState: () {});
                        },
                        icon: Icon(
                          updateTextUnderline[selectedTextIndex] ? Icons.format_underline : Icons.format_underline,
                          color: updateTextUnderline[selectedTextIndex] ? Colors.black : Colors.grey,
                        ),
                      ),
                      SizedBox(width: DSizes.spaceBtwItems),

                      /// font family
                      DropdownButton<String>(
                        isDense: true,
                        icon: const Icon(Icons.arrow_drop_down, size: 20),
                        menuMaxHeight: 200.h,
                        alignment: Alignment.bottomRight,
                        value: context.commonProvider.getTranslatedFontValueForDropdown(
                            textSelectedFontFamily[selectedTextIndex], context.commonProvider.fontTranslations),
                        items: context.commonProvider.fontTranslations.entries.map((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.value, // translated name
                            child: Text(
                              entry.value,
                              style: TextStyle(fontFamily: entry.key, fontSize: 16),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newFontTranslated) {
                          if (newFontTranslated != null) {
                            String fontKey = context.commonProvider.fontTranslations.entries
                                .firstWhere((entry) => entry.value == newFontTranslated)
                                .key;

                            LocalData.saveLocalData<String>("FontFamily", fontKey);
                            context.commonProvider
                                .changeFontFamily(fontKey, textSelectedFontFamily, selectedTextIndex, () {});
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),

              /// Text Alignment
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textAlignment, style: Theme.of(context).textTheme.bodyLarge),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => context.commonProvider
                        .changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.left, () {}),
                    icon: Icon(
                      Icons.format_align_left,
                      color: updateTextAlignment[selectedTextIndex] == TextAlign.left ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => context.commonProvider
                        .changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.center, () {}),
                    icon: Icon(
                      Icons.format_align_center,
                      color: updateTextAlignment[selectedTextIndex] == TextAlign.center ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.commonProvider
                        .changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.right, () {}),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.format_align_right,
                      color: updateTextAlignment[selectedTextIndex] == TextAlign.right ? Colors.black : Colors.grey,
                    ),
                  ),
                ],
              ),

              /// Font Size
              LabelSlider(
                titleText: "${AppLocalizations.of(context)!.textFontSize}:",
                minValue: 10,
                maxValue: 100,
                initialValue: updateTextFontSize[selectedTextIndex],
                onChanged: (value) {
                  context.commonProvider.changeFontSize(
                      fontValue: value, selectListTextFontSize: updateTextFontSize, selectIndex: selectedTextIndex);
                },
              ),

              /// Text position
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.alignment, style: Theme.of(context).textTheme.bodyLarge),

                  // Move left
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentLeft(
                        index: selectedTextIndex, currentOffset: textCodeOffsets, saveCurrentWidgetState: () {}),
                    icon: const Icon(CupertinoIcons.arrowtriangle_left),
                  ),

                  // Move right
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentRight(
                        index: selectedTextIndex, currentOffset: textCodeOffsets, saveCurrentWidgetState: () {}),
                    icon: const Icon(CupertinoIcons.arrowtriangle_right),
                  ),

                  // Move to the top
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentTop(
                        index: selectedTextIndex, currentOffset: textCodeOffsets, saveCurrentWidgetState: () {}),
                    icon: const Icon(CupertinoIcons.arrowtriangle_up),
                  ),

                  // Move to the bottom
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentBottom(
                        index: selectedTextIndex, currentOffset: textCodeOffsets, saveCurrentWidgetState: () {}),
                    icon: const Icon(CupertinoIcons.arrowtriangle_down),
                  ),
                ],
              ),
            ]
          : [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${AppLocalizations.of(context)!.dateAndFormat}:', style: Theme.of(context).textTheme.bodyLarge),
                  PrimaryButton(
                      height: DSizes.buttonHeight,
                      width: 200.w,
                      onPressed: () => context.timeProvider.showDatePickerDialog(context),
                      tittleText: Text(
                        AppLocalizations.of(context)!.selectDateAndFormat,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp),
                      ))
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${AppLocalizations.of(context)!.timeAndFormat} :',
                      style: Theme.of(context).textTheme.bodyLarge),
                  PrimaryButton(
                      height: DSizes.buttonHeight,
                      width: 200.w,
                      onPressed: () => context.timeProvider.showTimeDatePickerDialog(context),
                      tittleText: Text(
                        AppLocalizations.of(context)!.selectTimeAndFormat,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp),
                      ))
                ],
              ),
            ],
      bottomMenu: [
        TextButton(
            onPressed: () => context.timeProvider.setShowStyleContainer(false),
            child: Text(AppLocalizations.of(context)!.data,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.timeProvider.timeTextStyle ? Colors.grey : DColors.primary,
                    fontWeight: context.timeProvider.timeTextStyle ? FontWeight.normal : FontWeight.bold))),
        TextButton(
            onPressed: () => context.timeProvider.setShowStyleContainer(true),
            child: Text(AppLocalizations.of(context)!.textStyle,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.timeProvider.timeTextStyle ? DColors.primary : Colors.grey,
                    fontWeight: context.timeProvider.timeTextStyle ? FontWeight.bold : FontWeight.normal))),
      ],
    );
  }
}
