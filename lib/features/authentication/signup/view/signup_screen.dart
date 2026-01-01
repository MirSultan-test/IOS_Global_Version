import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../../common_function/style/input_field/input_field.dart';
import '../../../../utility/formated_validation/formated_validation.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/authentication/signup/provider/signup_provider.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final validation = DValidation();
    return ChangeNotifierProvider(
      create: (context) => SignUpProvider(),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: REdgeInsets.all(DSizes.paddingLg),
              child: Consumer<SignUpProvider>(
                builder: (context, signUpProvider, child) {
                  return Form(
                    key: signUpProvider.signUpFormKey,
                    child: Column(
                      children: [
                        SizedBox(height: 184.h),

                        // head line text
                        Text(AppLocalizations.of(context)!.createNewAccount,
                            style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 22.sp)),
                        SizedBox(height: DSizes.defaultSpace.h),

                        // username field
                        InputEditText(
                          controller: signUpProvider.userNameController,
                          hintText: AppLocalizations.of(context)!.userName,
                          textInputType: TextInputType.text,
                          validator: (value) => validation.validateEmptyText("${AppLocalizations.of(context!)!.firstName}", value),
                        ),
                        SizedBox(height: DSizes.spaceBtwInputFields.h),

                        // email field
                        InputEditText(
                          controller: signUpProvider.emailController,
                          hintText: AppLocalizations.of(context)!.email,
                          textInputType: TextInputType.emailAddress,
                          validator: validation.validateEmail,
                        ),
                        SizedBox(height: DSizes.spaceBtwInputFields.h),

                        // password field
                        InputEditText(
                          controller: signUpProvider.passwordController,
                          hintText: AppLocalizations.of(context)!.password,
                          textInputType: TextInputType.text,
                          isPass: !signUpProvider.isPasswordVisible,
                          suffix: IconButton(
                            onPressed: () => signUpProvider.setPasswordVisible(),
                            icon: Image.asset(
                              signUpProvider.isPasswordVisible
                                  ? 'assets/icons/password_visible_icon.png'
                                  : 'assets/icons/pass_icon.png',
                              color: Colors.black,
                              width: 24.w,
                              height: 24.h,
                            ),
                          ),
                          validator: validation.validatePassword,
                        ),
                        SizedBox(height: DSizes.spaceBtwInputFields.h),

                        // confirm password field
                        InputEditText(
                          controller: signUpProvider.confirmPasswordController,
                          hintText: AppLocalizations.of(context)!.confirmPassword,
                          textInputType: TextInputType.text,
                          isPass: !signUpProvider.isConfirmPasswordVisible,
                          suffix: IconButton(
                            onPressed: () => signUpProvider.setConfirmPasswordVisible(),
                            icon: Image.asset(
                              signUpProvider.isConfirmPasswordVisible
                                  ? 'assets/icons/password_visible_icon.png'
                                  : 'assets/icons/pass_icon.png',
                              color: Colors.black,
                              width: 24.w,
                              height: 24.h,
                            ),
                          ),
                          validator: (value) =>
                              validation.validateConfirmPassword(value, signUpProvider.passwordController.text),
                        ),
                        SizedBox(height: 40.h),

                        // created account button
                        PrimaryButton(
                          height: DSizes.buttonHeight,
                          isLoading: signUpProvider.isLoading,
                          onPressed: () => signUpProvider.performSignUp(context),
                          tittleText: Text(AppLocalizations.of(context)!.createAccount),
                        ),
                        SizedBox(height: DSizes.defaultSpace.h),

                        // already login button
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "${AppLocalizations.of(context)!.alreadyHaveAccount} ",
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14.sp),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)!.logIn,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge!
                                    .copyWith(color: DColors.textSecondary, fontSize: 16.sp),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.pushReplacementNamed(context, RouteNames.signInScreen);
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
}
