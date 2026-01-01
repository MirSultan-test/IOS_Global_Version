import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_slider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_primary_menu.dart';

class MenuText extends StatelessWidget {
  const MenuText({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menu: [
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
                    saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState(),
                  ),
                  icon: Icon(
                    Icons.format_bold,
                    color: (selectedTextIndex >= 0 &&
                            selectedTextIndex < updateTextBold.length &&
                            updateTextBold[selectedTextIndex])
                        ? Colors.black
                        : Colors.grey,
                  ),
                ),
                IconButton(
                    onPressed: () => context.commonProvider.toggleItalic(
                        selectListTextItalic: updateTextItalic,
                        selectedIndex: selectedTextIndex,
                        saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState()),
                    icon: Icon(
                      Icons.format_italic,
                      color: (selectedTextIndex >= 0 &&
                              selectedTextIndex < updateTextItalic.length &&
                              updateTextItalic[selectedTextIndex])
                          ? Colors.black
                          : Colors.grey,
                    )),
                IconButton(
                  onPressed: () {
                    context.commonProvider.toggleTextUnderline(
                        selectListTestUnderline: updateTextUnderline,
                        selectedIndex: selectedTextIndex,
                        saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState());
                  },
                  icon: Icon(
                    Icons.format_underline,
                    color: (selectedTextIndex >= 0 &&
                            selectedTextIndex < updateTextUnderline.length &&
                            updateTextUnderline[selectedTextIndex])
                        ? Colors.black
                        : Colors.grey,
                  ),
                ),
                SizedBox(width: DSizes.spaceBtwItems),

                /// font family
                DropdownButton<String>(
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  isDense: true,
                  menuMaxHeight: 200.h,
                  alignment: Alignment.bottomRight,
                  value: (selectedTextIndex >= 0 && selectedTextIndex < textSelectedFontFamily.length)
                      ? context.commonProvider.getTranslatedFontValueForDropdown(
                          textSelectedFontFamily[selectedTextIndex],
                          context.commonProvider.fontTranslations,
                        )
                      : null,
                  items: context.commonProvider.fontTranslations.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.value,
                      child: Text(entry.value, style: TextStyle(fontFamily: entry.key, fontSize: 16)),
                    );
                  }).toList(),
                  onChanged: (String? newFontTranslated) {
                    if (newFontTranslated != null) {
                      String fontKey = context.commonProvider.fontTranslations.entries
                          .firstWhere((entry) => entry.value == newFontTranslated)
                          .key;
                      LocalData.saveLocalData<String>("FontFamily", fontKey);
                      context.commonProvider.changeFontFamily(fontKey, textSelectedFontFamily, selectedTextIndex,
                          () => context.textEditingProvider.saveCurrentTextWidgetState());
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
              onPressed: () => context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex,
                  TextAlign.left, () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: Icon(
                Icons.format_align_left,
                color: updateTextAlignment.asMap().containsKey(selectedTextIndex) &&
                        updateTextAlignment[selectedTextIndex] == TextAlign.left
                    ? Colors.black
                    : Colors.grey,
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex,
                  TextAlign.center, () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: Icon(
                Icons.format_align_center,
                color: updateTextAlignment.asMap().containsKey(selectedTextIndex) &&
                        updateTextAlignment[selectedTextIndex] == TextAlign.center
                    ? Colors.black
                    : Colors.grey,
              ),
            ),
            IconButton(
              onPressed: () => context.commonProvider.changeAlignment(updateTextAlignment, selectedTextIndex,
                  TextAlign.right, () => context.textEditingProvider.saveCurrentTextWidgetState()),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.format_align_right,
                color: updateTextAlignment.asMap().containsKey(selectedTextIndex) &&
                        updateTextAlignment[selectedTextIndex] == TextAlign.right
                    ? Colors.black
                    : Colors.grey,
              ),
            ),
          ],
        ),

        /// Font Size
        LabelSlider(
          titleText: "${AppLocalizations.of(context)!.textFontSize}:",
          minValue: 1,
          maxValue: 100,
          initialValue: (selectedTextIndex >= 0 && selectedTextIndex < updateTextFontSize.length)
              ? updateTextFontSize[selectedTextIndex]
              : 14,
          onChanged: (value) async {
            context.commonProvider.changeFontSize(
                fontValue: value, selectListTextFontSize: updateTextFontSize, selectIndex: selectedTextIndex);
          },
          onChangeEnd: (value) => context.textEditingProvider.saveCurrentTextWidgetState(),
        ),

        /// Text position
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.alignmentLeft(
                  index: selectedTextIndex,
                  currentOffset: textCodeOffsets,
                  saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.alignmentRight(
                  index: selectedTextIndex,
                  currentOffset: textCodeOffsets,
                  saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.alignmentTop(
                  index: selectedTextIndex,
                  currentOffset: textCodeOffsets,
                  saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () => context.commonProvider.alignmentBottom(
                  index: selectedTextIndex,
                  currentOffset: textCodeOffsets,
                  saveCurrentWidgetState: () => context.textEditingProvider.saveCurrentTextWidgetState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
