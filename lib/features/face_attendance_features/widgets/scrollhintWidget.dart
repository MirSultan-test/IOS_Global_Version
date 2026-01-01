import 'package:flutter/material.dart';

class ScrollHintWidget extends StatefulWidget {
  final Widget child;
  ScrollHintWidget({required this.child});

  @override
  _ScrollHintWidgetState createState() => _ScrollHintWidgetState();
}

class _ScrollHintWidgetState extends State<ScrollHintWidget> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();

    // Delay then animate to show scroll hint
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_controller.hasClients) {
        await _controller.animateTo(30,
            duration: Duration(milliseconds: 300), curve: Curves.easeOut);
        await Future.delayed(Duration(milliseconds: 300));
        _controller.animateTo(0,
            duration: Duration(milliseconds: 300), curve: Curves.easeIn);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      child: widget.child,
    );
  }
}
