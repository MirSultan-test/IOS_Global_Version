import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';

import '../../../provider/dashboard_provider.dart';

class MenuTable extends StatelessWidget {
  const MenuTable({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCell = context.tableProvider.getSelectedCell();
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.symmetric(vertical: DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        InkWell(
          onTap: () {
            if (context.tableProvider.getSelectedCell()!.rowIndex == selectedRowIndex &&
                context.tableProvider.getSelectedCell()!.colIndex == selectedColIndex) {
              inputFieldDialog(
                context: context,
                inputControllers: textController,
                selectIndex: selectedTableIndex,
                listCodes: List.generate(20, (index) => context.tableProvider.getSelectedCell()!.text),
                onChanged: (value) {
                  context.tableProvider.updateSelectedCellText(value);
                },
              );
            }
          },
          child: Column(
            children: [
              Container(
                width: 160.w,
                height: 32.h,
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      selectedCell == null || selectedCell.text.isEmpty
                          ? AppLocalizations.of(context)!.writeContainerTextHere
                          : selectedCell.text,
                      style: Theme.of(context).textTheme.labelSmall,
                      textAlign: TextAlign.center,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
              Text(AppLocalizations.of(context)!.writeContainerTextHere, style: Theme.of(context).textTheme.labelSmall)
            ],
          ),
        ),
        LabelMenuButton(
          svgPath: DIcons.delete,
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.tableProvider.deleteTable(selectedTableIndex),
        ),
      ],
      menu: context.tableProvider.barcodeTextStyle
          ? [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.data, style: Theme.of(context).textTheme.bodyLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          final isCurrentlyBold = context.tableProvider.getSelectedCell()?.isBold ?? false;
                          context.tableProvider.tableToggleBold(!isCurrentlyBold);
                        },
                        icon: Icon(
                          Icons.format_bold,
                          color: context.tableProvider.getSelectedCell()!.isBold ? Colors.black : Colors.grey,
                        ),
                      ),
                      IconButton(
                          onPressed: () {
                            final isCurrentlyItalic = context.tableProvider.getSelectedCell()?.isItalic ?? false;
                            context.tableProvider.tableToggleItalic(!isCurrentlyItalic);
                          },
                          icon: Icon(
                            Icons.format_italic,
                            color: context.tableProvider.getSelectedCell()!.isItalic ? Colors.black : Colors.grey,
                          )),
                      IconButton(
                        onPressed: () {
                          final isCurrentlyIsUnderline = context.tableProvider.getSelectedCell()?.isUnderline ?? false;
                          context.tableProvider.tableToggleUnderline(!isCurrentlyIsUnderline);
                        },
                        icon: Icon(
                          Icons.format_underline,
                          color: context.tableProvider.getSelectedCell()!.isUnderline ? Colors.black : Colors.grey,
                        ),
                      ),
                      SizedBox(width: DSizes.spaceBtwItems),

                      /// font family
                      DropdownButton<String>(
                        value: context.commonProvider.getTranslatedFontValueForDropdown(
                            context.tableProvider.getSelectedCell()!.fontFamily, context.commonProvider.fontTranslations),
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
                            context.tableProvider.updateFontFamily(context, fontKey);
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
                    onPressed: () => context.tableProvider.changeAlignment(Alignment.centerLeft, newTextAlign: TextAlign.left),
                    icon: Icon(
                      Icons.format_align_left,
                      color:
                          context.tableProvider.getSelectedCell()!.alignment == Alignment.centerLeft ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => context.tableProvider.changeAlignment(Alignment.center, newTextAlign: TextAlign.center),
                    icon: Icon(
                      Icons.format_align_center,
                      color: context.tableProvider.getSelectedCell()!.alignment == Alignment.center ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.tableProvider.changeAlignment(Alignment.centerRight, newTextAlign: TextAlign.right),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.format_align_right,
                      color: context.tableProvider.getSelectedCell()!.alignment == Alignment.centerRight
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
                initialValue: context.tableProvider.getSelectedCell()!.fontSize,
                onChanged: (value) {
                  context.tableProvider.updateFontSize(value);
                },
              ),

              /// Text position
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("表格对齐", style: Theme.of(context).textTheme.bodyLarge),

                  // Move left
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionLeft(index: selectedTableIndex, currentOffset: tableOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_left),
                  ),

                  // Move right
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionRight(index: selectedTableIndex, currentOffset: tableOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_right),
                  ),

                  // Move to the top
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionTop(index: selectedTableIndex, currentOffset: tableOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_up),
                  ),

                  // Move to the bottom
                  IconButton(
                    onPressed: () =>
                        context.commonProvider.textPositionBottom(index: selectedTableIndex, currentOffset: tableOffsets),
                    icon: const Icon(CupertinoIcons.arrowtriangle_down),
                  ),
                ],
              ),
            ]
          : [
              /// Add delete row and colum section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => context.tableProvider.addColumn(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/icons/inset_colum_icon.png', height: 24.h),
                        Text(AppLocalizations.of(context)!.insertColum,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall!.apply(color: DColors.primary)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => context.tableProvider.addRow(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/icons/insert_row_icon.png', height: 24.h),
                        Text(AppLocalizations.of(context)!.insertRow,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall!.apply(color: DColors.primary)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => context.tableProvider.deleteColumn(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/icons/delete_colum_icon.png', height: 24.h),
                        Text(AppLocalizations.of(context)!.deleteColumn,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall!.apply(color: DColors.primary)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => context.tableProvider.deleteRow(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/delete_row_icon.png',
                          height: 24.h,
                        ),
                        Text(AppLocalizations.of(context)!.deleteRow,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall!.apply(color: DColors.primary)),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// table border style
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.lineType, style: Theme.of(context).textTheme.bodyLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context.tableProvider.setIsDottedLineUpdateFlag(false),
                        child: SizedBox(
                          width: 44.w,
                          height: 24.h,
                          child: !tableBorderStyle[selectedTableIndex]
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
                        onTap: () => context.tableProvider.setIsDottedLineUpdateFlag(true),
                        child: SizedBox(
                          height: 20.h,
                          width: 50.w,
                          child: tableBorderStyle[selectedTableIndex]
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

              /// combine and spilt cell
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.combineCell, style: Theme.of(context).textTheme.bodyLarge),
                  PrimaryButton(
                      width: 110.w,
                      height: DSizes.buttonHeight,
                      onPressed: () => context.tableProvider.combineCells(),
                      tittleText: Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          AppLocalizations.of(context)!.combine,
                          style: Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp))),
                  PrimaryButton(
                      width: 110.w,
                      height: DSizes.buttonHeight,
                      onPressed: () => context.tableProvider.splitCells(),
                      tittleText: Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          AppLocalizations.of(context)!.spilt,
                          style: Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp))),
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// Table line width
              LabelSlider(
                titleText: AppLocalizations.of(context)!.tableWidth,
                minValue: 0.0,
                maxValue: 10,
                initialValue: tableLineWidth[selectedTableIndex],
                onChanged: (value) => context.tableProvider.tableWidth(value),
              ),

              /// Row length
              LabelSlider(
                titleText: AppLocalizations.of(context)!.rowHeight,
                initialValue: tablesRowHeights.isNotEmpty &&
                        tablesRowHeights[selectedTableIndex].isNotEmpty &&
                        tablesSelectedCells[selectedTableIndex].isNotEmpty
                    ? tablesRowHeights[selectedTableIndex][tablesSelectedCells[selectedTableIndex].first.rowIndex]
                    : 50.0,
                minValue: 1,
                maxValue: selectHeightD + 30,
                onChanged: (value) {
                  context.tableProvider.adjustSelectedRowHeight(value);
                },
              ),

              /// Column length
              LabelSlider(
                titleText: AppLocalizations.of(context)!.columnWidth,
                initialValue: tablesColumnWidths.isNotEmpty &&
                        tablesColumnWidths[selectedTableIndex].isNotEmpty &&
                        tablesSelectedCells[selectedTableIndex].isNotEmpty
                    ? tablesColumnWidths[selectedTableIndex][tablesSelectedCells[selectedTableIndex].first.colIndex]
                    : 100.0,
                minValue: 1,
                maxValue: selectWidthD + 30,
                onChanged: (value) {
                  context.tableProvider.adjustSelectedColumnWidth(value);
                },
              ),
            ],
      bottomMenu: [
        TextButton(
            onPressed: () => context.tableProvider.setBarcodeTextStyle(false),
            child: Text(AppLocalizations.of(context)!.data,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.tableProvider.barcodeTextStyle ? Colors.grey : DColors.primary,
                    fontWeight: context.tableProvider.barcodeTextStyle ? FontWeight.normal : FontWeight.bold))),
        TextButton(
            onPressed: () => context.tableProvider.setBarcodeTextStyle(true),
            child: Text(AppLocalizations.of(context)!.textStyle,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: context.tableProvider.barcodeTextStyle ? DColors.primary : Colors.grey,
                    fontWeight: context.tableProvider.barcodeTextStyle ? FontWeight.bold : FontWeight.normal))),
      ],
    );
  }
}
