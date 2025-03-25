import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';

import 'variable.dart';

class LineContainer extends StatefulWidget {
  double borderLineWidth;
  bool isDottedLine;
  int selectIndex;
  LineContainer(
      {super.key,
      required this.selectIndex,
      required this.borderLineWidth,
      required this.isDottedLine});

  @override
  State<LineContainer> createState() => _LineContainerState();
}

class _LineContainerState extends State<LineContainer> {
  //double lineWidth = 100;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(
        width: updateLineWidth[widget.selectIndex],
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            border: lineBorderWidget
                ? Border.all(
                    color: selectedLineCodeIndex == widget.selectIndex
                        ? Colors.blue
                        : Colors.transparent,
                    width: 2.0)
                : null),
        child: widget.isDottedLine
            ? DottedLine(
                lineThickness: widget.borderLineWidth,
                alignment: WrapAlignment.start,
                dashColor: Colors.black,
                lineLength: updateLineWidth[widget.selectIndex],
              )
            : Divider(
                color: Colors.black,
                thickness: widget.borderLineWidth,
              ),
      ),
      Positioned(
        right: 0,
        bottom: 5,
        child: GestureDetector(
          onPanUpdate: (details) {
            _handleResizeGesture(details, widget.selectIndex);
          },
          //onPanUpdate: _handleResizeGesture,
          child: SizedBox(
            width: 20,
            height: 20,
            child: lineBorderWidget
                ? selectedLineCodeIndex == widget.selectIndex
                    ? Image.asset('assets/icons/zoom_icon.png')
                    : null
                : null,
          ),
        ),
      ),
    ]);
  }

  void _handleResizeGesture(DragUpdateDetails details, int lineIndex) {
    if (selectedLineCodeIndex == lineIndex) {
      setState(() {
        final newWidth =
            updateLineWidth[selectedLineCodeIndex] + details.delta.dx;
        const minWidth = 50.0;

        if (newWidth >= minWidth) {
          updateLineWidth[selectedLineCodeIndex] = newWidth;
        } else {
          updateLineWidth[selectedLineCodeIndex] = minWidth;
        }
      });
    }
  }
}
