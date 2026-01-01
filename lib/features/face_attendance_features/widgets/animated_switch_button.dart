import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utility/constants/colors.dart';

class ModernSwitchButton extends StatefulWidget {
  final Widget centerLogo;
  final double size;
  final String text;
  final Color activeColor;
  final Color inactiveColor;
  final Color backgroundColor;
  final Duration animationDuration;
  final VoidCallback? onTap;
  final bool isActive;

  const ModernSwitchButton({
    Key? key,
    required this.centerLogo,
    this.size = 80.0,
    required this.text,
    this.activeColor = const Color(0xFF8B5CF6), // Purple
    this.inactiveColor = const Color(0xFF4B5563), // Gray
    this.backgroundColor = const Color(0xFF1F2937), // Dark gray
    this.animationDuration = const Duration(milliseconds: 1000),
    this.onTap,
    this.isActive = false,
  }) : super(key: key);

  @override
  State<ModernSwitchButton> createState() => _ModernSwitchButtonState();
}

class _ModernSwitchButtonState extends State<ModernSwitchButton>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _scaleController;
  late AnimationController _rotationController;

  late Animation<double> _progressAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.elasticOut,
    ));

    // Start continuous progress animation
    _startProgressAnimation();
  }

  void _startProgressAnimation() {
    _progressController.repeat();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _scaleController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _scaleController.forward().then((_) {
      _scaleController.reverse();
    });

    if (widget.isActive) {
      _rotationController.forward();
    } else {
      _rotationController.reverse();
    }

    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Colors.white, // background color
          border: Border.all(
            color: DColors.primary.withOpacity(0.6), // border color
            width: 1, // border width
          ),
          borderRadius: BorderRadius.circular(12), // corner radius
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Your animated button
            AnimatedBuilder(
              animation: Listenable.merge([
                _progressAnimation,
                _scaleAnimation,
                _rotationAnimation,
              ]),
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background circle
                        Container(
                          width: widget.size,
                          height: widget.size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.backgroundColor,
                            // boxShadow: [
                            //   BoxShadow(
                            //     color: Colors.black.withOpacity(0.3),
                            //     blurRadius: 8,
                            //     offset: Offset(0, 2),
                            //   ),
                            // ],
                          ),
                        ),

                        // Animated progress ring
                        CustomPaint(
                          size: Size(widget.size, widget.size),
                          painter: ModernProgressPainter(
                            progress: _progressAnimation.value,
                            activeColor: widget.isActive
                                ? widget.activeColor
                                : widget.inactiveColor,
                            strokeWidth: 2.0,
                          ),
                        ),

                        // Inner content circle
                        Container(
                          width: widget.size * 0.50,
                          height: widget.size * 0.50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.backgroundColor,
                            border: Border.all(
                              color: widget.isActive
                                  ? widget.activeColor.withOpacity(0.3)
                                  : widget.inactiveColor.withOpacity(0.2),
                              width: 0,
                            ),
                          ),
                          child: Transform.rotate(
                            angle: _rotationAnimation.value * 2 * math.pi,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                child: widget.centerLogo,
                              ),
                            ),
                          ),
                        ),

                        // Glow effect if active
                        if (widget.isActive)
                          Container(
                            width: widget.size * 0.9,
                            height: widget.size * 0.9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: widget.activeColor.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),

            SizedBox(width: 5.w),
            Text(
              widget.text ?? 'Start',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: widget.isActive ? widget.activeColor : DColors.fBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ModernProgressPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final double strokeWidth;

  ModernProgressPainter({
    required this.progress,
    required this.activeColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth;

    // Background circle
    final backgroundPaint = Paint()
      ..color = activeColor.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress * 0.75; // 3/4 circle max
    const startAngle = -math.pi / 2; // Start from top

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );

    // Glowing effect for active state
    if (progress > 0.1) {
      final glowPaint = Paint()
        ..color = activeColor.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
