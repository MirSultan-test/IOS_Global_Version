import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../constants/global_variable.dart';
import '../../features/document_print/view/thermal_document_screen.dart';

class GlobalFilePath {
  static final GlobalFilePath _instance = GlobalFilePath._internal();
  final ValueNotifier<String?> filePathNotifier = ValueNotifier<String?>(null);

  factory GlobalFilePath() {
    return _instance;
  }

  GlobalFilePath._internal();

  Future<void> initPlatformState() async {
    nativePlatform.setMethodCallHandler((MethodCall call) async {
      if (call.method == "getFilePath") {
        String filePath = call.arguments;
        print("filePath: $filePath");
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
        print("filePath1: $filePath");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ThermalDocumentScreen(documentPaths: filePath),
          ),
        );
      }
    });
  }
}
