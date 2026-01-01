import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../../../utility/constants/global_variable.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../common_function/label_slider.dart';

class MenuBarcode extends StatelessWidget {
  const MenuBarcode({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      verticalPadding: 8,
      menu: context.barcodeProvider.barcodeTextStyle
          ? [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textStyle, style: context.bodyLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.commonProvider.toggleBold(
                            selectListTextBold: barTextBold,
                            selectedIndex: selectedBarCodeIndex,
                            saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                        icon: Icon(
                          Icons.format_bold,
                          color: barTextBold[selectedBarCodeIndex] ? Colors.black : Colors.grey,
                        ),
                      ),
                      IconButton(
                          onPressed: () => context.commonProvider.toggleItalic(
                              selectListTextItalic: barTextItalic,
                              selectedIndex: selectedBarCodeIndex,
                              saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                          icon: Icon(
                            Icons.format_italic,
                            color: barTextItalic[selectedBarCodeIndex] ? Colors.black : Colors.grey,
                          )),
                      IconButton(
                        onPressed: () {
                          context.commonProvider.toggleTextUnderline(
                              selectListTestUnderline: barTextUnderline,
                              selectedIndex: selectedBarCodeIndex,
                              saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState());
                        },
                        icon: Icon(
                          Icons.format_underline,
                          color: barTextUnderline[selectedBarCodeIndex] ? Colors.black : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              /// Font Size
              LabelSlider(
                titleText: "${AppLocalizations.of(context)!.textFontSize}:",
                minValue: 10,
                maxValue: 100,
                initialValue: barTextFontSize[selectedBarCodeIndex],
                onChanged: (value) {
                  context.commonProvider.changeFontSize(
                      fontValue: value, selectListTextFontSize: barTextFontSize, selectIndex: selectedBarCodeIndex);
                },
                onChangeEnd: (value) => context.barcodeProvider.saveCurrentBarcodeState(),
              ),

              /// Alignment widget
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

                  // Move left
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentLeft(
                        index: selectedBarCodeIndex,
                        currentOffset: barCodeOffsets,
                        saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                    icon: const Icon(CupertinoIcons.arrowtriangle_left),
                  ),

                  // Move right
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentRight(
                        index: selectedBarCodeIndex,
                        currentOffset: barCodeOffsets,
                        saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                    icon: const Icon(CupertinoIcons.arrowtriangle_right),
                  ),

                  // Move to the top
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentTop(
                        index: selectedBarCodeIndex,
                        currentOffset: barCodeOffsets,
                        saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                    icon: const Icon(CupertinoIcons.arrowtriangle_up),
                  ),

                  // Move to the bottom
                  IconButton(
                    onPressed: () => context.commonProvider.alignmentBottom(
                        index: selectedBarCodeIndex,
                        currentOffset: barCodeOffsets,
                        saveCurrentWidgetState: () => context.barcodeProvider.saveCurrentBarcodeState()),
                    icon: const Icon(CupertinoIcons.arrowtriangle_down),
                  ),
                ],
              ),
            ]

          /// barcode input data
          : [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.content, style: context.bodyLarge),
                  InkWell(
                    onTap: () => !context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            inputControllers: barcodeControllers,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: barCodes,
                            onChanged: (value) {
                              context.barcodeProvider.updateBarcodeInputData(value: value);
                            },
                          )
                        : DSnackBar.informationSnackBar(
                            title: "Both barcode can't use select one barcode. Use input starting value"),
                    child: Container(
                      height: 36.h,
                      width: 200.w,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: Center(
                        child: Text(
                          barCodes.isNotEmpty ? barCodes[selectedBarCodeIndex] : "1234",
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// barcode encoding type
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${AppLocalizations.of(context)!.encoding}${AppLocalizations.of(context)!.type}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  InkWell(
                    onTap: () {
                      PrimaryBottomSheet.showBottomSheet(
                          context: context,
                          widget: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Icon(Icons.close, size: 24, color: Colors.black),
                                    ),
                                    Text(AppLocalizations.of(context)!.selectedPaper,
                                        style: Theme.of(context).textTheme.titleLarge),
                                    InkWell(
                                      onTap: () {
                                        Navigator.pop(context);
                                      },
                                      child: Icon(Icons.done, size: 24, color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 200.h,
                                child: CupertinoPicker(
                                  itemExtent: 50,
                                  scrollController: FixedExtentScrollController(
                                      initialItem: selectBarcodeTypeIndex[selectedBarCodeIndex]),
                                  onSelectedItemChanged: (int index) async {
                                    selectBarcodeTypeIndex[selectedBarCodeIndex] = index;
                                    String selectedType = context.barcodeProvider.barcodeTypes[index];
                                    context.barcodeProvider.setEncodingType(selectedType);
                                  },
                                  children: context.barcodeProvider.barcodeTypes.asMap().entries.map((entry) {
                                    return Center(
                                      child: Text(
                                        entry.value,
                                        style: Theme.of(context).textTheme.bodyLarge,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              )
                            ],
                          ));
                    },
                    child: Container(
                      height: 36.h,
                      width: 200.w,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(8.r)),
                      ),
                      child: Center(
                        child: Text(
                          barEncodingType[selectedBarCodeIndex],
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// show barcode data
              SizedBox(
                height: 44.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.showBarcodeData, style: Theme.of(context).textTheme.bodyLarge),
                    ToggleButtons(
                      borderRadius: BorderRadius.circular(10),
                      borderColor: DColors.primary,
                      selectedBorderColor: DColors.primary,
                      fillColor: DColors.primary,
                      selectedColor: Colors.white,
                      color: Colors.black,
                      textStyle: Theme.of(context).textTheme.bodyLarge,
                      isSelected: [drawText[selectedBarCodeIndex], !drawText[selectedBarCodeIndex]],
                      onPressed: (int index) {
                        context.barcodeProvider.setToggleFlag(index);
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
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// Bar serial checkbox
              SizedBox(
                height: 44.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.barcodeSerial, style: Theme.of(context).textTheme.bodyLarge),
                    Checkbox(
                      value: context.barcodeProvider.isCheckedBarSerialNumber,
                      onChanged: (bool? value) {
                        context.barcodeProvider.toggleCheckbox(value ?? false);
                      },
                      activeColor: DColors.primary,
                    ),
                  ],
                ),
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// prefixNumber input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.prefix, style: Theme.of(context).textTheme.bodyLarge),
                  InkWell(
                    onTap: () => context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            inputControllers: prefixController,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: prefixNumber,
                            onChanged: (value) {
                              context.barcodeProvider.updateBarcodeInputData(inputFlag: "prefix", value: value);
                            },
                          )
                        : null,
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Container(
                        width: 100.w,
                        height: 36.h,
                        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                        child: Center(
                            child: Text(
                                context.barcodeProvider.isCheckedBarSerialNumber
                                    ? prefixNumber.isNotEmpty
                                        ? prefixNumber[selectedBarCodeIndex]
                                        : ""
                                    : "",
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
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
                  Text(AppLocalizations.of(context)!.suffix, style: Theme.of(context).textTheme.bodyLarge),
                  InkWell(
                    onTap: () => context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            inputControllers: suffixController,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: suffixNumber,
                            onChanged: (value) {
                              context.barcodeProvider.updateBarcodeInputData(inputFlag: "suffix", value: value);
                            },
                          )
                        : null,
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                          child: Text(
                              context.barcodeProvider.isCheckedBarSerialNumber
                                  ? suffixNumber.isNotEmpty
                                      ? suffixNumber[selectedBarCodeIndex]
                                      : ""
                                  : "",
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// main number input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.startingValue, style: Theme.of(context).textTheme.bodyLarge),
                  InkWell(
                    onTap: () => context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            selectInputType: TextInputType.number,
                            inputControllers: barcodeControllers,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: barCodes,
                            onChanged: (value) {
                              context.barcodeProvider.serialInput(inputFlag: "startValue", value: value);
                            },
                          )
                        : null,
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                        child: Text(
                          barCodes.isNotEmpty ? barCodes[selectedBarCodeIndex] : "1234",
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black),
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
                  Text(AppLocalizations.of(context)!.increment, style: Theme.of(context).textTheme.bodyLarge),
                  InkWell(
                    onTap: () => context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            selectInputType: TextInputType.number,
                            inputControllers: incrementController,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: incrementNumber.map((e) => e.toString()).toList(),
                            onChanged: (value) {
                              context.barcodeProvider.serialInput(inputFlag: "increment", value: value);
                            },
                          )
                        : null,
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                          child: Text(
                              context.barcodeProvider.isCheckedBarSerialNumber
                                  ? incrementNumber.isNotEmpty
                                      ? incrementNumber[selectedBarCodeIndex].toString()
                                      : ""
                                  : "",
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),

              /// end page
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.endPage, style: Theme.of(context).textTheme.bodyLarge),
                  InkWell(
                    onTap: () => context.barcodeProvider.isCheckedBarSerialNumber
                        ? inputFieldDialog(
                            context: context,
                            selectInputType: TextInputType.number,
                            inputControllers: endPageController,
                            selectIndex: selectedBarCodeIndex,
                            listCodes: endPageNumber.map((e) => e.toString()).toList(),
                            onChanged: (value) {
                              context.barcodeProvider.serialInput(inputFlag: "endPage", value: value);
                            },
                          )
                        : null,
                    child: Container(
                      width: 100.w,
                      height: 36.h,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(5)),
                      child: Center(
                          child: Text(
                              context.barcodeProvider.isCheckedBarSerialNumber
                                  ? endPageNumber.isNotEmpty
                                      ? endPageNumber[selectedBarCodeIndex].toString()
                                      : ""
                                  : "",
                              style: Theme.of(context).textTheme.bodyLarge!.apply(color: DColors.black))),
                    ),
                  )
                ],
              ),
            ],
      bottomMenu: [
        TextButton(
            onPressed: () => context.barcodeProvider.setBarcodeTextStyle(false),
            child: Text(AppLocalizations.of(context)!.data,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.barcodeProvider.barcodeTextStyle ? Colors.grey : DColors.primary,
                    fontWeight: context.barcodeProvider.barcodeTextStyle ? FontWeight.normal : FontWeight.bold))),
        TextButton(
            onPressed: () => context.barcodeProvider.setBarcodeTextStyle(true),
            child: Text(AppLocalizations.of(context)!.textStyle,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.barcodeProvider.barcodeTextStyle ? DColors.primary : Colors.grey,
                    fontWeight: context.barcodeProvider.barcodeTextStyle ? FontWeight.bold : FontWeight.normal))),
      ],
    );
  }
}
