import 'package:flutter/material.dart';
import 'package:flutter_emoji/flutter_emoji.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard({Key? key, required this.message, required this.time})
      : super(key: key);

  final String message;
  final String time;

  @override
  Widget build(BuildContext context) {
    final emojiParser = EmojiParser();
    final decodedMessage = String.fromCharCodes(message.runes);
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 120.w,
        ),
        child: Card(
          elevation: 0,
          color: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: REdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 8,
                  right: 50,
                  top: 5,
                  bottom: 10,
                ),
                child: SelectableText(
                  emojiParser.emojify(
                      decodedMessage),
                  style: const TextStyle(fontSize: 15,fontWeight: FontWeight.w500
                  ),
                    //contextMenuBuilder: ,
                  toolbarOptions: const ToolbarOptions(copy: true),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 1,
                child: Text(
                  time, // Use the formatted time here
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
