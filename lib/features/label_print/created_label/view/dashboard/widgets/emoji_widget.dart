import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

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
            tableOffsets.length +
            imageOffsets.length)
        : selectedEmojiIndex == iconIndex && emojiBorder;

    return RotatedBox(
      quarterTurns: emojiCodesContainerRotations[iconIndex].toInt(),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(5),
            height: updatedEmojiWidth[iconIndex],
            width: updatedEmojiWidth[iconIndex],
            decoration: BoxDecoration(
              border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2),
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
                if (isEmojiLock[iconIndex]) return;
                context.emojiProvider.handleResizeGesture(details, iconIndex);
              },
              onPanEnd: (_) => context.emojiProvider.saveCurrentEmojiState(),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedEmojiIndex == iconIndex && emojiBorder),
                  child: isEmojiLock[iconIndex]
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
