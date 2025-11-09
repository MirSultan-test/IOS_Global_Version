import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/*class CardOptionButton extends StatelessWidget {
  final double height;
  final String imagePath;
  final String title;
  final VoidCallback onTap;

  const CardOptionButton({
    this.height = 100,
    required this.imagePath,
    required this.title,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      height: 100.h,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            spreadRadius: 4,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Flexible(child: Image(image: AssetImage(imagePath), width: 80.w, height: 50.h)),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 10.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/

class CardOptionButton extends StatefulWidget {
  final double height;
  final String title;
  final VoidCallback onTap;
  final bool useSvg;
  final String imagePath;
  final List<String>? svgPaths;

  const CardOptionButton({
    this.height = 100,
    required this.title,
    required this.onTap,
    this.useSvg = false,
    this.imagePath = '',
    this.svgPaths,
    super.key,
  });

  @override
  State<CardOptionButton> createState() => _CardOptionButtonState();
}

class _CardOptionButtonState extends State<CardOptionButton> {
  int _currentSvgIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.useSvg && widget.svgPaths != null && widget.svgPaths!.length >= 2) {
      _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
        setState(() {
          _currentSvgIndex = (_currentSvgIndex + 1) % widget.svgPaths!.length;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      height: widget.height.h,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            spreadRadius: 4,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: widget.useSvg
                  ? SvgPicture.asset(
                      widget.svgPaths![_currentSvgIndex],
                      width: 80.w,
                      height: 50.h,
                      fit: BoxFit.contain,
                    )
                  : Image.asset(
                      widget.imagePath,
                      width: 80.w,
                      height: 50.h,
                      fit: BoxFit.contain,
                    ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                widget.title,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 10.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
