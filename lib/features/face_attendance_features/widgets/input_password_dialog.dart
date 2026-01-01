import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class InputPasswordDialog extends StatefulWidget {
  const InputPasswordDialog({super.key});

  @override
  State<InputPasswordDialog> createState() => _InputPasswordDialogState();
}

class _InputPasswordDialogState extends State<InputPasswordDialog> {
  bool isObscure = true;
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${AppLocalizations.of(context)?.inputPassword}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                color: DColors.primary,
              ),
            ),
            SizedBox(height: 38.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${AppLocalizations.of(context)?.password}",
                style: TextStyle(
                  color: DColors.primary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            SizedBox(height: 5,),
            TextField(
              controller: passwordController,
              obscureText: isObscure,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(



                filled: true,
                fillColor: Color(0xFF9E9B9B),
                suffixIcon: IconButton(
                  icon: SvgPicture.asset(isObscure ?'assets/icons/eye_close.svg' : 'assets/icons/eye_open.svg',color:DColors.primary,),
                  // icon: Icon(
                  //   isObscure ? Icons.visibility_off : Icons.visibility,
                  // ),
                  onPressed: () {
                    setState(() => isObscure = !isObscure);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: BorderSide.none,
                ),
              ),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: DColors.primary,
              ),
            ),
            SizedBox(height: 128.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, passwordController.text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child:  Text(
                  '${AppLocalizations.of(context)?.submit}',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize:16.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}