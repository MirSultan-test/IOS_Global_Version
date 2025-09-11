import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoProvider extends ChangeNotifier {
  VideoPlayerController? _controller;
  Future<void>? _initializeVideoFuture;
  bool _isPlaying = false;
  Duration _totalDuration = Duration.zero;
  Duration _currentDuration = Duration.zero;
  double _sliderValue = 0.0;

  String? _currentVideoUrl;
  String? get currentVideoUrl => _currentVideoUrl;

  VideoPlayerController? get controller => _controller;
  Future<void>? get initializeVideoFuture => _initializeVideoFuture;
  bool get isPlaying => _isPlaying;
  Duration get totalDuration => _totalDuration;
  Duration get currentDuration => _currentDuration;
  double get sliderValue => _sliderValue;

  void initializeAndPlayVideo(String videoUrl) {
    _controller?.dispose();

    _currentVideoUrl = videoUrl;

    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl))
      ..addListener(_videoListener)
      ..setLooping(false);

    _initializeVideoFuture = _controller!.initialize().then((_) {
      _totalDuration = _controller!.value.duration;
      _controller!.play();
      _isPlaying = true;
      _currentDuration = Duration.zero;
      _sliderValue = 0.0;
      notifyListeners();
    });
  }

  void _videoListener() {
    if (_controller != null && _controller!.value.isPlaying) {
      _currentDuration = _controller!.value.position;
      _sliderValue = _currentDuration.inSeconds.toDouble();
      notifyListeners();
    }
  }

  void playPause() {
    if (_controller == null) return;

    if (_controller!.value.isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
    _isPlaying = _controller!.value.isPlaying;
    notifyListeners();
  }

  void replay() {
    if (_controller == null) return;

    _controller!.seekTo(Duration.zero);
    _controller!.play();
    _isPlaying = true;
    notifyListeners();
  }

  void seekTo(double seconds) {
    if (_controller == null) return;

    _controller!.seekTo(Duration(seconds: seconds.toInt()));
  }

  String formatDuration(Duration duration) {
    String minutes = duration.inMinutes.toString().padLeft(2, '0');
    String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void pauseVideo() {
    if (_controller != null && _controller!.value.isPlaying) {
      _controller!.pause();
      _isPlaying = false;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
