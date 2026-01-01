import 'package:com.grozziie.printer/utility/url_launcher/in_app_web_view.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DUrlLauncherHelper {

  static void openWebView(BuildContext context, String webUrl) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => DWebViewPage(url: webUrl)));
  }

  static Future<void> launchPhoneCall(String phoneNumber) async {
    final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
    if (!await canLaunchUrl(uri)) {
      throw 'Could not launch phone call';
    }
    await launchUrl(uri);
  }

  static Future<void> launchEmail({required String to, String? subject, String? body}) async {
    final Uri uri = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        if (subject != null) 'subject': subject,
        if (body != null) 'body': body,
      },
    );

    if (!await canLaunchUrl(uri)) {
      throw 'Could not launch email';
    }
    await launchUrl(uri);
  }

  static Future<void> launchWebsite(String url, {LaunchMode mode = LaunchMode.externalApplication}) async {
    final Uri uri = Uri.parse(url);
    if (!await canLaunchUrl(uri)) {
      throw 'Could not launch website: $url';
    }
    await launchUrl(uri, mode: mode);
  }
}

// call number
//UrlLauncherHelper.launchPhoneCall('+1234567890'),

// Send Email Example
// UrlLauncherHelper.launchEmail(
// to: 'user@example.com',
// subject: 'Demo Email',
// body: 'This is a test email from Flutter app',
// ),
