import 'package:get/get.dart';
import '../../../../../common_function/function/font_load.dart';
import '../../../../../common_function/function/font_load.dart';
import '../../../../../data_layer/local/model/font_family_model.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../view/dashboard/widgets/table_widget.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../utility/constants/global_variable.dart';

class TableProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  bool barcodeTextStyle = false;

  void setShowTableWidget(bool flag) {
    showTableWidget = flag;
    showTableContainerFlag = flag;
    barcodeTextStyle = false;
    generateTable();
    notifyListeners();
  }

  void setBarcodeTextStyle(bool flag) {
    barcodeTextStyle = flag;
    notifyListeners();
  }

  void generateTable() {
    commonModel.generateBorderOff('table', true);
    tableCodes.add('Table');
    tableOffsets.add(Offset(0, (tableCodes.length * 5).toDouble()));
    _initializeCells();
    tableLineWidth.add(0.2);
    tablesColumnWidths.add([100.0, 100.0]);
    tablesRowHeights.add([50.0, 50.0]);
    tablesSelectedCells.add([]);
    selectedTableIndex = tableCodes.length - 1;
    rowCount.add(2);
    columnCount.add(2);
    for (var tableCells in tablesCells) {
      for (var cell in tableCells) {
        cell.isTapped = false;
        cell.isLongPressed = false;
      }
    }
    tableTextFocusNodes.add(FocusNode());
    textController.add(TextEditingController());
    tableBorderStyle.add(false);
    notifyListeners();
  }

  void _initializeCells() async {
    final double defaultFontSize = selectPrinter == "SDot" ? 15 : 6;
    final fontKey = await LocalData.getLocalData<String>("FontFamily");
    List<GridCell> cells = List.generate(2, (rowIndex) {
      return List.generate(2, (colIndex) {
        return GridCell(
            text: '',
            rowIndex: rowIndex,
            colIndex: colIndex,
            alignment: Alignment.center,
            textAlign: TextAlign.center,
            isBold: false,
            isItalic: false,
            isUnderline: false,
            fontSize: defaultFontSize,
            fontFamily: fontKey ?? "SIMSUN");
      });
    }).expand((cellList) => cellList).toList();
    tablesCells.add(cells);
    notifyListeners();
  }

  void onCellTap(int rowIndex, int colIndex, int i) {
    commonModel.showBorderContainerFlag('table', true, i);

    for (int j = 0; j < tablesCells.length; j++) {
      if (j != i) {
        for (var cell in tablesCells[j]) {
          cell.isTapped = false;
          cell.isLongPressed = false;
        }
        tablesSelectedCells[j].clear();
      }
    }

    // Clear long-pressed states for the current table
    for (var cell in tablesCells[i]) {
      cell.isLongPressed = false;
    }
    tablesSelectedCells[i].clear();

    // Handle the current tap
    for (var cell in tablesCells[i]) {
      cell.isTapped = false;
    }

    var tappedCell = tablesCells[i].firstWhere((cell) => cell.rowIndex == rowIndex && cell.colIndex == colIndex);
    tappedCell.isTapped = true;

    inputText = tappedCell.text;
    textController[i].text = inputText;

    tablesSelectedCells[i] = [tappedCell];
    selectedTextIndex = i;

    // Save the selected cell's position
    selectedRowIndex = rowIndex;
    selectedColIndex = colIndex;

    tableTextFocusNodes[i].requestFocus();

    notifyListeners();
  }

  void onCellLongPress(int rowIndex, int colIndex, int i) {
    if (selectedTextIndex != i) {
      for (var cell in tablesCells[selectedTableIndex]) {
        cell.isTapped = false;
        cell.isLongPressed = false;
      }
      tablesSelectedCells[selectedTableIndex].clear();
    }

    // Clear tap states for the current table
    for (var cell in tablesCells[i]) {
      cell.isTapped = false;
    }

    var longPressedCell = tablesCells[i].firstWhere((cell) => cell.rowIndex == rowIndex && cell.colIndex == colIndex);

    if (tablesSelectedCells[i].isNotEmpty) {
      var firstCell = tablesSelectedCells[i].first;
      int minRowIndex = firstCell.rowIndex < rowIndex ? firstCell.rowIndex : rowIndex;
      int maxRowIndex = firstCell.rowIndex > rowIndex ? firstCell.rowIndex : rowIndex;
      int minColIndex = firstCell.colIndex < colIndex ? firstCell.colIndex : colIndex;
      int maxColIndex = firstCell.colIndex > colIndex ? firstCell.colIndex : colIndex;

      for (var cell in tablesCells[i]) {
        cell.isLongPressed = false;
      }

      tablesSelectedCells[i].clear();

      for (var cell in tablesCells[i]) {
        if (cell.rowIndex >= minRowIndex &&
            cell.rowIndex <= maxRowIndex &&
            cell.colIndex >= minColIndex &&
            cell.colIndex <= maxColIndex) {
          cell.isLongPressed = true;
          tablesSelectedCells[i].add(cell);
        }
      }
    } else {
      longPressedCell.isLongPressed = !longPressedCell.isLongPressed;
      if (longPressedCell.isLongPressed) {
        tablesSelectedCells[i].add(longPressedCell);
      } else {
        tablesSelectedCells[i].remove(longPressedCell);
      }
    }

    selectedTextIndex = i;
    notifyListeners();
  }

  void addRow() {
    final double defaultFontSize = selectPrinter == "SDot" ? 15 : 6;
    if (tablesCells.isNotEmpty) {
      int tableIndex = selectedTableIndex;
      var cells = tablesCells[tableIndex];
      int currentRowCount = tablesRowHeights[tableIndex].length;
      int columnLength = tablesColumnWidths[tableIndex].length;

      for (int colIndex = 0; colIndex < columnLength; colIndex++) {
        cells.add(GridCell(
          text: '',
          rowIndex: currentRowCount,
          colIndex: colIndex,
          fontSize: defaultFontSize,
        ));
      }

      tablesRowHeights[tableIndex].add(50.0);
      rowCount[tableIndex] = tablesRowHeights[tableIndex].length;
    }
    notifyListeners();
  }

  void addColumn() {
    final double defaultFontSize = selectPrinter == "SDot" ? 15 : 6;
    if (tablesCells.isNotEmpty) {
      int tableIndex = selectedTableIndex;
      var cells = tablesCells[tableIndex];
      int currentColumnCount = tablesColumnWidths[tableIndex].length;
      int rowLength = tablesRowHeights[tableIndex].length;

      for (int rowIndex = 0; rowIndex < rowLength; rowIndex++) {
        cells.add(GridCell(
          text: '',
          rowIndex: rowIndex,
          colIndex: currentColumnCount,
          fontSize: defaultFontSize,
        ));
      }

      tablesColumnWidths[tableIndex].add(100.0);
      columnCount[tableIndex] = tablesColumnWidths[tableIndex].length;
    }
    notifyListeners();
  }

  void deleteRow() {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty && rowCount[selectedTableIndex] > 1) {
      int selectedRowIndex = tablesSelectedCells[selectedTableIndex].first.rowIndex;

      for (var cell in tablesCells[selectedTableIndex]) {
        if (cell.rowIndex < selectedRowIndex && cell.rowIndex + cell.rowSpan > selectedRowIndex) {
          cell.rowSpan -= 1;
        }
      }

      tablesCells[selectedTableIndex].removeWhere((cell) => cell.rowIndex == selectedRowIndex);

      for (var cell in tablesCells[selectedTableIndex]) {
        if (cell.rowIndex > selectedRowIndex) {
          cell.rowIndex -= 1;
        }
      }

      tablesRowHeights[selectedTableIndex].removeAt(selectedRowIndex);
      tablesSelectedCells[selectedTableIndex].clear();
      rowCount[selectedTableIndex] = tablesRowHeights[selectedTableIndex].length;
    }
    notifyListeners();
  }

  void deleteColumn() {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty && columnCount[selectedTableIndex] > 1) {
      int selectedColIndex = tablesSelectedCells[selectedTableIndex].first.colIndex;

      for (var cell in tablesCells[selectedTableIndex]) {
        if (cell.colIndex < selectedColIndex && cell.colIndex + cell.colSpan > selectedColIndex) {
          cell.colSpan -= 1;
        }
      }

      tablesCells[selectedTableIndex].removeWhere((cell) => cell.colIndex == selectedColIndex);

      for (var cell in tablesCells[selectedTableIndex]) {
        if (cell.colIndex > selectedColIndex) {
          cell.colIndex -= 1;
        }
      }

      tablesColumnWidths[selectedTableIndex].removeAt(selectedColIndex);
      tablesSelectedCells[selectedTableIndex].clear();
      columnCount[selectedTableIndex] = tablesColumnWidths[selectedTableIndex].length;
    }
    notifyListeners();
  }

  void deleteTable(int tableIndex) {
    if (tableIndex >= 0 && tableIndex < tableCodes.length) {
      commonModel.clearAllContainerBorder();

      tableCodes.removeAt(tableIndex);
      tableOffsets.removeAt(tableIndex);
      tableLineWidth.removeAt(tableIndex);

      if (tableIndex < tablesCells.length) {
        tablesCells.removeAt(tableIndex);
      }

      if (tableIndex < tablesSelectedCells.length) {
        tablesSelectedCells.removeAt(tableIndex);
      }

      if (tableIndex < tablesColumnWidths.length) {
        tablesColumnWidths.removeAt(tableIndex);
      }

      if (tableIndex < tablesRowHeights.length) {
        tablesRowHeights.removeAt(tableIndex);
      }

      if (tableIndex < tableTextFocusNodes.length) {
        tableTextFocusNodes.removeAt(tableIndex);
      }

      if (tableIndex < textController.length) {
        textController.removeAt(tableIndex);
      }

      if (tableIndex < rowCount.length) {
        rowCount.removeAt(tableIndex);
      }

      if (tableIndex < columnCount.length) {
        columnCount.removeAt(tableIndex);
      }

      // Adjust selectedTableCodeIndex
      if (tableCodes.isEmpty) {
        selectedTableIndex = -1;
      } else if (tableIndex <= selectedTableIndex) {
        selectedTableIndex = (selectedTableIndex - 1).clamp(0, tableCodes.length - 1);
      }

      if (tableIndex < tableBorderStyle.length) {
        tableBorderStyle.removeAt(tableIndex);
      }
    }
    notifyListeners();
  }

  void handleResizeGesture(DragUpdateDetails details, int tableIndex) {
    double minTableWidth = 10;
    double minTableHeight = 10;

    if (selectedTextIndex == tableIndex) {
      final colCount = tablesColumnWidths[tableIndex].length;
      final rowCount = tablesRowHeights[tableIndex].length;

      final dx = details.delta.dx / colCount;
      final dy = details.delta.dy / rowCount;

      for (int i = 0; i < colCount; i++) {
        final newWidth = tablesColumnWidths[tableIndex][i] + dx;
        tablesColumnWidths[tableIndex][i] = (newWidth >= minTableWidth ? newWidth : minTableWidth);
      }

      for (int i = 0; i < rowCount; i++) {
        final newHeight = tablesRowHeights[tableIndex][i] + dy;
        tablesRowHeights[tableIndex][i] = (newHeight >= minTableHeight ? newHeight : minTableHeight);
      }

      notifyListeners();
    }
  }

  /// Table Style Section
  void tableWidth(double value) {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty) {
      tableLineWidth[selectedTableIndex] = value;
    }
    notifyListeners();
  }

  void adjustSelectedRowHeight(double newHeight) {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty) {
      for (var cell in tablesSelectedCells[selectedTableIndex]) {
        tablesRowHeights[selectedTableIndex][cell.rowIndex] = newHeight;
      }
    }
    notifyListeners();
  }

  void adjustSelectedColumnWidth(double newWidth) {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty) {
      for (var cell in tablesSelectedCells[selectedTableIndex]) {
        tablesColumnWidths[selectedTableIndex][cell.colIndex] = newWidth;
      }
    }
    notifyListeners();
  }

  void updateSelectedCellText(String value) {
    if (tablesSelectedCells[selectedTableIndex].isNotEmpty) {
      inputText = value;
      for (var cell in tablesSelectedCells[selectedTableIndex]) {
        cell.text = inputText;
      }
    }
    notifyListeners();
  }

  void combineCells() {
    if (tablesSelectedCells[selectedTableIndex].length > 1) {
      // Sort the selected cells by row and column index
      tablesSelectedCells[selectedTableIndex].sort((a, b) {
        if (a.rowIndex != b.rowIndex) {
          return a.rowIndex.compareTo(b.rowIndex);
        } else {
          return a.colIndex.compareTo(b.colIndex);
        }
      });

      var topLeftCell = tablesSelectedCells[selectedTableIndex].first;

      // Calculate the full extent of the merge area considering current spans
      int minRowIndex = topLeftCell.rowIndex;
      int maxRowIndex = topLeftCell.rowIndex + topLeftCell.rowSpan - 1;
      int minColIndex = topLeftCell.colIndex;
      int maxColIndex = topLeftCell.colIndex + topLeftCell.colSpan - 1;

      for (var cell in tablesSelectedCells[selectedTableIndex]) {
        minRowIndex = minRowIndex < cell.rowIndex ? minRowIndex : cell.rowIndex;
        maxRowIndex = maxRowIndex > (cell.rowIndex + cell.rowSpan - 1) ? maxRowIndex : (cell.rowIndex + cell.rowSpan - 1);
        minColIndex = minColIndex < cell.colIndex ? minColIndex : cell.colIndex;
        maxColIndex = maxColIndex > (cell.colIndex + cell.colSpan - 1) ? maxColIndex : (cell.colIndex + cell.colSpan - 1);
      }

      // Set the new span for the top-left cell
      topLeftCell.rowSpan = (maxRowIndex - minRowIndex + 1);
      topLeftCell.colSpan = (maxColIndex - minColIndex + 1);

      // Remove the other cells that were merged into the topLeftCell
      tablesCells[selectedTableIndex].removeWhere((cell) {
        return cell != topLeftCell &&
            cell.rowIndex >= minRowIndex &&
            cell.rowIndex <= maxRowIndex &&
            cell.colIndex >= minColIndex &&
            cell.colIndex <= maxColIndex;
      });

      // Clear all selections after combining cells
      for (var cell in tablesCells[selectedTableIndex]) {
        cell.isTapped = false;
        cell.isLongPressed = false;
      }
      tablesSelectedCells[selectedTableIndex].clear();
    }
    notifyListeners();
  }

  void splitCells() {
    if (tablesSelectedCells[selectedTableIndex].length == 1) {
      var cell = tablesSelectedCells[selectedTableIndex].first;
      List<GridCell> newCells = [];

      // Split horizontally if the cell spans multiple columns
      for (int i = 0; i < cell.colSpan; i++) {
        newCells.add(
          GridCell(
            text: '',
            rowIndex: cell.rowIndex,
            colIndex: cell.colIndex + i,
          ),
        );
      }

      // Split vertically if the cell spans multiple rows
      for (int j = 1; j < cell.rowSpan; j++) {
        for (int i = 0; i < cell.colSpan; i++) {
          newCells.add(
            GridCell(
              text: '',
              rowIndex: cell.rowIndex + j,
              colIndex: cell.colIndex + i,
            ),
          );
        }
      }

      // Add new cells and remove the combined cell
      tablesCells[selectedTableIndex].remove(cell);
      tablesCells[selectedTableIndex].addAll(newCells);

      // Clear all selections after splitting
      tablesSelectedCells[selectedTableIndex].clear();
    }
    notifyListeners();
  }

  GridCell? getSelectedCell() {
    return tablesCells[selectedTableIndex].firstWhereOrNull(
      (cell) => cell.rowIndex == selectedRowIndex && cell.colIndex == selectedColIndex,
    );
  }

  /// Table Font Style section
  void tableToggleBold(bool isBold) {
    final selectedCells = tablesSelectedCells[selectedTableIndex];
    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) cell.isBold = isBold;
    } else {
      for (var cell in selectedCells) {
        cell.isBold = isBold;
      }
    }
    notifyListeners();
  }

  void tableToggleItalic(bool isItalic) {
    final selectedCells = tablesSelectedCells[selectedTableIndex];
    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) cell.isItalic = isItalic;
    } else {
      for (var cell in selectedCells) {
        cell.isItalic = isItalic;
      }
    }
    notifyListeners();
  }

  void tableToggleUnderline(bool isUnderline) {
    final selectedCells = tablesSelectedCells[selectedTableIndex];
    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) cell.isUnderline = isUnderline;
    } else {
      for (var cell in selectedCells) {
        cell.isUnderline = isUnderline;
      }
    }
    notifyListeners();
  }

  void changeAlignment(Alignment alignment, {TextAlign newTextAlign = TextAlign.center}) {
    final selectedCells = tablesSelectedCells[selectedTableIndex];
    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) {
        cell.alignment = alignment;
        cell.textAlign = newTextAlign;
      }
    } else {
      for (var cell in selectedCells) {
        cell.alignment = alignment;
        cell.textAlign = newTextAlign;
      }
    }
    notifyListeners();
  }

  void updateFontSize(double newSize) {
    final selectedCells = tablesSelectedCells[selectedTableIndex];
    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) cell.fontSize = newSize;
    } else {
      for (var cell in selectedCells) {
        cell.fontSize = newSize;
      }
    }
    notifyListeners();
  }

  void updateFontFamily(BuildContext context, String newFont) async {
    final selectedCells = tablesSelectedCells[selectedTableIndex];

    final selected = allFonts.firstWhere(
      (f) => f.name == newFont,
      orElse: () {
        debugPrint('Font not found: $newFont');
        return FontData(name: '', ext: '');
      },
    );
    if (selected.name.isEmpty || selected.ext.isEmpty) return;
    await loadFontFromJson(selected);

    if (selectedCells.isEmpty) {
      var cell = getSelectedCell();
      if (cell != null) cell.fontFamily = newFont;
    } else {
      for (var cell in selectedCells) {
        cell.fontFamily = newFont;
      }
    }

    notifyListeners();
  }

  void setIsDottedLineUpdateFlag(bool flag) {
    tableBorderStyle[selectedTableIndex] = flag;
    notifyListeners();
  }
}
