import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../constants/colors.dart';
import '../global_context.dart';

class DSnackBar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _currentSnackBar;

  /// Success SnackBar
  static void successSnackBar({required String title, String message = '', int duration = 3}) {
    _showSnackBar(
      title: title,
      message: message,
      duration: duration,
      icon: Iconsax.check,
      strokeColor: DColors.sSuccessStroke,
      backgroundColor: DColors.sSuccessBackground,
    );
  }

  /// Info SnackBar
  static void informationSnackBar({required String title, String message = '', int duration = 3}) {
    _showSnackBar(
      title: title,
      message: message,
      duration: duration,
      icon: Iconsax.warning_2,
      strokeColor: DColors.sInfoStroke,
      backgroundColor: DColors.sInfoBackground,
    );
  }

  /// Error SnackBar
  static void errorSnackBar({required String title, String message = '', int duration = 3}) {
    _showSnackBar(
      title: title,
      message: message,
      duration: duration,
      icon: Icons.error,
      strokeColor: DColors.sErrorStroke,
      backgroundColor: DColors.sErrorBackground,
    );
  }

  /// Private Method to Show SnackBar
  static void _showSnackBar({
    required String title,
    required String message,
    required int duration,
    required IconData icon,
    required Color strokeColor,
    required Color backgroundColor,
  }) {
    final context = GlobalContext.context;

    if (context == null) {
      debugPrint('No context available for SnackBar!');
      return;
    }

    // if a snackbar is already visible, skip
    if (_currentSnackBar != null) return;

    final snackBar = SnackBar(
      elevation: 0,
      duration: Duration(seconds: duration),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(20),
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: strokeColor)),
      content: Row(
        children: [
          Icon(icon, color: strokeColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: strokeColor)),
                if (message.isNotEmpty)
                  Text(message, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: strokeColor)),
              ],
            ),
          ),
        ],
      ),
    );

    _currentSnackBar = ScaffoldMessenger.of(context).showSnackBar(snackBar);

    // reset when snackbar closes
    _currentSnackBar!.closed.then((_) {
      _currentSnackBar = null;
    });
  }
}
