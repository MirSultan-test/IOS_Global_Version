import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:dotted_line/dotted_line.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class TableWidgetClass extends StatelessWidget {
  const TableWidgetClass({super.key, required this.tableIndex});
  final int tableIndex;

  @override
  Widget build(BuildContext context) {
    if (tableIndex < 0 || tableIndex >= tablesCells.length || tablesCells[tableIndex].isEmpty) {
      return const SizedBox();
    }

    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices
            .contains(tableIndex + textCodeOffsets.length + barCodeOffsets.length + qrCodeOffsets.length)
        : selectedTableIndex == tableIndex && tableBorder;

    return RotatedBox(
      quarterTurns: (tableIndex < tableContainerRotations.length) ? tableContainerRotations[tableIndex].toInt() : 0,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2)),
            child: CustomGridTable(
              columnCount: tablesColumnWidths[tableIndex].length,
              cells: tablesCells[tableIndex],
              columnWidths: tablesColumnWidths[tableIndex],
              rowHeights: tablesRowHeights[tableIndex],
              onCellTap: context.tableProvider.onCellTap,
              onCellLongPress: context.tableProvider.onCellLongPress,
              index: tableIndex,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                if (isTableLock[tableIndex]) return;
                context.tableProvider.handleResizeGesture(details, tableIndex);
              },
              onPanEnd: (_) => context.tableProvider.saveCurrentTableState(),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedTableIndex == tableIndex && tableBorder),
                  child: isTableLock[tableIndex]
                      ? SvgPicture.asset(DIcons.lockWidget, width: 20, height: 20)
                      : Image.asset(DImages.widgetZoomIcon, width: 24, height: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomGridTable extends StatelessWidget {
  final int index;
  final int columnCount;
  final List<GridCell> cells;
  final List<double> rowHeights;
  final List<double> columnWidths;
  final Function(int, int, int) onCellTap;
  final Function(int, int, int) onCellLongPress;

  const CustomGridTable({
    required this.index,
    required this.cells,
    required this.columnCount,
    required this.columnWidths,
    required this.rowHeights,
    required this.onCellTap,
    required this.onCellLongPress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty || rowHeights.isEmpty || columnWidths.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      width: columnWidths.reduce((a, b) => a + b),
      height: rowHeights.reduce((a, b) => a + b),
      child: Stack(
        children: _buildCells(context),
      ),
    );
  }

  List<Widget> _buildCells(BuildContext context) {
    List<Widget> gridChildren = [];

    for (GridCell cell in cells) {
      double left = columnWidths.sublist(0, cell.colIndex).fold(0, (sum, width) => sum + width);
      double top = rowHeights.sublist(0, cell.rowIndex).fold(0, (sum, height) => sum + height);

      double width = columnWidths.sublist(cell.colIndex, cell.colIndex + cell.colSpan).fold(0, (sum, w) => sum + w);
      double height = rowHeights.sublist(cell.rowIndex, cell.rowIndex + cell.rowSpan).fold(0, (sum, h) => sum + h);

      final isLastRow = (cell.rowIndex + cell.rowSpan) == rowHeights.length;
      final isLastCol = (cell.colIndex + cell.colSpan) == columnWidths.length;
      final lineWidth = tableLineWidth[index];

      gridChildren.add(
        Positioned(
          left: left,
          top: top,
          width: width,
          height: height,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              final globalIndex = textCodeOffsets.length + barCodeOffsets.length + qrCodeOffsets.length + index;
              if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
                context.commonProvider.showBorderContainerFlag('table', true, globalIndex);
              } else {
                selectedRowIndex = cell.rowIndex;
                selectedColIndex = cell.colIndex;
                onCellTap(cell.rowIndex, cell.colIndex, index);
              }
            },
            onDoubleTap: () {
              if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
              if (!context.tableProvider.checkSelectCell()) return;
              if (cell.rowIndex == selectedRowIndex && cell.colIndex == selectedColIndex) {
                inputFieldDialog(
                  context: context,
                  inputControllers: textController,
                  selectIndex: selectedTableIndex,
                  listCodes: List.generate(20, (_) => context.tableProvider.getSelectedCell()!.text),
                  onChanged: (value) {
                    context.tableProvider.updateSelectedCellText(value);
                  },
                );
              }
            },
            onLongPress: () => onCellLongPress(cell.rowIndex, cell.colIndex, index),
            child: Stack(
              children: [
                if (tableBorderStyle[index]) ...[
                  // Dotted Borders (conditionally drawn)
                  if (true) _dottedTop(lineWidth),
                  if (true) _dottedLeft(lineWidth),
                  if (isLastRow) _dottedBottom(lineWidth),
                  if (isLastCol) _dottedRight(lineWidth),
                ] else ...[
                  // Solid Borders (conditionally drawn)
                  if (true) _solidTop(lineWidth),
                  if (true) _solidLeft(lineWidth),
                  if (isLastRow) _solidBottom(lineWidth),
                  if (isLastCol) _solidRight(lineWidth),
                ],
                Container(
                  color: selectedTableIndex == index
                      ? cell.isTapped
                          ? Colors.blue.shade50
                          : cell.isLongPressed
                              ? DColors.sInfoBackground
                              : Colors.transparent
                      : null,
                  child: Align(
                    alignment: cell.alignment,
                    child: RotatedBox(
                      quarterTurns: cell.rotation.toInt(),
                      child: Text(
                        cell.text,
                        textAlign: cell.textAlign,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: cell.isBold ? FontWeight.bold : FontWeight.normal,
                          fontStyle: cell.isItalic ? FontStyle.italic : FontStyle.normal,
                          decoration: cell.isUnderline ? TextDecoration.underline : null,
                          fontSize: cell.fontSize,
                          fontFamily: cell.fontFamily,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return gridChildren;
  }

  Widget _solidTop(double width) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: Container(height: width, color: Colors.black),
      );

  Widget _solidBottom(double width) => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(height: width, color: Colors.black),
      );

  Widget _solidLeft(double width) => Positioned(
        top: 0,
        bottom: 0,
        left: 0,
        child: Container(width: width, color: Colors.black),
      );

  Widget _solidRight(double width) => Positioned(
        top: 0,
        bottom: 0,
        right: 0,
        child: Container(width: width, color: Colors.black),
      );

  Widget _dottedTop(double width) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: DottedLine(
          direction: Axis.horizontal,
          dashLength: 4,
          dashGapLength: 2,
          lineThickness: width,
          dashColor: Colors.black,
        ),
      );

  Widget _dottedBottom(double width) => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: DottedLine(
          direction: Axis.horizontal,
          dashLength: 4,
          dashGapLength: 2,
          lineThickness: width,
          dashColor: Colors.black,
        ),
      );

  Widget _dottedLeft(double width) => Positioned(
        top: 0,
        bottom: 0,
        left: 0,
        child: RotatedBox(
          quarterTurns: 1,
          child: DottedLine(
            direction: Axis.horizontal,
            dashLength: 4,
            dashGapLength: 2,
            lineThickness: width,
            dashColor: Colors.black,
          ),
        ),
      );

  Widget _dottedRight(double width) => Positioned(
        top: 0,
        bottom: 0,
        right: 0,
        child: RotatedBox(
          quarterTurns: 1,
          child: DottedLine(
            direction: Axis.horizontal,
            dashLength: 4,
            dashGapLength: 2,
            lineThickness: width,
            dashColor: Colors.black,
          ),
        ),
      );
}

class GridCell {
  String text;
  int colSpan;
  int rowSpan;
  int rowIndex;
  int colIndex;
  bool isTapped;
  bool isLongPressed;
  Alignment alignment;
  TextAlign textAlign;
  bool isBold;
  bool isItalic;
  bool isUnderline;
  double fontSize;
  String fontFamily;
  double rotation;

  GridCell({
    required this.text,
    this.colSpan = 1,
    this.rowSpan = 1,
    required this.rowIndex,
    required this.colIndex,
    this.isTapped = false,
    this.isLongPressed = false,
    this.alignment = Alignment.center,
    this.textAlign = TextAlign.center,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderline = false,
    this.fontSize = 6,
    this.fontFamily = "SIMSUN",
    this.rotation = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'colSpan': colSpan,
      'rowSpan': rowSpan,
      'rowIndex': rowIndex,
      'colIndex': colIndex,
      'isTapped': isTapped ? 1 : 0,
      'isLongPressed': isLongPressed ? 1 : 0,
      'alignment': _alignmentToString(alignment),
      'textAlign': _textAlignToString(textAlign),
      'isBold': isBold ? 1 : 0,
      'isItalic': isItalic ? 1 : 0,
      'isUnderline': isUnderline ? 1 : 0,
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'rotation': rotation,
    };
  }

  static GridCell fromMap(Map<String, dynamic> map) {
    return GridCell(
      text: map['text'],
      colSpan: map['colSpan'],
      rowSpan: map['rowSpan'],
      rowIndex: map['rowIndex'],
      colIndex: map['colIndex'],
      isTapped: map['isTapped'] == 1,
      isLongPressed: map['isLongPressed'] == 1,
      alignment: _parseAlignment(map['alignment']),
      textAlign: _parseTextAlign(map['textAlign']),
      isBold: map['isBold'] == 1,
      isItalic: map['isItalic'] == 1,
      isUnderline: map['isUnderline'] == 1,
      fontSize: map['fontSize'] ?? 6,
      fontFamily: map['fontFamily'] ?? "chinese_msyh",
      rotation: map['rotation'] ?? 0.0,
    );
  }

  static String _alignmentToString(Alignment alignment) {
    if (alignment == Alignment.centerLeft) return 'centerLeft';
    if (alignment == Alignment.centerRight) return 'centerRight';
    if (alignment == Alignment.topLeft) return 'topLeft';
    if (alignment == Alignment.topCenter) return 'topCenter';
    if (alignment == Alignment.topRight) return 'topRight';
    if (alignment == Alignment.bottomLeft) return 'bottomLeft';
    if (alignment == Alignment.bottomCenter) return 'bottomCenter';
    if (alignment == Alignment.bottomRight) return 'bottomRight';
    return 'center';
  }

  static Alignment _parseAlignment(String alignmentStr) {
    switch (alignmentStr) {
      case 'centerLeft':
        return Alignment.centerLeft;
      case 'centerRight':
        return Alignment.centerRight;
      case 'topLeft':
        return Alignment.topLeft;
      case 'topCenter':
        return Alignment.topCenter;
      case 'topRight':
        return Alignment.topRight;
      case 'bottomLeft':
        return Alignment.bottomLeft;
      case 'bottomCenter':
        return Alignment.bottomCenter;
      case 'bottomRight':
        return Alignment.bottomRight;
      default:
        return Alignment.center;
    }
  }

  static String _textAlignToString(TextAlign textAlign) {
    switch (textAlign) {
      case TextAlign.left:
        return 'left';
      case TextAlign.right:
        return 'right';
      case TextAlign.justify:
        return 'justify';
      case TextAlign.start:
        return 'start';
      case TextAlign.end:
        return 'end';
      case TextAlign.center:
        return 'center';
    }
  }

  static TextAlign _parseTextAlign(String textAlignStr) {
    switch (textAlignStr) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      case 'justify':
        return TextAlign.justify;
      case 'start':
        return TextAlign.start;
      case 'end':
        return TextAlign.end;
      default:
        return TextAlign.center;
    }
  }

  // use for isolated
  GridCell copyWith({
    String? text,
    int? colSpan,
    int? rowSpan,
    int? rowIndex,
    int? colIndex,
    bool? isTapped,
    bool? isLongPressed,
    Alignment? alignment,
    TextAlign? textAlign,
    bool? isBold,
    bool? isItalic,
    bool? isUnderline,
    double? fontSize,
    String? fontFamily,
    double? rotation,
  }) {
    return GridCell(
      text: text ?? this.text,
      colSpan: colSpan ?? this.colSpan,
      rowSpan: rowSpan ?? this.rowSpan,
      rowIndex: rowIndex ?? this.rowIndex,
      colIndex: colIndex ?? this.colIndex,
      isTapped: isTapped ?? this.isTapped,
      isLongPressed: isLongPressed ?? this.isLongPressed,
      alignment: alignment ?? this.alignment,
      textAlign: textAlign ?? this.textAlign,
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      isUnderline: isUnderline ?? this.isUnderline,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      rotation: rotation ?? this.rotation,
    );
  }

  static GridCell fromJson(Map<String, dynamic> json) => fromMap(json);
  Map<String, dynamic> toJson() => toMap();

  factory GridCell.defaultCell() {
    return GridCell(
      text: '',
      colSpan: 1,
      rowSpan: 1,
      rowIndex: 0,
      colIndex: 0,
      isTapped: false,
      isLongPressed: false,
      alignment: Alignment.center,
      textAlign: TextAlign.center,
      isBold: false,
      isItalic: false,
      isUnderline: false,
      fontSize: 14.0,
      fontFamily: '',
      rotation: 0.0,
    );
  }
}
