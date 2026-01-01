import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_slider.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class MenuSerialNumber extends StatelessWidget {
  const MenuSerialNumber({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      verticalPadding: 8,
      menu: context.serialNumberProvider.serialTextStyle
          ? [
              /// Text style
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textStyle, style: context.bodyLarge),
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
                      SizedBox(width: 14),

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
                  Text(AppLocalizations.of(context)!.textAlignment, style: context.bodyLarge),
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
                  Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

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
              )
            ]
          : [
              /// prefixNumber input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.prefix, style: context.bodyLarge),
                  InkWell(
                    onTap: () => inputFieldDialog(
                      context: context,
                      inputControllers: prefixController,
                      selectIndex: selectedTextIndex,
                      listCodes: prefixNumber,
                      onChanged: (value) {
                        context.serialNumberProvider.inputData("prefix", value);
                      },
                    ),
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                          (prefixNumber.isNotEmpty && selectedTextIndex < prefixNumber.length)
                              ? prefixNumber[selectedTextIndex]
                              : '',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodyLarge.apply(color: DColors.black),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// suffixNumber input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.suffix, style: context.bodyLarge),
                  InkWell(
                    onTap: () => inputFieldDialog(
                      context: context,
                      inputControllers: suffixController,
                      selectIndex: selectedTextIndex,
                      listCodes: suffixNumber,
                      onChanged: (value) {
                        context.serialNumberProvider.inputData("suffix", value);
                      },
                    ),
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                          (suffixNumber.isNotEmpty && selectedTextIndex < suffixNumber.length)
                              ? suffixNumber[selectedTextIndex]
                              : '',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodyLarge.apply(color: DColors.black),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// main number input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.startingValue, style: context.bodyLarge),
                  InkWell(
                    onTap: () => inputFieldDialog(
                      context: context,
                      selectInputType: TextInputType.number,
                      inputControllers: textControllers,
                      selectIndex: selectedTextIndex,
                      listCodes: textCodes,
                      onChanged: (value) {
                        context.serialNumberProvider.inputData("startValue", value);
                      },
                    ),
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                          (textCodes.isNotEmpty && selectedTextIndex < textCodes.length)
                              ? textCodes[selectedTextIndex]
                              : '',
                          style: context.bodyLarge.apply(color: DColors.black),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// increment number input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.increment, style: context.bodyLarge),
                  InkWell(
                    onTap: () => inputFieldDialog(
                      context: context,
                      selectInputType: TextInputType.number,
                      inputControllers: incrementController,
                      selectIndex: selectedTextIndex,
                      listCodes: incrementNumber.map((e) => e.toString()).toList(),
                      onChanged: (value) {
                        context.serialNumberProvider.inputData("increment", value);
                      },
                    ),
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                          (incrementNumber.isNotEmpty && selectedTextIndex < incrementNumber.length)
                              ? incrementNumber[selectedTextIndex].toString()
                              : '',
                          style: context.bodyLarge.apply(color: DColors.black),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// end page
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.endPage, style: context.bodyLarge),
                  InkWell(
                    onTap: () => inputFieldDialog(
                      context: context,
                      selectInputType: TextInputType.number,
                      inputControllers: endPageController,
                      selectIndex: selectedTextIndex,
                      listCodes: endPageNumber.map((e) => e.toString()).toList(),
                      onChanged: (value) {
                        context.serialNumberProvider.inputData("endPage", value);
                      },
                    ),
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                            (endPageNumber.isNotEmpty && selectedTextIndex < endPageNumber.length)
                                ? endPageNumber[selectedTextIndex].toString()
                                : '',
                            style: context.bodyLarge.apply(color: DColors.black)),
                      ),
                    ),
                  )
                ],
              ),
            ],
      bottomMenu: [
        TextButton(
            onPressed: () => context.serialNumberProvider.setShowStyleContainer(false),
            child: Text(AppLocalizations.of(context)!.data,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.serialNumberProvider.serialTextStyle ? Colors.grey : DColors.primary,
                    fontWeight: context.serialNumberProvider.serialTextStyle ? FontWeight.normal : FontWeight.bold))),
        TextButton(
            onPressed: () => context.serialNumberProvider.setShowStyleContainer(true),
            child: Text(AppLocalizations.of(context)!.textStyle,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.serialNumberProvider.serialTextStyle ? DColors.primary : Colors.grey,
                    fontWeight: context.serialNumberProvider.serialTextStyle ? FontWeight.bold : FontWeight.normal))),
      ],
    );
  }
}
