
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef ColumnSliderValueChange = void Function(double newValue);
typedef RowSliderValueChange = void Function(double newValue);

class TableWidgetClass extends StatefulWidget {
  final BuildContext context;
  final int tableIndex;
  final ColumnSliderValueChange columnSliderValueChange;
  final RowSliderValueChange rowSliderValueChange;

  const TableWidgetClass({
    super.key,
    required this.context,
    required this.tableIndex,
    required this.columnSliderValueChange,
    required this.rowSliderValueChange,
  });

  @override
  State<TableWidgetClass> createState() => _TableWidgetClassState();
}

class _TableWidgetClassState extends State<TableWidgetClass> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              color: Colors.transparent,
              border: tableBorderWidget
                  ? Border.all(
                      width: 2,
                      color: selectedTableCodeIndex == widget.tableIndex ? Colors.blue : Colors.transparent,
                    )
                  : null),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder.all(width: updateTableCellWidth[widget.tableIndex], color: Colors.black),
            columnWidths: <int, TableColumnWidth>{
              for (var colIndex = 0; colIndex < updateTableColumn[widget.tableIndex]; colIndex++)
                colIndex: FixedColumnWidth(columnWidths[widget.tableIndex][colIndex]),
            },
            children: [
              for (var rowIndex = 0; rowIndex < updateTableRow[widget.tableIndex]; rowIndex++)
                TableRow(
                  children: [
                    for (var colIndex = 0; colIndex < updateTableColumn[widget.tableIndex]; colIndex++)
                      Container(
                          height: rowHeights[widget.tableIndex][rowIndex],
                          color: tableCellColor
                                  ? (selectedRowIndex[widget.tableIndex] == rowIndex &&
                                          selectedColIndex[widget.tableIndex] == colIndex
                                      ? selectedTableCodeIndex == widget.tableIndex
                                          ? Colors.blue.shade100
                                          : Colors.transparent
                                      : null)
                                  : null,
                          child: InkWell(
                            onTap: () {
                              // Selected Table cell
                              selectedRowIndex[widget.tableIndex] = rowIndex;
                              selectedColIndex[widget.tableIndex] = colIndex;
                              tableCellColor = true;
                              tableBorderWidget = false;

                              // Update the values
                              widget.columnSliderValueChange(
                                  columnWidths[widget.tableIndex][selectedColIndex[widget.tableIndex]]);
                              widget.rowSliderValueChange(
                                  rowHeights[widget.tableIndex][selectedRowIndex[widget.tableIndex]]);
                            },
                            onDoubleTap: tableCellColor
                                ? () {
                                    selectedRowIndex[widget.tableIndex] = rowIndex;
                                    selectedColIndex[widget.tableIndex] = colIndex;
                                    tableCellColor = true;
                                    tableBorderWidget = false;
                                    _showTextInputDialog(context);
                                  }
                                : null,
                            child: Align(
                              alignment: tableTextAlignment[widget.tableIndex][rowIndex][colIndex],
                              child: Text(
                                cellTexts[widget.tableIndex][rowIndex][colIndex],
                                style: TextStyle(
                                  fontWeight: tableTextBold[widget.tableIndex][rowIndex][colIndex]
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontStyle: tableTextItalic[widget.tableIndex][rowIndex][colIndex]
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                  decoration: tableTextUnderline[widget.tableIndex][rowIndex][colIndex]
                                      ? TextDecoration.underline
                                      : null,
                                  fontSize: tableTextFontSize[widget.tableIndex][rowIndex][colIndex],
                                ),
                              ),
                            ),
                          )),
                  ],
                ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.tableIndex);
            },
            child: Visibility(
              visible: selectedTableCodeIndex == widget.tableIndex ? tableBorderWidget : false,
              child: SizedBox(
                width: 15.w,
                height: 15.h,
                child: Image.asset('assets/icons/zoom_icon.png'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleResizeGesture(DragUpdateDetails details, int tableIndex) {
    if (selectedTableCodeIndex == tableIndex) {
      setState(() {
        for (int i = 0; i < columnWidths[widget.tableIndex].length; i++) {
          final newWidth = columnWidths[widget.tableIndex][i] + details.delta.dx;
          columnWidths[widget.tableIndex][i] = (newWidth >= minTableWidth ? newWidth : minTableWidth);
        }
        for (int i = 0; i < rowHeights[widget.tableIndex].length; i++) {
          final newHeight = rowHeights[widget.tableIndex][i] + details.delta.dy;
          rowHeights[widget.tableIndex][i] = (newHeight >= minTableHeight ? newHeight : minTableHeight);
        }
      });
    }
  }

  void _showTextInputDialog(BuildContext context) {
    // Check if the indices are within the range of the lists
    if (selectedTableCodeIndex < cellTexts.length &&
        selectedRowIndex[selectedTableCodeIndex] < cellTexts[selectedTableCodeIndex].length &&
        selectedColIndex[selectedTableCodeIndex] < cellTexts[selectedTableCodeIndex][0].length) {
      String currentInputText = cellTexts[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
          [selectedColIndex[selectedTableCodeIndex]];
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextFormField(
                      initialValue: currentInputText,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      onChanged: (value) {
                        setState(() {
                          currentInputText = value;
                          cellTexts[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                              [selectedColIndex[selectedTableCodeIndex]] = currentInputText;
                        });
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
}

/*class _TableWidgetClassState extends State<TableWidgetClass> {
  List<List<int>> selectedCells = [];
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              color: Colors.transparent,
              border: tableBorderWidget
                  ? Border.all(
                      width: 2,
                      color: selectedTableCodeIndex == widget.tableIndex ? Colors.blue : Colors.transparent,
                    )
                  : null),
          child: Column(
            children: [
              ElevatedButton(
                  onPressed: () {
                    print('Dolon babu');
                    // Combine the selected cells into one
                    if (selectedCells.length > 1) {
                      final firstCell = selectedCells.first;
                      final combinedData = selectedCells
                          .map((cell) => cellTexts[widget.tableIndex][cell[0]][cell[1]])
                          .join(' ');
                      cellTexts[widget.tableIndex][firstCell[0]][firstCell[1]] = combinedData;

                      // Clear the other cells
                      selectedCells.skip(1).forEach((cell) {
                        cellTexts[widget.tableIndex][cell[0]][cell[1]] = '';
                      });

                      // Clear the selection
                      selectedCells.clear();
                      setState(() {});
                    }
                  },
                  child: const Text('Combine')),
              Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder.all(width: updateTableCellWidth[widget.tableIndex], color: Colors.black),
                columnWidths: <int, TableColumnWidth>{
                  for (var colIndex = 0; colIndex < updateTableColumn[widget.tableIndex]; colIndex++)
                    colIndex: FixedColumnWidth(columnWidths[widget.tableIndex][colIndex]),
                },
                children: [
                  for (var rowIndex = 0; rowIndex < updateTableRow[widget.tableIndex]; rowIndex++)
                    TableRow(
                      children: [
                        for (var colIndex = 0; colIndex < updateTableColumn[widget.tableIndex]; colIndex++)
                          Container(
                              height: rowHeights[widget.tableIndex][rowIndex],
                              color: selectedCells.any((cell) => cell[0] == rowIndex && cell[1] == colIndex)
                                  ? Colors.blue.shade400
                                  : tableCellColor
                                      ? (selectedRowIndex[widget.tableIndex] == rowIndex &&
                                              selectedColIndex[widget.tableIndex] == colIndex
                                          ? selectedTableCodeIndex == widget.tableIndex
                                              ? Colors.blue.shade100
                                              : Colors.transparent
                                          : null)
                                      : null,
                              child: InkWell(
                                onLongPress: () {
                                  // Toggle selection of Table cell
                                  if (selectedTableCodeIndex == widget.tableIndex) {
                                    final cell = [rowIndex, colIndex];
                                    setState(() {
                                      if (selectedCells.any((selectedCell) =>
                                          selectedCell[0] == cell[0] && selectedCell[1] == cell[1])) {
                                        print('Is Unselected table cell');
                                        selectedCells.removeWhere((selectedCell) =>
                                            selectedCell[0] == cell[0] && selectedCell[1] == cell[1]);
                                      } else {
                                        print('Is Selected table cell');
                                        selectedCells.add(cell);
                                      }
                                    });
                                  }
                                },
                                child: Align(
                                  alignment: tableTextAlignment[widget.tableIndex][rowIndex][colIndex],
                                  child: Text(
                                    cellTexts[widget.tableIndex][rowIndex][colIndex],
                                    style: TextStyle(
                                      fontWeight: tableTextBold[widget.tableIndex][rowIndex][colIndex]
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontStyle: tableTextItalic[widget.tableIndex][rowIndex][colIndex]
                                          ? FontStyle.italic
                                          : FontStyle.normal,
                                      decoration: tableTextUnderline[widget.tableIndex][rowIndex][colIndex]
                                          ? TextDecoration.underline
                                          : null,
                                      fontSize: tableTextFontSize[widget.tableIndex][rowIndex][colIndex],
                                    ),
                                  ),
                                ),
                              )),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.tableIndex);
            },
            child: Visibility(
              visible: selectedTableCodeIndex == widget.tableIndex ? tableBorderWidget : false,
              child: SizedBox(
                width: 15.w,
                height: 15.h,
                child: Image.asset('assets/icons/zoom_icon.png'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleResizeGesture(DragUpdateDetails details, int tableIndex) {
    if (selectedTableCodeIndex == tableIndex) {
      setState(() {
        for (int i = 0; i < columnWidths[widget.tableIndex].length; i++) {
          final newWidth = columnWidths[widget.tableIndex][i] + details.delta.dx;
          columnWidths[widget.tableIndex][i] = (newWidth >= minTableWidth ? newWidth : minTableWidth);
        }
        for (int i = 0; i < rowHeights[widget.tableIndex].length; i++) {
          final newHeight = rowHeights[widget.tableIndex][i] + details.delta.dy;
          rowHeights[widget.tableIndex][i] = (newHeight >= minTableHeight ? newHeight : minTableHeight);
        }
      });
    }
  }

  void _showTextInputDialog(BuildContext context) {
    // Check if the indices are within the range of the lists
    if (selectedTableCodeIndex < cellTexts.length &&
        selectedRowIndex[selectedTableCodeIndex] < cellTexts[selectedTableCodeIndex].length &&
        selectedColIndex[selectedTableCodeIndex] < cellTexts[selectedTableCodeIndex][0].length) {
      String currentInputText = cellTexts[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
          [selectedColIndex[selectedTableCodeIndex]];
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextFormField(
                      initialValue: currentInputText,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      onChanged: (value) {
                        setState(() {
                          currentInputText = value;
                          cellTexts[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                              [selectedColIndex[selectedTableCodeIndex]] = currentInputText;
                        });
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
}*/

/*Container(
                              height: rowHeights[widget.tableIndex][rowIndex],
                              color: selectedCells.any((cell) => cell[0] == rowIndex && cell[1] == colIndex)
                                  ? Colors.blue.shade400
                                  : tableCellColor
                                  ? (selectedRowIndex[widget.tableIndex] == rowIndex &&
                                  selectedColIndex[widget.tableIndex] == colIndex
                                  ? selectedTableCodeIndex == widget.tableIndex
                                  ? Colors.blue.shade100
                                  : Colors.transparent
                                  : null)
                                  : null,
                              child: InkWell(
                                onLongPress: () {
                                  // Toggle selection of Table cell
                                  if (selectedTableCodeIndex == widget.tableIndex) {
                                    final cell = [rowIndex, colIndex];
                                    setState(() {
                                      if (selectedCells.any((selectedCell) =>
                                      selectedCell[0] == cell[0] && selectedCell[1] == cell[1])) {
                                        print('Is Unselected table cell');
                                        selectedCells.removeWhere((selectedCell) =>
                                        selectedCell[0] == cell[0] && selectedCell[1] == cell[1]);
                                      } else {
                                        print('Is Selected table cell');
                                        selectedCells.add(cell);
                                      }
                                    });
                                  }
                                },

                                child: Align(
                                  alignment: tableTextAlignment[widget.tableIndex][rowIndex][colIndex],
                                  child: Text(
                                    cellTexts[widget.tableIndex][rowIndex][colIndex],
                                    style: TextStyle(
                                      fontWeight: tableTextBold[widget.tableIndex][rowIndex][colIndex]
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontStyle: tableTextItalic[widget.tableIndex][rowIndex][colIndex]
                                          ? FontStyle.italic
                                          : FontStyle.normal,
                                      decoration: tableTextUnderline[widget.tableIndex][rowIndex][colIndex]
                                          ? TextDecoration.underline
                                          : null,
                                      fontSize: tableTextFontSize[widget.tableIndex][rowIndex][colIndex],
                                    ),
                                  ),
                                ),
                              )),*/
