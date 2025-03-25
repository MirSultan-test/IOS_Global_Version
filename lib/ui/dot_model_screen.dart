import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/ui/user_guide_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../default/app_bar.dart';
import '../default/function_button.dart';
import '../default/search_bar.dart';
import '../shop/model/product_model.dart';
import '../shop/provider/product_provider.dart';

class DotModel extends StatefulWidget {
  static const routeName = '/dotScreen';
  const DotModel({super.key});

  @override
  State<DotModel> createState() => _DotModelState();
}

class _DotModelState extends State<DotModel> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.dotMatrixPrinter, context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomSearchBar(title: AppLocalizations.of(context)!.selectPrinterDevice),
          ListTile(
            leading: Text(
              AppLocalizations.of(context)!.printerModel,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.black.withOpacity(0.6),
              ),
            ),
            trailing: TextButton(
              onPressed: () {},
              child: Text(
                AppLocalizations.of(context)!.seeAll,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.white,
              width: double.infinity,
              margin: REdgeInsets.all(8),
              child: context.read<ProductProvider>().dotPrinterList.isNotEmpty
                  ? GridView.builder(
                      padding: REdgeInsets.all(5), // Updated from REdgeInsets to EdgeInsets
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: context.read<ProductProvider>().dotPrinterList.length,
                      itemBuilder: (context, index) {
                        var product = context.read<ProductProvider>().dotPrinterList[index];
                        List<String>? imageLinks = context.read<ProductProvider>().getImageLinks(product);
                        return FunctionButtonWidget2(
                          imageAssetPath: product.productImg!,
                          buttonText: context.read<ProductProvider>().dotPrinterList[index].modelNumber!,
                          onPressed: () {
                            ProductModel product = context.read<ProductProvider>().dotPrinterList[index];

                            Navigator.pushNamed(context, UserGuideScreen.routeName, arguments: product);
                          },
                        );
                      },
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }
}
