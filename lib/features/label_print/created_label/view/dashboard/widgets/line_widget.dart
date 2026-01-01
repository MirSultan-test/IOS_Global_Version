import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:dotted_line/dotted_line.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class LineWidgetContainerClass extends StatelessWidget {
  final double borderLineWidth;
  final bool isDottedLine;
  final int lineIndex;
  const LineWidgetContainerClass({
    super.key,
    required this.lineIndex,
    required this.borderLineWidth,
    required this.isDottedLine,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(
            lineIndex +
                textCodeOffsets.length +
                barCodeOffsets.length +
                qrCodeOffsets.length +
                tableOffsets.length +
                imageOffsets.length +
                emojiCodeOffsets.length +
                shapeOffsets.length,
          )
        : selectedLineIndex == lineIndex && lineBorder;

    return RotatedBox(
      quarterTurns: lineCodesContainerRotations[lineIndex].toInt(),
      child: Stack(
        children: [
          Container(
            width: updateLineWidth[lineIndex],
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border:  Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2)),
            child: isDottedLine
                ? Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: DottedLine(
                      direction: Axis.horizontal,
                      alignment: WrapAlignment.center,
                      lineLength: double.infinity,
                      lineThickness: borderLineWidth,
                      dashColor: Colors.black,
                      dashRadius: 4.0,
                      dashGapLength: 4.0,
                      dashGapColor: Colors.transparent,
                      dashGapRadius: 0.0,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Divider(color: Colors.black, thickness: borderLineWidth),
                  ),
          ),
          Positioned(
            right: 0,
            bottom: 5,
            child: GestureDetector(
              onPanUpdate: (details) {
                if (isLineLock[lineIndex]) return;
                context.lineProvider.handleResizeGesture(details, lineIndex);
              },
              onPanEnd: (_) => context.lineProvider.saveCurrentLineWidgetState(),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedLineIndex == lineIndex && lineBorder),
                  child: isLineLock[lineIndex]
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
