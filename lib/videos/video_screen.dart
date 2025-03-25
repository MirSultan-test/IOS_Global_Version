import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../default/app_bar.dart';
import '../shop/provider/product_provider.dart';
import '../utility/constants.dart';

class VideoScreen extends StatefulWidget {
  static const routeName = '/videoScreen';
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isPlaying = false;
  late Duration _totalDuration = Duration.zero;
  late Duration _currentDuration = Duration.zero;
  double _sliderValue = 0.0;

  int selectedIndex = 0;

  String selectedVideo = 'assets/animation/video.mp4';

  Future<void> getDataFromServer() async {
    await context.read<ProductProvider>().getFeatureVideos();
  }

  void initializeAndPlayVideo(String videoUrl) {
    _controller = VideoPlayerController.network(videoUrl)
      ..addListener(_videoListener)
      ..setLooping(false);

    _initializeVideoPlayerFuture = _controller.initialize().then((_) {
      _totalDuration = _controller.value.duration;
      _controller.play(); // Auto-play the new video
      setState(() {
        _isPlaying = true;
        _currentDuration = Duration.zero;
        _sliderValue = 0.0;
      });
    });
  }

  @override
  void initState() {
    super.initState();

    // Check if there's a valid video URL in the first video item
    var videoUrl = context.read<ProductProvider>().allFeatureVideosList.isNotEmpty
        ? context.read<ProductProvider>().allFeatureVideosList[0].showingVideo
        : null;

    if (videoUrl != null && videoUrl.isNotEmpty) {
      initializeAndPlayVideo(videoUrl);
    } else {
      // Handle the case where there's no video URL
      setState(() {
        selectedVideo = ''; // Set selected video to empty
      });
    }
  }

  void _videoListener() {
    if (_controller.value.isPlaying) {
      setState(() {
        _currentDuration = _controller.value.position;
        _sliderValue = _currentDuration.inSeconds.toDouble();
      });
    }
  }

  void _playPause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {
      _isPlaying = _controller.value.isPlaying;
    });
  }

  void _replay() {
    _controller.seekTo(Duration.zero);
    _controller.play();
    setState(() {
      _isPlaying = true;
    });
  }

  void _seekTo(double seconds) {
    _controller.seekTo(Duration(seconds: seconds.toInt()));
  }

  String _formatDuration(Duration duration) {
    String minutes = duration.inMinutes.toString().padLeft(2, '0');
    String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.videos, context),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            // Video Player section
            if (selectedVideo.isNotEmpty) // Only show video player if there's a valid video
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 250.h,
                      width: double.infinity,
                      child: FutureBuilder(
                        future: _initializeVideoPlayerFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done) {
                            return AspectRatio(
                              aspectRatio: _controller.value.aspectRatio,
                              child: Align(
                                alignment: Alignment.center,
                                child: VideoPlayer(_controller),
                              ),
                            );
                          } else {
                            return const Center(child: SizedBox(height: 50, width: 50, child: CircularProgressIndicator()));
                          }
                        },
                      ),
                    ),
                    Slider(
                      value: _sliderValue,
                      activeColor: Theme.of(context).primaryColor,
                      onChanged: _isPlaying ? _seekTo : null,
                      min: 0,
                      max: _totalDuration.inSeconds.toDouble(),
                    ),
                    Padding(
                      padding: REdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(_currentDuration),
                            style: const TextStyle(fontSize: 16),
                          ),
                          IconButton(
                            onPressed: _playPause,
                            icon: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 36,
                            ),
                          ),
                          IconButton(
                            onPressed: _replay,
                            icon: const Icon(
                              Icons.replay,
                              size: 36,
                            ),
                          ),
                          Text(
                            _formatDuration(_totalDuration),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              // Fallback UI for no video
              Center(
                child: Text(
                  AppLocalizations.of(context)!.noVideoAvailable,
                  style: const TextStyle(fontSize: 20, color: Colors.red),
                ),
              ),
            SizedBox(height: 5.h),
            Expanded(
              child: ListView.builder(
                itemCount: context.read<ProductProvider>().allFeatureVideosList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedVideo = context.read<ProductProvider>().allFeatureVideosList[index].showingVideo!;

                        // Dispose of the previous video controller
                        _controller.dispose();

                        initializeAndPlayVideo(selectedVideo);

                        _initializeVideoPlayerFuture = _controller.initialize().then((_) {
                          _totalDuration = _controller.value.duration;
                          _controller.play();
                          _isPlaying = true;
                          _currentDuration = Duration.zero;
                          _sliderValue = 0.0;
                        });
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      height: 60.h,
                      margin: REdgeInsets.symmetric(vertical: 6, horizontal: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.play_circle),
                            title: Text(
                              context.read<ProductProvider>().allFeatureVideosList[index].title!,
                              style: txtLeaveStyle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
