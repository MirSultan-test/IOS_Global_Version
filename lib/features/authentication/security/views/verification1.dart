import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../face_attendance_features/services/email_verification_service.dart';

class Verification1 extends StatefulWidget {
  final String useEmail;
  const Verification1({super.key, required this.useEmail});

  @override
  State<Verification1> createState() => _Verification1State();
}

class _Verification1State extends State<Verification1> {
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

  void _handlePaste(String pastedText) {
    // Remove any non-alphanumeric characters
    String cleanText = pastedText.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

    if (cleanText.length >= 6) {
      firstContontroller.text = cleanText[0];
      secondContontroller.text = cleanText[1];
      thirdContontroller.text = cleanText[2];
      fourthContontroller.text = cleanText[3];
      fifthContontroller.text = cleanText[4];
      sixthControlller.text = cleanText[5];
      sixthFocus.requestFocus();
    } else {
      // Fill available characters
      final controllers = [
        firstContontroller,
        secondContontroller,
        thirdContontroller,
        fourthContontroller,
        fifthContontroller,
        sixthControlller
      ];

      for (int i = 0; i < cleanText.length && i < 6; i++) {
        controllers[i].text = cleanText[i];
      }

      if (cleanText.isNotEmpty && cleanText.length < 6) {
        final focuses = [firstFocus, secondFocus, thirdFocus, fourthFocus, fifthFocus, sixthFocus];
        focuses[cleanText.length].requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Verification',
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
              'Verification Code',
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
                'Please enter the code we sent to your ${widget.useEmail}',
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOtpField(firstContontroller, firstFocus, secondFocus),
                SizedBox(width: 15.w),
                _buildOtpField(secondContontroller, secondFocus, thirdFocus),
                SizedBox(width: 15.w),
                _buildOtpField(thirdContontroller, thirdFocus, fourthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(fourthContontroller, fourthFocus, fifthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(fifthContontroller, fifthFocus, sixthFocus),
                SizedBox(width: 15.w),
                _buildOtpField(sixthControlller, sixthFocus, null),
              ],
            ),
            SizedBox(height: 30.h),
            InkWell(
              onTap: () async {
                if(codeSendingAgain) {
                  return;
                }
                CustomAlertDialog().showAlertCircular('Sending..');
                setState(() {
                  codeSendingAgain = true;
                });
                bool success = await EmailVerificationService().resendVerification(
                    email: widget.useEmail,
                    password: LocalData.password
                );
                if(success) {
                  DSnackBar.successSnackBar(title: "Code sent successfully");
                } else {
                  DSnackBar.errorSnackBar(title: "Something went wrong");
                }
                Navigator.pop(context);
                setState(() {
                  codeSendingAgain = false;
                });
              },
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Resend Code',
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
              "Verify & Save",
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
      DSnackBar.successSnackBar(title: 'Email verified successfully');
      Navigator.pop(context);
    } else {
      DSnackBar.errorSnackBar(title: 'Invalid verification code');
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
        ],
        maxLength: 6,
        enabled: !isLoading,
        decoration: otpInputDecoration(),
        onChanged: (value) {
          // Check for paste (multiple characters at once)
          if (value.length > 1) {
            _handlePasteFromField(value, controller);
            return;
          }

          if (value.isNotEmpty && nextFocus != null) {
            nextFocus.requestFocus();
          } else if (value.isEmpty) {
            // Handle backspace - move to previous field
            if (controller == secondContontroller) {
              firstFocus.requestFocus();
            } else if (controller == thirdContontroller) {
              secondFocus.requestFocus();
            } else if (controller == fourthContontroller) {
              thirdFocus.requestFocus();
            } else if (controller == fifthContontroller) {
              fourthFocus.requestFocus();
            } else if (controller == sixthControlller) {
              fifthFocus.requestFocus();
            }
          }
        },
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