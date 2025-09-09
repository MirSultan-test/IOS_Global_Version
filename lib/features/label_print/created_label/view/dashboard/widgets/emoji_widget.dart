import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';

class EmojiWidgetClass extends StatelessWidget {
  final int iconIndex;
  const EmojiWidgetClass({super.key, required this.iconIndex});

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(iconIndex +
        textCodeOffsets.length +
        barCodeOffsets.length +
        qrCodeOffsets.length +
        imageOffsets.length +
        shapeOffsets.length)
        : selectedEmojiIndex == iconIndex && emojiBorder;

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          height: updatedEmojiWidth[iconIndex],
          width: updatedEmojiWidth[iconIndex],
          decoration: BoxDecoration(
            border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 3),
          ),
          child: Image.memory(
            selectedEmojis[iconIndex],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              context.emojiProvider.handleResizeGesture(details, iconIndex);
            },
            child: Visibility(
              visible: !isMultiSelectEnabled && (selectedEmojiIndex == iconIndex && emojiBorder),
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
