import 'package:com.grozziie.printer/features/base_section/view/widgets/recommend_products_screen.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../utility/get_receive_path/get_receive_path.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/menu_option.dart';
import '../../../data_layer/server/repository/updated_app_version/userbase_send_data.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/slider_screen.dart';

class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  final userBaseSendData = UserBaseSendData();

  @override
  void initState() {
    /*final baseProvider = Provider.of<BaseProvider>(context, listen: false);
    baseProvider.handleFileSharing(context);*/
    //print('Come');
    //userBaseSendData.sendUserInformationToServer();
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
