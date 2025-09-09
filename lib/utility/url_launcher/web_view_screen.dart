import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../route/route_name.dart';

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
  //bool isLoading = false;

  // void _autoFillLoginForm(String url) {
  //   if (url.contains('login') && url.contains('https://www.wowomart.com/')) {
  //     _webViewController.evaluateJavascript(source: '''
  //     document.getElementById('CustomerEmail').value = '${UserData.userEmail}';
  //     document.getElementById('CustomerPassword').value = '${UserData.password}';
  //   ''');
  //   }
  // }

  Future<void> _autoFillLoginForm(String url) async {
    if (url.contains('login') && url.contains('https://www.wowomart.com/')) {
      isShowPasswordLoading = true;

      print("Come first");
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
            setTimeout(fillForm, 500);  // Retry after 500ms if fields are not yet available
          }
        }
        fillForm();
      })();                                   
    ''');

      //await Future.delayed(Duration(seconds: 4));
      //Navigator.pop(context);
      print('print come');
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Url: ${widget.url}');
    return WillPopScope(
      onWillPop: () async {
        if (await _webViewController.canGoBack()) {
          await backScreen(_webViewController, _historyList);
        } else {
          //Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const BottomNavBar()));
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: primaryBlue,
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
            //initialUrlRequest: URLRequest(url: Uri.parse(widget.url)),
            initialUrlRequest: URLRequest(url: WebUri.uri(Uri.parse(widget.url))),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            onLoadStart: (controller, url) {
              if (url.toString().contains('login') || url.toString().contains('checkout')) {
                isShowPasswordLoading = true;
                print("ddddddd");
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
              print("Allaaaaaa Url: $url");
              if (!url!.toString().contains('/login')) {
                if (_historyList.isEmpty || _historyList.last != url.toString()) {
                  //print("Load Url: $url");
                  _historyList.add(url.toString());
                }
              } else {
                await _autoFillLoginForm(url.toString());

                print('Dolon kkkk');
                // Navigator.pop(context);
                // Navigator.pop(context);
                // if(isShowPasswordLoading)
                //   {
                //     isShowPasswordLoading = false;
                //   }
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
        print("previousUrl: $previousUrl");
        //await controller.loadUrl(urlRequest: URLRequest(url: WebUri(previousUrl)));//Uri.parse(previousUrl)
        await controller.loadUrl(
         // urlRequest: URLRequest(url: Uri.parse(previousUrl)),
          urlRequest: URLRequest(url: WebUri.uri(Uri.parse(previousUrl))),
        );
      } else {
        //Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const BottomNavBar()));
        Navigator.pushNamed(context, RouteNames.mainScreen);
      }
    } else {
      //Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const BottomNavBar()));
      Navigator.pushNamed(context, RouteNames.mainScreen);
    }
  }
}
