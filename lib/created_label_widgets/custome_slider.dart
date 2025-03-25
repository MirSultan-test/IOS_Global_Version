import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utility/app_style.dart';

class CustomSlider extends StatefulWidget {
  final BuildContext context;
  final String text;
  final double initialValue;
  final double minValue;
  final double maxValue;
  final Function(double) onChanged;

  const CustomSlider({
    Key? key,
    required this.context,
    required this.text,
    required this.initialValue,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  _CustomSliderState createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider> {
  double _value = 2.0;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          height: 25.h,
          width: 100.w,
          child: Text(widget.text, style: bodySmall),
        ),
        SizedBox(
          width: 198.w,
          child: Slider(
            min: widget.minValue,
            max: widget.maxValue,
            value: _value,
            activeColor: primaryBlue,
            onChanged: (value) {
              setState(() {
                _value = value;
              });
              widget.onChanged(value);
            },
          ),
        ),
        Container(
          height: 20.0,
          width: 32.0,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey),
          ),
          child: Center(
            child: Text(
              _value.toStringAsFixed(0),
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}
