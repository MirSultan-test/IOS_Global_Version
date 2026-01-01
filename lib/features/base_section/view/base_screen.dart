import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utility/get_receive_path/get_receive_path.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/menu_option.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/slider_screen.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/recommend_products_screen.dart';

class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  @override
  void initState() {
    GlobalFilePath().getFilePath(context);
    context.profileProvider.getData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.baseAppBar(),
      body: Padding(
        padding: REdgeInsets.symmetric(horizontal: DSizes.paddingMd),
        child: SingleChildScrollView(
          child: Column(
            spacing: DSizes.spaceBtwItems,
            children: [
              SliderScreen(),
              MenuOption(),
              RecommendProductsScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
