import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Result class for payment WebView
class PaymentWebViewResult {
  final bool success;
  final String? email;
  final String? duration;
  final String? paymentIntent;
  final String? redirectStatus;
  final String? errorMessage;

  PaymentWebViewResult({
    required this.success,
    this.email,
    this.duration,
    this.paymentIntent,
    this.redirectStatus,
    this.errorMessage,
  });
}

/// WebView widget for handling Stripe payment flow
class PaymentWebView extends StatefulWidget {
  final String duration;
  final String amount;
  final String packageId;
  final String encodedEmail;
  final String country;
  final String platform;
  final String shopName;

  const PaymentWebView({
    super.key,
    required this.duration,
    required this.amount,
    required this.packageId,
    required this.encodedEmail,
    required this.country,
    required this.platform,
    required this.shopName,
  });

  /// Constructs the payment URL
  /// Format: https://printernoble.com/onlineprint/payment/:duration/:amount/:packageId/:encodedEmail/:country/:platform/:shopName
  String get paymentUrl {
    final encodedDuration = Uri.encodeComponent(duration);
    return 'https://printernoble.com/onlineprint/payment/$encodedDuration/$amount/$packageId/$encodedEmail/$country/$platform/$shopName';
  }

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool isLoading = true;
  String? currentUrl;
  double loadingProgress = 0;
  bool _hasHandledSuccess = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                isLoading = true;
                currentUrl = url;
              });
            }
            // Check URL on page start as well
            _checkForSuccessUrl(url);
          },
          onProgress: (progress) {
            if (mounted) {
              setState(() {
                loadingProgress = progress / 100;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() {
                isLoading = false;
                currentUrl = url;
              });
            }
            // Check URL on page finish - most reliable
            _checkForSuccessUrl(url);
          },
          onWebResourceError: (error) {},
          onNavigationRequest: (request) {
            final url = request.url;

            if (_isSuccessUrl(url)) {
              _handlePaymentSuccess(url);
              return NavigationDecision.prevent;
            }

            // Check for cancel/failure patterns
            if (_isCancelUrl(url)) {
              _handlePaymentCancelled();
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
          onUrlChange: (change) {
            if (change.url != null) {
              _checkForSuccessUrl(change.url!);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  /// Check URL for success pattern (called from multiple places)
  void _checkForSuccessUrl(String url) {
    if (_hasHandledSuccess) return;

    if (_isSuccessUrl(url)) {
      _handlePaymentSuccess(url);
    }
  }

  /// Check if URL matches the success pattern
  bool _isSuccessUrl(String url) {
    // Match: https://printernoble.com/onlineprint/success?...redirect_status=succeeded
    final isSuccess =
        url.contains('printernoble.com/onlineprint/success') && url.contains('redirect_status=succeeded');
    debugPrint('Payment WebView - Is success URL: $isSuccess for $url');
    return isSuccess;
  }

  /// Check if URL indicates cancellation
  bool _isCancelUrl(String url) {
    return url.contains('redirect_status=failed') ||
        url.contains('redirect_status=canceled') ||
        (url.contains('cancel') && !url.contains('printernoble.com/onlineprint/payment'));
  }

  /// Parse success URL and return result
  void _handlePaymentSuccess(String url) {
    if (_hasHandledSuccess) return;
    _hasHandledSuccess = true;


    try {
      final uri = Uri.parse(url);
      final queryParams = uri.queryParameters;

      final result = PaymentWebViewResult(
        success: true,
        email: queryParams['email'],
        duration: queryParams['duration'],
        paymentIntent: queryParams['payment_intent'],
        redirectStatus: queryParams['redirect_status'],
      );

      // Pop with success result
      if (mounted) {
        Navigator.pop(context, result);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context, PaymentWebViewResult(success: true));
      }
    }
  }

  /// Handle payment cancellation
  void _handlePaymentCancelled() {
    if (mounted) {
      Navigator.pop(
        context,
        PaymentWebViewResult(
          success: false,
          errorMessage:  AppLocalizations.of(context)!.paymentWasCancelled,
        ),
      );
    }
  }

  /// Handle back button / manual close
  Future<bool> _onWillPop() async {
    // Check if webview can go back
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false;
    }

    // Confirm exit if payment is in progress
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title:  Text( AppLocalizations.of(context)!.cancelPayment),
        content:  Text( AppLocalizations.of(context)!.confirmCancelPayment),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context)!.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppLocalizations.of(context)!.yes,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      Navigator.pop(
        context,
        PaymentWebViewResult(
          success: false,
          errorMessage:  AppLocalizations.of(context)!.paymentCancelledByUser,
        ),
      );
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _onWillPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.payment),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _onWillPop(),
          ),
          bottom: isLoading
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    value: loadingProgress > 0 ? loadingProgress : null,
                    backgroundColor: Colors.grey[200],
                  ),
                )
              : null,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (isLoading && loadingProgress < 0.3)
              Container(
                color: Colors.white,
                child:  Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.loadingPaymentPage,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
