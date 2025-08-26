import 'dart:convert';
import 'dart:typed_data';

import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../utility/constants/global_variable.dart';
import '../../../../../../utility/constants/image_string.dart';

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
        ? selectedWidgetIndices
        .contains(imageIndex + textCodeOffsets.length + barCodeOffsets.length + qrCodeOffsets.length)
        : selectedImageIndex == imageIndex && imageBorder;

    return Stack(
      children: [
        Container(
            margin: const EdgeInsets.all(5),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            width: updateImageSize[imageIndex],
            height: updateImageSize[imageIndex],
            decoration: BoxDecoration(
              border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 3),
            ),
            child: Image.memory(imageDate)
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              context.imageTakeProvider.handleResizeGesture(details, imageIndex);
            },
            child: Visibility(
              visible: !isMultiSelectEnabled && (selectedImageIndex == imageIndex && imageBorder),
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset(DImages.widgetZoomIcon),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
