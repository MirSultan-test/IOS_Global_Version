import 'package:flutter/material.dart';
import '../../../utility/default_sizes/sizes.dart';

class PrimaryCard extends StatelessWidget {
  final double height;
  final Widget child;
  const PrimaryCard({super.key, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: EdgeInsets.symmetric(vertical: DSizes.paddingSm, horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25), // 10% opacity (0.1 * 255)
            offset: Offset(-2, 2),
            blurRadius: 7,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}
