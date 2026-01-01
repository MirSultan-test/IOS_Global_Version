import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class TextWidgetClass extends StatelessWidget {
  final String labelText;
  final bool isBold;
  final bool isItalic;
  final bool isUnderline;
  final TextAlign textAlignment;
  final double textFontSize;
  final int textIndex;
  final double textWidthSize;
  final double? textHeightSize;
  final String fontFamily;

  const TextWidgetClass({
    super.key,
    required this.labelText,
    required this.textIndex,
    required this.isBold,
    required this.isItalic,
    required this.isUnderline,
    required this.textAlignment,
    required this.textFontSize,
    required this.textWidthSize,
    this.textHeightSize,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected =
        isMultiSelectEnabled ? selectedWidgetIndices.contains(textIndex) : selectedTextIndex == textIndex && textBorder;
    return RotatedBox(
      quarterTurns: textContainerRotations[textIndex].toInt(),
      child: Stack(
        children: [
          Container(
            width: textWidthSize,
            height: textHeightSize,
            margin: const EdgeInsets.all(5),
            constraints: const BoxConstraints(minHeight: 5),
            decoration:
                BoxDecoration(border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2)),
            child: Text(
              labelText,
              style: TextStyle(
                color: Colors.black,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
                decoration: isUnderline ? TextDecoration.underline : null,
                fontFamily: fontFamily,
                fontSize: textFontSize,
              ),
              textAlign: textAlignment,
              maxLines: null,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                if (isTextLock[textIndex]) return;
                context.textEditingProvider.handleResizeGesture(details, textIndex);
              },
              onPanEnd: (_) => context.textEditingProvider.saveCurrentTextWidgetState(),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedTextIndex == textIndex && textBorder),
                  child: isTextLock[textIndex]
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
