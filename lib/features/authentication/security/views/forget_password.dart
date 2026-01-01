import 'package:com.grozziie.printer/features/authentication/security/views/verification.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/verification1.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/email_verification_service.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../route/route_name.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Forget Password',style: TextStyle(
          color: Colors.black.withOpacity(0.6),
          fontSize: 20.sp,
        ),),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
Spacer(flex: 1,),
            Text('Enter Email Address',style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16.sp,color: DColors.primary,),),
            SizedBox(height: 10.h,),
            Align(
              alignment: Alignment.center,
              child: Text(
                'Please enter your email address to get verification code',
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 30.h,),
            TextFormField(
              style: TextStyle(
                fontSize: 12.sp,
                color: DColors.fBlack,
              ),
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                counterText: '',
                hintText: "user@gmail.com",
                hintStyle: TextStyle(fontSize: 12.sp, color: DColors.grey),
                floatingLabelBehavior: FloatingLabelBehavior.never,
                labelStyle: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.black.withOpacity(0.6),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: Color(0x66004368)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: BorderSide(color: DColors.primary),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: BorderSide(color: Color(0xFFC90033)),
                ),
              ),

              validator: (value) {
                if (value!=null&&value.isNotEmpty&&
                    !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                        .hasMatch(value!.trim())) {
                  return "Enter a valid email address";
                }
                return null;
              },
            ),
            Spacer(flex: 2,),

          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed:(){
              _showConfirmationDialog(context,email:emailController.text);
            },
            label: Text(
              "Send",
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF004368),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.w),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context, {required String email}) {
    bool isLoading = false; // Move this OUTSIDE the builder

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter DState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Avatar with question mark
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade100,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          DIcons.sure,
                          height: 30.sp,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title text
                    Text(
                      'Forget Password?',
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                        fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                        color: DColors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // Description text
                    Text(
                      'You have to verify your email address ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                        fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
                        color: DColors.black.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Skip button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              foregroundColor: DColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Skip'),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Verify button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                              DState(() {
                                isLoading = true;
                              });

                              await sendCodeToThatEmail(
                               email:email
                              );

                              DState(() {
                                isLoading = false;
                              });

                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(width: 1, color: DColors.primary),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ).copyWith(
                              side: MaterialStateProperty.all(
                                BorderSide(width: 1, color: DColors.primary),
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
                                : const Text('Verify'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  Future<void> sendCodeToThatEmail({required String email})
  async {
    bool success = await EmailVerificationService().forgotPassword(email: email);
    if (success) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>Verification1(useEmail: email)));
    } else {
      DSnackBar.informationSnackBar(title: 'Your email is not valid');
    }
  }
}
