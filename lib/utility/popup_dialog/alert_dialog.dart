
import 'package:flutter/material.dart';

import '../global_context.dart';

class CustomAlertDialog {
  final BuildContext? context = GlobalContext.context;

  void showAlert(String title, String message) {
    if (context != null) {
      debugPrint('No context available for SnackBar!');
      showDialog(
        context: context!,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  void showAlertCircular(String message) {
    if (context != null) {
      debugPrint('No context available for SnackBar!');
      showDialog(
        context: context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: SizedBox(
              height: 100,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(message, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
  }
}
