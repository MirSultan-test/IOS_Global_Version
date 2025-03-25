import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/shop/product_card.dart';
import 'package:com.grozziie.printer/shop/provider/product_provider.dart';
import 'package:provider/provider.dart';
import '../default/search_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  int selectedIndex = 2;
  //final ProductModel product;

  @override
  void initState() {
    //getDataFromServer().then((value) => setState(() {}));

    _tabController = TabController(length: 3, vsync: this);
    _tabController.index = selectedIndex;

    super.initState();
  }

  Future<void> getDataFromServer() async {
    await context.read<ProductProvider>().getAllProduct();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar(),
      body: Column(
        children: [
          CustomSearchBar(title: AppLocalizations.of(context)!.searchProduct),
          SizedBox(height: 10.h),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 350.h,
                child: RotatedBox(
                  quarterTurns: -1,
                  child: TabBar(
                    tabs: [
                      Tab(
                        text: AppLocalizations.of(context)!.attendance,
                      ),
                      Tab(
                        text: AppLocalizations.of(context)!.dot,
                      ),
                      Tab(
                        text: AppLocalizations.of(context)!.thermal,
                      ),
                    ],
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.black.withOpacity(0.8),
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: Colors.black.withOpacity(0.4),
                    ),
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: EdgeInsets.zero,
                    labelColor: Colors.white,
                  ),
                ),
              ),
              Flexible(
                child: TabBarView(
                  //dragStartBehavior: DragStartBehavior.down,
                  controller: _tabController,
                  children: [
                    context
                            .read<ProductProvider>()
                            .attendanceMachineList
                            .isNotEmpty
                        ? ListView.builder(
                            itemCount: context
                                .read<ProductProvider>()
                                .attendanceMachineList
                                .length,
                            itemBuilder: (BuildContext context, int index) {
                              return ProductCard(
                                product: context
                                    .read<ProductProvider>()
                                    .attendanceMachineList[index],
                              );
                            },
                          )
                        : Center(
                            child: Text(AppLocalizations.of(context)!
                                .noProductAvailableRightNow)),
                    context.read<ProductProvider>().dotPrinterList.isNotEmpty
                        ? ListView.builder(
                            itemCount: context
                                .read<ProductProvider>()
                                .dotPrinterList
                                .length,
                            itemBuilder: (BuildContext context, int index) {
                              return ProductCard(
                                  product: context
                                      .read<ProductProvider>()
                                      .dotPrinterList[index]);
                            })
                        : Center(
                            child: Text(AppLocalizations.of(context)!
                                .noProductAvailableRightNow)),
                    context
                            .read<ProductProvider>()
                            .thermalPrinterList
                            .isNotEmpty
                        ? ListView.builder(
                            itemCount: context
                                .read<ProductProvider>()
                                .thermalPrinterList
                                .length,
                            shrinkWrap: true,
                            itemBuilder: (BuildContext context, int index) {
                              return ProductCard(
                                  product: context
                                      .read<ProductProvider>()
                                      .thermalPrinterList[index]);
                            })
                        : Center(
                            child: Text(AppLocalizations.of(context)!
                                .noProductAvailableRightNow)),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
