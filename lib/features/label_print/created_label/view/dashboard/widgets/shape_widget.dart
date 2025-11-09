import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class ShapeWidgetClass extends StatelessWidget {
  final double figureLineWidth;
  final int shapeIndex;
  final bool isSquare;
  final bool isRoundSquare;
  final bool isCircular;
  final bool isOvalCircular;

  const ShapeWidgetClass({
    super.key,
    required this.figureLineWidth,
    required this.shapeIndex,
    required this.isSquare,
    required this.isRoundSquare,
    required this.isCircular,
    required this.isOvalCircular,
  });

  @override
  @override
  Widget build(BuildContext context) {
    double width = isFixedFigureSize[shapeIndex] ? trueShapeWidth[shapeIndex] : updateShapeWidth[shapeIndex];
    double height = isFixedFigureSize[shapeIndex] ? trueShapeHeight[shapeIndex] : updateShapeHeight[shapeIndex];

    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(
            shapeIndex +
                textCodeOffsets.length +
                barCodeOffsets.length +
                qrCodeOffsets.length +
                tableOffsets.length +
                imageOffsets.length +
                emojiCodeOffsets.length,
          )
        : selectedShapeIndex == shapeIndex && shapeBorder;

    return Stack(
      children: [
        if (isSquare)
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2),
            ),
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                border: Border.all(color: Colors.black, width: figureLineWidth),
              ),
            ),
          ),
        if (isRoundSquare)
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(
                color: (isMultiSelectEnabled || (selectedShapeIndex == shapeIndex && shapeBorder))
                    ? Colors.blue
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: figureLineWidth),
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        if (isCircular)
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(
                color: (isMultiSelectEnabled || (selectedShapeIndex == shapeIndex && shapeBorder))
                    ? Colors.blue
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              width: width,
              height: width, // Circle requires equal width and height
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: figureLineWidth),
              ),
            ),
          ),
        if (isOvalCircular)
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(
                color: (isMultiSelectEnabled || (selectedShapeIndex == shapeIndex && shapeBorder))
                    ? Colors.blue
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.elliptical(width, height),
                ),
                border: Border.all(color: Colors.black, width: figureLineWidth),
              ),
            ),
          ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              if (isShapeLock[shapeIndex]) return;
              context.shapeProvider.handleResizeGesture(details);
            },
            onPanEnd: (_) => context.shapeProvider.saveCurrentShapeState(),
            child: Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
              child: Visibility(
                visible: !isMultiSelectEnabled && (selectedShapeIndex == shapeIndex && shapeBorder),
                child: isShapeLock[shapeIndex]
                    ? SvgPicture.asset(DIcons.lockWidget, width: 20, height: 20)
                    : Image.asset(DImages.widgetZoomIcon, width: 24, height: 24),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
