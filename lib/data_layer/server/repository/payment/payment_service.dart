import 'dart:convert';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utility/url_launcher/url_launcher.dart';

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  Future<void> makePayment({required BuildContext context, required String paymentUrl}) async {
    try {
      await DUrlLauncherHelper.launchWebsite(paymentUrl, mode: LaunchMode.inAppBrowserView);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<Map<String, int>> fetchPdfAmount({required String endPoint}) async {
    final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      int allowMarkPdf = jsonResponse['allowMark'];

      // Extract the region code from the language code
      String regionCode = LocalData.languageCode.split('-').last;

      // Find a key in the JSON that matches the region code
      String? matchedKey = jsonResponse.keys.firstWhere(
        (key) => key.substring(0, 2).toUpperCase() == regionCode,
        orElse: () => 'SGD',
      );

      // Return both allowMarkPdf and matched key's value
      return {
        'allowMarkPdf': allowMarkPdf,
        'pdfAmount': jsonResponse[matchedKey],
      };
    } else {
      throw Exception('Failed to load PDF amount');
    }
  }

  Future<bool> isPaymentValid({required String endPoint, required String userEmail}) async {
    try {
      final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint + userEmail));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        int paymentStatus = jsonResponse['paymentStatus'];
        String? paymentTime = jsonResponse['paymentTime'];

        // Save API response to local storage
        await _savePaymentInfoToLocal(paymentStatus, paymentTime);

        // Validate the fetched payment information
        return _validatePayment(paymentStatus, paymentTime);
      } else {
        throw Exception('Failed to fetch payment information');
      }
    } catch (e) {
      debugPrint("API error: $e. Falling back to local data.");

      // Fetch data from local storage in case of an API failure
      final localData = await _getPaymentInfoFromLocal();
      if (localData != null) {
        int paymentStatus = localData['paymentStatus'];
        String? paymentTime = localData['paymentTime'];
        return _validatePayment(paymentStatus, paymentTime);
      } else {
        debugPrint("Error: No local data found.");
        return false;
      }
    }
  }

  /// Local Storage save data
  Future<void> _savePaymentInfoToLocal(int paymentStatus, String? paymentTime) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('paymentStatus', paymentStatus);
    if (paymentTime != null) {
      prefs.setString('paymentTime', paymentTime);
    }
  }

  Future<Map<String, dynamic>?> _getPaymentInfoFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('paymentStatus') && prefs.containsKey('paymentTime')) {
      return {
        'paymentStatus': prefs.getInt('paymentStatus'),
        'paymentTime': prefs.getString('paymentTime'),
      };
    }
    return null;
  }

  bool _validatePayment(int paymentStatus, String? paymentTime) {
    if (paymentStatus == 1) {
      if (paymentTime != null) {
        // Parse and check if within 1 year
        DateTime paymentDate = DateTime.parse(paymentTime);
        DateTime currentDate = DateTime.now();
        Duration difference = currentDate.difference(paymentDate);

        // Check if payment is within 1 year (365 days)
        if (difference.inDays <= 365) {
          return true;
        }
      } else {
        debugPrint("Error: paymentTime is null in the local data.");
      }
    }
    return false;
  }

  /// Show plan dialog
  Future<void> showPaymentDialog({required BuildContext context, required int pdfAmount, required String userEmail}) async {
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text('Active Plan', style: Theme.of(context).textTheme.titleSmall!.copyWith(color: primaryBlue)),
          ),
          content: SizedBox(
            width: 250,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "\$",
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 40,
                          color: primaryBlue,
                        ),
                      ),
                      TextSpan(
                        text: pdfAmount.toString(),
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 60,
                          color: primaryBlue,
                        ),
                      ),
                      TextSpan(
                        text: "/Year",
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 30,
                          color: primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                Text("Upgrade to our 1-year plan and unlock \n Premium selection",
                    style: TextStyle(fontFamily: pRegular, fontSize: 12.sp), textAlign: TextAlign.center, maxLines: 2),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(DSizes.spaceBtwItems),
              child: Center(
                  child: PrimaryButton(
                      height: DSizes.buttonHeight,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        PaymentService.instance
                            .makePayment(context: dialogContext, paymentUrl: 'https://grozziieget.zjweiting.com:3090/');
                      },
                      tittleText: Text(
                        'Start plan for 1 year',
                      ))),
            ),
          ],
        );
      },
    );
  }
}
