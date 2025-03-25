import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DocCustomRowWidget extends StatelessWidget {
  final String imagePath;
  final String text;
  final TextEditingController countController;
  final Function(int)? onChange;

  const DocCustomRowWidget({
    super.key,
    required this.imagePath,
    required this.text,
    required this.countController,
    this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              imagePath,
              width: 24.w,
              height: 24.h,
            ),
            SizedBox(width: 10.w),
            Text(text, style: TextStyle(fontSize: 15.sp)),
          ],
        ),

        Container(
          width: 65.w,
          height: 22.h,
          decoration: BoxDecoration(
            color: const Color(0xff004368).withOpacity(0.08),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: TextField(
            keyboardType: TextInputType.text,
            textAlign: TextAlign.center,
            controller: countController,
            maxLines: 1,
            maxLength: 3,
            enableInteractiveSelection: false,
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              isDense: true,
            ),
            onChanged: (value) {
              if (value.isEmpty) {
                onChange?.call(0);
              } else {
                try {
                  int intValue = int.parse(value);
                  onChange?.call(intValue);
                } catch (e) {
                  onChange?.call(0);
                }
              }
            },
            style: TextStyle(fontSize: 15.sp),
          ),
        ),
      ],
    );
  }
}
