import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/video_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  @override
  void initState() {
    super.initState();

    final videoProvider = Provider.of<VideoProvider>(context, listen: false);

    if (context.productRepository.allVideosUrlList.isNotEmpty) {
      String videoUrl = context.productRepository.allVideosUrlList[0].showingVideo!;
      if (videoUrl.isNotEmpty) {
        videoProvider.initializeAndPlayVideo(videoUrl);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(AppLocalizations.of(context)!.videos)),
      body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Consumer<VideoProvider>(
            builder: (context, videoProvider, child) {
              return Column(
                children: [
                  if (videoProvider.controller != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey, width: 1), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 250.h,
                            width: double.infinity,
                            child: FutureBuilder(
                              future: videoProvider.initializeVideoFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done) {
                                  return ClipRect(
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      alignment: Alignment.center,
                                      child: SizedBox(
                                        width: videoProvider.controller!.value.size.width,
                                        height: videoProvider.controller!.value.size.height,
                                        child: VideoPlayer(videoProvider.controller!),
                                      ),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                    child: SizedBox(
                                      height: 50,
                                      width: 50,
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          Slider(
                            value: videoProvider.sliderValue,
                            activeColor: DColors.primary,
                            onChanged: videoProvider.isPlaying ? videoProvider.seekTo : null,
                            min: 0,
                            max: videoProvider.totalDuration.inSeconds.toDouble(),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(videoProvider.formatDuration(videoProvider.currentDuration),
                                    style: const TextStyle(fontSize: 16)),
                                IconButton(
                                    onPressed: videoProvider.playPause,
                                    icon: Icon(videoProvider.isPlaying ? Icons.pause : Icons.play_arrow, size: 36)),
                                IconButton(onPressed: videoProvider.replay, icon: const Icon(Icons.replay, size: 36)),
                                Text(videoProvider.formatDuration(videoProvider.totalDuration),
                                    style: const TextStyle(fontSize: 16)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Center(
                      child: Text(
                        AppLocalizations.of(context)!.noVideoAvailable,
                        style: const TextStyle(fontSize: 20, color: Colors.red),
                      ),
                    ),
                  SizedBox(height: 5.h),
                  Expanded(
                    child: ListView.builder(
                      itemCount: context.productRepository.allVideosUrlList.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            String selectedVideo = context.productRepository.allVideosUrlList[index].showingVideo!;
                            videoProvider.initializeAndPlayVideo(selectedVideo);
                          },
                          child: Container(
                            width: double.infinity,
                            height: 60.h,
                            margin: EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade200, width: 1.0),
                            ),
                            child: Container(
                              color:
                                  videoProvider.currentVideoUrl == context.productRepository.allVideosUrlList[index].showingVideo
                                      ? Colors.grey.shade200
                                      : Colors.white,
                              child: ListTile(
                                leading: const Icon(Icons.play_circle),
                                title: Text(
                                  context.productRepository.allVideosUrlList[index].title!,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          )),
    );
  }

  @override
  void deactivate() {
    super.deactivate();
    Provider.of<VideoProvider>(context, listen: false).pauseVideo();
  }
}
