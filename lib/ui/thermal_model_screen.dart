import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/shop/model/product_model.dart';
import 'package:com.grozziie.printer/ui/user_guide_screen.dart';
import 'package:provider/provider.dart';
import '../default/app_bar.dart';
import '../default/function_button.dart';
import '../default/search_bar.dart';
import '../shop/provider/product_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ThermalModel extends StatefulWidget {
  static const routeName = '/thermalScreen';
  const ThermalModel({super.key});

  @override
  State<ThermalModel> createState() => _ThermalModelState();
}

class _ThermalModelState extends State<ThermalModel> {
  Future<void> getDataFromServer() async {
    await context.read<ProductProvider>().getThermalProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: appBar2(
            AppLocalizations.of(context)!.thermalMatrixPrinter, context),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomSearchBar(
                title: AppLocalizations.of(context)!.enterYourPrinterName),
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
                margin: REdgeInsets.all(8),
                child: context
                        .read<ProductProvider>()
                        .thermalPrinterList
                        .isNotEmpty
                    ? GridView.builder(
                        padding: REdgeInsets.all(5),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: context
                            .read<ProductProvider>()
                            .thermalPrinterList
                            .length,
                        itemBuilder: (context, index) {
                          var product = context
                              .read<ProductProvider>()
                              .thermalPrinterList[index];
                          return FunctionButtonWidget2(
                            imageAssetPath: product.productImg!,
                            buttonText: context
                                .read<ProductProvider>()
                                .thermalPrinterList[index]
                                .modelNumber!,
                            onPressed: () {
                              ProductModel product = context
                                  .read<ProductProvider>()
                                  .thermalPrinterList[index];

                              Navigator.pushNamed(
                                  context, UserGuideScreen.routeName,
                                  arguments: product);
                            },
                          );
                        },
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            )
          ],
        ));
  }
}
