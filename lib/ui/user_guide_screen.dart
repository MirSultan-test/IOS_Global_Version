import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../shop/model/product_model.dart';
import '../shop/provider/product_provider.dart';
import '../theme/hex_color.dart';
import '../utility/constants.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class UserGuideScreen extends StatefulWidget {
  ProductModel product;

  UserGuideScreen({Key? key, required this.product}) : super(key: key);

  static const routeName = '/userGuideScreen';

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen>
    with TickerProviderStateMixin {
  //final String? videoAssetPath;

  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isPlaying = false;
  late Duration _totalDuration = Duration.zero;
  late Duration _currentDuration = Duration.zero;
  double _sliderValue = 0.0;

  late TabController _tabController;

  int selectedIndex = 0;

  String selectedVideo = 'assets/animation/video.mp4';

  late List<String> videoList;

  @override
  void initState() {
    videoList = context.read<ProductProvider>().getVideoLinks(widget.product);
    _controller = VideoPlayerController.network(videoList[0])
      ..addListener(_videoListener)
      ..setLooping(false);

    _initializeVideoPlayerFuture = _controller.initialize().then((_) {
      _totalDuration = _controller.value.duration;
    });

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // Pause the video when the tab changes
      if (_controller.value.isPlaying) {
        _controller.pause();
        setState(() {
          _isPlaying = false;
        });
      }
      selectedIndex = _tabController.index;
      setState(() {});
    });

    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.userGuide, context),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(25.r)),
                color: Colors.grey.shade300,
              ),
              child: TabBar(
                tabs:  [
                  Tab(
                    text: AppLocalizations.of(context)!.userGuide,
                  ),
                  Tab(
                    text: AppLocalizations.of(context)!.videos,
                  ),
                ],
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(25.r)),
                  color: HexColor('154F9B'),
                ),
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: TabBarView(
                dragStartBehavior: DragStartBehavior.down,
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    child: Padding(
                        padding: REdgeInsets.all(10.0),
                        child: Image.network(
                          '${widget.product.allInstructionsImage}',
                          fit: BoxFit.fitWidth,
                        )),
                  ),
                  //Center(child: CircularProgressIndicator())
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey, width: 1),
                              borderRadius: BorderRadius.circular(10)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FutureBuilder(
                                future: _initializeVideoPlayerFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    return AspectRatio(
                                      aspectRatio:
                                          _controller.value.aspectRatio,
                                      child: VideoPlayer(_controller),
                                    );
                                  } else {
                                    return const CircularProgressIndicator();
                                  }
                                },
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDuration(_currentDuration),
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    IconButton(
                                      onPressed: _playPause,
                                      icon: Icon(
                                        _isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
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
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: videoList.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  // Update the selected video and initialize the player
                                  setState(() {
                                    selectedVideo = videoList[index];
                                    _controller = VideoPlayerController.network(
                                        selectedVideo)
                                      ..addListener(_videoListener)
                                      ..setLooping(false);

                                    _initializeVideoPlayerFuture =
                                        _controller.initialize().then((_) {
                                      _totalDuration =
                                          _controller.value.duration;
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
                                  margin: REdgeInsets.symmetric(
                                      vertical: 6, horizontal: 6),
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
                                          '${AppLocalizations.of(context)!.videoName} ${index + 1}',
                                          style: txtLeaveStyle,
                                        ),
                                        // trailing: const Text('10:00 min'),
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
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
