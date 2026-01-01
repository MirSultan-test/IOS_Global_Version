import '../../route/route_name.dart';
import '../constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../local_storage/local_data.dart';

/*class DWebViewPage extends StatefulWidget {
  final String url;

  const DWebViewPage({super.key, required this.url});

  @override
  State<DWebViewPage> createState() => _DWebViewPageState();
}

class _DWebViewPageState extends State<DWebViewPage> {
  late InAppWebViewController _webViewController;
  bool canGoBack = false;
  final List<String> _historyList = [];

  void _autoFillLoginForm(String url) {
    if (url.contains('login') && url.contains('https://www.wowomart.com/')) {
      _webViewController.evaluateJavascript(source: '''
      (function() {
        function fillForm() {
          var emailField = document.getElementById('CustomerEmail');
          var passwordField = document.getElementById('CustomerPassword');

          if (emailField && passwordField) {
            emailField.value = '${LocalData.userEmail}';
            passwordField.value = '${LocalData.password}';
            console.log("Autofill success!");
          } else {
            setTimeout(fillForm, 500);
          }
        }
        fillForm();
      })();                                   
    ''');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (await _webViewController.canGoBack()) {
          await backScreen(_webViewController, _historyList);
        } else {
          Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: DColors.primary,
          iconTheme: const IconThemeData(color: DColors.white),
          title: Center(child: Text("Wowomart", style: Theme.of(context).textTheme.titleSmall!.apply(color: DColors.white))),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: DColors.white),
              onPressed: () {
                _webViewController.reload();
              },
            ),
          ],
        ),
        body: InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(widget.url)),
          onWebViewCreated: (controller) {
            _webViewController = controller;
          },
          onLoadStart: (controller, url) {
            _autoFillLoginForm(url.toString());
          },
          onLoadStop: (controller, url) async {
            if (!url!.toString().contains('/login')) {
              if (_historyList.isEmpty || _historyList.last != url.toString()) {
                _historyList.add(url.toString());
              }
            }
          },
        ),
      ),
    );
  }

  Future<void> backScreen(InAppWebViewController controller, List<String> historyList) async {
    if (historyList.isNotEmpty) {
      historyList.removeLast();

      if (historyList.isNotEmpty) {
        String previousUrl = historyList.last;
        //print("previousUrl: $previousUrl");
        await controller.loadUrl(urlRequest: URLRequest(url: WebUri(previousUrl)));
      } else {
        Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
      }
    } else {
      Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
    }
  }
}*/

class DWebViewPage extends StatefulWidget {
  final String url;
  const DWebViewPage({super.key, required this.url});

  @override
  State<DWebViewPage> createState() => _DWebViewPageState();
}

class _DWebViewPageState extends State<DWebViewPage> {
  late InAppWebViewController _webViewController;
  bool canGoBack = false;
  final List<String> _historyList = [];
  bool isShowPasswordLoading = false;

  Future<void> _autoFillLoginForm(String url) async {
    if (url.contains('login') && url.contains('https://www.wowomart.com/')) {
      isShowPasswordLoading = true;

      await _webViewController.evaluateJavascript(source: '''
      (function() {
        function fillForm() {
          var emailField = document.getElementById('CustomerEmail');
          var passwordField = document.getElementById('CustomerPassword');

          if (emailField && passwordField) {
            emailField.value = '${LocalData.userEmail}';
            passwordField.value = '${LocalData.password}';
            console.log("Autofill success!");
          } else {
            setTimeout(fillForm, 500);
          }
        }
        fillForm();
      })();                                   
    ''');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (await _webViewController.canGoBack()) {
          await backScreen(_webViewController, _historyList);
        } else {
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: DColors.primary,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Center(child: Text("Wowomart", style: Theme.of(context).textTheme.titleSmall!.apply(color: Colors.white))),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () {
                _webViewController.reload();
              },
            ),
          ],
        ),
        body: InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri.uri(Uri.parse(widget.url))),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            onLoadStart: (controller, url) {
              if (url.toString().contains('login') || url.toString().contains('checkout')) {
                isShowPasswordLoading = true;
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      content: SizedBox(
                        height: 100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text("Loading....", style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }
            },
            onLoadStop: (controller, url) async {
              if (!url!.toString().contains('/login')) {
                if (_historyList.isEmpty || _historyList.last != url.toString()) {
                  _historyList.add(url.toString());
                }
              } else {
                await _autoFillLoginForm(url.toString());
              }
              if (isShowPasswordLoading) {
                isShowPasswordLoading = false;
                Navigator.pop(context);
              }
            }),
      ),
    );
  }

  Future<void> backScreen(InAppWebViewController controller, List<String> historyList) async {
    if (historyList.isNotEmpty) {
      historyList.removeLast();

      if (historyList.isNotEmpty) {
        String previousUrl = historyList.last;
        await controller.loadUrl(
          urlRequest: URLRequest(url: WebUri.uri(Uri.parse(previousUrl))),
        );
      } else {
        Navigator.pushNamed(context, RouteNames.mainScreen);
      }
    } else {
      Navigator.pushNamed(context, RouteNames.mainScreen);
    }
  }

  @override
  void dispose() {
    isShowPasswordLoading = false;
    Navigator.pop(context);
    Navigator.pop(context);
    super.dispose();
  }
}
