import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../common_function/common_row_widget.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_slider.dart';
import '../../../provider/dashboard_provider.dart';
import '../../../provider/widgets_provider/table_provider.dart';

class MenuTable extends StatelessWidget {
  const MenuTable({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCell = context.tableProvider.getSelectedCell();
    return LabelPrimaryMenu(
      menu: context.tableProvider.barcodeTextStyle
          ? [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textStyle, style: Theme.of(context).textTheme.bodyLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          final isCurrentlyBold = context.tableProvider
                                  .getCurrentCell(selectedTableIndex, selectedRowIndex, selectedColIndex)
                                  ?.isBold ??
                              false;
                          context.tableProvider.tableToggleBold(!isCurrentlyBold);
                        },
                        icon: Icon(
                          Icons.format_bold,
                          color: context.tableProvider
                                      .getCurrentCell(selectedTableIndex, selectedRowIndex, selectedColIndex)
                                      ?.isBold ==
                                  true
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                      IconButton(
                          onPressed: () {
                            final isCurrentlyItalic = context.tableProvider.getSelectedCell()?.isItalic ?? false;
                            context.tableProvider.tableToggleItalic(!isCurrentlyItalic);
                          },
                          icon: Icon(
                            Icons.format_italic,
                            color: context.tableProvider
                                        .getCurrentCell(selectedTableIndex, selectedRowIndex, selectedColIndex)
                                        ?.isItalic ==
                                    true
                                ? Colors.black
                                : Colors.grey,
                          )),
                      IconButton(
                        onPressed: () {
                          final isCurrentlyIsUnderline = context.tableProvider.getSelectedCell()?.isUnderline ?? false;
                          context.tableProvider.tableToggleUnderline(!isCurrentlyIsUnderline);
                        },
                        icon: Icon(
                          Icons.format_underline,
                          color: context.tableProvider
                                      .getCurrentCell(selectedTableIndex, selectedRowIndex, selectedColIndex)
                                      ?.isUnderline ==
                                  true
                              ? Colors.black
                              : Colors.grey,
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
                            context.tableProvider.getSelectedCell()?.fontFamily ?? "",
                            context.commonProvider.fontTranslations),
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
                  Text(AppLocalizations.of(context)!.textAlignment, style: context.bodyLarge),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: selectedCell == null
                        ? null
                        : () {
                            if (!context.tableProvider.checkSelectCell()) return;
                            context.tableProvider.changeAlignment(Alignment.centerLeft, textAlign: TextAlign.left);
                          },
                    icon: Icon(
                      Icons.format_align_left,
                      color: selectedCell?.alignment == Alignment.centerLeft ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: selectedCell == null
                        ? null
                        : () {
                            if (!context.tableProvider.checkSelectCell()) return;
                            context.tableProvider.changeAlignment(Alignment.center, textAlign: TextAlign.center);
                          },
                    icon: Icon(
                      Icons.format_align_center,
                      color: selectedCell?.alignment == Alignment.center ? Colors.black : Colors.grey,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: selectedCell == null
                        ? null
                        : () {
                            if (!context.tableProvider.checkSelectCell()) return;
                            context.tableProvider.changeAlignment(Alignment.centerRight, textAlign: TextAlign.right);
                          },
                    icon: Icon(
                      Icons.format_align_right,
                      color: selectedCell?.alignment == Alignment.centerRight ? Colors.black : Colors.grey,
                    ),
                  ),
                ],
              ),

              /// Font Size
              LabelSlider(
                titleText: "${AppLocalizations.of(context)!.textFontSize}:",
                minValue: 1,
                maxValue: 100,
                conditionFlag: "table",
                initialValue: selectedCell?.fontSize ?? 14,
                onChanged: (value) {
                  if (selectedCell != null) {
                    context.tableProvider.updateFontSize(value);
                  }
                },
                onChangeEnd: (value) => context.tableProvider.saveCurrentTableState(),
              ),

              /// Font rotation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.fontRotated, style: context.bodyLarge),
                  IconButton(
                    icon: SvgPicture.asset(DIcons.rotated, width: 24.w, height: 24.h),
                    onPressed: () {
                      if (!context.tableProvider.checkSelectCell()) return;
                      context.tableProvider.fontRotateFunction();
                    },
                  ),
                ],
              ),

              /// Text position
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

                  // Move left
                  IconButton(
                    onPressed: () {
                      context.commonProvider.alignmentLeft(
                        index: selectedTableIndex,
                        currentOffset: tableOffsets,
                        saveCurrentWidgetState: () => context.tableProvider.saveCurrentTableState(),
                      );
                    },
                    icon: const Icon(CupertinoIcons.arrowtriangle_left),
                  ),

                  // Move right
                  IconButton(
                    onPressed: () {
                      context.commonProvider.alignmentRight(
                        index: selectedTableIndex,
                        currentOffset: tableOffsets,
                        saveCurrentWidgetState: () => context.tableProvider.saveCurrentTableState(),
                      );
                    },
                    icon: const Icon(CupertinoIcons.arrowtriangle_right),
                  ),

                  // Move to the top
                  IconButton(
                    onPressed: () {
                      context.commonProvider.alignmentTop(
                        index: selectedTableIndex,
                        currentOffset: tableOffsets,
                        saveCurrentWidgetState: () => context.tableProvider.saveCurrentTableState(),
                      );
                    },
                    icon: const Icon(CupertinoIcons.arrowtriangle_up),
                  ),

                  // Move to the bottom
                  IconButton(
                    onPressed: () {
                      context.commonProvider.alignmentBottom(
                        index: selectedTableIndex,
                        currentOffset: tableOffsets,
                        saveCurrentWidgetState: () => context.tableProvider.saveCurrentTableState(),
                      );
                    },
                    icon: const Icon(CupertinoIcons.arrowtriangle_down),
                  ),
                ],
              ),
            ]
          : [
              /// ADD, REMOVE, ROW SECTION
              CommonRowWidget(
                labelText: AppLocalizations.of(context)!.insertRow,
                iconPathLeft: 'assets/icons/label_print/add_row_above.png',
                iconPathRight: 'assets/icons/label_print/add_row_bottom.png',
                removeIconPath: 'assets/icons/label_print/remove_row.png',
                onPressLeft: (count) {
                  context.tableProvider.addTableCell(action: TableAction.rowTop, count: count);
                },
                onPressRight: (count) {
                  context.tableProvider.addTableCell(action: TableAction.rowBottom, count: count);
                },
                onPressRemove: () {
                  context.tableProvider.deleteSelectedRows();
                },
              ),

              /// ADD, REMOVE, COLUMN SECTION
              CommonRowWidget(
                labelText: AppLocalizations.of(context)!.insertColum,
                iconPathLeft: 'assets/icons/label_print/add_column_left.png',
                iconPathRight: 'assets/icons/label_print/add_column_right.png',
                removeIconPath: 'assets/icons/label_print/remove_column.png',
                onPressLeft: (count) {
                  context.tableProvider.addTableCell(action: TableAction.colLeft, count: count);
                },
                onPressRight: (count) {
                  context.tableProvider.addTableCell(action: TableAction.colRight, count: count);
                },
                onPressRemove: () {
                  context.tableProvider.deleteSelectedColumns();
                },
              ),

              /// TABLE BORDER STYLE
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
                          child: (selectedTableIndex >= 0 &&
                                  selectedTableIndex < tableBorderStyle.length &&
                                  !tableBorderStyle[selectedTableIndex])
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
                          child: (selectedTableIndex >= 0 &&
                                  selectedTableIndex < tableBorderStyle.length &&
                                  tableBorderStyle[selectedTableIndex])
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
              SizedBox(height: 8.h),

              /// COMBINE & SPLIT CELL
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
                          style:
                              Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp))),
                  PrimaryButton(
                      width: 110.w,
                      height: DSizes.buttonHeight,
                      onPressed: () => context.tableProvider.splitCells(),
                      tittleText: Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          AppLocalizations.of(context)!.spilt,
                          style:
                              Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.white, fontSize: 12.sp))),
                ],
              ),

              /// TABLE BORDER WIDTH
              LabelSlider(
                titleText: AppLocalizations.of(context)!.tableWidth,
                minValue: 0.0,
                maxValue: 10,
                conditionFlag: "table",
                initialValue: tableLineWidth[selectedTableIndex],
                onChanged: (value) {
                  if (!context.tableProvider.checkSelectCell()) return;
                  context.tableProvider.tableWidth(value);
                },
                onChangeEnd: (value) => context.tableProvider.saveCurrentTableState(),
              ),

              /// ROW HEIGHT LENGTH
              LabelSlider(
                titleText: AppLocalizations.of(context)!.rowHeight,
                initialValue: tablesRowHeights.isNotEmpty &&
                        tablesRowHeights[selectedTableIndex].isNotEmpty &&
                        tablesSelectedCells[selectedTableIndex].isNotEmpty
                    ? tablesRowHeights[selectedTableIndex][tablesSelectedCells[selectedTableIndex].first.rowIndex]
                    : 50.0,
                minValue: 1,
                maxValue: selectHeightD + 30,
                conditionFlag: "table",
                onChanged: (value) {
                  if (!context.tableProvider.checkSelectCell()) return;
                  context.tableProvider.adjustSelectedRowHeight(value);
                },
                onChangeEnd: (value) => context.tableProvider.saveCurrentTableState(),
              ),

              /// COLUMN WIDTH LENGTH
              LabelSlider(
                titleText: AppLocalizations.of(context)!.columnWidth,
                initialValue: tablesColumnWidths.isNotEmpty &&
                        tablesColumnWidths[selectedTableIndex].isNotEmpty &&
                        tablesSelectedCells[selectedTableIndex].isNotEmpty
                    ? tablesColumnWidths[selectedTableIndex][tablesSelectedCells[selectedTableIndex].first.colIndex]
                    : 100.0,
                minValue: 1,
                maxValue: selectWidthD + 30,
                conditionFlag: "table",
                onChanged: (value) {
                  if (!context.tableProvider.checkSelectCell()) return;
                  context.tableProvider.adjustSelectedColumnWidth(value);
                },
                onChangeEnd: (value) => context.tableProvider.saveCurrentTableState(),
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
