import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'discount_banner.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../utility/url_launcher/url_launcher.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../common_function/style/card/primary_card.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import 'package:com.grozziie.printer/utility/shimmer_loading/card_list_shimmer.dart';

import 'discount_banner.dart';

class RecommendProductsScreen extends StatelessWidget {
  const RecommendProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductRepository>(
      builder: (context, productRepo, child) {
        return Column(
          children: [
            /// product tittle
            SizedBox(
              height: 30.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.recommendedProduct,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(fontSize: 18.sp),
                  ),
                  Lottie.asset('assets/animation/down.json')
                ],
              ),
            ),
            SizedBox(height: 4.h),

            context.productRepository.discountCode.isNotEmpty ? DiscountBanner() : SizedBox.shrink(),
            context.productRepository.discountCode.isNotEmpty ? SizedBox(height: 4.h) : SizedBox.shrink(),

            /// product list
            productRepo.isLoading
                ? CardListShimmer(height: 112.h, itemCount: 5)
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: productRepo.recommendProduct.length,
                    itemBuilder: (context, index) {
                      final product = productRepo.recommendProduct[index];
                      return PrimaryCard(
                        height: 114.h,
                        child: InkWell(
                          onTap: () async {
                            if (product.mark == 0) {
                              Navigator.pushNamed(context, RouteNames.productsDetailsScreen, arguments: product);
                            } else if (product.mark == 1) {
                              final url = product.link?.toString() ?? '';
                              if (url.isEmpty) throw 'Invalid URL';
                              DUrlLauncherHelper.openWebView(context, url);
                            }
                          },
                          child: Padding(
                            padding: REdgeInsets.all(12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                // image section
                                CachedNetworkImage(
                                    imageUrl: product.productImg!,
                                    placeholder: (context, url) => Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(height: 80, width: 80, color: Colors.white)),
                                    errorWidget: (context, url, error) => const Icon(Icons.error)),
                                SizedBox(width: 14.w),

                                // description section
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(height: 2.h),
                                      Text('${AppLocalizations.of(context)!.model} : ${product.modelNumber!}',
                                          style: context.bodySmall.copyWith(color: DColors.cardTextPrimary)),
                                      Text(product.productDescription!,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: context.bodyMedium.copyWith(color: DColors.cardTextPrimary)),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('${product.productPrice}',
                                              style: context.titleSmall.copyWith(color: Colors.black)),
                                          Text('${product.productOriginalPrice}',
                                              style: context.titleSmall
                                                  .copyWith(decoration: TextDecoration.lineThrough, color: DColors.textPrimary)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        );
      },
    );
  }
}
