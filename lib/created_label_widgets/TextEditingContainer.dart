
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';

// ignore: must_be_immutable
class TextEditingContainer extends StatefulWidget {
  String labelText;
  bool isBold;
  bool isItalic;
  bool isUnderline;
  TextAlign textAlignment;
  double textFontSize;
  int? textIndex;

  TextEditingContainer({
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
  TextEditingContainerState createState() => TextEditingContainerState();
}

class  TextEditingContainerState extends State<TextEditingContainer> {
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: - textContainerRotations[widget.textIndex!],
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(5),
            width: updateTextWidthSize[widget.textIndex!] > 0
                ? updateTextWidthSize[widget.textIndex!]
                : 1.0,
            constraints: const BoxConstraints(
              minWidth: 30,
            ),
            decoration: BoxDecoration(
              border: textBorderWidget
                  ? Border.all(
                      color: selectedTextCodeIndex == widget.textIndex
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
                visible: selectedTextCodeIndex == widget.textIndex
                    ? textBorderWidget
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
    if (selectedTextCodeIndex == textIndex) {
      setState(() {
        final newWidth =
            updateTextWidthSize[selectedTextCodeIndex] + details.delta.dx;
        const minWidth = 20.0;
        if (newWidth >= minWidth) {
          updateTextWidthSize[selectedTextCodeIndex] = newWidth;
        } else {
          updateTextWidthSize[selectedTextCodeIndex] = minWidth;
        }
      });
    }
  }
}



