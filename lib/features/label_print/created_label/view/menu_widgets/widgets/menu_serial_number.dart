import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../common_function/label_slider.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/global_variable.dart';

class MenuSerialNumber extends StatelessWidget {
  const MenuSerialNumber({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.symmetric(vertical: DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        LabelMenuButton(
          imagePath: 'assets/icons/rotated_icon.png',
          title: AppLocalizations.of(context)!.rotate,
          onPressed: () => context.commonProvider.rotateFunction(textContainerRotations, selectedTextIndex),
        ),
        LabelMenuButton(
          svgPath: DIcons.delete,
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.textProvider.deleteTextCode(selectedTextIndex),
        ),
      ],
      menu: context.serialNumberProvider.serialTextStyle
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
                        onPressed: () => context.commonProvider
                            .toggleBold(selectListTextBold: updateTextBold, selectedIndex: selectedTextIndex),
                        icon: Icon(
                          updateTextBold[selectedTextIndex] ? Icons.format_bold : Icons.format_bold,
                          color: updateTextBold[selectedTextIndex] ? Colors.black : Colors.grey,
                        ),
                      ),
                      IconButton(
                          onPressed: () => context.commonProvider
                              .toggleItalic(selectListTextItalic: updateTextItalic, selectedIndex: selectedTextIndex),
                          icon: Icon(
                            updateTextItalic[selectedTextIndex] ? Icons.format_italic : Icons.format_italic,
                            color: updateTextItalic[selectedTextIndex] ? Colors.black : Colors.grey,
                          )),
                      IconButton(
                        isSelected: context.commonProvider.isUnderline,
                        onPressed: () {
                          context.commonProvider.toggleTextUnderline(
                              selectListTestUnderline: updateTextUnderline, selectedIndex: selectedTextIndex);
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
                            context.commonProvider.changeFontFamily(fontKey, textSelectedFontFamily, selectedTextIndex);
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
                    onPressed: () =>
                        context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.left),
                    icon: Icon(
                      Icons.format_align_left,
                      color: updateTextAlignment[selectedTextIndex] == TextAlign.left ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () =>
                        context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.center),
                    icon: Icon(
                      Icons.format_align_center,
                      color: updateTextAlignment[selectedTextIndex] == TextAlign.center ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex, TextAlign.right),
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
                  Text(AppLocalizations.of(context)!.textPosition, style: Theme.of(context).textTheme.bodyLarge),

                  // Move left
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionLeft(index: selectedTextIndex, currentOffset: textCodeOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_left),
                  ),

                  // Move right
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionRight(index: selectedTextIndex, currentOffset: textCodeOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_right),
                  ),

                  // Move to the top
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionTop(index: selectedTextIndex, currentOffset: textCodeOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_up),
                  ),

                  // Move to the bottom
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionBottom(index: selectedTextIndex, currentOffset: textCodeOffsets),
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
                  Text(AppLocalizations.of(context)!.prefix, style: Theme.of(context).textTheme.bodyLarge),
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
                          child: Text(prefixNumber.isNotEmpty ? prefixNumber[selectedTextIndex] : '',
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// suffixNumber input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.suffix, style: Theme.of(context).textTheme.bodyLarge),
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
                          child: Text(suffixNumber.isNotEmpty ? suffixNumber[selectedTextIndex] : '',
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// main number input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.startingValue, style: Theme.of(context).textTheme.bodyLarge),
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
                        child: Text(textCodes.isNotEmpty ? textCodes[selectedTextIndex] : '',
                            style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black)),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// increment number input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.increment, style: Theme.of(context).textTheme.bodyLarge),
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
                          child: Text(incrementNumber.isNotEmpty ? incrementNumber[selectedTextIndex].toString() : '',
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// end page
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.endPage, style: Theme.of(context).textTheme.bodyLarge),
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
                          child: Text(endPageNumber.isNotEmpty ? endPageNumber[selectedTextIndex].toString() : '',
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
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
