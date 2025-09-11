import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utility/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InputEditText extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isPass;
  final TextInputType textInputType;
  final Widget? prefix;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const InputEditText({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPass = false,
    required this.textInputType,
    this.prefix,
    this.suffix,
    this.validator, this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100,
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.all(10),
          hintText: hintText,
          prefixIcon: prefix,
          suffixIcon: suffix,
          border: InputBorder.none,
        ),
        keyboardType: textInputType,
        obscureText: isPass,
        validator: validator,
        inputFormatters: inputFormatters,
        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal, color: DColors.black), // input text style
      ),
    );
  }
}
