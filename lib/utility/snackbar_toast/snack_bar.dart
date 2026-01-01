import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../constants/colors.dart';
import '../global_context.dart';

class DSnackBar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _currentSnackBar;

  /// Success SnackBar
  static void successSnackBar(
      {required String title,
        String message = '',
        String? name,
        int duration = 3,
        int icon = 1}) {
    _showSnackBar(
      name: name,
      title: title,
      message: message,
      duration: duration,
      icon: icon == 1 ? Iconsax.check : null,
      strokeColor: DColors.sSuccessStroke,
      backgroundColor: DColors.sSuccessBackground,
    );
  }

  /// Warning SnackBar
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
    String? name,
    required String title,
    required String message,
    required int duration,
    IconData? icon,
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
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4, // space between texts
                  runSpacing: 2, // vertical spacing if wrapped
                  children: [
                    if (name != null && name.isNotEmpty)
                      Text(
                        name,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: DColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: strokeColor,
                      ),
                    ),
                  ],
                ),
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