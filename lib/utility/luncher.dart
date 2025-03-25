import 'package:url_launcher/url_launcher.dart';

class DUrlLauncherHelper {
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
