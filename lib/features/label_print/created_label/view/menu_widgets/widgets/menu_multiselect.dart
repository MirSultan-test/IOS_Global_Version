import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

import '../../../common_function/label_slider.dart';

class MenuMultiselect extends StatefulWidget {
  const MenuMultiselect({super.key});

  @override
  State<MenuMultiselect> createState() => _MenuMultiselectState();
}

class _MenuMultiselectState extends State<MenuMultiselect> {
  bool isStyleSelected = false;
  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menu: isStyleSelected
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
                      const SizedBox(width: DSizes.spaceBtwItems),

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
            ]
          : [
              const SizedBox(height: 8),

              // Align section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),
                  DPadController(
                    onTop: () => context.multipleWidgetProvider.multiSelectMoveTop(),
                    onBottom: () => context.multipleWidgetProvider.multiSelectMoveBottom(),
                    onLeft: () => context.multipleWidgetProvider.multiSelectMoveLeft(),
                    onRight: () => context.multipleWidgetProvider.multiSelectMoveRight(),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Vertical Spacing Row
              _buildSpacingRow(
                context,
                title: AppLocalizations.of(context)!.verticalSpacing,
                iconData: Icons.view_headline,
                onDecreaseSpace: () => context.multipleWidgetProvider.decreaseVerticalSpacing(context),
                onIncreaseSpace: () => context.multipleWidgetProvider.increaseVerticalSpacing(context),
                onPositionCenter: () => context.multipleWidgetProvider.centerVertically(context),
              ),

              // Horizontal Spacing Row
              _buildSpacingRow(
                context,
                title: AppLocalizations.of(context)!.horizontalSpacing,
                iconData: Icons.view_column,
                onDecreaseSpace: () => context.multipleWidgetProvider.decreaseHorizontalSpacing(context),
                onIncreaseSpace: () => context.multipleWidgetProvider.increaseHorizontalSpacing(context),
                onPositionCenter: () => context.multipleWidgetProvider.centerHorizontally(context),
              ),
            ],
      bottomMenu: textCodes.isEmpty || !selectedWidgetIndices.any((i) => i < textCodeOffsets.length)
          ? []
          : [
              TextButton(
                onPressed: () {
                  isStyleSelected = false;
                  setState(() {});
                },
                child: Text(AppLocalizations.of(context)!.alignment,
                    style: context.labelMedium.copyWith(
                        color: !isStyleSelected ? DColors.primary : Colors.grey,
                        fontWeight: !isStyleSelected ? FontWeight.bold : FontWeight.normal)),
              ),
              TextButton(
                onPressed: () {
                  if (isMultiSelectEnabled == true || selectedWidgetIndices.isNotEmpty || textCodes.isNotEmpty) {
                    isStyleSelected = true;
                    setState(() {});
                  }
                },
                child: Text(AppLocalizations.of(context)!.style,
                    style: context.labelMedium.copyWith(
                        color: isStyleSelected ? DColors.primary : Colors.grey,
                        fontWeight: isStyleSelected ? FontWeight.bold : FontWeight.normal)),
              ),
            ],
    );
  }
}

class DPadController extends StatelessWidget {
  final VoidCallback onTop;
  final VoidCallback onBottom;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  const DPadController({
    super.key,
    required this.onTop,
    required this.onBottom,
    required this.onLeft,
    required this.onRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 90,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Up Arrow
          Positioned(
            top: -20,
            child: IconButton(
              icon: const Icon(Icons.arrow_drop_up, size: 50),
              onPressed: onTop,
            ),
          ),

          // Down Arrow
          Positioned(
            bottom: -20,
            child: IconButton(
              icon: const Icon(Icons.arrow_drop_down, size: 50),
              onPressed: onBottom,
            ),
          ),

          // Left Arrow
          Positioned(
            left: -20,
            child: IconButton(
              icon: const Icon(Icons.arrow_left, size: 50),
              onPressed: onLeft,
            ),
          ),

          // Right Arrow
          Positioned(
            right: -20,
            child: IconButton(
              icon: const Icon(Icons.arrow_right, size: 50),
              onPressed: onRight,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildSpacingRow(
  BuildContext context, {
  required String title,
  required IconData iconData,
  required VoidCallback onDecreaseSpace,
  required VoidCallback onIncreaseSpace,
  required VoidCallback onPositionCenter,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      // Title Text
      Text(title, style: context.bodyLarge),

      // Controls Group (Icon, -, +)
      Row(
        children: [
          // Icon Button (to represent the reset/default state)
          IconButton(icon: Icon(iconData), onPressed: onPositionCenter, color: Colors.black54, iconSize: 24),
          SizedBox(width: 12.w),

          // Decrease Button (-)
          IconButton(
              icon: const Text('—', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w400)),
              onPressed: onDecreaseSpace,
              color: Colors.black),
          const SizedBox(width: 12),

          // Increase Button (+)
          IconButton(
            icon: const Text('+', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w400)),
            onPressed: onIncreaseSpace,
            color: Colors.black,
          ),
        ],
      ),
    ],
  );
}
