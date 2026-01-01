import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../face_attendance_features/services/email_verification_service.dart';

class Verification extends StatefulWidget {
  final String useEmail;
  const Verification({super.key, required this.useEmail});

  @override
  State<Verification> createState() => _VerificationState();
}

class _VerificationState extends State<Verification> {
  final firstContontroller = TextEditingController();
  final secondContontroller = TextEditingController();
  final thirdContontroller = TextEditingController();
  final fourthContontroller = TextEditingController();
  final fifthContontroller = TextEditingController();
  final sixthControlller = TextEditingController();

  final firstFocus = FocusNode();
  final secondFocus = FocusNode();
  final thirdFocus = FocusNode();
  final fourthFocus = FocusNode();
  final fifthFocus = FocusNode();
  final sixthFocus = FocusNode();

  bool isLoading = false;
  bool codeSendingAgain = false;

  @override
  void dispose() {
    firstContontroller.dispose();
    secondContontroller.dispose();
    thirdContontroller.dispose();
    fourthContontroller.dispose();
    fifthContontroller.dispose();
    sixthControlller.dispose();

    firstFocus.dispose();
    secondFocus.dispose();
    thirdFocus.dispose();
    fourthFocus.dispose();
    fifthFocus.dispose();
    sixthFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    print("comeVerification");
    super.initState();
  }

  void _handlePasteFromField(String pastedText, TextEditingController currentController) {
    // Remove any non-alphanumeric characters
    String cleanText = pastedText.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

    // Clear all fields first
    firstContontroller.clear();
    secondContontroller.clear();
    thirdContontroller.clear();
    fourthContontroller.clear();
    fifthContontroller.clear();
    sixthControlller.clear();

    // Fill fields based on cleaned text length
    final controllers = [
      firstContontroller,
      secondContontroller,
      thirdContontroller,
      fourthContontroller,
      fifthContontroller,
      sixthControlller
    ];

    final focuses = [
      firstFocus,
      secondFocus,
      thirdFocus,
      fourthFocus,
      fifthFocus,
      sixthFocus
    ];

    int charsToFill = cleanText.length > 6 ? 6 : cleanText.length;

    for (int i = 0; i < charsToFill; i++) {
      controllers[i].text = cleanText[i];
    }

    // Move focus to the next empty field or last field if all filled
    if (charsToFill < 6) {
      focuses[charsToFill].requestFocus();
    } else {
      focuses[5].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.verification,
          style: TextStyle(
            color: Colors.black.withOpacity(0.6),
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Spacer(flex: 1),
            CircleAvatar(
              backgroundColor: DColors.primary.withOpacity(0.1),
              radius: 80.h,
              child: SvgPicture.asset(
                DIcons.verificaition_icon,
                height: 100.h,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              AppLocalizations.of(context)!.verificationCode,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: DColors.primary,
              ),
            ),
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.center,
              child: Text(
                '${AppLocalizations.of(context)!.pleaseEnterTheCode}"${widget.useEmail}"',
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOtpField(firstContontroller, firstFocus, null, secondFocus),
                SizedBox(width: 15.w),
                _buildOtpField(secondContontroller, secondFocus, firstFocus, thirdFocus),
                SizedBox(width: 15.w),
                _buildOtpField(thirdContontroller, thirdFocus, secondFocus, fourthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(fourthContontroller, fourthFocus, thirdFocus, fifthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(fifthContontroller, fifthFocus, fourthFocus, sixthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(sixthControlller, sixthFocus, fifthFocus, null),
              ],
            ),
            SizedBox(height: 30.h),
            InkWell(
              onTap: () async {
                if(codeSendingAgain) {
                  return;
                }
                CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.sending}..');
                setState(() {
                  codeSendingAgain = true;
                });
                bool success = await EmailVerificationService().resendVerification(
                    email: widget.useEmail,
                    password: LocalData.password
                );
                if(success) {
                  DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.codeSentSuccessfully);
                } else {
                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
                }
                Navigator.pop(context);
                setState(() {
                  codeSendingAgain = false;
                });
              },
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  AppLocalizations.of(context)!.resendCode,
                  style: TextStyle(color: DColors.primary, fontSize: 14.sp),
                ),
              ),
            ),
            Spacer(flex: 2),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
              setState(() {
                isLoading = true;
              });

              await sendCodeToApi(
                  code: "${firstContontroller.text}${secondContontroller.text}${thirdContontroller.text}${fourthContontroller.text}${fifthContontroller.text}${sixthControlller.text}"
              );

              setState(() {
                isLoading = false;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF004368),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.w),
              ),
            ),
            child: isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Text(
              AppLocalizations.of(context)!.verifyAndSave,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> sendCodeToApi({required String code}) async {
    bool success = await EmailVerificationService().verifyUser(code: code);
    if(success) {
      firstContontroller.clear();
      secondContontroller.clear();
      thirdContontroller.clear();
      fourthContontroller.clear();
      fifthContontroller.clear();
      sixthControlller.clear();
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.feedback);
      Navigator.pop(context);
      Navigator.pop(context);
    } else {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.invalidVerificationCode);
      firstContontroller.clear();
      secondContontroller.clear();
      thirdContontroller.clear();
      fourthContontroller.clear();
      fifthContontroller.clear();
      sixthControlller.clear();
    }
  }

  Widget _buildOtpField(
      TextEditingController controller,
      FocusNode currentFocus,
      FocusNode? previousFocus,
      FocusNode? nextFocus,
      ) {
    return Container(
      height: 50.h,
      width: 40.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: DColors.primary.withOpacity(0.3),
          width: 1.2,
        ),
      ),
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (event) {
          // Handle backspace/delete key press
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace) {
            if (controller.text.isEmpty && previousFocus != null) {
              // If field is empty and backspace is pressed, move to previous field
              previousFocus.requestFocus();
            }
          }
        },
        child: TextField(
          controller: controller,
          focusNode: currentFocus,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: DColors.primary,
          ),
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            LengthLimitingTextInputFormatter(1),
          ],
          enabled: !isLoading,
          decoration: otpInputDecoration(),
          onChanged: (value) {
            if (value.isNotEmpty) {
              // Move to next field when a character is entered
              if (nextFocus != null) {
                nextFocus.requestFocus();
              }
            }
          },
          onTap: () {
            // When field is tapped, select all text for easy replacement
            controller.selection = TextSelection(
              baseOffset: 0,
              extentOffset: controller.text.length,
            );
          },
        ),
      ),
    );
  }
}

InputDecoration otpInputDecoration() {
  return const InputDecoration(
    counterText: '',
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
  );
}