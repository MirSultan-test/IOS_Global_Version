import 'dart:convert';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_style.dart';

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  final baseUrl = "https://grozziieget.zjweiting.com:8033/tht/";

  Future<void> makePayment({required BuildContext context, required String paymentUrl}) async {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WebViewPage(url: paymentUrl),
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // Future<int> fetchPdfAmount({required String endPoint}) async {
  //   final response = await http.get(Uri.parse(baseUrl + endPoint));
  //
  //   if (response.statusCode == 200) {
  //     final jsonResponse = jsonDecode(response.body);
  //
  //     // Extract the region code from the language code
  //     String regionCode = UserData.languageCode.split('-').last;
  //
  //     // Find a key in the JSON that matches the region code
  //     String? matchedKey = jsonResponse.keys.firstWhere(
  //           (key) => key.substring(0, 2).toUpperCase() == regionCode,
  //       orElse: () => 'SGD',
  //     );
  //
  //     // Return the value corresponding to the matched key
  //     return jsonResponse[matchedKey];
  //   } else {
  //     throw Exception('Failed to load PDF amount');
  //   }
  // }

  Future<Map<String, int>> fetchPdfAmount({required String endPoint}) async {
    final response = await http.get(Uri.parse(baseUrl + endPoint));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      int allowMarkPdf = jsonResponse['allowMark'];

      // Extract the region code from the language code
      String regionCode = UserData.languageCode.split('-').last;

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
      final response = await http.get(Uri.parse(baseUrl + endPoint + userEmail));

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
  Future<void> showPaymentDialog(
      {required BuildContext context, required int pdfAmount, required String userEmail}) async {
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              'Active Plan',
              style: bodyMedium.copyWith(
                fontSize: 18.sp,
                color: primaryBlue,
                fontWeight: FontWeight.normal,
              ),
            ),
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
                    style: TextStyle(fontFamily: pRegular, fontSize: 12.sp),
                    textAlign: TextAlign.center,
                    maxLines: 2),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 30, bottom: 40, right: 30, top: 20),
              child: Center(
                child: ReusableButton(
                  width: 200.w,
                  height: 35.h,
                  buttonColor: primaryBlue,
                  textModify: Text(
                    'Start plan for 1 year',
                    style: TextStyle(fontFamily: pBold, fontSize: 15.sp),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    PaymentService.instance.makePayment(
                        context: dialogContext, paymentUrl: 'https://grozziieget.zjweiting.com:3090/');
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class WebViewPage extends StatelessWidget {
  final String url;

  const WebViewPage({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double progress = 0;
    late InAppWebViewController inAppWebViewController;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(
              url: Uri.parse(url),
            ),
            onWebViewCreated: (controller) {
              inAppWebViewController = controller;
            },
            onProgressChanged: (controller, control) {
              progress = control / 100;
            },
          ),
          progress < 1 ? LinearProgressIndicator(value: progress) : const SizedBox(),
        ],
      ),
    );
  }
}