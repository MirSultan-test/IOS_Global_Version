import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/shop/product_details.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import '../data_layer/server/model/product/product_model.dart';
import '../route/route_name.dart';
import 'model/product_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (product.mark == 0) {
          Navigator.pushNamed(context, RouteNames.productsDetailsScreen, arguments: product);
        } else if (product.mark == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => WebViewPage(product: product)),
          );
        }
      },
      child: Card(
        elevation: 3,
        margin: REdgeInsets.symmetric(horizontal: 15, vertical: 5),
        shadowColor: Colors.grey.shade400,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Left side: Product Image
            Expanded(
              child: Padding(
                padding: REdgeInsets.only(left: 10, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10.h),
                    Text(
                      '${AppLocalizations.of(context)!.type}: ${product.connectorType!}',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: TextStyle(
                          color: const Color(0xff000000).withOpacity(1.0),
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: pLight),
                    ),
                    Text(
                      '${AppLocalizations.of(context)!.model} : ${product.modelNumber!}',
                      style: TextStyle(
                        color: const Color(0xff000000).withOpacity(0.7),
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      product.productDescription!,
                      overflow: TextOverflow.clip,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '${AppLocalizations.of(context)!.currency}${product.productPrice}',
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.h),
            // Right side: Product Information
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Container(
                width: 120.w,
                height: 110.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Image.network(
                  product.productImg!,
                ),
              ),
            ),
          ],
        ),
      ),

      /* Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          height: 120.h,
          width: 125.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 2,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // product information
              Container(
                height: 120.h,
                width: 170.w,
                color: Colors.blue,
                child: Padding(
                  padding: const EdgeInsets.only(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${AppLocalizations.of(context)!.type}: ${product.connectorType!}',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 10.h),
                      Text('${AppLocalizations.of(context)!.name}: ${product.modelNumber!}',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade500),
                      ),
                      SizedBox(height: 13.h),
                      Text(AppLocalizations.of(context)!.price,
                        style:  TextStyle(fontSize: 15.sp,fontWeight: FontWeight.w400,),
                      ),

                      Text('${AppLocalizations.of(context)!.currency}${product.productPrice}',
                        style:  TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),

              // image show
              SizedBox(
                height: 110.h,
                width: 110.w,
                child: Image.network(
                  product.productImg!,
                ),
              )
            ],
          ),
        ),
      )*/
    );
  }
}

class WebViewPage extends StatelessWidget {
  final ProductModel product;

  WebViewPage({required this.product});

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
                url: WebUri.uri(Uri.parse(product.link as String)), // Use the link from ProductModel
              ),
              onWebViewCreated: (controller) {
                inAppWebViewController = controller;
              },
              onProgressChanged: (controller, progress) {
                _progress = progress / 100;
              },
            ),
            _progress < 1 ? LinearProgressIndicator(value: _progress) : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
