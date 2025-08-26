import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../utility/constants/colors.dart';

class CommonRow extends StatelessWidget {
  final String title;
  final Widget? child;
  final TextEditingController? controller;
  final bool readOnly;
  final ValueChanged<int>? onChange;

  const CommonRow({
    super.key,
    required this.title,
    this.child,
    this.controller,
    this.onChange,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50.h,
      padding: REdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Center(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          child ?? _defaultTextField(context),
        ],
      ),
    );
  }

  /// Default TextFormField when `child` is not provided
  Widget _defaultTextField(BuildContext context) {
    return SizedBox(
      width: 80.w,
      child: TextFormField(
        readOnly: readOnly,
        maxLines: 1,
        maxLength: 3,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        controller: controller ?? TextEditingController(),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Colors.grey, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Colors.grey, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: DColors.primary, width: 2),
          ),
        ),
        onChanged: (value) {
          if (onChange != null) {
            int intValue = int.tryParse(value) ?? 0;
            onChange!(intValue);
          }
        },
        style: Theme.of(context).textTheme.bodyLarge!,
        enableInteractiveSelection: false,
      ),
    );
  }
}
