import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data_layer/server/model/product/product_model.dart';
import 'model/product_model.dart';

class ShopifyWebViewCookies extends StatefulWidget {
  const ShopifyWebViewCookies({super.key});

  @override
  State<ShopifyWebViewCookies> createState() => _ShopifyWebViewCookiesState();
}

class _ShopifyWebViewCookiesState extends State<ShopifyWebViewCookies> {
  bool signButtonPresssed = false;
  late WebViewController _webViewController;
  late CookieManager cookieManager;

  @override
  void initState() {
    super.initState();
    cookieManager = CookieManager.instance();
    _webViewController = WebViewController();
    _loadCookies();
  }

  // Method to auto-fill login credentials if on the login page
  void _autoLogin(String url) {
    if (url.contains('login') && url.contains('https://www.wowomart.com/')) {
      _webViewController.runJavaScript('''
      document.getElementById('CustomerEmail').value = '${LocalData.userEmail}'; 
      document.getElementById('CustomerPassword').value = '${LocalData.password}';
      
      document.querySelectorAll("button").forEach(button => {
        if (button.innerText.trim() === "Sign In") {
          button.addEventListener("click", function() {
            // Send message to Flutter when button is clicked
            flutterChannel.postMessage("signInClicked");
          });
        }
      });
    ''');
    }
  }




  // Method to load cookies and determine which page to load
  Future<void> _loadCookies() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? cookiesList = prefs.getStringList('cookies');

    if (cookiesList != null && cookiesList.isNotEmpty) {
      print("notnull");
      // If cookies exist, load the main page
      _webViewController.loadRequest(Uri.parse('https://www.wowomart.com/'));
    } else {
      print('Null&empty');
      // If no cookies, load the account page
      _webViewController.loadRequest(
          Uri.parse('https://www.wowomart.com/account'));
    }
    print("loadCookies: ${cookiesList}");
  }

  // Method to save cookies to SharedPreferences after successful login
  Future<void> _saveCookies() async {
    var cookies = await _webViewController.runJavaScriptReturningResult(
        'document.cookie');

    if (cookies is String && cookies.isNotEmpty) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String> cookieList = cookies
          .split(';')
          .map((e) => e.trim())
          .toList();
      await prefs.setStringList('cookies', cookieList);
      print("Cookies saved: $cookieList");
    } else {
      print("No cookies found or invalid result: $cookies");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: WebViewWidget(
          controller: _webViewController
            ..setJavaScriptMode(JavaScriptMode.unrestricted) // Enable JS
            ..addJavaScriptChannel(
              'flutterChannel',  // JavaScript channel name
              onMessageReceived: (JavaScriptMessage message) {
                if (message.message == "signInClicked") {
                  print("✅ Sign In button was clicked!");
                  signButtonPresssed = true;
                  _webViewController.loadRequest(Uri.parse('https://www.wowomart.com/'));

                }
              },
            )
            ..setNavigationDelegate(NavigationDelegate(
              onPageStarted: (String url) {
                print("Page started loading: $url");
              },
              onPageFinished: (String url) {
                print("Page finished loading: $url");
                _autoLogin(url);

                if(signButtonPresssed)_saveCookies();
              },
            ))
            ..loadRequest(Uri.parse('about:blank')),
        ),
      ),
    );
  }

  @override
  void dispose() {

    super.dispose();
  }
}

class WebViewPageScreen extends StatelessWidget {
  final ProductModel product;

  const WebViewPageScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    double _progress = 0;
    late InAppWebViewController inAppWebViewController;

    return WillPopScope(
      onWillPop: () async {
        if (await inAppWebViewController.canGoBack()) {
          inAppWebViewController.goBack();
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('wowomart'),
        ),
        body: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(
                  url: WebUri.uri(Uri.parse(product.link as String))),
              onWebViewCreated: (controller) {
                inAppWebViewController = controller;
              },
              onProgressChanged: (controller, progress) {
                _progress = progress / 100;
              },
            ),
            _progress < 1
                ? LinearProgressIndicator(value: _progress)
                : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
