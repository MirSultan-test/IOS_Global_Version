import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/constants/colors.dart';



class ConfirmPasswordDialog extends StatefulWidget {
  const ConfirmPasswordDialog({super.key});

  @override
  State<ConfirmPasswordDialog> createState() => _ConfirmPasswordDialogState();
}

class _ConfirmPasswordDialogState extends State<ConfirmPasswordDialog> {
  bool isObscure1 = true;
  bool isObscure2 = true;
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
            SizedBox(height: 5),
            TextField(
              controller: passwordController,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(
                filled: true,
                fillColor: Color(0x999E9B9B),
                suffixIcon: IconButton(
                  icon: SvgPicture.asset(
                    isObscure1
                        ? 'assets/icons/eye_close.svg'
                        : 'assets/icons/eye_open.svg',
                    color:DColors.primary,
                  ),
                  // icon: Icon(
                  //   isObscure ? Icons.visibility_off : Icons.visibility,
                  // ),
                  onPressed: () {
                    setState(() => isObscure1 = !isObscure1);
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
            SizedBox(height: 20.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${AppLocalizations.of(context)?.confirmPassword}",
                style: TextStyle(
                  color: DColors.primary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: passwordController,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(
                filled: true,
                fillColor: Color(0x999E9B9B),
                suffixIcon: IconButton(
                  icon: SvgPicture.asset(
                    isObscure2
                        ? 'assets/icons/eye_close.svg'
                        : 'assets/icons/eye_open.svg',
                    color:DColors.primary,
                  ),
                  // icon: Icon(
                  //   isObscure ? Icons.visibility_off : Icons.visibility,
                  // ),
                  onPressed: () {
                    setState(() => isObscure2 = !isObscure2);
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
            SizedBox(height: 48.h),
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
                child: Text(
                  '${AppLocalizations.of(context)?.submit}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,

                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}