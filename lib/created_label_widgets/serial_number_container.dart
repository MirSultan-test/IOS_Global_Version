import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:flutter/material.dart';

class SerialNumberContainer extends StatefulWidget {
  String labelText;
  bool isBold;
  bool isItalic;
  bool isUnderline;
  TextAlign textAlignment;
  double textFontSize;
  int? textIndex;

  SerialNumberContainer({
    Key? key,
    required this.labelText,
    this.textIndex,
    required this.isBold,
    required this.isItalic,
    required this.isUnderline,
    required this.textAlignment,
    required this.textFontSize,
  }) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  SerialNumberContainerState createState() => SerialNumberContainerState();
}

class  SerialNumberContainerState extends State<SerialNumberContainer> {
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: - serialContainerRotations[widget.textIndex!],
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(5),
            width: updateSerialWidthSize[widget.textIndex!] > 0
                ? updateSerialWidthSize[widget.textIndex!]
                : 1.0,
            constraints: const BoxConstraints(
              minWidth: 30,
            ),
            decoration: BoxDecoration(
              border: serialBorderWidget
                  ? Border.all(
                color: selectedSerialCodeIndex == widget.textIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 2.0,
              )
                  : null,
            ),
            child: Text(
              widget.labelText,
              style: TextStyle(
                fontWeight: widget.isBold ? FontWeight.bold : FontWeight.normal,
                fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
                decoration: widget.isUnderline ? TextDecoration.underline : null,
                fontSize: widget.textFontSize,
              ),
              textAlign: widget.textAlignment,
              maxLines: null,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                handleResizeGesture(details, widget.textIndex);
              },
              child: Visibility(
                visible: selectedSerialCodeIndex == widget.textIndex
                    ? serialBorderWidget
                    : false,
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: Image.asset('assets/icons/zoom_icon.png'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void handleResizeGesture(DragUpdateDetails details, int? textIndex) {
    if (selectedSerialCodeIndex == textIndex) {
      setState(() {
        final newWidth =
            updateSerialWidthSize[selectedSerialCodeIndex] + details.delta.dx;
        const minWidth = 20.0;
        if (newWidth >= minWidth) {
          updateSerialWidthSize[selectedSerialCodeIndex] = newWidth;
        } else {
          updateSerialWidthSize[selectedSerialCodeIndex] = minWidth;
        }
      });
    }
  }
}