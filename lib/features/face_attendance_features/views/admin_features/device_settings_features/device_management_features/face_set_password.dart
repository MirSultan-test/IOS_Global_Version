import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../../localData/face_localdata.dart';

class FaceSetPassword extends StatefulWidget {
  final BluetoothDevice bDevice;
  final String macId;
  const FaceSetPassword({super.key,required this.bDevice,required this.macId});

  @override
  State<FaceSetPassword> createState() => Face_SepPasswordState();
}

class Face_SepPasswordState extends State<FaceSetPassword> {
  bool searchingForDevice = true;
  StreamSubscription? _scanSubscription;
  final List<ScanResult> _scanResults = [];
  static const int SCAN_TIMEOUT_SECONDS = 6;
  static const String DEVICE_SEARCH_KEY = "";
  final targetDeviceName = FaceLocalData.adminMacId;
  bool btnLoading = false;
  List<int> ReadValue = [];
  var tryConnectTimes = 0;
  final passwordController = TextEditingController();
  final confirmPasswordController =
      TextEditingController();

  Future<void> _setPassword() async {
    try {
      String password = passwordController.text;
      String confirmPassword = confirmPasswordController.text;

      if (password != confirmPassword) {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.passwordNotMatch);
        return; // Exit function if passwords don't match
      }
      if (password.length != 6) {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.passwordMust6Digits);
        return;
      }
      try {
        if (!BluetoothConstants.connectedDevice!.isConnected) {
          BluetoothConstants.connectedDevice!.connect();
        }
      } catch (e) {
        print('try to connect again problem: $e');
      }

      List<int> passwordBytes = password.split('').map(int.parse).toList();
      List<int> emailBytes = utf8.encode(LocalData.userEmail.toLowerCase());

      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x04, 0x53, // Fixed header
        ...passwordBytes,
        ...emailBytes,
        0x0A
      ];

      // Send command to the printer twice
      try {
        var characteristic =
            await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
        await characteristic.write(commandBytes);
        await characteristic.write(commandBytes);
      } catch (e) {
        print('ErrorHappendDuringPasswordChange');
        return;
      }

      final prefs = await SharedPreferences.getInstance();

      FaceLocalData.addDeviceCredential(widget.macId, password);
      print('credential : ${FaceLocalData.deviceCredentials}');
      // prefs.setString('savedPasswordFace',password );
      // FaceLocalData.adminPassword = password;
      FaceLocalData.saveAdminData();

      passwordController.clear();
      confirmPasswordController.clear(); // Clear the confirm password field

      Navigator.pop(context);

      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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
      onTap: ()=> FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar:
            DAppBar.appBar(context, AppLocalizations.of(context)!.setPassword),
        body:  Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.setPasswordSetupKey,
                        style: Theme.of(context).textTheme.titleSmall),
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
                                LengthLimitingTextInputFormatter(
                                    6), // Limit input to 6 digits
                              ],
                              decoration: InputDecoration(
                                labelText:
                                    AppLocalizations.of(context)!.enterPassword,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.never,
                                border: OutlineInputBorder(),
                              ),
                              obscureText: false,
                              // Optional: Hide password characters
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
                          child:
                              Text(AppLocalizations.of(context)!.confirmPassword),
                        ),
                        SizedBox(width: 10.h),
                        Expanded(
                          child: SizedBox(
                            width: 200.h,
                            child: TextField(
                              controller: confirmPasswordController,
                              // Use a separate controller
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(
                                    6), // Limit input to 6 digits
                              ],
                              decoration: InputDecoration(
                                labelText:
                                    AppLocalizations.of(context)!.confirmPassword,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.never,
                                border: OutlineInputBorder(),
                              ),
                              obscureText: false,
                              // Optional: Hide password characters
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Text(AppLocalizations.of(context)!.details,
                        style: Theme.of(context).textTheme.titleSmall),
                    SizedBox(height: DSizes.spaceBtwItems),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                              text: AppLocalizations.of(context)!.passwordD1),
                          TextSpan(
                              text:
                                  '\n${AppLocalizations.of(context)!.passwordD2}'),
                          TextSpan(
                              text:
                                  '\n${AppLocalizations.of(context)!.passwordD3}'),
                          TextSpan(
                              text:
                                  '\n${AppLocalizations.of(context)!.passwordD4}'),
                          TextSpan(
                              text:
                                  '\n${AppLocalizations.of(context)!.passwordD5}'),
                          TextSpan(
                              text:
                                  '\n${AppLocalizations.of(context)!.passwordD6}'),
                        ],
                      ),
                    ),
                    Spacer(),

                  ],
                ),
              ),
        bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
          child: PrimaryButton(
            height: DSizes.buttonHeight,
            onPressed: () {
              _setPassword();
            },
            tittleText: Text(AppLocalizations.of(context)!.set),
          ),
        ),
      ),
    );
  }
}
