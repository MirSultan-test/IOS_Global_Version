import 'dart:typed_data';
import 'package:badges/badges.dart' as badges;
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_function/function/bluetooth_handler.dart';
import '../../../default/search_bar.dart';
import '../../../route/route_name.dart';
import '../../../utility/constants/colors.dart';
import '../../../utility/constants/global_variable.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/popup_dialog/alert_dialog.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../helper/func.dart';
import '../provider/shop_provider.dart';
import 'online_printer_home.dart';
import 'package:http/http.dart' as http;

class BatchPrint extends StatefulWidget {
  final int initialTab;
  final String? filterType;
  final String? fromType;
  const BatchPrint({
    super.key,
    this.initialTab = 0,
    this.filterType,
    this.fromType,
  });

  @override
  _BatchPrintState createState() => _BatchPrintState();
}

class _BatchPrintState extends State<BatchPrint> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool selectAll = false;
  List<int> selectedOrders = [];

  bool _hasPrinter = false;

  late String ip = "";
  late String bluetoothName = "";
  late int connectionType = 0;

  final List<String> tiktokTabs = [
    'Waiting for shipment',
    'Shipping',
    'Printed',
    'On The Way',
    'Delivered',
    'Cancel',
  ];

  final List<String> lazadaTabs = [
    'Waiting for shipment',
    'Packed',
    'Printed',
    'Ready to Ship',
    'On The Way',
    'Delivered',
    'Returned',
    'Cancelled',
  ];

  final List<String> shopeeTabs = [
    'Ready To Ship',
    'Processed',
    'Processed Printed',
    'On The Way',
    'Delivered',
    'Completed',
    'Cancelled',
  ];

  List<String> get tabs {
    if (selectedShop == "TikTok") {
      return tiktokTabs;
    } else if (selectedShop == "Lazada") {
      return lazadaTabs;
    } else if (selectedShop == "Shopee") {
      return shopeeTabs;
    }
    return tiktokTabs;
  }

  final Map<String, String> tiktokStatusMap = {
    'Waiting for shipment': "AWAITING_SHIPMENT",
    'On The Way': "IN_TRANSIT",
    'Shipping': "AWAITING_COLLECTION",
    'Printed': "AWAITING_COLLECTION",
    'Delivered': "DELIVERED",
    'Cancel': "CANCELLED",
  };

  final List<String> tiktokTabKeys = [
    'Waiting for shipment',
    'Shipping',
    'Printed',
    'On The Way',
    'Delivered',
    'Cancel',
  ];

  final List<String> lazadaTabKeys = [
    'Waiting for shipment',
    'Packed',
    'Printed',
    'Ready to Ship',
    'On The Way',
    'Delivered',
    'Returned',
    'Cancelled',
  ];

  final List<String> shopeeTabKeys = [
    'Ready To Ship',
    'Processed',
    'Processed Printed',
    'On The Way',
    'Delivered',
    'Completed',
    'Cancelled',
  ];

  List<String> getLocalizedTabs(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (selectedShop == "TikTok") {
      return [
        l10n.waitingForShipment,
        l10n.shipping,
        l10n.printed,
        l10n.onTheWay,
        l10n.delivered,
        l10n.cancel,
      ];
    } else if (selectedShop == "Lazada") {
      return [
        l10n.waitingForShipment,
        l10n.packed,
        l10n.printed,
        l10n.readyToShip,
        l10n.onTheWay,
        l10n.delivered,
        l10n.returned,
        l10n.cancelled,
      ];
    } else {
      return [
        l10n.readyToShip,
        l10n.processed,
        l10n.processedPrinted,
        l10n.onTheWay,
        l10n.delivered,
        l10n.completed,
        l10n.cancelled,
      ];
    }
  }

  List<String> get tabKeys {
    if (selectedShop == "TikTok") return tiktokTabKeys;
    if (selectedShop == "Lazada") return lazadaTabKeys;
    return shopeeTabKeys;
  }

  final Map<String, String> lazadaStatusMap = {
    'Waiting for shipment': "pending",
    'Packed': "Packed",
    'Printed': "Packed",
    'Ready to Ship': "ready_to_ship",
    'On The Way': "shipped",
    'Delivered': "delivered",
    'Returned': "returned",
    'Cancelled': "Canceled",
  };

  final Map<String, String> shopeeStatusMap = {
    'Ready To Ship': "READY_TO_SHIP",
    'Processed': "PROCESSED",
    'Processed Printed': "PROCESSED",
    'On The Way': "SHIPPED",
    'Delivered': "SHIPPED",
    'Completed': "COMPLETED",
    'Cancelled': "CANCELLED",
  };

  DateTimeRange? selectedDateRange;
  bool isLoading = false;
  late DateTimeRange defaultDateRange;
  final FocusNode searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _checkPrinterStatus();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    defaultDateRange = DateTimeRange(start: todayStart, end: todayStart);
    _tabController = TabController(length: tabs.length, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDateRange();

      if (widget.initialTab < tabs.length) {
        _tabController.animateTo(widget.initialTab);
      }

      if (widget.filterType != null && widget.filterType!.isNotEmpty) {
        final shopProvider = context.read<ShopProvider>();

        switch (widget.filterType) {
          case 'printed':
            if (selectedShop == "TikTok") {
              shopProvider.filteredPrinted = List.from(shopProvider.printedToday);
            } else if (selectedShop == "Shopee") {
              shopProvider.filteredProcessPrintedS = List.from(shopProvider.printedTodayS);
            } else {
              shopProvider.filteredPrintedL = List.from(shopProvider.printedTodayL);
            }
            break;

          case 'shipped':
            if (selectedShop == "TikTok") {
              shopProvider.filteredOnTheWay = List.from(shopProvider.shippingToday);
            } else if (selectedShop == "Shopee") {
              shopProvider.filteredOnTheWayS = List.from(shopProvider.shippingTodayS);
            } else {
              shopProvider.filteredOnTheWayL = List.from(shopProvider.shippingTodayL);
            }
            break;

          case 'transit':
            if (selectedShop == "TikTok") {
              shopProvider.filteredShipping = List.from(shopProvider.shipping);
            } else if (selectedShop == "Shopee") {
              shopProvider.filteredProcessS = List.from(shopProvider.processS);
            } else {
              shopProvider.filteredPackedL = List.from(shopProvider.packedL);
            }
            break;
        }

        shopProvider.setSearching(true);
      }
    });

    _tabController.addListener(() async {
      if (!mounted) return;

      setState(() {
        isLoading = true;
        selectedOrders.clear();
        selectAll = false;
      });

      final String tabName = tabKeys[_tabController.index];
      final String? orderStatus = selectedShop == "TikTok"
          ? tiktokStatusMap[tabName]
          : selectedShop == "Lazada"
              ? lazadaStatusMap[tabName]
              : shopeeStatusMap[tabName];

      if (orderStatus != null) {
        await callApi(orderStatus);
      }

      setState(() {
        isLoading = false;
      });
    });
  }

  void _initializeDateRange() {
    final fromType = widget.fromType?.toLowerCase() ?? '';
    final region = context.read<ShopProvider>().currentShopRegion;

    if (fromType.contains('today')) {
      final todayTs = getTodayTimestamps(region);
      final todayTimestamps = getApiTimestamps(region,
          dateRange: DateTimeRange(
            start: todayTs.start,
            end: todayTs.start, // same day
          ));
      selectedDateRange = DateTimeRange(
        start: todayTimestamps.fromUtc,
        end: todayTimestamps.toUtc,
      );
    } else {
      // Default 7 days
      final timestamps = getApiTimestamps(region);
      selectedDateRange = DateTimeRange(
        start: timestamps.fromUtc,
        end: timestamps.toUtc,
      );
    }

    defaultDateRange = selectedDateRange!;
    setState(() {});
  }

  Future<void> _checkPrinterStatus() async {
    final device = await LocalData.getLocalData<String>('thermalDevice');
    if (mounted) {
      setState(() {
        _hasPrinter = device != null;
      });
    }
  }

  Future<void> callApi(String statusName) async {
    final now = DateTime.now();
    final start = selectedDateRange?.start ?? now.subtract(const Duration(days: 7));
    final end = selectedDateRange?.end ?? now;
    if (selectedShop == 'TikTok') {
      final params = {
        "openId": LocalData.tiktokOpenId,
        "cipher": selectedCipher,
        "pageSize": 100,
        "createTimeGe": start.millisecondsSinceEpoch ~/ 1000,
        "createTimeLt": end.millisecondsSinceEpoch ~/ 1000,
        "updateTimeGe": start.millisecondsSinceEpoch ~/ 1000,
        "updateTimeLt": end.millisecondsSinceEpoch ~/ 1000,
        "orderStatus": statusName,
        "isBuyerRequestCancel": false,
        "shippingType": selectedShop.toUpperCase(),
        "sortField": "create_time",
        "sortOrder": "DESC",
      };

      try {
        await context.read<ShopProvider>().getTiktokList(params, selectedCipher);
      } catch (e) {
        debugPrint("Error fetching orders: $e");
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
      }
    } else if (selectedShop == 'Lazada') {
      final params = {
        "account": LocalData.lazadaAccountId,
        "limit": 100,
        "createdAfter": start.toUtc().toIso8601String(),
        "createdBefore": end.toUtc().toIso8601String(),
        "updateAfter": start.toUtc().toIso8601String(),
        "updateBefore": end.toUtc().toIso8601String(),
        "status": statusName,
        "sortBy": "updated_at",
        "sortDirection": "DESC",
      };
      try {
        await context.read<ShopProvider>().getLazadaList(params);
      } catch (e) {
        debugPrint("Error fetching orders: $e");
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
      }
    } else if (selectedShop == 'Shopee') {
      final params = {
        "pageSize": 100,
        "shopId": LocalData.shopeeShopId,
        "timeTo": end.millisecondsSinceEpoch ~/ 1000,
        "timeFrom": start.millisecondsSinceEpoch ~/ 1000,
        "orderStatus": statusName,
      };

      try {
        await context.read<ShopProvider>().getShopeeList(params);
      } catch (e) {
        debugPrint("Error fetching orders: $e");
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final navigator = Navigator.of(context);
          context.read<ShopProvider>().clearAllFilteredLists();
          CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
          await context.read<ShopProvider>().fetchAllOrders(
                cipher: selectedCipher,
                selectedShop: selectedShop,
              );
          if (navigator.canPop()) {
            navigator.pop();
          }
          if (navigator.canPop()) {
            navigator.pop();
          }
        }
      },
      child: GestureDetector(
        onTap: () => searchFocusNode.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () async {
                final navigator = Navigator.of(context);
                context.read<ShopProvider>().clearAllFilteredLists();
                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                await context.read<ShopProvider>().fetchAllOrders(cipher: selectedCipher, selectedShop: selectedShop);
                if (navigator.canPop()) {
                  navigator.pop();
                }
                if (navigator.canPop()) {
                  navigator.pop();
                }
              },
            ),
            title: Text('${AppLocalizations.of(context)!.batchPrint}($selectedShop)',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20.sp, color: Colors.black87)),
            actions: [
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
          body: Padding(
            padding: REdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomSearchBar(
                  title: AppLocalizations.of(context)!.search,
                  selectedShop: selectedShop,
                  tabController: _tabController,
                  focusNode: searchFocusNode,
                ),
                SizedBox(height: DSizes.spaceBtwItems.h),
                ExpansionTile(
                  title: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.orderSettings,
                        style: context.titleSmall.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "(${getLocalizedTabs(context)[_tabController.index]})",
                        style: context.bodySmall.copyWith(
                          color: DColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  dense: true,
                  enableFeedback: false,
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  collapsedShape: const RoundedRectangleBorder(
                    side: BorderSide.none,
                  ),
                  shape: const RoundedRectangleBorder(
                    side: BorderSide.none,
                  ),
                  trailing: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 24,
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (selectedShop == "TikTok")
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppLocalizations.of(context)!.selectShipmentProvider,
                              style: context.titleSmall.copyWith(color: DColors.primary),
                            ),
                          ),
                        SizedBox(height: 8),
                        if (selectedShop == "TikTok")
                          Consumer<ShopProvider>(
                            builder: (context, shopProvider, _) {
                              return Wrap(
                                spacing: 16,
                                children: shopProvider.shippingProviders.map((provider) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Radio<String>(
                                        value: provider["name"],
                                        groupValue: shopProvider.providerName,
                                        onChanged: (value) {
                                          shopProvider.providerName = value!;
                                          setState(() {});
                                        },
                                      ),
                                      Text(provider["name"]),
                                    ],
                                  );
                                }).toList(),
                              );
                            },
                          ),
                      ],
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            AppLocalizations.of(context)!.orderStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.titleSmall.copyWith(color: DColors.primary),
                          ),
                        ),
                        SizedBox(width: DSizes.spaceBtwItems.w),
                        Expanded(
                          flex: 3,
                          child: Container(
                            height: 32.h,
                            padding: REdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(8.0)),
                              border: Border.all(
                                color: Colors.grey,
                                width: 1,
                              ),
                            ),
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(0, 0),
                              ),
                              onPressed: () async {
                                searchFocusNode.unfocus();
                                await _showCustomDateRangePicker();
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 18),
                                  SizedBox(width: 1),
                                  Expanded(
                                    child: Text(
                                      selectedDateRange != null
                                          ? "${DateFormat('dd MMMM', Localizations.localeOf(context).toString()).format(selectedDateRange!.start)} - ${DateFormat('dd MMMM', Localizations.localeOf(context).toString()).format(selectedDateRange!.end)}"
                                          : "${DateFormat('dd MMMM', Localizations.localeOf(context).toString()).format(defaultDateRange.start)} - ${DateFormat('dd MMMM', Localizations.localeOf(context).toString()).format(defaultDateRange.end)}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.bodyMedium.copyWith(
                                        color: DColors.primary.withOpacity(0.6),
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios_sharp, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        labelColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: MediaQuery.of(context).size.width * 0.01,
                        ),
                        unselectedLabelColor: DColors.primary,
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabAlignment: TabAlignment.start,
                        indicator: BoxDecoration(
                          color: DColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: DColors.primary,
                          ),
                        ),
                        dividerColor: Colors.transparent,
                        tabs: getLocalizedTabs(context)
                            .map(
                              (e) => Container(
                                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: DColors.primary),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(e)),
                            )
                            .toList(),
                      ),
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      tabs.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _tabController.index == index ? DColors.primary : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: selectedShop == "TikTok"
                      ? TabBarView(
                          controller: _tabController,
                          children: [
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredAwaitingShipment : p.awaitingShipment,
                              ),
                            ),
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredShipping : p.shipping,
                              ),
                            ),
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredPrinted : p.printed,
                              ),
                            ),
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredOnTheWay : p.onTheWay,
                              ),
                            ),
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredDelivered : p.delivered,
                              ),
                            ),
                            Consumer<ShopProvider>(
                              builder: (_, p, __) => buildOrderListForTikTok(
                                p.isSearching ? p.filteredCancelled : p.cancelled,
                              ),
                            ),
                          ],
                        )
                      : selectedShop == "Lazada"
                          ? TabBarView(
                              controller: _tabController,
                              children: [
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredAwaitingShipmentL : p.awaitingShipmentL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredPackedL : p.packedL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredPrintedL : p.printedL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredShippingL : p.shippingL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredOnTheWayL : p.onTheWayL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredDeliveredL : p.deliveredL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredReturnedL : p.returnedL,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForLazada(
                                    p.isSearching ? p.filteredCancelledL : p.cancelledL,
                                  ),
                                ),
                              ],
                            )
                          : TabBarView(
                              controller: _tabController,
                              children: [
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredReadyToShipS : p.readyToShipS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredProcessS : p.processS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredProcessPrintedS : p.processPrintedS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredOnTheWayS : p.onTheWayS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredDeliveredS : p.deliveredS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredCompleteS : p.completedS,
                                  ),
                                ),
                                Consumer<ShopProvider>(
                                  builder: (_, p, __) => buildOrderListForShopee(
                                    p.isSearching ? p.filteredCancelledS : p.cancelledS,
                                  ),
                                ),
                              ],
                            ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isLoading
              ? SizedBox.shrink()
              : Padding(
                  padding: DPaddingTheme.bottomNavigationBarPadding(context),
                  child: AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, _) {
                      if (selectedShop == "TikTok") {
                        switch (_tabController.index) {
                          case 0:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.confirmAndPackage,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredAwaitingShipment.isNotEmpty
                                    ? context.read<ShopProvider>().filteredAwaitingShipment
                                    : context.read<ShopProvider>().awaitingShipment,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseSelectOrder);
                                return;
                              }
                              CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                              final provider = context.read<ShopProvider>();
                              bool success = false;
                              for (int index in selectedOrders) {
                                final order = provider.filteredAwaitingShipment.isNotEmpty
                                    ? provider.filteredAwaitingShipment[index]
                                    : provider.awaitingShipment[index];
                                final lineItem = order['lineItems']?[0];
                                final packageId = lineItem?['packageId']?.toString() ?? '';

                                if (packageId.isEmpty) continue;

                                success = await context.read<ShopProvider>().orderAcceptedAndPackageTiktok({
                                  "cipher": selectedCipher,
                                  "packageId": packageId,
                                }, selectedCipher);
                              }
                              if (success) {
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.awaitingShipment;
                                final filteredList = provider.filteredAwaitingShipment;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;

                                setState(() {});
                                DSnackBar.successSnackBar(
                                  title: AppLocalizations.of(context)!.success,
                                );
                              } else {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.failed,
                                );
                              }
                              Navigator.of(context).pop();
                            });
                          case 1:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.orderShippingAndPrint,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredShipping.isNotEmpty
                                    ? context.read<ShopProvider>().filteredShipping
                                    : context.read<ShopProvider>().shipping,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }

                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredShipping.isNotEmpty
                                      ? provider.filteredShipping[index]
                                      : provider.shipping[index];
                                  final lineItem = order['lineItems']?[0];
                                  final packageId = lineItem?['packageId']?.toString() ?? '';
                                  if (packageId.isEmpty) continue;

                                  final pdfBytes = await provider.fetchShipPdfAsBitmap(
                                    selectedCipher,
                                    packageId,
                                  );

                                  if (pdfBytes != null) pdfs.add(pdfBytes);

                                  await http.post(
                                    Uri.parse(
                                        "https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/printedIds/add?tikTokPrintedId=${order["id"].toString()}&email=${LocalData.userEmail}"),
                                    headers: {"Content-Type": "application/json"},
                                  );
                                }
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.shipping;
                                final filteredList = provider.filteredShipping;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });

                          case 2:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.printAwbAgain,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredPrinted.isNotEmpty
                                    ? context.read<ShopProvider>().filteredPrinted
                                    : context.read<ShopProvider>().printed,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredPrinted.isNotEmpty
                                      ? provider.filteredPrinted[index]
                                      : provider.printed[index];
                                  final lineItem = order['lineItems']?[0];
                                  final packageId = lineItem?['packageId']?.toString() ?? '';
                                  if (packageId.isEmpty) continue;

                                  final pdfBytes = await provider.fetchShipPdfAsBitmap(
                                    selectedCipher,
                                    packageId,
                                  );

                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });
                          case 3: // on the way
                            return buildBottomBar(AppLocalizations.of(context)!.exportToExcel, null, onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredOnTheWay.isNotEmpty
                                    ? context.read<ShopProvider>().filteredOnTheWay
                                    : context.read<ShopProvider>().onTheWay,
                                selectedOrders,
                                selectedShop,
                              );
                            });
                          case 4: // Delivered
                            return buildBottomBar(AppLocalizations.of(context)!.exportToExcel, null, onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredDelivered.isNotEmpty
                                    ? context.read<ShopProvider>().filteredDelivered
                                    : context.read<ShopProvider>().delivered,
                                selectedOrders,
                                selectedShop,
                              );
                            });
                          case 5: // Cancelled
                            return buildBottomBar(AppLocalizations.of(context)!.exportToExcel, null, onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredCancelled.isNotEmpty
                                    ? context.read<ShopProvider>().filteredCancelled
                                    : context.read<ShopProvider>().cancelled,
                                selectedOrders,
                                selectedShop,
                              );
                            });
                        }
                      } else if (selectedShop == "Lazada") {
                        switch (_tabController.index) {
                          case 0:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.confirmAndPackage,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredAwaitingShipmentL.isNotEmpty
                                    ? context.read<ShopProvider>().filteredAwaitingShipmentL
                                    : context.read<ShopProvider>().awaitingShipmentL,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                              final provider = context.read<ShopProvider>();
                              bool success = false;
                              for (int index in selectedOrders) {
                                final order = provider.filteredAwaitingShipmentL.isNotEmpty
                                    ? provider.filteredAwaitingShipmentL[index]
                                    : provider.awaitingShipmentL[index];
                                final id = order['order_number'].toString();
                                final packageId = await context.read<ShopProvider>().fetchPackageId(id);
                                var data = {
                                  "packages": [
                                    {"package_id": packageId}
                                  ]
                                };
                                success = await context.read<ShopProvider>().orderAcceptedAndPackageLazada(data);
                              }
                              if (success) {
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.awaitingShipmentL;
                                final filteredList = provider.filteredAwaitingShipmentL;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;

                                setState(() {});
                                DSnackBar.successSnackBar(
                                  title: AppLocalizations.of(context)!.success,
                                );
                              } else {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.failed,
                                );
                              }
                              Navigator.of(context).pop();
                            });
                          case 1:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.orderShippingAndPrint,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredPackedL.isNotEmpty
                                    ? context.read<ShopProvider>().filteredPackedL
                                    : context.read<ShopProvider>().packedL,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredPackedL.isNotEmpty
                                      ? provider.filteredPackedL[index]
                                      : provider.packedL[index];
                                  final id = order['order_number'].toString();
                                  final packageId = await context.read<ShopProvider>().fetchPackageId(id);

                                  var data = {
                                    "doc_type": "PDF",
                                    "print_item_list": true,
                                    "packages": [
                                      {"package_id": packageId}
                                    ]
                                  };
                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForLazada(data);

                                  if (pdfBytes != null) pdfs.add(pdfBytes);

                                  print('LocalData.userEmail ${LocalData.userEmail}');
                                  await http.post(
                                    Uri.parse(
                                        "https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/lazada/printedIds/add?LazadaPrintedId=${order["order_number"].toString()}&email=${LocalData.userEmail}"),
                                    headers: {"Content-Type": "application/json"},
                                  );
                                }
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.packedL;
                                final filteredList = provider.filteredPackedL;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});

                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });

                          case 2: // printed
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.printLazadaAwb,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredPrintedL.isNotEmpty
                                    ? context.read<ShopProvider>().filteredPrintedL
                                    : context.read<ShopProvider>().printedL,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }

                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final id = provider.filteredPrintedL.isNotEmpty
                                      ? provider.filteredPrintedL[index]['order_number'].toString()
                                      : provider.printedL[index]['order_number'].toString();
                                  final packageId = await context.read<ShopProvider>().fetchPackageId(id);

                                  var data = {
                                    "doc_type": "PDF",
                                    "print_item_list": true,
                                    "packages": [
                                      {"package_id": packageId}
                                    ]
                                  };

                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForLazada(data);

                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                }
                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotation_value': 0,
                                  'language_code': LocalData.languageCode,
                                  'printercategory': printCategory,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });
                          case 3: // Shipped
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.printLazadaAwb,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredShippingL.isNotEmpty
                                    ? context.read<ShopProvider>().filteredShippingL
                                    : context.read<ShopProvider>().shippingL,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final id = provider.filteredShippingL.isNotEmpty
                                      ? provider.filteredShippingL[index]['order_number'].toString()
                                      : provider.shippingL[index]['order_number'].toString();
                                  final packageId = await context.read<ShopProvider>().fetchPackageId(id);

                                  var data = {
                                    "doc_type": "PDF",
                                    "print_item_list": true,
                                    "packages": [
                                      {"package_id": packageId}
                                    ]
                                  };

                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForLazada(data);

                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});

                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });
                          case 4:
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredOnTheWayL.isNotEmpty
                                      ? context.read<ShopProvider>().filteredOnTheWayL
                                      : context.read<ShopProvider>().onTheWayL,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );
                          case 5: // Delivered
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredDeliveredL.isNotEmpty
                                      ? context.read<ShopProvider>().filteredDeliveredL
                                      : context.read<ShopProvider>().deliveredL,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );
                          case 6: // return
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseSelectOrder);
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredReturnedL.isNotEmpty
                                      ? context.read<ShopProvider>().filteredReturnedL
                                      : context.read<ShopProvider>().returnedL,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );
                          case 7: // cancel
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredCancelledL.isNotEmpty
                                      ? context.read<ShopProvider>().filteredCancelledL
                                      : context.read<ShopProvider>().cancelledL,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );
                        }
                      } else if (selectedShop == "Shopee") {
                        switch (_tabController.index) {
                          case 0:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.confirmAndPackage,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredReadyToShipS.isNotEmpty
                                    ? context.read<ShopProvider>().filteredReadyToShipS
                                    : context.read<ShopProvider>().readyToShipS,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                              final provider = context.read<ShopProvider>();
                              bool success = false;
                              for (int index in selectedOrders) {
                                final order = provider.filteredReadyToShipS.isNotEmpty
                                    ? provider.filteredReadyToShipS[index]
                                    : provider.readyToShipS[index];
                                final orderSn = order['order_sn']?.toString() ?? '';
                                if (orderSn.isEmpty) continue;

                                success = await context.read<ShopProvider>().orderAcceptedAndPackageShopee(
                                    {"shopId": LocalData.shopeeShopId, "orderSn": orderSn, "packageNumber": ''});
                              }
                              if (success) {
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.readyToShipS;
                                final filteredList = provider.filteredReadyToShipS;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;

                                setState(() {});
                                DSnackBar.successSnackBar(
                                  title: AppLocalizations.of(context)!.success,
                                );
                              } else {
                                DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failed);
                              }
                              Navigator.of(context).pop();
                            });
                          case 1: // Shipping
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.orderShippingAndPrint,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredProcessS.isNotEmpty
                                    ? context.read<ShopProvider>().filteredProcessS
                                    : context.read<ShopProvider>().processS,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredProcessS.isNotEmpty
                                      ? provider.filteredProcessS[index]
                                      : provider.processS[index];
                                  final orderSn = order['order_sn']?.toString() ?? '';
                                  if (orderSn.isEmpty) continue;

                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForShopee(
                                    orderSn,
                                  );
                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                  await http.post(
                                    Uri.parse(
                                        "https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/shopee/printedIds/add?shopeePrintedId=${order["order_sn"].toString()}&email=${LocalData.userEmail}"),
                                    headers: {"Content-Type": "application/json"},
                                  );
                                }
                                selectedOrders.sort((a, b) => b.compareTo(a));
                                final normalList = provider.processS;
                                final filteredList = provider.filteredProcessS;

                                for (int index in selectedOrders) {
                                  if (normalList.isNotEmpty && index < normalList.length) {
                                    normalList.removeAt(index);
                                  }
                                  if (filteredList.isNotEmpty && index < filteredList.length) {
                                    filteredList.removeAt(index);
                                  }
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });
                          case 2:
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.printAwbAgain,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredProcessPrintedS.isNotEmpty
                                    ? context.read<ShopProvider>().filteredProcessPrintedS
                                    : context.read<ShopProvider>().processPrintedS,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredProcessPrintedS.isNotEmpty
                                      ? provider.filteredProcessPrintedS[index]
                                      : provider.processPrintedS[index];
                                  final orderSn = order['order_sn']?.toString() ?? '';
                                  if (orderSn.isEmpty) continue;

                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForShopee(
                                    orderSn,
                                  );
                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });
                          case 3:
                            /* return buildBottomBar(
                              "Export Excel",
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(title: "Please select order);
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().onTheWayS,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );*/
                            return buildBottomBar(
                                AppLocalizations.of(context)!.exportToExcel, AppLocalizations.of(context)!.printAwbAgain,
                                onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredOnTheWayS.isNotEmpty
                                    ? context.read<ShopProvider>().filteredOnTheWayS
                                    : context.read<ShopProvider>().onTheWayS,
                                selectedOrders,
                                selectedShop,
                              );
                            }, onRight: () async {
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                final hasDevice = await LocalData.getLocalData<String>('thermalDevice');
                                if (hasDevice == null) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.selectPrinterDevice);
                                  await connectPrinter(
                                    context: context,
                                    deviceKey: 'thermalDevice',
                                    deviceNameKey: 'thermalDeviceName',
                                    printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                                    type: 'THERMAL',
                                    dashboardRoute: RouteNames.mainScreen,
                                    onConnected: () {
                                      setState(() {});
                                    },
                                  );
                                  return;
                                }
                                CustomAlertDialog().showAlertCircularSearch(AppLocalizations.of(context)!.loading);
                                final provider = context.read<ShopProvider>();
                                List<Uint8List> pdfs = [];

                                for (int index in selectedOrders) {
                                  final order = provider.filteredOnTheWayS.isNotEmpty
                                      ? provider.filteredOnTheWayS[index]
                                      : provider.onTheWayS[index];
                                  final orderSn = order['order_sn']?.toString() ?? '';

                                  if (orderSn.isEmpty) continue;

                                  final pdfBytes = await provider.fetchShipPdfAsBitmapForShopee(
                                    orderSn,
                                  );
                                  if (pdfBytes != null) pdfs.add(pdfBytes);
                                }

                                selectedOrders.clear();
                                selectAll = false;
                                Navigator.of(context).pop();
                                setState(() {});
                                var rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';

                                ip = await LocalData.getLocalData<String>('ipForThermal') ?? '0.0.0.0';
                                final checkConnectivity =
                                    await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');
                                connectionType = await getConnectionType(checkConnectivity ?? "");
                                final getDeviceName = connectionType == 1 ? ip.trim() : rawDevice;
                                print("getDeviceName: $getDeviceName");

                                await nativePlatform.invokeMethod('getSwiftNavigator5', {
                                  'images': pdfs,
                                  'width': 800.0,
                                  'height': 1080.0,
                                  'rotationDegree': 0,
                                  'printercategory': printCategory,
                                  'language_code': LocalData.languageCode,
                                  'rotation_value': 0,
                                  'getThermalBlueToothName': getDeviceName,
                                });
                              });
                            });

                          case 4:
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseSelectOrder);
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredDeliveredS.isNotEmpty
                                      ? context.read<ShopProvider>().filteredDeliveredS
                                      : context.read<ShopProvider>().deliveredS,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );

                          case 5:
                            return buildBottomBar(
                              AppLocalizations.of(context)!.exportToExcel,
                              null,
                              onLeft: () async {
                                if (selectedOrders.isEmpty) {
                                  DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                  );
                                  return;
                                }
                                await exportOrdersToExcel(
                                  context.read<ShopProvider>().filteredCompleteS.isNotEmpty
                                      ? context.read<ShopProvider>().filteredCompleteS
                                      : context.read<ShopProvider>().completedS,
                                  selectedOrders,
                                  selectedShop,
                                );
                              },
                            );
                          case 6: // Cancelled
                            return buildBottomBar(AppLocalizations.of(context)!.exportToExcel, null, onLeft: () async {
                              if (selectedOrders.isEmpty) {
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.pleaseSelectOrder,
                                );
                                return;
                              }
                              await exportOrdersToExcel(
                                context.read<ShopProvider>().filteredCancelledS.isNotEmpty
                                    ? context.read<ShopProvider>().filteredCancelledS
                                    : context.read<ShopProvider>().cancelledS,
                                selectedOrders,
                                selectedShop,
                              );
                            });
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _showCustomDateRangePicker() async {
    DateTimeRange tempSelectedRange = selectedDateRange ?? defaultDateRange;

    final fromController = TextEditingController(text: "${tempSelectedRange.start.toLocal()}".split(' ')[0]);
    final toController = TextEditingController(text: "${tempSelectedRange.end.toLocal()}".split(' ')[0]);

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Center(
                child: Text(
              AppLocalizations.of(context)!.selectDate,
              style: context.titleMedium.copyWith(color: DColors.primary),
            )),
            contentPadding: const EdgeInsets.all(16),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: tempSelectedRange.start,
                            firstDate: DateTime(2023),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              tempSelectedRange = DateTimeRange(
                                start: picked,
                                end: tempSelectedRange.end,
                              );
                              fromController.text = "${tempSelectedRange.start.toLocal()}".split(' ')[0];
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TextFormField(
                            controller: fromController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.startDate,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context)!.to,
                      style: context.bodySmall,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: tempSelectedRange.end,
                            firstDate: DateTime(2023),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              tempSelectedRange = DateTimeRange(
                                start: tempSelectedRange.start,
                                end: picked,
                              );
                              toController.text = "${tempSelectedRange.end.toLocal()}".split(' ')[0];
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TextFormField(
                            controller: toController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.endDate,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CancelButton(
                        height: 44.h,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Flexible(
                      child: PrimaryButton(
                        height: 44.h,
                        onPressed: () async {
                          if (!mounted) return;

                          Navigator.of(context).pop();

                          setState(() => selectedDateRange = tempSelectedRange);

                          BuildContext? loadingContext;

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (ctx) {
                              loadingContext = ctx;
                              return Center(
                                child: CircularProgressIndicator(
                                  color: DColors.primary.withOpacity(0.4),
                                ),
                              );
                            },
                          );

                          try {
                            await context.read<ShopProvider>().fetchAllOrders(
                                  cipher: selectedCipher,
                                  selectedShop: selectedShop,
                                  dateRange: selectedDateRange,
                                );
                          } catch (e) {
                            DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
                          } finally {
                            if (mounted && loadingContext != null) {
                              Navigator.of(loadingContext!).pop();
                            }
                          }
                        },
                        tittleText: Text(AppLocalizations.of(context)!.search),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Widget buildOrderListForLazada(List<dynamic> orders) {
    final totalItems = orders.fold<int>(0, (sum, order) {
      final count = order['items_count'];
      if (count is int) return sum + count;
      if (count is String) return sum + (int.tryParse(count) ?? 0);
      return sum;
    });
    return Column(
      children: [
        Row(
          children: [
            Checkbox(
              value: selectAll,
              visualDensity: const VisualDensity(horizontal: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (value) {
                setState(() {
                  selectAll = value!;
                  if (selectAll) {
                    selectedOrders = List.generate(orders.length, (index) => index);
                  } else {
                    selectedOrders.clear();
                  }
                });
              },
            ),
            Expanded(
              child: Text(
                "${AppLocalizations.of(context)!.selectAll}(${selectedOrders.length}/${orders.length}  ${AppLocalizations.of(context)!.order})",
                style: context.labelSmall,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: DColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "$totalItems ${AppLocalizations.of(context)!.items}",
                style: context.labelSmall.copyWith(
                  color: DColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        isLoading
            ? Expanded(child: Center(child: CircularProgressIndicator()))
            : Expanded(
                child: orders.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context)!.noDataFound,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      )
                    : ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final name = order['customer_first_name'] ?? 'Lazada Order';

                          final number = order['order_id'] ?? '';
                          final count = order['items_count'] ?? '';

                          bool isSelected = selectAll || selectedOrders.contains(index);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedOrders.contains(index)) {
                                  selectedOrders.remove(index);
                                } else {
                                  selectedOrders.add(index);
                                }
                              });
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isSelected ? DColors.primary : Colors.grey.shade100,
                                  width: 2,
                                ),
                              ),
                              child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 2),
                                  leading: Image.asset(
                                    'assets/icons/lazada_order.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.inventory_2_rounded,
                                    ),
                                  ),
                                  title: Text(
                                    safeText(name),
                                    style: context.bodyLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  subtitle:
                                      Text('${AppLocalizations.of(context)!.orderNumber} $number', style: context.bodyMedium),
                                  trailing: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '${AppLocalizations.of(context)!.items} $count',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.end,
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            foregroundColor: DColors.primary,
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          onPressed: () async {
                                            searchFocusNode.unfocus();
                                            await detailsDialogLazada(context, order);
                                          },
                                          child: Text(
                                            AppLocalizations.of(context)!.details,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ),
                          );
                        },
                      ),
              ),
      ],
    );
  }

  Widget buildOrderListForTikTok(List<dynamic> orders) {
    final totalItems = orders.fold<int>(0, (sum, order) {
      final List<dynamic> lineItems = order['lineItems'] ?? [];
      return sum + lineItems.length;
    });
    return Column(
      children: [
        Row(
          children: [
            Checkbox(
              value: selectAll,
              visualDensity: const VisualDensity(horizontal: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (value) {
                setState(() {
                  selectAll = value!;
                  if (selectAll) {
                    selectedOrders = List.generate(orders.length, (index) => index);
                  } else {
                    selectedOrders.clear();
                  }
                });
              },
            ),
            Expanded(
              child: Text(
                "${AppLocalizations.of(context)!.selectAll}(${selectedOrders.length}/${orders.length} ${AppLocalizations.of(context)!.order})",
                style: context.labelSmall,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: DColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "$totalItems ${AppLocalizations.of(context)!.items}",
                style: context.labelSmall?.copyWith(
                  color: DColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        isLoading
            ? Expanded(child: Center(child: CircularProgressIndicator()))
            : Expanded(
                child: orders.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context)!.noDataFound,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      )
                    : ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final List<dynamic> lineItems = order['lineItems'] ?? [];
                          final itemCount = lineItems.length;

                          // First item for preview image
                          final firstItem = lineItems.isNotEmpty ? lineItems[0] : null;
                          final imageUrl = firstItem?['skuImage'] ?? '';
                          final number = order['id'] ?? '';
                          final recipientName = order['recipientAddress']?['name'] ?? AppLocalizations.of(context)!.unknown;

                          bool isSelected = selectAll || selectedOrders.contains(index);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedOrders.contains(index)) {
                                  selectedOrders.remove(index);
                                } else {
                                  selectedOrders.add(index);
                                }
                              });
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isSelected ? DColors.primary : Colors.grey.shade100,
                                  width: 2,
                                ),
                              ),
                              child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      imageUrl,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
                                    ),
                                  ),
                                  title: Text(
                                    safeText(recipientName),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${AppLocalizations.of(context)!.orderNumber} $number',
                                    style: context.bodyMedium,
                                  ),
                                  trailing: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '$itemCount ${AppLocalizations.of(context)!.items}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            foregroundColor: DColors.primary,
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          onPressed: () async {
                                            searchFocusNode.unfocus();
                                            detailsDialogTiktok(context, order);
                                          },
                                          child: Text(
                                            AppLocalizations.of(context)!.details,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )

                                  /*Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$itemCount ${AppLocalizations.of(context)!.items}',
                            style: context.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: DColors.primary,
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: DColors.primary,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              searchFocusNode.unfocus();
                              detailsDialogTiktok(context, order);
                            },
                            child: Text(AppLocalizations.of(context)!.details),
                          ),
                        ],
                      ),
                    ),*/
                                  ),
                            ),
                          );
                        },
                      ),
              ),
      ],
    );
  }

  Widget buildOrderListForShopee(List<dynamic> orders) {
    final totalItems = orders.fold<int>(0, (sum, order) {
      final int itemCount = order['item_count'] ?? 0;
      return sum + itemCount;
    });

    return Column(
      children: [
        Row(
          children: [
            Checkbox(
              value: selectAll,
              visualDensity: const VisualDensity(horizontal: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (value) {
                setState(() {
                  selectAll = value!;
                  if (selectAll) {
                    selectedOrders = List.generate(orders.length, (index) => index);
                  } else {
                    selectedOrders.clear();
                  }
                });
              },
            ),
            Expanded(
              child: Text(
                "${AppLocalizations.of(context)!.selectAll}(${selectedOrders.length}/${orders.length} ${AppLocalizations.of(context)!.order})",
                style: context.labelSmall,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: DColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "$totalItems ${AppLocalizations.of(context)!.items}",
                style: context.labelSmall.copyWith(
                  color: DColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        isLoading
            ? const Expanded(child: Center(child: CircularProgressIndicator()))
            : Expanded(
                child: ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final orderSN = order['order_sn'] ?? '';
                    final orderStatus = order['order_status'] ?? 'Unknown';

                    bool isSelected = selectAll || selectedOrders.contains(index);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selectedOrders.contains(index)) {
                            selectedOrders.remove(index);
                          } else {
                            selectedOrders.add(index);
                          }
                        });
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected ? DColors.primary : Colors.grey.shade200,
                            width: 2,
                          ),
                        ),
                        child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            leading: CircleAvatar(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                color: DColors.primary,
                              ),
                            ),
                            title: Text(
                              '${AppLocalizations.of(context)!.orderNumber}: $orderSN',
                              style: context.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: Text(
                              '${AppLocalizations.of(context)!.status}: $orderStatus',
                              style: context.bodyMedium,
                            ),
                            trailing: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${AppLocalizations.of(context)!.items} ${order['item_count'] ?? 0}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: DColors.primary,
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () async {
                                      searchFocusNode.unfocus();
                                      detailsDialogShopee(context, order);
                                    },
                                    child: Text(
                                      AppLocalizations.of(context)!.details,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            /*TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: DColors.primary,
                            ),
                            onPressed: () {
                              detailsDialogShopee(context, order);
                            },
                            child: Text(AppLocalizations.of(context)!.details),
                          ),*/
                            ),
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }
}
