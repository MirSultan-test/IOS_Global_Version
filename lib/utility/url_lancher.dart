import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class DWebViewPage extends StatelessWidget {
  final String url;
  final String appBarName;

  const DWebViewPage({Key? key, required this.url, required this.appBarName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double progress = 0;
    late InAppWebViewController inAppWebViewController;

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarName),
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(
              url: Uri.parse(url),
            ),
            onWebViewCreated: (controller) {
              inAppWebViewController = controller;
            },
            onProgressChanged: (controller, control) {
              progress = control / 100;
            },
          ),
          progress < 1 ? LinearProgressIndicator(value: progress) : const SizedBox(),
        ],
      ),
    );
  }
}
