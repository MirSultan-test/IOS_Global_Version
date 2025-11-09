import 'dart:async';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../utility/shimmer_loading/shimmer_loading.dart';
import '../../../../utility/url_launcher/web_view_screen.dart';

class DiscountBanner extends StatefulWidget {
  const DiscountBanner({super.key});

  @override
  State<DiscountBanner> createState() => _DiscountBannerState();
}

class _DiscountBannerState extends State<DiscountBanner> {
  final ScrollController _scrollController = ScrollController();
  late Timer _scrollTimer;
  bool _userInteracting = false;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 35), (_) {
      if (!_userInteracting) {
        if (_scrollController.hasClients) {
          final max = _scrollController.position.maxScrollExtent;
          final current = _scrollController.offset;
          if (current < max) {
            _scrollController.jumpTo(current + 1);
          } else {
            _scrollController.jumpTo(0);
          }
        }
      }
    });
  }

  void _onUserInteractionStart() {
    _userInteracting = true;
  }

  void _onUserInteractionEnd() {
    Future.delayed(const Duration(seconds: 2), () {
      _userInteracting = false;
    });
  }

  @override
  void dispose() {
    _scrollTimer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _onUserInteractionStart(),
      onPanCancel: _onUserInteractionEnd,
      onPanEnd: (_) => _onUserInteractionEnd(),
      child: Container(
        height: 40,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFF6363),
              Color(0xFFE056CA),
              Color(0xFFFFC164),
            ],
            stops: [0.0, 0.32, 1.0],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: context.productRepository.discountCode.isEmpty
            ? ShimmerLoading(height: 20.h)
            : InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DWebViewPage(url: "https://www.wowomart.com")),
                  );
                },
                child: ListView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: Text(
                          '🚀 Limited Time Offer! Use Coupon Code ${context.productRepository.discountCode} for ${context.productRepository.discountPercent}% Off! 🎉',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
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
