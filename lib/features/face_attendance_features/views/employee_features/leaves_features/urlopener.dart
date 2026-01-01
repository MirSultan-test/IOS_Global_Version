import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/leaves_features/urlopenermodal.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/leaves_features/urlopenerscreen.dart';
import 'package:flutter/material.dart';

// Utility class for URL operations
class UrlOpener {
  // Open URL in full screen
  static void openFullScreen(
    BuildContext context,
    String url, {
    String? title,
  }) {
    UrlOpenerScreen.openUrl(context, url, title: title);
  }

  // Open URL in modal
  static void openModal(
    BuildContext context,
    String url, {
    String? title,
    double height = 0.8,
  }) {
    UrlOpenerModal.showUrlModal(
      context,
      url,
      title: title,
      height: height,
    );
  }

  // Validate URL
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  // Add protocol if missing
  static String formatUrl(String url) {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return 'https://$url';
    }
    return url;
  }
}
