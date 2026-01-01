import 'dart:convert';
import 'package:badges/badges.dart' as badges;
import 'package:com.grozziie.printer/features/online_printer/provider/shop_provider.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_service_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_info_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/price_plan_online_printer.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../route/route_name.dart';
import '../../../utility/constants/colors.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/popup_dialog/alert_dialog.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../helper/func.dart';
import 'batch_print.dart';

String selectedShop = "TikTok";
String selectedCipher = '';

class OnlinePrinterHome extends StatefulWidget {
  const OnlinePrinterHome({super.key});

  @override
  _OnlinePrinterHomeState createState() => _OnlinePrinterHomeState();
}

class _OnlinePrinterHomeState extends State<OnlinePrinterHome> {
  String? selectedOption;
  final GlobalKey _buttonKey = GlobalKey();
  final Map<String, List<String>> shopOptions = {};
  int touchedIndex = -1;
  int currentPage = 0;
  final PageController _pageController = PageController();
  bool loading = false;
  bool _hasPrinter = false;
  bool isPaymentValid = false;
  PaymentRecordOnline? currentPaymentRecord;

  String currentRegion = '';
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWithPaymentCheck();
    });
    super.initState();
    _checkPrinterStatus();
  }

  Future<void> _checkPrinterStatus() async {
    final device = await LocalData.getLocalData<String>('thermalDevice');
    if (mounted) {
      setState(() {
        _hasPrinter = device != null;
      });
    }
  }

  // ============ PAYMENT CHECK ENTRY POINT ============
  /// This method checks payment first, then loads shop data
  Future<void> _initializeWithPaymentCheck() async {
    CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);

    try {
      final paymentValid = await _checkPaymentStatus();

      if (!paymentValid) {
        Navigator.of(context).pop();
        final shopName = await _getCurrentShopName();
        if (shopName.isNotEmpty) {
          await _navigateToPricingPlans();
        }
        return;
      }
      await _loadShopData();

      Navigator.of(context).pop();
      setState(() {});
    } catch (e) {
      Navigator.of(context).pop();
      // Fallback to original initData if payment check fails
      await initData();
    }
  }

  /// Check if user has valid payment for current platform
  Future<bool> _checkPaymentStatus() async {
    try {
      final email = _getCurrentUserEmail();
      final platform = selectedShop;
      final shopProvider = context.read<ShopProvider>();

      String shopName = '';

      if (platform == "TikTok") {
        await shopProvider.getTiktokShop();
        if (shopProvider.shops.isNotEmpty) {
          final firstShop = shopProvider.shops.first;
          selectedOption = firstShop["name"] as String;
          selectedCipher = firstShop["cipher"] ?? '';

          final openId = firstShop["openId"] ?? firstShop["id"] ?? '';
          await LocalData.saveLocalData('tiktokOpenId', openId);
          await LocalData.saveLocalData('tiktokChipper', selectedCipher);
          LocalData.tiktokOpenId = openId;

          shopName = (await LocalData.getLocalData<String>('tiktok_open_id'))!;
          debugPrint('TikTok shopName: $shopName');
        }
      } else if (platform == "Lazada") {
        await shopProvider.getLazadaShop();
        final saved = await LocalData.getLocalData<String>('lazada_shops');
        if (saved != null) {
          final shops = List<Map<String, dynamic>>.from(json.decode(saved));
          if (shops.isNotEmpty) {
            shopName = shops.first["LazadaAPPKey"] ?? '';
            selectedOption = shopName;
            await LocalData.saveLocalData('lazadaAccountId', shopName);
            LocalData.lazadaAccountId = shopName;
          }
        }
      } else if (platform == "Shopee") {
        await shopProvider.getShopeeShop();
        final saved = await LocalData.getLocalData<String>('shopee_shops');
        if (saved != null) {
          final shops = List<Map<String, dynamic>>.from(json.decode(saved));
          if (shops.isNotEmpty) {
            shopName = shops.first["ShopeeAPPKey"] ?? '';
            selectedOption = shopName;
            await LocalData.saveLocalData('shopeeShopId', shopName);
            LocalData.shopeeShopId = shopName;
          }
        }
      }

      if (email.isEmpty) return false;
      if (platform.isEmpty) return false;
      if (shopName.isEmpty) return false;

      final result = await PaymentServiceOnline.instance.checkPaymentValidity(
        email: email,
        platform: platform,
        shopName: shopName,
      );

      if (!mounted) return false;

      if (result.isValid && result.record != null) {
        setState(() {
          isPaymentValid = true;
          currentPaymentRecord = result.record;
        });
        return true;
      }

      setState(() {
        isPaymentValid = false;
        currentPaymentRecord = null;
      });
      return false;
    } catch (e, stack) {
      return false;
    }
  }

  Future<void> _navigateToPricingPlans() async {
    final platform = selectedShop;
    final shopName = await _getCurrentShopName();

    if (!mounted) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => PricingPlansOnlineScreen(
          platform: platform,
          shopName: shopName,
          shopDisplayName: selectedShop == "TikTok" ? selectedOption : null, // ADD THIS
          onPaymentSuccess: () {},
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _initializeWithPaymentCheck();
    }
  }

  /// Load shop data (extracted from original initData)
  Future<void> _loadShopData() async {
    final shopProvider = context.read<ShopProvider>();

    if (selectedShop == "TikTok") {
      await shopProvider.getTiktokShop();
      if (shopProvider.shops.isNotEmpty) {
        selectedOption = shopProvider.shops.map((s) => s["name"] as String).first;
        final selectedShopData = shopProvider.shops.firstWhere((s) => s["name"] == selectedOption);
        selectedCipher = selectedShopData["cipher"];
      }
    } else if (selectedShop == "Lazada") {
      await shopProvider.getLazadaShop();
      final lazadaSaved = await LocalData.getLocalData<String>('lazada_shops');
      if (lazadaSaved != null) {
        final list =
            (List<Map<String, dynamic>>.from(json.decode(lazadaSaved))).map((s) => s["LazadaAPPKey"] as String).toSet().toList();
        if (list.isNotEmpty) selectedOption = list.first;
      }
    } else if (selectedShop == "Shopee") {
      await shopProvider.getShopeeShop();
      final shopeeSaved = await LocalData.getLocalData<String>('shopee_shops');
      shopOptions["Shopee"] = shopeeSaved != null
          ? List<String>.from(
              (List<Map<String, dynamic>>.from(json.decode(shopeeSaved)))
                  .map((s) => s["ShopeeAPPKey"] as String)
                  .toSet()
                  .toList(),
            )
          : <String>[];
      if (shopOptions["Shopee"]!.isNotEmpty) {
        LocalData.shopeeShopId = selectedOption = shopOptions["Shopee"]!.first;
      }
    }

    // Fetch orders
    await shopProvider.fetchAllOrders(
      cipher: selectedCipher,
      selectedShop: selectedShop,
    );
  }

  String _getCurrentUserEmail() {
    return LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty ? LocalData.alternateEmail : LocalData.userEmail;
  }

  Future<String> _getCurrentShopName() async {
    switch (selectedShop.toLowerCase()) {
      case 'tiktok':
        return LocalData.tiktokOpenId;
      case 'shopee':
        return LocalData.shopeeShopId;
      case 'lazada':
        return LocalData.lazadaAccountId;
      default:
        return '';
    }
  }

  Future<void> initData() async {
    final shopProvider = context.read<ShopProvider>();
    CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
    if (selectedShop == "TikTok") {
      await shopProvider.getTiktokShop();
      if (shopProvider.shops.isNotEmpty) {
        selectedOption = shopProvider.shops.map((s) => s["name"] as String).first;
        final selectedShopData = shopProvider.shops.firstWhere((s) => s["name"] == selectedOption);
        selectedCipher = selectedShopData["cipher"];
      }
    } else if (selectedShop == "Lazada") {
      await shopProvider.getLazadaShop();
      final lazadaSaved = await LocalData.getLocalData<String>('lazada_shops');
      if (lazadaSaved != null) {
        final list =
            (List<Map<String, dynamic>>.from(json.decode(lazadaSaved))).map((s) => s["LazadaAPPKey"] as String).toSet().toList();
        if (list.isNotEmpty) selectedOption = list.first;
      }
    } else if (selectedShop == "Shopee") {
      await shopProvider.getShopeeShop();
      final shopeeSaved = await LocalData.getLocalData<String>('shopee_shops');
      shopOptions["Shopee"] = shopeeSaved != null
          ? List<String>.from(
              (List<Map<String, dynamic>>.from(json.decode(shopeeSaved)))
                  .map((s) => s["ShopeeAPPKey"] as String)
                  .toSet()
                  .toList(),
            )
          : <String>[];
      if (shopOptions["Shopee"]!.isNotEmpty) {
        LocalData.shopeeShopId = selectedOption = shopOptions["Shopee"]!.first;
      }
    }

    // Fetch orders
    await shopProvider.fetchAllOrders(
      cipher: selectedCipher,
      selectedShop: selectedShop,
    );

    Navigator.of(context).pop();
    setState(() {});
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await Navigator.pushNamed(context, RouteNames.mainScreen);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () async {
              await Navigator.pushNamed(context, RouteNames.mainScreen);
            },
          ),
          title: Text(AppLocalizations.of(context)!.onlinePrint,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20.sp, color: Colors.black87)),
          actions: [
            // Subscription status badge (NEW)
            if (currentPaymentRecord != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _buildSubscriptionBadge(),
              ),
            badges.Badge(
              position: badges.BadgePosition.topEnd(top: 6, end: 6),
              showBadge: !_hasPrinter,
              badgeStyle: const badges.BadgeStyle(
                badgeColor: Colors.transparent,
                padding: EdgeInsets.zero,
              ),
              badgeContent: const Icon(Icons.info, color: Colors.red, size: 18),
              child: IconButton(
                icon: const Icon(Icons.print, color: Colors.black),
                onPressed: () async {
                  connectPrinter(
                    context: context,
                    deviceKey: 'thermalDevice',
                    deviceNameKey: 'thermalDeviceName',
                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                    type: 'THERMAL',
                    dashboardRoute: RouteNames.mainScreen,
                    onConnected: () {
                      setState(() {
                        _hasPrinter = true;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer<ShopProvider>(
                builder: (context, shopProvider, child) {
                  final List<Map<String, dynamic>> graphData = [
                    {
                      "title": AppLocalizations.of(context)!.printed,
                      "value": selectedShop == "TikTok"
                          ? shopProvider.printed.length
                          : selectedShop == "Shopee"
                              ? shopProvider.processPrintedS.length
                              : shopProvider.printedL.length,
                      "color": DColors.primary,
                    },
                    {
                      "title": AppLocalizations.of(context)!.newOrder,
                      "value": selectedShop == "TikTok"
                          ? shopProvider.awaitingShipment.length
                          : selectedShop == "Shopee"
                              ? shopProvider.readyToShipS.length
                              : shopProvider.awaitingShipmentL.length,
                      "color": DColors.primary.withOpacity(0.8),
                    },
                    {
                      "title": AppLocalizations.of(context)!.canceled,
                      "value": selectedShop == "TikTok"
                          ? shopProvider.cancelled.length
                          : selectedShop == "Shopee"
                              ? shopProvider.cancelledS.length
                              : shopProvider.cancelledL.length,
                      "color": DColors.primary.withOpacity(0.6),
                    },
                    {
                      "title": AppLocalizations.of(context)!.processing,
                      "value": selectedShop == "TikTok"
                          ? shopProvider.shipping.length
                          : selectedShop == "Shopee"
                              ? shopProvider.processS.length
                              : shopProvider.shippingL.length,
                      "color": DColors.primary.withOpacity(0.4),
                    },
                  ];
                  final List<Map<String, dynamic>> items = selectedShop == "TikTok"
                      ? [
                          {
                            'icon': 'assets/icons/printerIcon.png',
                            'title': AppLocalizations.of(context)!.printedToday,
                            'count': '${shopProvider.printedToday.length}',
                            'color': DColors.primary.withOpacity(0.1)
                          },
                          {
                            'icon': 'assets/icons/car.png',
                            'title': AppLocalizations.of(context)!.shippedToday,
                            'count': '${shopProvider.shippingToday.length}',
                            'color': Colors.blue.shade50
                          },
                          {
                            'icon': 'assets/icons/card_icon.png',
                            'title': AppLocalizations.of(context)!.needToPrint,
                            'count': '${shopProvider.shipping.length}',
                            'color': Colors.cyan.shade50
                          },
                        ]
                      : selectedShop == "Shopee"
                          ? [
                              {
                                'icon': 'assets/icons/printerIcon.png',
                                'title': AppLocalizations.of(context)!.printedToday,
                                'count': '${shopProvider.printedTodayS.length}',
                                'color': DColors.primary.withOpacity(0.1)
                              },
                              {
                                'icon': 'assets/icons/car.png',
                                'title': AppLocalizations.of(context)!.shippedToday,
                                'count': '${shopProvider.shippingTodayS.length}',
                                'color': Colors.blue.shade50
                              },
                              {
                                'icon': 'assets/icons/card_icon.png',
                                'title': AppLocalizations.of(context)!.needToPrint,
                                'count': '${shopProvider.processS.length}',
                                'color': Colors.cyan.shade50
                              },
                            ]
                          : [
                              {
                                'icon': 'assets/icons/printerIcon.png',
                                'title': AppLocalizations.of(context)!.printedToday,
                                'count': '${shopProvider.printedTodayL.length}',
                                'color': DColors.primary.withOpacity(0.1)
                              },
                              {
                                'icon': 'assets/icons/car.png',
                                'title': AppLocalizations.of(context)!.shippedToday,
                                'count': '${shopProvider.shippingTodayL.length}',
                                'color': Colors.blue.shade50
                              },
                              {
                                'icon': 'assets/icons/card_icon.png',
                                'title': AppLocalizations.of(context)!.needToPrint,
                                'count': '${shopProvider.packedL.length}',
                                'color': Colors.cyan.shade50
                              },
                            ];
                  List<List<Map<String, dynamic>>> pages = [];
                  for (var i = 0; i < items.length; i += 2) {
                    pages.add(items.sublist(i, i + 2 > items.length ? items.length : i + 2));
                  }

                  final DateTimeRange defaultDateRange = DateTimeRange(
                    start: DateTime.now().subtract(const Duration(days: 7)),
                    end: DateTime.now(),
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)!.hey} ${LocalData.userName}",
                        style: context.titleMedium.copyWith(color: DColors.primary),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),
                      Text(
                        AppLocalizations.of(context)!.selectShop,
                        style: context.titleSmall.copyWith(color: DColors.primary),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildShopRow("TikTok"),
                          buildShopRow("Lazada"),
                          buildShopRow("Shopee"),
                        ],
                      ),
                      Text(
                        AppLocalizations.of(context)!.overview,
                        style: context.titleSmall.copyWith(color: DColors.primary),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),
                      SizedBox(
                        height: 144,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: pages.length,
                          onPageChanged: (index) {
                            setState(() {
                              currentPage = index;
                            });
                          },
                          itemBuilder: (context, pageIndex) {
                            final pageItems = pages[pageIndex];
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: pageItems.map((item) {
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      int tabIndex = 0;
                                      String filterType = '';

                                      if (selectedShop == "TikTok") {
                                        if (item['title'] == AppLocalizations.of(context)!.printedToday) {
                                          tabIndex = 2;
                                          filterType = 'printed';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.shippedToday) {
                                          tabIndex = 3;
                                          filterType = 'shipped';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.needToPrint) {
                                          tabIndex = 1;
                                          filterType = 'transit';
                                        }
                                      } else if (selectedShop == "Lazada") {
                                        if (item['title'] == AppLocalizations.of(context)!.printedToday) {
                                          tabIndex = 2;
                                          filterType = 'printed';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.shippedToday) {
                                          tabIndex = 4;
                                          filterType = 'shipped';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.needToPrint) {
                                          tabIndex = 1;
                                          filterType = 'transit';
                                        }
                                      } else if (selectedShop == "Shopee") {
                                        if (item['title'] == AppLocalizations.of(context)!.printedToday) {
                                          tabIndex = 2;
                                          filterType = 'printed';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.shippedToday) {
                                          tabIndex = 3;
                                          filterType = 'shipped';
                                        }
                                        if (item['title'] == AppLocalizations.of(context)!.needToPrint) {
                                          tabIndex = 1;
                                          filterType = 'transit';
                                        }
                                      }
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BatchPrint(
                                            initialTab: tabIndex,
                                            filterType: filterType,
                                            fromType: item['title'],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: item['color'],
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Image.asset(item['icon'], width: 24, height: 24),
                                          Text(item['title'], style: TextStyle(color: Colors.black87, fontSize: 16)),
                                          Text(item['count'], style: TextStyle(color: Colors.black54, fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList()
                                ..addAll(
                                  pageItems.length == 1 ? [Expanded(child: Container())] : [],
                                ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          pages.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: currentPage == index ? 12 : 8,
                            height: currentPage == index ? 12 : 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: currentPage == index ? DColors.primary : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              AppLocalizations.of(context)!.last7DaysActivities,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.titleSmall.copyWith(color: DColors.primary),
                            ),
                          ),
                          SizedBox(width: DSizes.spaceBtwItems.w),
                          Expanded(
                            flex: 1,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                              ),
                              onPressed: null,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 18),
                                  SizedBox(width: 4),
                                  Text(
                                    "${DateFormat('dd MMM', Localizations.localeOf(context).toString()).format(defaultDateRange.start)} - ${DateFormat('dd MMM', Localizations.localeOf(context).toString()).format(defaultDateRange.end)}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.bodyMedium.copyWith(color: DColors.primary.withOpacity(0.6)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(8.0)),
                          border: Border.all(
                            color: DColors.primary.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () {
                                int tabIndex = 2;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BatchPrint(
                                      initialTab: tabIndex,
                                      fromType: '7days',
                                    ),
                                  ),
                                );
                              },
                              dense: true,
                              leading: Container(
                                width: 32.0,
                                height: 32.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                                  color: DColors.grey,
                                ),
                                child: Padding(
                                  padding: REdgeInsets.all(6.0),
                                  child: Image.asset(
                                    'assets/icons/printerIcon.png',
                                    width: 16.0,
                                    height: 16.0,
                                  ),
                                ),
                              ),
                              title: Text(
                                AppLocalizations.of(context)!.printed,
                                style: context.bodyLarge.copyWith(color: DColors.primary),
                              ),
                              trailing: selectedShop == 'TikTok'
                                  ? Text(
                                      "${shopProvider.printed.length}",
                                      style: context.titleSmall.copyWith(color: DColors.primary),
                                    )
                                  : selectedShop == 'Shopee'
                                      ? Text(
                                          "${shopProvider.processPrintedS.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        )
                                      : Text(
                                          "${shopProvider.printedL.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        ),
                            ),
                            Padding(
                              padding: REdgeInsets.symmetric(horizontal: 16),
                              child: Divider(color: Colors.grey.shade200, thickness: 1),
                            ),
                            ListTile(
                              dense: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BatchPrint(
                                      initialTab: 0,
                                      fromType: '7days',
                                    ),
                                  ),
                                );
                              },
                              leading: Container(
                                width: 32.0,
                                height: 32.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                                  color: DColors.grey,
                                ),
                                child: Padding(
                                  padding: REdgeInsets.all(6.0),
                                  child: Image.asset(
                                    'assets/icons/neworder.png',
                                    width: 16.0,
                                    height: 16.0,
                                  ),
                                ),
                              ),
                              title: Text(
                                AppLocalizations.of(context)!.newOrder,
                                style: context.bodyLarge.copyWith(color: DColors.primary),
                              ),
                              trailing: selectedShop == 'TikTok'
                                  ? Text(
                                      "${shopProvider.awaitingShipment.length}",
                                      style: context.titleSmall.copyWith(color: DColors.primary),
                                    )
                                  : selectedShop == 'Shopee'
                                      ? Text(
                                          "${shopProvider.readyToShipS.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        )
                                      : Text(
                                          "${shopProvider.awaitingShipmentL.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        ),
                            ),
                            Padding(
                              padding: REdgeInsets.symmetric(horizontal: 16),
                              child: Divider(color: Colors.grey.shade200, thickness: 1),
                            ),
                            ListTile(
                              dense: true,
                              onTap: () {
                                int tabIndex = 0;

                                if (selectedShop == "TikTok") {
                                  tabIndex = 5;
                                } else if (selectedShop == "Lazada") {
                                  tabIndex = 7;
                                } else if (selectedShop == "Shopee") {
                                  tabIndex = 6;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BatchPrint(
                                      initialTab: tabIndex,
                                      fromType: '7days',
                                    ),
                                  ),
                                );
                              },
                              leading: Container(
                                width: 32.0,
                                height: 32.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                                  color: DColors.grey,
                                ),
                                child: Padding(
                                  padding: REdgeInsets.all(6.0),
                                  child: Image.asset(
                                    'assets/icons/cancel.png',
                                    width: 16.0,
                                    height: 16.0,
                                  ),
                                ),
                              ),
                              title: Text(
                                AppLocalizations.of(context)!.canceled,
                                style: context.bodyLarge.copyWith(color: DColors.primary),
                              ),
                              trailing: selectedShop == 'TikTok'
                                  ? Text(
                                      "${shopProvider.cancelled.length}",
                                      style: context.titleSmall.copyWith(color: DColors.primary),
                                    )
                                  : selectedShop == 'Shopee'
                                      ? Text(
                                          "${shopProvider.cancelledS.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        )
                                      : Text(
                                          "${shopProvider.cancelledL.length}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        ),
                            ),
                            Padding(
                              padding: REdgeInsets.symmetric(horizontal: 16),
                              child: Divider(color: Colors.grey.shade200, thickness: 1),
                            ),
                            ListTile(
                              dense: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BatchPrint(
                                      initialTab: 1,
                                      fromType: '7days',
                                    ),
                                  ),
                                );
                              },
                              leading: Container(
                                width: 32.0,
                                height: 32.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                                  color: DColors.grey,
                                ),
                                child: Padding(
                                  padding: REdgeInsets.all(6.0),
                                  child: Image.asset(
                                    'assets/icons/car.png',
                                    width: 16.0,
                                    height: 16.0,
                                  ),
                                ),
                              ),
                              title: Text(
                                AppLocalizations.of(context)!.processingForDelivery,
                                style: context.bodyLarge.copyWith(color: DColors.primary),
                              ),
                              trailing: selectedShop == 'TikTok'
                                  ? Text(
                                      "${shopProvider.processingTikTok}",
                                      style: context.titleSmall.copyWith(color: DColors.primary),
                                    )
                                  : selectedShop == 'Shopee'
                                      ? Text(
                                          "${shopProvider.processingShopee}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        )
                                      : Text(
                                          "${shopProvider.processingLazada}",
                                          style: context.titleSmall.copyWith(color: DColors.primary),
                                        ),
                            ),
                            Padding(
                              padding: REdgeInsets.symmetric(horizontal: 16),
                              child: Divider(color: Colors.grey.shade200, thickness: 1),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),
                      Text(
                        AppLocalizations.of(context)!.statisticsLast7Days,
                        style: context.titleSmall.copyWith(color: DColors.primary),
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(8.0)),
                          border: Border.all(
                            color: DColors.primary.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      AppLocalizations.of(context)!.overview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.bodyLarge.copyWith(color: DColors.primary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(width: DSizes.spaceBtwItems.w),
                                  Expanded(
                                    flex: 1,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size(0, 0),
                                      ),
                                      onPressed: null,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Icon(Icons.calendar_month_outlined, size: 18),
                                          SizedBox(width: 4),
                                          Text(
                                            "${DateFormat('dd MMM', Localizations.localeOf(context).toString()).format(defaultDateRange.start)} - ${DateFormat('dd MMM', Localizations.localeOf(context).toString()).format(defaultDateRange.end)}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: context.bodyMedium.copyWith(color: DColors.primary.withOpacity(0.6)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 180.w,
                                    height: 180.h,
                                    child: PieChart(
                                      PieChartData(
                                        sectionsSpace: 2,
                                        centerSpaceRadius: 0,
                                        pieTouchData: PieTouchData(
                                          touchCallback: (event, response) {
                                            setState(() {
                                              if (!event.isInterestedForInteractions ||
                                                  response == null ||
                                                  response.touchedSection == null) {
                                                touchedIndex = -1;
                                                return;
                                              }
                                              touchedIndex = response.touchedSection!.touchedSectionIndex;
                                            });
                                          },
                                        ),
                                        sections: List.generate(graphData.length, (i) {
                                          final isTouched = i == touchedIndex;
                                          return PieChartSectionData(
                                            color: graphData[i]['color'],
                                            value: graphData[i]['value'].toDouble(),
                                            title: "${graphData[i]['value']} \n ${graphData[i]['title']}",
                                            radius: isTouched ? 60 : 50,
                                            titleStyle: TextStyle(
                                              fontSize: 6,
                                              fontWeight: isTouched ? FontWeight.bold : FontWeight.normal,
                                              color: Colors.white,
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: DSizes.spaceBtwItems.w),
                                  Expanded(
                                    child: Column(
                                      children: graphData.map((item) {
                                        return Row(
                                          children: [
                                            Container(width: 12, height: 12, color: item['color']),
                                            const SizedBox(width: 8),
                                            Text("${item['title']}: ${item['value']}"),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              )),
        ),
      ),
    );
  }

  Widget buildShopRow(String shop) {
    final isSelected = selectedShop == shop;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      child: Row(
        children: [
          Radio<String>(
            value: shop,
            groupValue: selectedShop,
            onChanged: (value) async {
              if (value == null || value == selectedShop) return;

              selectedShop = value;

              setState(() {});
              await _initializeWithPaymentCheck();
            },
          ),
          Text(shop),
          if (isSelected)
            IconButton(
              key: _buttonKey,
              icon: Icon(
                Icons.arrow_drop_down,
                color: DColors.primary,
              ),
              onPressed: () async {
                final shopProvider = context.read<ShopProvider>();

                List<String> options = [];

                if (shop == "TikTok") {
                  options = shopProvider.shops.map((s) => s["name"] as String).toList();
                } else if (shop == "Shopee") {
                  final saved = await LocalData.getLocalData<String>('shopee_shops');

                  if (saved != null) {
                    final shops = List<Map<String, dynamic>>.from(json.decode(saved));
                    options = shops.map((s) => s["ShopeeAPPKey"] as String).toSet().toList();
                  }
                } else if (shop == "Lazada") {
                  final saved = await LocalData.getLocalData<String>('lazada_shops');

                  if (saved != null) {
                    final shops = List<Map<String, dynamic>>.from(json.decode(saved));

                    options = shops.map((s) => s["LazadaAPPKey"] as String).toSet().toList();
                  }
                }

                // If no options available, show message
                if (options.isEmpty) {
                  DSnackBar.errorSnackBar(
                    title: AppLocalizations.of(context)!.pleaseAuthorizeOrAddShop,
                  );
                  return;
                }

                final RenderBox renderBox = _buttonKey.currentContext!.findRenderObject() as RenderBox;
                final Offset offset = renderBox.localToGlobal(Offset.zero);
                final Size size = renderBox.size;

                final option = await showMenu<String>(
                  context: context,
                  position: RelativeRect.fromLTRB(
                    offset.dx - 60,
                    offset.dy + size.height,
                    offset.dx + size.width - 60,
                    offset.dy,
                  ),
                  items: options
                      .map((e) => PopupMenuItem<String>(
                            value: e,
                            child: Text(e),
                          ))
                      .toList(),
                );

                if (option != null) {
                  await _onShopChanged(shop, selectedOptionFromDropdown: option);
                }
              },
            ),
          if (isSelected && selectedOption != null)
            Flexible(
              child: Text(
                selectedOption!,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _onShopChanged(String shop, {String? selectedOptionFromDropdown}) async {
    selectedShop = shop;
    selectedOption = selectedOptionFromDropdown;

    final shopProvider = context.read<ShopProvider>();
    String tempShopName = '';
    String tiktokAppKey = '';

    if (shop == "TikTok" && selectedOptionFromDropdown != null) {
      final selectedShopData = shopProvider.shops.firstWhere((s) => s["name"] == selectedOptionFromDropdown, orElse: () => {});

      final shopIndex = shopProvider.shops.indexWhere((s) => s["name"] == selectedOptionFromDropdown);

      final tiktokShopsSaved = await LocalData.getLocalData<String>('tiktok_shops');
      if (tiktokShopsSaved != null) {
        final tiktokShops = List<Map<String, dynamic>>.from(json.decode(tiktokShopsSaved));
        final region = selectedShopData["region"];

        // Try to match by region first
        final matchedShop = tiktokShops.firstWhere(
          (s) => s["ShopCountry"] == region,
          orElse: () => <String, dynamic>{},
        );

        if (matchedShop.isNotEmpty) {
          tiktokAppKey = matchedShop["TikTokAPPKey"] ?? '';
        } else if (shopIndex >= 0 && shopIndex < tiktokShops.length) {
          tiktokAppKey = tiktokShops[shopIndex]["TikTokAPPKey"] ?? '';
        }
      }
      tempShopName = tiktokAppKey.isNotEmpty ? tiktokAppKey : (selectedShopData["id"]?.toString() ?? '');
    } else if (shop == "Lazada") {
      final lazadaSaved = await LocalData.getLocalData<String>('lazada_shops');
      if (lazadaSaved != null) {
        final shops = List<Map<String, dynamic>>.from(json.decode(lazadaSaved));
        final shopData = shops.firstWhere(
          (s) => s["LazadaAPPKey"] == selectedOptionFromDropdown,
          orElse: () => shops.isNotEmpty ? shops.first : {},
        );
        tempShopName = shopData["LazadaAPPKey"] ?? '';
      }
    } else if (shop == "Shopee") {
      final shopeeSaved = await LocalData.getLocalData<String>('shopee_shops');
      if (shopeeSaved != null) {
        final shops = List<Map<String, dynamic>>.from(json.decode(shopeeSaved));
        final shopData = shops.firstWhere(
          (s) => s["ShopeeAPPKey"] == selectedOptionFromDropdown,
          orElse: () => shops.isNotEmpty ? shops.first : {},
        );
        tempShopName = shopData["ShopeeAPPKey"] ?? '';
      }
    }

    // Check payment for the NEW platform and shop
    CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);

    final email = _getCurrentUserEmail();
    final result = await PaymentServiceOnline.instance.checkPaymentValidity(
      email: email,
      platform: shop,
      shopName: tempShopName,
    );

    Navigator.of(context).pop();

    if (!result.isValid) {
      setState(() {
        isPaymentValid = false;
        currentPaymentRecord = null;
      });
      await _navigateToPricingPlans();
      return;
    }

    // ============ PAYMENT VALID - PROCEED WITH SHOP CHANGE ============
    setState(() {
      isPaymentValid = true;
      currentPaymentRecord = result.record;
    });

    CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);

    if (shop == "TikTok") {
      final selectedShopData = shopProvider.shops.firstWhere((s) => s["name"] == selectedOption, orElse: () => {});
      selectedCipher = selectedShopData["cipher"] ?? '';
      await LocalData.saveLocalData('tiktokChipper', selectedCipher);

      shopProvider.updateShopRegion(selectedShopData['region']);
      //currentRegion = firstShop['region'];
      // Save TikTokAPPKey to tiktok_open_id
      final valueToSave = tiktokAppKey.isNotEmpty ? tiktokAppKey : tempShopName;
      if (valueToSave.isNotEmpty) {
        await LocalData.saveLocalData('tiktok_open_id', valueToSave);
        LocalData.tiktokOpenId = valueToSave;
        //await shopProvider.getTiktokShop();
      }
    } else if (shop == "Lazada") {
      final lazadaSaved = await LocalData.getLocalData<String>('lazada_shops');
      if (lazadaSaved != null) {
        final shops = List<Map<String, dynamic>>.from(json.decode(lazadaSaved));
        if (selectedOption == null && shops.isNotEmpty) selectedOption = shops.first["LazadaAPPKey"];
        final shopData = shops.firstWhere((s) => s["LazadaAPPKey"] == selectedOption);
        await LocalData.saveLocalData('lazadaAccountId', shopData["LazadaAPPKey"]);

        print('shopData ${shopData.toString()}');

        shopProvider.updateShopRegion(shopData['ShopCountry']);
        LocalData.lazadaAccountId = shopData["LazadaAPPKey"];
        //await shopProvider.getLazadaShop();
      }
    } else if (shop == "Shopee") {
      final shopeeSaved = await LocalData.getLocalData<String>('shopee_shops');
      if (shopeeSaved != null) {
        final shops = List<Map<String, dynamic>>.from(json.decode(shopeeSaved));
        if (selectedOption == null && shops.isNotEmpty) selectedOption = shops.first["ShopeeAPPKey"];
        final shopData = shops.firstWhere((s) => s["ShopeeAPPKey"] == selectedOption);
        print('========');
        print(shopData.toString());
        shopProvider.updateShopRegion(shopData['ShopCountry']);
        await LocalData.saveLocalData('shopeeShopId', shopData["ShopeeAPPKey"]);
        LocalData.shopeeShopId = shopData["ShopeeAPPKey"];
        //await shopProvider.getShopeeShop();
      }
    }

    await shopProvider.fetchAllOrders(cipher: selectedCipher, selectedShop: selectedShop);

    //await _initializeWithPaymentCheck();

    Navigator.of(context).pop();
    setState(() {});
  }

  /// Subscription badge widget (NEW)
  Widget _buildSubscriptionBadge() {
    final record = currentPaymentRecord;

    if (record == null) {
      return const SizedBox.shrink();
    }

    final remainingDays = record.remainingDays;
    final isExpiringSoon = remainingDays <= 7;

    return GestureDetector(
      onTap: () => _showSubscriptionDetails(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isExpiringSoon ? Colors.orange.shade100 : DColors.primary.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isExpiringSoon ? Icons.warning : Icons.verified,
              size: 14,
              color: isExpiringSoon ? Colors.orange : DColors.primary,
            ),
            const SizedBox(width: 4),
            Text(
              '$remainingDays ${AppLocalizations.of(context)!.days}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isExpiringSoon ? Colors.orange.shade800 : DColors.primary.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubscriptionDetails() {
    final record = currentPaymentRecord;
    if (record == null) return;

    if (record.shopPlatform.toLowerCase() != selectedShop.toLowerCase()) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
      return;
    }

    // FIX: Use selectedOption for TikTok display name, otherwise use record.shopName
    String displayShopName = record.shopName;
    if (selectedShop == "TikTok" && selectedOption != null) {
      displayShopName = selectedOption!;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.subscriptionDetails),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(AppLocalizations.of(context)!.platform, record.shopPlatform.toUpperCase()),
            _buildDetailRow(AppLocalizations.of(context)!.shop, displayShopName), // FIX: Use displayShopName
            _buildDetailRow(AppLocalizations.of(context)!.expireIn, _formatDate(record.paymentExpireTime)),
            _buildDetailRow(
              AppLocalizations.of(context)!.remaining,
              '${record.remainingDays} ${AppLocalizations.of(context)!.days}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToPricingPlans();
            },
            child: Text(AppLocalizations.of(context)!.reNew),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
