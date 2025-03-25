import 'package:flutter/material.dart';

class SnackBarHelper {
  static void showErrorSnackBar(BuildContext context, String message, {String title = "Error"}) {
    _showOverlaySnackBar(context, message, title, Colors.red, Icons.error);
  }

  static void showSuccessSnackBar(BuildContext context, String message, {String title = "Success"}) {
    _showOverlaySnackBar(context, message, title, Colors.green, Icons.check_circle);
  }

  static void _showOverlaySnackBar(BuildContext context, String message, String title, Color backgroundColor, IconData icon) {
    final overlay = Overlay.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final margin = screenWidth >= 100 ? const EdgeInsets.symmetric(horizontal: 100) : EdgeInsets.zero;

    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50.0, // Position near the top of the screen
        left: margin.left,
        right: margin.right,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            margin: margin,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$title: $message',
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // Automatically remove the overlay after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }
}
