import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'label_inputfield_dialog.dart';
import '../../../../utility/constants/icon_string.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import '../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_menu_button.dart';

class LabelPrimaryMenu extends StatelessWidget {
  final List<Widget>? rowHeaderList;
  final List<Widget> menu;
  final List<Widget>? bottomMenu;
  final ScrollPhysics scrollPhysics;
  final double verticalPadding;
  final bool thumbAlwaysVisible;

  const LabelPrimaryMenu({
    super.key,
    this.rowHeaderList,
    required this.menu,
    this.bottomMenu,
    this.verticalPadding = 0.0,
    this.scrollPhysics = const AlwaysScrollableScrollPhysics(),
    this.thumbAlwaysVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    final selectedCell = context.tableProvider.getSelectedCell();
    final bool isAnyWidgetSelected = (isMultiSelectEnabled && selectedWidgetIndices.isNotEmpty) ||
        (selectedTextIndex != -1 && textBorder == true) ||
        (selectedBarCodeIndex != -1 && barcodeBorder == true) ||
        (selectedQRCodeIndex != -1 && qrcodeBorder == true) ||
        (selectedImageIndex != -1 && imageBorder == true) ||
        (selectedTableIndex != -1 && tableBorder == true) ||
        (selectedEmojiIndex != -1 && emojiBorder == true) ||
        (selectedShapeIndex != -1 && shapeBorder == true) ||
        (selectedLineIndex != -1 && lineBorder == true);
    return Column(
      children: [
        /// Header section
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            height: 68.h,
            decoration: BoxDecoration(
                color: DColors.sInfoBackground,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      // Template Button
                      LabelMenuButton(
                          svgPath: DIcons.dashboard,
                          title: AppLocalizations.of(context)!.template,
                          onPressed: () => context.commonProvider.clearAllBorder()),
                      SizedBox(width: 4.w),

                      // Divider
                      Container(width: 4, color: DColors.grey),
                      SizedBox(width: 4.w),

                      // Row Header List
                      Expanded(
                        child: rowHeaderList != null && rowHeaderList!.isNotEmpty
                            ? Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: rowHeaderList!)
                            : showBackgroundImageContainerFlag || showLocalBackgroundImageContainerFlag
                                ? SizedBox.shrink()
                                : HorizontalScrollWithHint(
                                    children: [
                                      // Table Cell Input Field
                                      if (tableBorder == true) ...[
                                        InkWell(
                                          onTap: () {
                                            if (context.tableProvider.getSelectedCell()!.rowIndex == selectedRowIndex &&
                                                context.tableProvider.getSelectedCell()!.colIndex == selectedColIndex) {
                                              inputFieldDialog(
                                                context: context,
                                                inputControllers: textController,
                                                selectIndex: selectedTableIndex,
                                                listCodes: List.generate(
                                                    20, (index) => context.tableProvider.getSelectedCell()!.text),
                                                onChanged: (value) {
                                                  context.tableProvider.updateSelectedCellText(value);
                                                },
                                              );
                                            }
                                          },
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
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
                                              Text(AppLocalizations.of(context)!.writeContainerTextHere,
                                                  style: Theme.of(context).textTheme.labelSmall)
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Multi-Select Button
                                      LabelMenuButton(
                                        svgPath: isMultiSelectEnabled ? DIcons.selectWidget : DIcons.unSelectWidget,
                                        title: !isMultiSelectEnabled
                                            ? AppLocalizations.of(context)!.select
                                            : AppLocalizations.of(context)!.unSelect,
                                        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                                        onPressed: () => context.multipleWidgetProvider.multiSelectWidget(),
                                      ),

                                      // Lock/Unlock Button
                                      LabelMenuButton(
                                        svgPath: context.commonProvider.getIcon(),
                                        colorFilter: isAnyWidgetSelected
                                            ? null
                                            : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                        title: context.commonProvider.getTitle(context),
                                        onPressed: isAnyWidgetSelected
                                            ? () {
                                                try {
                                                  if (isMultiSelectEnabled && selectedWidgetIndices.isNotEmpty) {
                                                    context.multipleWidgetProvider.multiSelectWidgetLockToggle();
                                                    return;
                                                  }

                                                  /// Text lock toggle
                                                  if (selectedTextIndex != -1 && textBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedTextIndex,
                                                      lockList: isTextLock,
                                                      saveCurrentWidgetState:
                                                          context.tableProvider.saveCurrentTableState,
                                                    );
                                                    return;
                                                  }

                                                  /// Barcode lock toggle
                                                  if (selectedBarCodeIndex != -1 && barcodeBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedBarCodeIndex,
                                                      lockList: isBarcodeLock,
                                                      saveCurrentWidgetState:
                                                          context.barcodeProvider.saveCurrentBarcodeState,
                                                    );
                                                    return;
                                                  }

                                                  /// QR code lock toggle
                                                  if (selectedQRCodeIndex != -1 && qrcodeBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedQRCodeIndex,
                                                      lockList: isQrcodeLock,
                                                      saveCurrentWidgetState:
                                                          context.qrCodeProvider.saveCurrentQrcodeState,
                                                    );
                                                    return;
                                                  }

                                                  /// Table lock toggle
                                                  if (selectedTableIndex != -1 && tableBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedTableIndex,
                                                      lockList: isTableLock,
                                                      saveCurrentWidgetState:
                                                          context.tableProvider.saveCurrentTableState,
                                                    );
                                                    return;
                                                  }

                                                  /// Image lock toggle
                                                  if (selectedImageIndex != -1 && imageBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedImageIndex,
                                                      lockList: isImageLock,
                                                      saveCurrentWidgetState:
                                                          context.imageTakeProvider.saveCurrentImageState,
                                                    );
                                                    return;
                                                  }

                                                  /// Emoji lock toggle
                                                  if (selectedEmojiIndex != -1 && emojiBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedEmojiIndex,
                                                      lockList: isEmojiLock,
                                                      saveCurrentWidgetState:
                                                          context.emojiProvider.saveCurrentEmojiState,
                                                    );
                                                    return;
                                                  }

                                                  /// Shape lock toggle
                                                  if (selectedShapeIndex != -1 && shapeBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedShapeIndex,
                                                      lockList: isShapeLock,
                                                      saveCurrentWidgetState:
                                                          context.shapeProvider.saveCurrentShapeState,
                                                    );
                                                    return;
                                                  }

                                                  /// Line lock toggle
                                                  if (selectedLineIndex != -1 && lineBorder == true) {
                                                    context.commonProvider.widgetLockToggle(
                                                      index: selectedLineIndex,
                                                      lockList: isLineLock,
                                                      saveCurrentWidgetState:
                                                          context.lineProvider.saveCurrentLineWidgetState,
                                                    );
                                                    return;
                                                  }
                                                } catch (e) {
                                                  debugPrint("❌ Error toggling widget lock: $e");
                                                }
                                              }
                                            : null,
                                      ),

                                      // Undo Button
                                      Consumer<GlobalUndoRedoManager>(
                                        builder: (context, undoRedo, _) {
                                          return isMultiSelectEnabled
                                              ? SizedBox.shrink()
                                              : LabelMenuButton(
                                                  svgPath: DIcons.undo,
                                                  title: AppLocalizations.of(context)!.undo,
                                                  colorFilter: undoRedo.canUndo
                                                      ? null
                                                      : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                                  onPressed: undoRedo.canUndo
                                                      ? () {
                                                          if (context.mounted) undoRedo.undo();
                                                        }
                                                      : null,
                                                );
                                        },
                                      ),

                                      // Redo Button
                                      Consumer<GlobalUndoRedoManager>(
                                        builder: (context, undoRedo, _) {
                                          return isMultiSelectEnabled
                                              ? SizedBox.shrink()
                                              : LabelMenuButton(
                                                  svgPath: DIcons.redo,
                                                  title: AppLocalizations.of(context)!.redo,
                                                  colorFilter: undoRedo.canRedo
                                                      ? null
                                                      : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                                  onPressed: undoRedo.canRedo ? () => undoRedo.redo() : null,
                                                );
                                        },
                                      ),

                                      // duplicate Button
                                      LabelMenuButton(
                                        svgPath: DIcons.duplicate,
                                        colorFilter: isAnyWidgetSelected
                                            ? null
                                            : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                        title: AppLocalizations.of(context)!.duplicate,
                                        onPressed: isAnyWidgetSelected
                                            ? () => context.copyPasteProvider.duplicateWidget(context)
                                            : null,
                                      ),

                                      // Rotate Button
                                      isMultiSelectEnabled || qrcodeBorder || shapeBorder
                                          ? SizedBox.shrink()
                                          : LabelMenuButton(
                                              svgPath: DIcons.rotated,
                                              colorFilter: isAnyWidgetSelected
                                                  ? null
                                                  : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                              title: AppLocalizations.of(context)!.rotate,
                                              onPressed: isAnyWidgetSelected
                                                  ? () {
                                                      if (selectedTextIndex != -1 && textBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: textContainerRotations,
                                                            selectedIndex: selectedTextIndex,
                                                            saveCurrentWidgetState:
                                                                context.textEditingProvider.saveCurrentTextWidgetState);
                                                        return;
                                                      }

                                                      if (selectedTextIndex != -1 && barcodeBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: barCodesContainerRotations,
                                                            selectedIndex: selectedBarCodeIndex,
                                                            saveCurrentWidgetState:
                                                                context.barcodeProvider.saveCurrentBarcodeState);
                                                        return;
                                                      }

                                                      if (selectedTextIndex != -1 && tableBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: tableContainerRotations,
                                                            selectedIndex: selectedTableIndex,
                                                            saveCurrentWidgetState:
                                                                context.tableProvider.saveCurrentTableState);
                                                        return;
                                                      }

                                                      if (selectedImageIndex != -1 && imageBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: imageCodesContainerRotations,
                                                            selectedIndex: selectedImageIndex,
                                                            saveCurrentWidgetState:
                                                                context.imageTakeProvider.saveCurrentImageState);
                                                        return;
                                                      }

                                                      if (selectedEmojiIndex != -1 && emojiBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: emojiCodesContainerRotations,
                                                            selectedIndex: selectedEmojiIndex,
                                                            saveCurrentWidgetState:
                                                                context.emojiProvider.saveCurrentEmojiState);
                                                        return;
                                                      }

                                                      if (selectedLineIndex != -1 && lineBorder == true) {
                                                        context.commonProvider.rotateFunction(
                                                            rotations: lineCodesContainerRotations,
                                                            selectedIndex: selectedLineIndex,
                                                            saveCurrentWidgetState:
                                                                context.lineProvider.saveCurrentLineWidgetState);
                                                        return;
                                                      }
                                                    }
                                                  : null,
                                            ),

                                      // Delete Button
                                      LabelMenuButton(
                                        svgPath: DIcons.delete,
                                        colorFilter: isAnyWidgetSelected
                                            ? null
                                            : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                        title: AppLocalizations.of(context)!.delete,
                                        onPressed: isAnyWidgetSelected
                                            ? () async {
                                                try {
                                                  /// Multi-select delete
                                                  if (isMultiSelectEnabled && selectedWidgetIndices.isNotEmpty) {
                                                    context.multipleWidgetProvider.multiSelectWidgetDelete();
                                                    return;
                                                  }

                                                  /// Single widget delete
                                                  if (selectedTextIndex != -1 && textBorder == true) {
                                                    context.textEditingProvider.deleteTextCode(selectedTextIndex);
                                                    return;
                                                  }

                                                  if (selectedBarCodeIndex != -1 && barcodeBorder == true) {
                                                    context.barcodeProvider.deleteBarCode(selectedBarCodeIndex);
                                                    return;
                                                  }

                                                  if (selectedQRCodeIndex != -1 && qrcodeBorder == true) {
                                                    context.qrCodeProvider.deleteQRCode(selectedQRCodeIndex);
                                                    return;
                                                  }

                                                  if (selectedImageIndex != -1 && imageBorder == true) {
                                                    context.imageTakeProvider.deleteImageCode(selectedImageIndex);
                                                    return;
                                                  }

                                                  if (selectedTableIndex != -1 && tableBorder == true) {
                                                    context.tableProvider.deleteTable(selectedTableIndex);
                                                    return;
                                                  }

                                                  if (selectedEmojiIndex != -1 && emojiBorder == true) {
                                                    context.emojiProvider.deleteEmojiItems(selectedEmojiIndex);
                                                    return;
                                                  }

                                                  if (selectedShapeIndex != -1 && shapeBorder == true) {
                                                    context.shapeProvider.deleteShapeCode(selectedShapeIndex);
                                                    return;
                                                  }

                                                  if (selectedLineIndex != -1 && lineBorder == true) {
                                                    context.lineProvider.deleteLineCode(selectedLineIndex);
                                                    return;
                                                  }

                                                  // DSnackBar.informationSnackBar(
                                                  //     title: AppLocalizations.of(context)!.deleteWidget);
                                                } catch (e) {
                                                  debugPrint("❌ Error deleting widget: $e");
                                                }
                                              }
                                            : null,
                                      ),
                                    ],
                                  ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        /// menu Button
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Scrollbar(
              thumbVisibility: thumbAlwaysVisible,
              child: SingleChildScrollView(
                physics: scrollPhysics,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: verticalPadding),
                child: Column(children: menu),
              ),
            ),
          ),
        ),

        /// Bottom Menu (Optional)
        if (bottomMenu != null && bottomMenu!.isNotEmpty)
          Container(
            height: 36.h,
            decoration:
                BoxDecoration(color: DColors.grey, border: Border(top: BorderSide(color: DColors.grey, width: 2.0))),
            child: Row(
              children: bottomMenu!,
            ),
          ),
      ],
    );
  }
}

class HorizontalScrollWithHint extends StatefulWidget {
  final List<Widget> children;
  const HorizontalScrollWithHint({super.key, required this.children});

  @override
  State<HorizontalScrollWithHint> createState() => _HorizontalScrollWithHintState();
}

class _HorizontalScrollWithHintState extends State<HorizontalScrollWithHint> {
  final ScrollController _controller = ScrollController();
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_controller.hasClients) return;

    final maxScroll = _controller.position.maxScrollExtent;
    final current = _controller.offset;

    // check if reached end
    final isAtEnd = current >= maxScroll - 5;

    if (isAtEnd != _atEnd) {
      setState(() => _atEnd = isAtEnd);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(children: widget.children),
        ),
        Positioned(
          left: 110,
          bottom: -4,
          child: Row(
            children: [
              _dot(color: _atEnd ? Colors.grey : DColors.primary),
              const SizedBox(width: 4),
              _dot(color: _atEnd ? DColors.primary : Colors.grey),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dot({required Color color}) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      );
}
