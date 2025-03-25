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

class AttendanceModel extends StatefulWidget {
  static const routeName = '/attendanceScreen';
  const AttendanceModel({super.key});

  @override
  State<AttendanceModel> createState() => _AttendanceModelState();
}

class _AttendanceModelState extends State<AttendanceModel> {
  Future<void> getDataFromServer() async {
    await context.read<ProductProvider>().getAttendanceProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: appBar2(AppLocalizations.of(context)!.attendanceMachine, context),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomSearchBar(title: AppLocalizations.of(context)!.enterYourPrinterName),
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
                child:
                context.read<ProductProvider>().attendanceMachineList.isNotEmpty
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
                      .attendanceMachineList
                      .length,
                  itemBuilder: (context, index) {
                    var product = context
                        .read<ProductProvider>()
                        .attendanceMachineList[index];

                    // List<String>? imageLinks = context
                    //     .read<ProductProvider>()
                    //     .getImageLinks(product);

                    return FunctionButtonWidget2(
                      imageAssetPath: product.productImg!,

                      // imageLinks?[0] != null
                      //     ? '${imageLinks?[0]}'
                      //     : '${context.read<ProductProvider>().thermalPrinterList[index].productImg}',

                      buttonText: context
                          .read<ProductProvider>()
                          .attendanceMachineList[index]
                          .modelNumber!,
                      onPressed: () {
                        ProductModel product = context
                            .read<ProductProvider>()
                            .attendanceMachineList[index];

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
