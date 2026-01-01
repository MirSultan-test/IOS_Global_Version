import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../utility/app_style.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import '../../../../common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../../common_function/style/input_field/input_field.dart';
import '../../../../utility/formated_validation/formated_validation.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/features/authentication/signing/provider/signing_provider.dart';

import '../../../face_attendance_features/widgets/forget_password_dialog.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final validation = DValidation();
    return ChangeNotifierProvider(
      create: (context) => SignInProvider(),
      child: Scaffold(
        body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xff0798E9).withAlpha(80),
                Colors.transparent,
                Color(0xff0798E9).withAlpha(80),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: REdgeInsets.all(DSizes.paddingLg),
              child: Consumer<SignInProvider>(
                builder: (context, signInProvider, child) {
                  return Form(
                    key: signInProvider.signInFormKey,
                    child: Column(
                      children: [
                        // App Icon
                        Padding(padding: EdgeInsets.all(102), child: Image.asset(loginAppIcon)),

                        // login text
                        Text(
                          AppLocalizations.of(context)!.logIn,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(color: DColors.textSecondary, fontSize: 22.sp),
                        ),
                        SizedBox(height: DSizes.defaultSpace.h),

                        // input email
                        InputEditText(
                          controller: signInProvider.emailController,
                          hintText: AppLocalizations.of(context)!.email,
                          textInputType: TextInputType.emailAddress,
                          validator: validation.validateEmail,
                        ),
                        SizedBox(height: DSizes.spaceBtwInputFields.h),

                        // input password
                        InputEditText(
                          controller: signInProvider.passwordController,
                          hintText: AppLocalizations.of(context)!.password,
                          textInputType: TextInputType.text,
                          isPass: !signInProvider.isPasswordVisible,
                          suffix: IconButton(
                            onPressed: () => signInProvider.setPasswordVisible(),
                            icon: Image.asset(
                              signInProvider.isPasswordVisible
                                  ? 'assets/icons/password_visible_icon.png'
                                  : 'assets/icons/pass_icon.png',
                              color: Colors.black,
                              width: 24.w,
                              height: 24.h,
                            ),
                          ),
                          //validator: validation.validatePassword,
                        ),
                        SizedBox(height: DSizes.spaceBtwInputFields.h),

                        // forget password
                        InkWell(
                            onTap: () {
                              // DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.fMessage);
                              // Navigator.pushNamed(context, RouteNames.forgetPassword);
                            },
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppLocalizations.of(context)!.forgetPassword,
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14.sp),
                              ),
                            )),
                        SizedBox(height: 66.h),

                        // login button
                        PrimaryButton(
                          //width: 162.w,
                          height: DSizes.buttonHeight,
                          isLoading: signInProvider.isLoading,
                          onPressed: () => signInProvider.performSignIn(context),
                          tittleText: Text(AppLocalizations.of(context)!.logIn),
                        ),
                        SizedBox(height: DSizes.defaultSpace.h),

                        // created account
                        //Spacer(),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "${AppLocalizations.of(context)!.doNotHaveAccount}? ",
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14.sp),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)!.createAccount,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge!
                                    .copyWith(color: DColors.textSecondary, fontSize: 16.sp),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.pushNamed(context, RouteNames.signUpScreen);
                                  },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Method to show the forget password dialog
  void _showForgetPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return ForgetPasswordDialog();
      },
    );
  }
}
