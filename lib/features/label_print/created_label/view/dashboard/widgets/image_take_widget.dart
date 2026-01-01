import 'dart:typed_data';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class ImagesTakeWidgetClass extends StatelessWidget {
  final Uint8List imageDate;
  final int imageIndex;

  const ImagesTakeWidgetClass({
    super.key,
    required this.imageIndex,
    required this.imageDate,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(
            imageIndex + textCodeOffsets.length + barCodeOffsets.length + qrCodeOffsets.length + tableOffsets.length)
        : selectedImageIndex == imageIndex && imageBorder;

    return RotatedBox(
      quarterTurns: imageCodesContainerRotations[imageIndex].toInt(),
      child: Stack(
        children: [
          Container(
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.all(5),
              width: updateImageSize[imageIndex],
              height: updateImageSize[imageIndex],
              decoration: BoxDecoration(
                border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2),
              ),
              child: Image.memory(imageDate)),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                if (isImageLock[imageIndex]) return;
                context.imageTakeProvider.handleResizeGesture(details, imageIndex);
              },
              onPanEnd: (_) => context.imageTakeProvider.saveCurrentImageState(),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedImageIndex == imageIndex && imageBorder),
                  child: isImageLock[imageIndex]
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
