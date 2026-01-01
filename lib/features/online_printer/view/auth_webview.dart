/*
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AuthWebView extends StatefulWidget {
  final String url;
  final String? platform;

  const AuthWebView({super.key, required this.url, this.platform});

  @override
  State<AuthWebView> createState() => _AuthWebViewState();
}

class _AuthWebViewState extends State<AuthWebView> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
          onNavigationRequest: (request) {
            final url = request.url;
            print('Navigation URL: $url');
            print('bool: ${url.contains("shop_id=")}');

            // ✅ Shopee redirect
            if (widget.platform == "shopee" && url.contains("shop_id=")) {
              final uri = Uri.parse(url);
              final shopId = uri.queryParameters["shop_id"];
              final code = uri.queryParameters["code"];
              final state = uri.queryParameters["state"];

              print('-----SHOPEE SAVED-----');
              print('Shop ID: $shopId');
              print('Code: $code');
              print('State: $state');

              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted && context.mounted) {
                  Navigator.pop(context, {
                    "code": code,
                    "shop_id": shopId,
                    "state": state,
                  });
                }
              });

              return NavigationDecision.prevent;
            }

            // ✅ Lazada redirect
            if (widget.platform == "lazada" && url.contains("account=")) {
              final uri = Uri.parse(url);

              if (mounted) {
                Navigator.pop(context, {
                  "state": uri.queryParameters["lgd-state"],
                  "account": uri.queryParameters["account"],
                });
              }
              return NavigationDecision.prevent;
            }

            // ✅ TikTok
            if (widget.platform == "tiktok" && url.contains("openId")) {
              final uri = Uri.parse(url);

              if (mounted) {
                Navigator.pop(context, {
                  'open_id': uri.queryParameters['openId'],
                  'state': uri.queryParameters['tiktok-state'],
                });
              }
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authorization'),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
*/

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AuthWebView extends StatefulWidget {
  final String url;
  final String? platform;

  const AuthWebView({super.key, required this.url, this.platform});

  @override
  State<AuthWebView> createState() => _AuthWebViewState();
}

class _AuthWebViewState extends State<AuthWebView> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) {
            setState(() => isLoading = false);

            // Force desktop viewport + slight zoom adjustment
            /*_controller.runJavaScript("""
              try {
                  var meta = document.createElement('meta');
                  meta.name = 'viewport';
                  meta.content = 'width=1024, initial-scale=0.9';
                  document.head.appendChild(meta);
                  
                  document.body.style.zoom = '0.90';
              } catch(e) { console.log(e); }
            """);*/
          },
          onNavigationRequest: (request) {
            final url = request.url;

            // Shopee return
            if (widget.platform == "shopee" &&
                url.contains("code=") &&
                url.contains("shop_id=") &&
                url.contains("state=")) {
              final uri = Uri.parse(url);
              Navigator.pop(context, {
                "code": uri.queryParameters["code"],
                "shop_id": uri.queryParameters["shop_id"],
                "state": uri.queryParameters["state"],
              });
              return NavigationDecision.prevent;
            }

            // Lazada return
            if (widget.platform == "lazada" && url.contains("account=")) {
              final uri = Uri.parse(url);
              Navigator.pop(context, {
                "state": uri.queryParameters["lgd-state"],
                "account": uri.queryParameters["account"],
              });
              return NavigationDecision.prevent;
            }

            // TikTok return
            if (widget.platform == "tiktok" && url.contains("openId")) {
              final uri = Uri.parse(url);
              Navigator.pop(context, {
                'open_id': uri.queryParameters['openId'],
                'state': uri.queryParameters['tiktok-state'],
              });
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.authorize),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
