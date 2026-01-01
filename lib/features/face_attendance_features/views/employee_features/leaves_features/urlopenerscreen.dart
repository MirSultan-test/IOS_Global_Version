import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/leaves_features/urlopenerWidget.dart';
import 'package:flutter/material.dart';

class UrlOpenerScreen extends StatelessWidget {
  final String url;
  final String? title;

  const UrlOpenerScreen({
    Key? key,
    required this.url,
    this.title,
  }) : super(key: key);

  static void openUrl(
    BuildContext context,
    String url, {
    String? title,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UrlOpenerScreen(
          url: url,
          title: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return UrlOpenerWidget(
      url: url,
      title: title,
      appBarColor: Theme.of(context).primaryColor,
    );
  }
}
