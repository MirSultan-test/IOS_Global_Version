// Stateful Dialog Widget
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class ForgetPasswordDialog extends StatefulWidget {
  @override
  _ForgetPasswordDialogState createState() => _ForgetPasswordDialogState();
}

class _ForgetPasswordDialogState extends State<ForgetPasswordDialog> {
  int selectedOption = 0;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    '${AppLocalizations.of(context)?.forgetPassword}',
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),

                  ),
                ),
                // Align(
                //   alignment: Alignment.centerRight,
                //   child: IconButton(
                //     onPressed: () => Navigator.of(context).pop(),
                //     icon: Icon(Icons.close, size: 24.sp),
                //     padding: EdgeInsets.zero,
                //     constraints: BoxConstraints(),
                //   ),
                // ),
              ],
            ),
            SizedBox(height: 16.h),

            // Subtitle
            // Text(
            //   'Choose your preferred method to reset your password',
            //   style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            //     color: Colors.grey[600],
            //     fontSize: 14.sp,
            //   ),
            //   textAlign: TextAlign.center,
            // ),
            // SizedBox(height: 24.h),

            // Option Selection
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  // Email Option
                  RadioListTile<int>(
                    value: 0,
                    groupValue: selectedOption,
                    onChanged: (value) {
                      setState(() {
                        selectedOption = value!;
                      });
                    },
                    title: Row(
                      children: [
                        Icon(Icons.email_outlined, size: 20.sp,color: DColors.primary,),
                        SizedBox(width: 8.w),
                        Text(
                          '${AppLocalizations.of(context)?.email}',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ],
                    ),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                  Divider(height: 1, color: Colors.grey[300]),

                  // Phone Option
                  RadioListTile<int>(
                    value: 1,
                    groupValue: selectedOption,
                    onChanged: (value) {
                      setState(() {
                        selectedOption = value!;
                      });
                    },
                    title: Row(
                      children: [
                        Icon(Icons.phone_outlined, size: 20.sp,color: DColors.primary,),
                        SizedBox(width: 8.w),
                        Text(
                          '${AppLocalizations.of(context)?.phoneNumber}',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ],
                    ),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Input Field
            Form(
              key: _formKey,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                child: selectedOption == 0
                    ? _buildEmailField()
                    : _buildPhoneField(),
              ),
            ),
            SizedBox(height: 24.h),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)?.cancel}',
                      style: TextStyle(fontSize: 16.sp,color: DColors.primary),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleForgetPassword,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Text(
                      '${AppLocalizations.of(context)?.sendCode}',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      key: ValueKey('email'),
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        // labelText: 'Email Address',
        hintText: '${AppLocalizations.of(context)?.enterYourEmailAddress}',
        prefixIcon: Icon(Icons.email_outlined,color: DColors.primary,),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '${AppLocalizations.of(context)?.pleaseEnterYourEmailAddress}';
        }
        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return '${AppLocalizations.of(context)?.pleaseEnterValidEmailAddress}';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      key: ValueKey('phone'),
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        labelText: '${AppLocalizations.of(context)?.phoneNumber}',
        hintText: '${AppLocalizations.of(context)?.enterYourPhoneNumber}',
        prefixIcon: Icon(Icons.phone_outlined,color: DColors.primary,),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '${AppLocalizations.of(context)?.pleaseEnterYourPhoneNumber}';
        }
        if (value.length < 10) {
          return '${AppLocalizations.of(context)?.pleaseEnterValidPhoneNumber}';
        }
        return null;
      },
    );
  }

  void _handleForgetPassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(Duration(seconds: 2));

      // Handle the forget password logic here
      String contactInfo = selectedOption == 0
          ? _emailController.text.trim()
          : _phoneController.text.trim();

      String method = selectedOption == 0 ? '${AppLocalizations.of(context)?.email}' : '${AppLocalizations.of(context)?.phone}';

      // Close dialog and show success message
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)?.resetCodeSendToYour} $method ${AppLocalizations.of(context)?.scfly}!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // TODO: Navigate to OTP verification screen or handle API response
      print('Reset code sent to $contactInfo via $method');

    } catch (e) {
   DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.failedToSendResetCodePleaseTryAgain}");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}