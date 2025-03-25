import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerDialog extends StatefulWidget {
  final VideoPlayerController controller;

  const VideoPlayerDialog({super.key, required this.controller});

  @override
  _VideoPlayerDialogState createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<VideoPlayerDialog> {
  late ChewieController chewieController;

  @override
  void initState() {
    super.initState();
    chewieController = ChewieController(
      videoPlayerController: widget.controller,
      autoPlay: true,
      looping: false,
      // Add other customization options as needed
    );
  }

  @override
  void dispose() {
    widget.controller.dispose();
    chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double videoAspectRatio = widget.controller.value.aspectRatio;
    double videoHeight = MediaQuery.of(context).size.width / videoAspectRatio;

    return Dialog(
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: videoHeight,
          child: Center(
            child: Chewie(
              controller: chewieController,
            ),
          ),
        ),
      ),
    );
  }
}
