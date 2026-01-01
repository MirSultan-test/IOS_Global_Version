import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

// Simple URL Opener Widget
class UrlOpenerWidget extends StatefulWidget {
  final String url;
  final String? title;
  final bool showAppBar;
  final Color? appBarColor;
  final Widget? loadingWidget;

  const UrlOpenerWidget({
    Key? key,
    required this.url,
    this.title,
    this.showAppBar = true,
    this.appBarColor,
    this.loadingWidget,
  }) : super(key: key);

  @override
  State<UrlOpenerWidget> createState() => _UrlOpenerWidgetState();
}

class _UrlOpenerWidgetState extends State<UrlOpenerWidget> {
  InAppWebViewController? webViewController;
  bool isLoading = true;
  String currentUrl = '';
  double progress = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(widget.title ?? 'Web View'),
              backgroundColor: widget.appBarColor,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => webViewController?.reload(),
                ),
                IconButton(
                  icon: const Icon(Icons.open_in_browser),
                  onPressed: () async {
                    final uri = Uri.parse(currentUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            )
          : null,
      body: Column(
        children: [
          if (isLoading)
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
            ),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              onWebViewCreated: (controller) {
                webViewController = controller;
              },
              onLoadStart: (controller, url) {
                setState(() {
                  isLoading = true;
                  currentUrl = url.toString();
                });
              },
              onLoadStop: (controller, url) {
                setState(() {
                  isLoading = false;
                  currentUrl = url.toString();
                });
              },
              onProgressChanged: (controller, progress) {
                setState(() {
                  this.progress = progress / 100;
                });
              },
              initialSettings: InAppWebViewSettings(
                useShouldOverrideUrlLoading: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
