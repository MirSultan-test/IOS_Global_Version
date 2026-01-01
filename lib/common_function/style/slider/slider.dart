import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../route/route_name.dart';
import '../../../utility/constants/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:com.grozziie.printer/common_function/style/slider/provider/slider_provider.dart';

import '../../../utility/url_launcher/url_launcher.dart';

class CommonSlider extends StatelessWidget {
  final List<String> imageUrls;
  final List<String>? imageUrlsLink;
  final List<int>? mark;

  const CommonSlider({
    super.key,
    required this.imageUrls,
    this.imageUrlsLink,
    this.mark,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SliderProvider()..initialize(imageUrls),
      child: Consumer<SliderProvider>(
        builder: (context, sliderProvider, child) {
          return Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: sliderProvider.pageController,
                  itemCount: sliderProvider.imageUrls.length,
                  onPageChanged: sliderProvider.onPageChanged,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        if (mark?[index] == 0) {
                          print("come in here");
                          // Navigator.pushNamed(context, RouteNames.productsDetailsScreen,
                          //     arguments: context.productRepository.eventProducts[index]);
                        } else if (mark?[index] == 1) {
                          DUrlLauncherHelper.openWebView(context, imageUrlsLink![index]);
                        }
                      },
                      child: CachedNetworkImage(
                          imageUrl: sliderProvider.imageUrls[index],
                          errorWidget: (context, url, error) => const Icon(Icons.error)),
                    );
                  },
                ),
              ),
              SizedBox(height: 4.h),
              SizedBox(
                height: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    sliderProvider.imageUrls.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: sliderProvider.currentPage == index ? 10 : 8,
                      height: sliderProvider.currentPage == index ? 10 : 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: sliderProvider.currentPage == index ? DColors.primary : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
