import 'package:flutter/material.dart';

import '../../utility/app_style.dart';

class HeadingColumn extends StatelessWidget {
  const HeadingColumn({super.key, required this.headingText, required this.child});

  final String headingText;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Image(image: AssetImage('assets/icons/rectangle.png')),
            const SizedBox(height: 20),
            Text(headingText,
                style: TextStyle(
                    fontSize: 20,
                    fontFamily: pMedium,
                    color: Colors.black.withOpacity(0.6),
                    fontWeight: FontWeight.w400)),
            const SizedBox(height: 20),
            child
          ],
        ),
      ),
    );
  }
}
