import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../variable.dart';

// ignore: must_be_immutable
class EmojiContainer extends StatefulWidget {
  final int iconIndex;

  const EmojiContainer({
    super.key,
    required this.iconIndex,
  });

  @override
  State<EmojiContainer> createState() => _EmojiContainerState();
}

class _EmojiContainerState extends State<EmojiContainer> {
  double minEmojiWidth = 30.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          height: updateEmojiWidth[widget.iconIndex],
          width: updateEmojiWidth[widget.iconIndex],
          decoration: BoxDecoration(
            border: emojiIconBorderWidget
                ? Border.all(
                color: selectedEmojiCodeIndex == widget.iconIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 2)
                : null,
          ),
          child: (selectedEmojiIcons[widget.iconIndex] is Uint8List)
              ? Image.memory(
            selectedEmojiIcons[widget.iconIndex],
          )
              : (selectedEmojiIcons[widget.iconIndex] is String)
              ? Image.network(
            selectedEmojiIcons[widget.iconIndex],
          )
              : null,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.iconIndex);
            },
            // onPanUpdate: _handleResizeGesture,
            child: Visibility(
              visible: selectedEmojiCodeIndex == widget.iconIndex
                  ? emojiIconBorderWidget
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
    );
  }

  void _handleResizeGesture(DragUpdateDetails details, int? emojiIndex) {
    if (selectedEmojiCodeIndex == emojiIndex) {
      setState(() {
        final newEmojiSize =
            updateEmojiWidth[selectedEmojiCodeIndex] + details.delta.dx;

        updateEmojiWidth[selectedEmojiCodeIndex] =
        newEmojiSize >= minEmojiWidth ? newEmojiSize : minEmojiWidth;
      });
    }
  }
}