import 'dart:async';
import 'package:flutter/material.dart';

class SliderProvider extends ChangeNotifier {
  final PageController pageController = PageController();

  Timer? _timer;
  List<String> _imageUrls = [];

  int _currentPage = 0;
  int get currentPage => _currentPage;
  List<String> get imageUrls => _imageUrls;

  void initialize(List<String> urls) {
    print(urls.length);
    _imageUrls = urls;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentPage < _imageUrls.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    });
  }

  void onPageChanged(int index) {
    _currentPage = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    pageController.dispose();
    super.dispose();
  }
}
