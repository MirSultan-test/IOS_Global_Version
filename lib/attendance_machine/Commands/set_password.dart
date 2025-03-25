import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../default/toaster.dart';
import '../utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SetupPassword extends StatefulWidget {
  const SetupPassword({super.key});

  @override
  State<SetupPassword> createState() => _SetupPasswordState();
}

class _SetupPasswordState extends State<SetupPassword> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController(); // Added controller for confirm password

  Future<void> _setPassword() async {
    try {
      String password = passwordController.text;
      String confirmPassword = confirmPasswordController.text;

      // Validate if password and confirm password match
      if (password != confirmPassword) {
        Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
        return; // Exit function if passwords don't match
      }

      // Ensure the password is of valid length (6 digits)
      if (password.length != 6) {
        Toaster.error(AppLocalizations.of(context)!.passwordMust6Digits);
        return;
      }

      // Convert password to byte array
      List<int> passwordBytes = password.split('').map(int.parse).toList();

      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x04, 0x53, // Fixed header
        ...passwordBytes
      ];

      // Send command to the printer twice
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(commandBytes);
      await characteristic.write(commandBytes);

      passwordController.clear();
      confirmPasswordController.clear(); // Clear the confirm password field

      Navigator.pop(context);

      Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      Toaster.success(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: appBar2(AppLocalizations.of(context)!.setPassword, context),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.setPasswordSetupKey,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  SizedBox(
                    width: 100.h,
                    child: Text(AppLocalizations.of(context)!.password),
                  ),
                  SizedBox(width: 10.h),
                  Expanded(
                    child: SizedBox(
                      width: 200.h,
                      child: TextField(
                        controller: passwordController,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                        ],
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.enterPassword,
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true, // Optional: Hide password characters
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  SizedBox(
                    width: 100.h,
                    child: Text(AppLocalizations.of(context)!.confirmPassword),
                  ),
                  SizedBox(width: 10.h),
                  Expanded(
                    child: SizedBox(
                      width: 200.h,
                      child: TextField(
                        controller: confirmPasswordController, // Use a separate controller
                        inputFormatters: [

                          LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                        ],
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.confirmPassword,
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true, // Optional: Hide password characters
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text(
                AppLocalizations.of(context)!.details,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
              ),
              SizedBox(height: 10.h),
               Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD1}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD2}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD3}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD4}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD5}'),
                    TextSpan(text: '\n${AppLocalizations.of(context)!.passwordD6}'),
                  ],
                ),
              ),
              SizedBox(height: 60.h),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    _setPassword();
                  },
                  child: Text(
                    AppLocalizations.of(context)!.set,
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
