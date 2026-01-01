import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';

import '../global_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';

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

  void showAlertCircular(String message,{bool barrierDismissible = false}) {
    if (context != null) {
      debugPrint('No context available for SnackBar!');
      showDialog(
        context: context!,
        barrierDismissible: barrierDismissible,
        builder: (BuildContext context) {
          return AlertDialog(
            content: SizedBox(
              height: 100,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: DSizes.spaceBtwItems),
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

  void showAlertCircularSearch(String message) {
    if (context != null) {
      debugPrint('No context available for SnackBar!');
      showDialog(
        context: context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return WillPopScope(
            onWillPop: () async {
              return false;
            },
            child: AlertDialog(
              content: SizedBox(
                height: 100,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: DSizes.spaceBtwItems),
                      Text(message, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
  }

  Future<bool> showDeleteWarningDialog(BuildContext context, {String? message}) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // tap outside won't close
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 48, color: DColors.primary),
                  SizedBox(height: DSizes.spaceBtwItems),
                  Text('${AppLocalizations.of(context)!.areYouSure}?',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(message ?? AppLocalizations.of(context)!.doYouWantToDeleteThisItem,
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          height: DSizes.buttonHeight,
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          tittleText: Text(AppLocalizations.of(context)!.delete),
                        ),
                      ),

                      /* ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(AppLocalizations.of(context)!.delete),
                        ),
                      ),*/

                      const SizedBox(width: 12),
                      Expanded(
                          child: CancelButton(
                              height: DSizes.buttonHeight, onPressed: () => Navigator.pop(context, false))),
                    ],
                  )
                ],
              ),
            ),
          ),
        ) ??
        false;
  }

  Future<void> showAlertDialogForWidget({required String title,required Widget widget})async {
    if (context != null) {
      debugPrint('No context available for SnackBar!');
      showDialog(
        context: context!,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: widget,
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
}
