import 'dart:ui';
import 'package:flutter/material.dart';


class HomeScreen extends StatelessWidget {
  void _insertOverlay(BuildContext context) {
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => ChatHeadButton(),
    );
    overlayState?.insert(overlayEntry);
  }

  @override
  Widget build(BuildContext context) {
    // This is just to demonstrate inserting the overlay when the screen is built
    WidgetsBinding.instance?.addPostFrameCallback((_) {
      _insertOverlay(context);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Overlay Example'),
      ),
      body: Center(
        child: Text('Hello, World!'),
      ),
    );
  }
}

class ChatHeadButton extends StatefulWidget {
  @override
  _ChatHeadButtonState createState() => _ChatHeadButtonState();
}

class _ChatHeadButtonState extends State<ChatHeadButton> {
  double xPosition = 50;
  double yPosition = 50;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: yPosition,
      left: xPosition,
      child: GestureDetector(
        onPanUpdate: (tapInfo) {
          setState(() {
            xPosition += tapInfo.delta.dx;
            yPosition += tapInfo.delta.dy;
          });
        },
        child: Container(
          width: 100,
          height: 100,
          color: Colors.blue,
          child: Center(
            child: Text('Drag'),
          ),
        ),
      ),
    );
  }
}
