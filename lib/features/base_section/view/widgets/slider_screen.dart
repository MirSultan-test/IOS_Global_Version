import 'package:com.grozziie.printer/common_function/style/slider/slider.dart';
import 'package:com.grozziie.printer/data_layer/server/repository/product/product_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../utility/shimmer_loading/shimmer_loading.dart';

class SliderScreen extends StatelessWidget {
  const SliderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductRepository>(
      builder: (context, value, child) {
        return SizedBox(
          height: 200.h,
          child: value.isLoading
              ? ShimmerLoading(height: 200.h)
              : CommonSlider(
                  imageUrlsLink: value.homeSliderProductLink,
                  imageUrls: value.homeSliderImage,
                  mark: value.homeLinkMark),
        );
      },
    );
  }
}
