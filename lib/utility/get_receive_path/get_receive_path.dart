import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../../created_label_widgets/variable.dart';
import '../../document_section/thermal/ui/pdf_view_screen.dart';

class GlobalFilePath {
  static final GlobalFilePath _instance = GlobalFilePath._internal();
  final ValueNotifier<String?> filePathNotifier = ValueNotifier<String?>(null);

  factory GlobalFilePath() {
    return _instance;
  }

  GlobalFilePath._internal();

  Future<void> initPlatformState() async {
    platform.setMethodCallHandler((MethodCall call) async {
      if (call.method == "getFilePath") {
        String filePath = call.arguments;
        updateFilePath(filePath);
      }
    });
  }

  void updateFilePath(String newFilePath) {
    filePathNotifier.value = newFilePath;
  }

  void getFilePath(BuildContext context) {
    filePathNotifier.addListener(() {
      final filePath = filePathNotifier.value;
      if (filePath != null && filePath.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ThermalPdfScreen(pdfPaths: filePath),
          ),
        );
      }
    });
  }
}
