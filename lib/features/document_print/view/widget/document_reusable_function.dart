import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';

class DocCustomRowWidget extends StatelessWidget {
  final String imagePath;
  final String text;
  final TextEditingController countController;
  final Function(int)? onChange;
  final Function(int)? onFieldSubmitted;

  const DocCustomRowWidget({
    super.key,
    required this.imagePath,
    required this.text,
    required this.countController,
    this.onChange,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(imagePath, width: 24.w, height: 24.h),
            SizedBox(width: 12.w),
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
        SizedBox(
          width: 80.w,
          height: 30.h,
          child: TextFormField(
            maxLines: 1,
            maxLength: 3,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            controller: countController,
            decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.grey, width: 1)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey, width: 1)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: DColors.primary, width: 2))),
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
            onFieldSubmitted: (value) {
              if (value.isEmpty) {
                onFieldSubmitted?.call(0);
              } else {
                try {
                  int intValue = int.parse(value);
                  onFieldSubmitted?.call(intValue);
                } catch (e) {
                  onFieldSubmitted?.call(0);
                }
              }
            },
            style: Theme.of(context).textTheme.bodyLarge!,
            enableInteractiveSelection: false,
          ),
        ),
      ],
    );
  }
}
