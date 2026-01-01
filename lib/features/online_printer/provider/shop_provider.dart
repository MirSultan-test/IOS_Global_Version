import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf_image_renderer/pdf_image_renderer.dart';
import '../../../network/network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/global_context.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../helper/func.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ShopProvider with ChangeNotifier {
  List<Map<String, dynamic>> shops = [];
  Map<String, dynamic>? selectedShop;
  final String baseUrl = "https://grozziieget.zjweiting.com:8033/tht/grozziiePrinter";

  String currentShopRegion = 'MY';

  List<dynamic> awaitingShipment = [];
  List<dynamic> shipping = [];
  List<dynamic> onTheWay = [];
  List<dynamic> printed = [];
  List<dynamic> delivered = [];
  List<dynamic> cancelled = [];

  List<Map<String, dynamic>> awaitingShipmentL = [];
  List<Map<String, dynamic>> packedL = [];
  List<Map<String, dynamic>> onTheWayL = [];
  List<Map<String, dynamic>> printedL = [];
  List<Map<String, dynamic>> shippingL = [];
  List<Map<String, dynamic>> deliveredL = [];
  List<Map<String, dynamic>> returnedL = [];
  List<Map<String, dynamic>> cancelledL = [];

  List<Map<String, dynamic>> readyToShipS = [];
  List<Map<String, dynamic>> processS = [];
  List<Map<String, dynamic>> processPrintedS = [];
  List<Map<String, dynamic>> onTheWayS = [];
  List<Map<String, dynamic>> deliveredS = [];
  List<Map<String, dynamic>> completedS = [];
  List<Map<String, dynamic>> cancelledS = [];

  List<Map<String, dynamic>> shippingProviders = [];
  String providerName = "";

  List<Map<String, dynamic>> filteredAwaitingShipment = [];
  List<Map<String, dynamic>> filteredShipping = [];
  List<Map<String, dynamic>> filteredOnTheWay = [];
  List<Map<String, dynamic>> filteredPrinted = [];
  List<Map<String, dynamic>> filteredDelivered = [];
  List<Map<String, dynamic>> filteredCancelled = [];

  List<Map<String, dynamic>> filteredAwaitingShipmentL = [];
  List<Map<String, dynamic>> filteredOnTheWayL = [];
  List<Map<String, dynamic>> filteredPackedL = [];
  List<Map<String, dynamic>> filteredPrintedL = [];
  List<Map<String, dynamic>> filteredShippingL = [];
  List<Map<String, dynamic>> filteredDeliveredL = [];
  List<Map<String, dynamic>> filteredReturnedL = [];
  List<Map<String, dynamic>> filteredCancelledL = [];

  List<Map<String, dynamic>> filteredReadyToShipS = [];
  List<Map<String, dynamic>> filteredProcessS = [];
  List<Map<String, dynamic>> filteredProcessPrintedS = [];
  List<Map<String, dynamic>> filteredOnTheWayS = [];
  List<Map<String, dynamic>> filteredDeliveredS = [];
  List<Map<String, dynamic>> filteredCompleteS = [];
  List<Map<String, dynamic>> filteredCancelledS = [];

  List<Map<String, dynamic>> printedToday = [];
  List<Map<String, dynamic>> shippingToday = [];

  List<Map<String, dynamic>> printedTodayL = [];
  List<Map<String, dynamic>> shippingTodayL = [];

  List<Map<String, dynamic>> printedTodayS = [];
  List<Map<String, dynamic>> shippingTodayS = [];

  int processingTikTok = 0;
  int processingLazada = 0;
  int processingShopee = 0;

  bool isSearching = false;

  static String tiktokShops = '';

  void setSearching(bool value) {
    isSearching = value;
    notifyListeners();
  }

  void updateShopRegion(String region) {
    if (region.isNotEmpty) {
      currentShopRegion = region.toUpperCase();
      debugPrint("✅ Shop region updated to: $currentShopRegion");
      notifyListeners();
    }
  }

  Future<void> addLazadaShop(String email, String accountId) async {
    await getLazadaShop();
    final url = Uri.parse("$baseUrl/lazada/shop/add");
    final body = {
      "LazadaUserEmail": email,
      "ShopCountry": currentShopRegion,
      "LazadaAPPKey": accountId,
      "active": true,
    };

    final response = await http.post(url, body: jsonEncode(body), headers: {
      "Content-Type": "application/json",
    });

    if (response.statusCode == 201) {
      await LocalData.saveLocalData('lazada_account_id', accountId);
      LocalData.lazadaAccountId = accountId;

      await _checkAndAddFreeTrialForShop(
        email: email,
        shopPlatform: "lazada",
        shopName: accountId,
      );

      DSnackBar.successSnackBar(
        title: "✅${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.lazadaShopAddedSuccessfully}",
      );
    } else {
      DSnackBar.errorSnackBar(
        title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.failedToSet,
      );
    }
  }

  Future<void> addTikTokShop(String email, String openId) async {
    await getAuthorizeTiktokShop(openId);
    final url = Uri.parse("$baseUrl/tiktok/shop/add");
    final body = {
      "TikTokUserEmail": email,
      "ShopCountry": currentShopRegion,
      "TikTokAPPKey": openId,
      "active": true,
    };

    final response = await http.post(url, body: jsonEncode(body), headers: {
      "Content-Type": "application/json",
    });

    if (response.statusCode == 201) {
      await LocalData.saveLocalData('tiktok_open_id', openId);
      LocalData.tiktokOpenId = openId;

      await _checkAndAddFreeTrialForShop(
        email: email,
        shopPlatform: "tiktok",
        shopName: openId,
      );

      DSnackBar.successSnackBar(
        title: "✅${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.tiktokShopLinkedSuccessfully}",
      );
    } else {
      DSnackBar.errorSnackBar(
        title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.failedToSet,
      );
    }
  }

  Future<void> addShopeeShop(String shopId, String code) async {
    await getShopeeShop();

    final dynamicUrl = Uri.parse(
      "https://grozziie.zjweiting.com:3091/shopee-open-shop/auth/dynamic?code=$code&state=$shopId",
    );

    try {
      await http.get(dynamicUrl);
    } catch (e) {
      DSnackBar.errorSnackBar(
          title: "⚠ ${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.dynamicShopeeCallFailed}");
    }

    final url = Uri.parse("$baseUrl/shopee/shop/add");
    final body = {
      "ShopeeUserEmail": LocalData.userEmail,
      "ShopCountry": currentShopRegion,
      "ShopeeAPPKey": shopId,
      "active": true,
    };

    final response = await http.post(url, body: jsonEncode(body), headers: {
      "Content-Type": "application/json",
    });

    if (response.statusCode == 201) {
      await LocalData.saveLocalData('shopee_shop_id', shopId);
      LocalData.shopeeShopId = shopId;

      await _checkAndAddFreeTrialForShop(
        email: LocalData.userEmail ?? "",
        shopPlatform: "shopee",
        shopName: shopId,
      );

      DSnackBar.successSnackBar(
        title: "✅${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.shopeeShopLinkedSuccessfully}",
      );
    } else {
      DSnackBar.errorSnackBar(
        title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.failedToSet,
      );
    }
  }

  Future<void> _checkAndAddFreeTrialForShop({
    required String email,
    required String shopPlatform,
    required String shopName,
  }) async {
    try {
      final paymentUrl = Uri.parse(
        "https://grozziieget.zjweiting.com:8033/tht/printerUserPaymentInfo/$email",
      );
      final paymentRes = await http.get(paymentUrl);

      if (paymentRes.statusCode == 200) {
        final paymentData = json.decode(paymentRes.body);

        final platformData = paymentData["result"]?[shopPlatform];
        final List<String> paidShopNames = [];

        if (platformData != null && platformData is List) {
          for (var p in platformData) {
            if (p["shopName"] != null) {
              paidShopNames.add(p["shopName"].toString());
            }
          }
        }

        debugPrint("🔍 Paid shops for $shopPlatform: $paidShopNames");

        if (!paidShopNames.contains(shopName)) {
          await _addFreeTrialPayment(
            email: email,
            shopPlatform: shopPlatform,
            shopName: shopName,
          );
        } else {
          debugPrint("✅ Shop $shopName already has payment");
        }
      } else {
        await _addFreeTrialPayment(
          email: email,
          shopPlatform: shopPlatform,
          shopName: shopName,
        );
      }
    } catch (e) {
      debugPrint("❌ Error checking payment info: $e");
    }
  }

  Future<int> _fetchFreeTrialDuration(String platform) async {
    try {
      final url = Uri.parse(
        "https://grozziieget.zjweiting.com:8033/tht/grozziiePrinter/pricing/country/MY/platform/$platform",
      );
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final freeTrialDays = data["freeTrialDays"] ?? data["result"]?["freeTrialDays"] ?? 14;
        return freeTrialDays is int ? freeTrialDays : int.tryParse(freeTrialDays.toString()) ?? 14;
      }
    } catch (e) {
      debugPrint("❌ Error fetching free trial duration: $e");
    }
    return 14;
  }

  Future<void> _addFreeTrialPayment({
    required String email,
    required String shopPlatform,
    required String shopName,
  }) async {
    try {
      final freeTrialDays = await _fetchFreeTrialDuration(shopPlatform);

      final now = DateTime.now().toUtc();
      final expireTime = now.add(Duration(days: freeTrialDays));

      String formatDateTime(DateTime dt) {
        return "${dt.toIso8601String().split('.')[0]}Z";
      }

      final paymentInfo = {
        "email": email,
        "shopPlatform": shopPlatform,
        "shopName": shopName,
        "paymentTime": formatDateTime(now),
        "paymentExpireTime": formatDateTime(expireTime),
        "amount": 0,
        "currency": "USD",
      };

      debugPrint("📤 Adding free trial: $paymentInfo");

      final url = Uri.parse(
        "https://grozziieget.zjweiting.com:8033/tht/printerUserPaymentInfo/add",
      );

      final response = await http.post(
        url,
        body: jsonEncode(paymentInfo),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint("✅ Free trial added for $shopPlatform shop: $shopName");
        await LocalData.saveLocalData('paymentInfo', response.body);
      } else {
        debugPrint("❌ Failed to add free trial: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Error adding free trial payment: $e");
    }
  }

  Future<void> getTiktokShop() async {
    try {
      final url = Uri.parse("https://grozziieget.zjweiting.com:8033/tht/grozziiePrinter/tiktok/shop/${LocalData.userEmail}");

      final res = await http.get(url);

      if (res.statusCode == 200) {
        final body = json.decode(res.body);

        if (body["code"] == 200 && body["data"] != null && body["data"].isNotEmpty) {
          List<Map<String, dynamic>> tiktokShops = List<Map<String, dynamic>>.from(body["data"]);

          await LocalData.saveLocalData('tiktok_shops', json.encode(tiktokShops));

          LocalData.tiktokOpenId = tiktokShops.first["TikTokAPPKey"];

          debugPrint('***tiktok***');
          debugPrint(tiktokShops.first.toString());

          // FIX: Use ShopCountry field from saved data
          final savedRegion = tiktokShops.first['ShopCountry'];
          if (savedRegion != null && savedRegion.toString().isNotEmpty) {
            updateShopRegion(savedRegion.toString());
          }

          await LocalData.saveLocalData('tiktok_open_id', tiktokShops.first["TikTokAPPKey"]);

          shops.clear();

          for (var shop in tiktokShops) {
            await getAuthorizeTiktokShop(shop["TikTokAPPKey"]);
          }

          debugPrint("TikTok shops saved successfully: ${tiktokShops.length} shops, authorized: ${shops.length}");
        } else {
          debugPrint("No TikTok shop data found");
        }
      } else {
        debugPrint("API Error: ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching TikTok shop: $e");
    }
  }

  Future<void> getAuthorizeTiktokShop(String openId) async {
    try {
      final res = await Network().getDataOpen2('/api/dev/shops/authorizedShops?openId=$openId');

      final body = json.decode(res.body);

      if (res.statusCode == 200 && body["code"] == 0) {
        List<Map<String, dynamic>> newShops = List<Map<String, dynamic>>.from(body["data"]["shops"]);
        if (newShops.isNotEmpty) {
          final apiRegion = newShops.first['region'];
          if (apiRegion != null && apiRegion.toString().isNotEmpty) {
            updateShopRegion(apiRegion.toString());
          }
        }
        shops.addAll(newShops);
        notifyListeners();
      } else {
        debugPrint("Server Error: ${body["message"]}");
      }
    } catch (e) {
      debugPrint("Error fetching shops: $e");
    }
  }

  Future<void> getLazadaShop() async {
    try {
      final url =
          Uri.parse("https://grozziieget.zjweiting.com:8033/tht/grozziiePrinter/lazada/shop/${LocalData.userEmail}/Active");
      debugPrint("Fetching Lazada shops from: $url");

      final res = await http.get(url);
      debugPrint("Response status code: ${res.statusCode}");

      if (res.statusCode != 200) {
        debugPrint("API Error: ${res.statusCode}");
        return;
      }

      final body = json.decode(res.body);
      debugPrint("Lazada API response body: $body");

      if (body["code"] != 200 || body["data"] == null || body["data"].isEmpty) {
        debugPrint("No Lazada shop data found");
        return;
      }

      List<Map<String, dynamic>> activeShops = List<Map<String, dynamic>>.from(body["data"]);
      debugPrint("Active shops fetched: ${activeShops.map((s) => s["LazadaAPPKey"]).toList()}");

      final dynamicUrl = Uri.parse("https://grozziie.zjweiting.com:3091/lazada-open-shop/api/dev/dynamic/all");
      debugPrint("Fetching dynamic shop info from: $dynamicUrl");

      final dynamicRes = await http.get(dynamicUrl);
      debugPrint("Dynamic API response status: ${dynamicRes.statusCode}");

      if (dynamicRes.statusCode != 200) {
        debugPrint("Dynamic API Error: ${dynamicRes.statusCode}");
        return;
      }

      final dynamicBody = json.decode(dynamicRes.body) as Map<String, dynamic>;
      debugPrint("Dynamic API response keys: ${dynamicBody.keys.toList()}");

      List<Map<String, dynamic>> enrichedShops = [];

      for (var shop in activeShops) {
        final appKey = shop["LazadaAPPKey"];
        debugPrint("Processing shop appKey: $appKey");

        if (dynamicBody.containsKey(appKey)) {
          final dynamicData = dynamicBody[appKey];
          final countryUserInfo = dynamicData["country_user_info"];
          final shopCountry = (countryUserInfo is List && countryUserInfo.isNotEmpty) ? countryUserInfo.first["country"] : null;

          debugPrint("Matched dynamic shop. ShopCountry: $shopCountry");

          enrichedShops.add({
            ...shop,
            "ShopCountry": shopCountry,
          });
        } else {
          debugPrint("No dynamic data found for appKey: $appKey");
          enrichedShops.add(shop);
        }
      }

      await LocalData.saveLocalData('lazada_shops', json.encode(enrichedShops));
      debugPrint("Merged shops saved locally: ${enrichedShops.map((s) => s["ShopCountry"]).toList()}");

      if (enrichedShops.isNotEmpty) {
        LocalData.lazadaAccountId = enrichedShops.first["LazadaAPPKey"];

        debugPrint('***lazada***');
        debugPrint(enrichedShops.first.toString());

        final region = enrichedShops.first['ShopCountry'];
        if (region != null && region.toString().isNotEmpty) {
          updateShopRegion(region.toString());
        }

        debugPrint("Default LazadaAccountId set: ${LocalData.lazadaAccountId}");

        await LocalData.saveLocalData('lazadaAccountId', enrichedShops.first["LazadaAPPKey"]);
      }

      debugPrint("✅ Lazada shops merged & saved successfully");
    } catch (e, stack) {
      debugPrint("❌ Error fetching Lazada shops: $e");
      debugPrint(stack.toString());
    }
  }

  Future<void> getShopeeShop() async {
    try {
      final url = Uri.parse("https://grozziieget.zjweiting.com:8033/tht/grozziiePrinter/shopee/shop/${LocalData.userEmail}");

      final res = await http.get(url);
      if (res.statusCode == 200) {
        final body = json.decode(res.body);

        if (body["code"] == 200 && body["data"] != null && body["data"].isNotEmpty) {
          List<Map<String, dynamic>> shops = List<Map<String, dynamic>>.from(body["data"]);

          await LocalData.saveLocalData('shopee_shops', json.encode(shops));

          LocalData.shopeeShopId = body["data"][0]["ShopeeAPPKey"];

          debugPrint('***shopee***');
          debugPrint(body["data"][0]['ShopCountry'].toString());

          // FIX: Update region from ShopCountry
          final region = body["data"][0]['ShopCountry'];
          if (region != null && region.toString().isNotEmpty) {
            updateShopRegion(region.toString());
          }

          debugPrint("Shopee shops saved successfully");
        } else {
          debugPrint("No Shopee shop data found");
        }
      } else {
        debugPrint("API Error: ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching Shopee shops: $e");
    }
  }

  Future<void> updateRegionForShop(String platform, String shopIdentifier) async {
    try {
      if (platform == "TikTok") {
        // Get region from authorized shops API
        final res = await Network().getDataOpen2('/api/dev/shops/authorizedShops?openId=${LocalData.tiktokOpenId}');
        final body = json.decode(res.body);
        if (res.statusCode == 200 && body["code"] == 0) {
          final shopsList = body["data"]["shops"] as List<dynamic>? ?? [];
          final matchedShop = shopsList.firstWhere(
            (s) => s["name"] == shopIdentifier || s["id"] == shopIdentifier,
            orElse: () => null,
          );
          if (matchedShop != null && matchedShop["region"] != null) {
            updateShopRegion(matchedShop["region"].toString());
          }
        }
      } else if (platform == "Lazada") {
        final saved = await LocalData.getLocalData<String>('lazada_shops');
        if (saved != null) {
          final shops = List<Map<String, dynamic>>.from(json.decode(saved));
          final matchedShop = shops.firstWhere(
            (s) => s["LazadaAPPKey"] == shopIdentifier,
            orElse: () => {},
          );
          if (matchedShop.isNotEmpty) {
            final region = matchedShop['ShopCountry'];
            if (region != null) {
              updateShopRegion(region.toString());
            }
          }
        }
      } else if (platform == "Shopee") {
        final saved = await LocalData.getLocalData<String>('shopee_shops');
        if (saved != null) {
          final shops = List<Map<String, dynamic>>.from(json.decode(saved));
          final matchedShop = shops.firstWhere(
            (s) => s["ShopeeAPPKey"] == shopIdentifier,
            orElse: () => {},
          );
          if (matchedShop.isNotEmpty) {
            final region = matchedShop['ShopCountry'];
            if (region != null) {
              updateShopRegion(region.toString());
            }
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Error updating region for shop: $e");
    }
  }

  Future<bool> orderAcceptedAndPackageTiktok(Map<String, dynamic> data, String chipper) async {
    try {
      final res = await Network().postPackageTiktok(data, '/api/dev/package/ship-package', chipper);
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        return true;
      } else {
        debugPrint("Server Error: ${body["message"]}");
        return false;
      }
    } catch (e) {
      debugPrint("Error fetching shops: $e");
      return false;
    }
  }

  Future<bool> orderAcceptedAndPackageLazada(Map<String, dynamic> params) async {
    try {
      final res = await Network().postPackageLazada(params);
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        return true;
      } else {
        debugPrint("Server Error: ${body["message"]}");
        return false;
      }
    } catch (e) {
      debugPrint("Error fetching shops: $e");
      return false;
    }
  }

  Future<bool> orderAcceptedAndPackageShopee(Map<String, dynamic> data) async {
    try {
      final res = await Network().getShippingParameter(data);

      if (res == null || res.statusCode != 200) {
        debugPrint("❌ Failed to fetch shipping parameters");
        return false;
      }

      final body = json.decode(res.body);
      final pickupList = body["body"]?["response"]?["pickup"]?["address_list"] as List<dynamic>?;

      if (pickupList == null || pickupList.isEmpty) {
        debugPrint("❌ No pickup address found in response");
        return false;
      }

      final pickupAddress = pickupList.first;
      final pickupAddressId = pickupAddress["address_id"];
      final timeSlots = pickupAddress["time_slot_list"] as List<dynamic>? ?? [];

      if (timeSlots.isEmpty) {
        debugPrint("❌ No pickup time slots available");
        return false;
      }

      final recommendedSlot = timeSlots.firstWhere(
        (slot) => (slot["flags"] as List?)?.contains("recommended") ?? false,
        orElse: () => timeSlots.first,
      );

      final pickupTimeId = recommendedSlot["pickup_time_id"];
      debugPrint("✅ Selected pickup: address_id=$pickupAddressId, time_id=$pickupTimeId");

      final shipSuccess = await Network().shipShopeeOrder(
        shopId: data["shopId"],
        orderSn: data["orderSn"],
        packageNumber: data["packageNumber"],
        pickupAddressId: pickupAddressId,
        pickupTimeId: pickupTimeId,
      );

      if (shipSuccess) {
        debugPrint("✅ Shopee order shipped successfully!");
        return true;
      } else {
        debugPrint("⚠️ Shopee shipment failed for orderSn=${data["orderSn"]}");
        return false;
      }
    } catch (e, s) {
      debugPrint("❌ Error in orderAcceptedAndPackageShopee: $e\n$s");
      return false;
    }
  }

  Future<void> getTiktokList(Map<String, dynamic> data, String cipher) async {
    final res = await Network().postDataTiktok(data, '/api/dev/order/list/filter', cipher);
    final body = json.decode(res.body);

    if (body["code"] == 0 && body["data"] != null) {
      final orders = body["data"]["orders"] ?? [];
      final status = data["orderStatus"];

      if (orders.isNotEmpty) {
        final firstOrder = orders[0];
        final deliveryOptionId = firstOrder["deliveryOptionId"]?.toString() ?? "";
        if (deliveryOptionId.isNotEmpty) {
          await fetchShippingProviders(deliveryOptionId, cipher);
        }
      }

      List<Map<String, dynamic>> printedList = [];
      Set<String> printedIds = {};
      try {
        final printedRes = await http.get(
          Uri.parse("https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/printedIds"),
        );

        if (printedRes.statusCode == 200) {
          printedList = List<Map<String, dynamic>>.from(json.decode(printedRes.body));
          printedIds = printedList.map((e) => e["tikTokPrintedId"].toString()).toSet();
        }
      } catch (e) {
        debugPrint("Error fetching printedIds: $e");
      }

      switch (status) {
        case "AWAITING_SHIPMENT":
          awaitingShipment = orders;
          break;

        case "AWAITING_COLLECTION":
          processingTikTok = orders.length;

          final userEmail = (LocalData.userEmail ?? "").toLowerCase();

          // FIX: Use region-aware timestamps instead of device local time
          //final today = _getRegionTodayTimestamps();
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final todayEnd = todayStart.add(const Duration(days: 1));

          final currentShopOrderIds = orders.map((o) => o["id"]?.toString() ?? "").toSet();

          final todayPrintedIds = printedList
              .where((p) {
                final printedEmail = (p["email"]?.toString() ?? "").toLowerCase();
                if (printedEmail != userEmail) return false;

                final printedId = p["tikTokPrintedId"]?.toString() ?? "";
                if (!currentShopOrderIds.contains(printedId)) return false;

                final raw = p["createdAt"];
                if (raw == null) return false;

                try {
                  final date = DateTime.parse(raw);
                  //final dateEpoch = date.millisecondsSinceEpoch ~/ 1000;
                  //return dateEpoch >= today.startEpoch && dateEpoch < today.endEpoch;.
                  return date.isAfter(todayStart) && date.isBefore(todayEnd);
                } catch (_) {
                  return false;
                }
              })
              .map((p) => p["tikTokPrintedId"]?.toString() ?? "")
              .toSet();

          debugPrint("🔍 todayPrintedIds: $todayPrintedIds");

          shipping = orders.where((o) => !printedIds.contains(o["id"]?.toString() ?? "")).toList();
          printed = orders.where((o) => printedIds.contains(o["id"].toString())).toList();
          printedToday =
              orders.where((o) => todayPrintedIds.contains(o["id"]?.toString() ?? "")).cast<Map<String, dynamic>>().toList();

          processingTikTok = orders.length - printed.length;

          debugPrint("🔍 printedToday count: ${printedToday.length}");
          break;

        case "DELIVERED":
          delivered = orders;
          break;
        case "IN_TRANSIT":
          onTheWay = orders;
          shippingToday = _filterToday(onTheWay.cast<Map<String, dynamic>>(), "Tiktok");
          break;
        case "CANCELLED":
          cancelled = orders;
          break;
      }
    }
    notifyListeners();
  }

  Future<void> getLazadaList(Map<String, dynamic> data) async {
    try {
      final res = await Network().getDataLazada(data, '/api/dev/orders');
      final outer = json.decode(res.body);

      if (outer["code"] == "0") {
        final inner = json.decode(outer["body"]);
        final List<dynamic> orders = inner["data"]["orders"] ?? [];
        final status = data["status"]?.toString().toLowerCase() ?? "";

        Set<String> printedIds = {};
        List<Map<String, dynamic>> printedList = [];
        try {
          final printedRes = await http.get(
            Uri.parse("https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/lazada/printedIds"),
          );
          if (printedRes.statusCode == 200) {
            final decoded = json.decode(printedRes.body);
            printedList = List<Map<String, dynamic>>.from(decoded ?? []);
            printedIds = printedList.map((e) => e["lazadaPrintedId"]?.toString() ?? "").toSet();
          }
        } catch (e) {
          debugPrint("Error fetching printedIds (Lazada): $e");
        }

        switch (status) {
          case "pending":
            awaitingShipmentL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            break;

          case "shipped":
            onTheWayL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            shippingTodayL = _filterToday(onTheWayL.cast<Map<String, dynamic>>(), "Lazada");

            debugPrint('shippingTodayL');
            debugPrint(shippingTodayL.toString());
            break;

          case "packed":
            packedL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            break;

          case "ready_to_ship":
            final userEmail = (LocalData.userEmail ?? "").toLowerCase();

            // FIX: Use region-aware timestamps
            //final today = _getRegionTodayTimestamps();
            final now = DateTime.now();
            final todayStart = DateTime(now.year, now.month, now.day);
            final todayEnd = todayStart.add(const Duration(days: 1));

            final currentShopOrderIds = orders.map((o) => o["order_id"]?.toString() ?? "").toSet();

            final todayPrintedIds = printedList
                .where((p) {
                  final printedEmail = (p["email"]?.toString() ?? "").toLowerCase();
                  if (printedEmail != userEmail) return false;

                  final printedId = p["lazadaPrintedId"]?.toString() ?? "";
                  if (!currentShopOrderIds.contains(printedId)) return false;

                  final raw = p["createdAt"];
                  if (raw == null) return false;

                  try {
                    final date = DateTime.parse(raw);
                    // final dateEpoch = date.millisecondsSinceEpoch ~/ 1000;
                    // return dateEpoch >= today.startEpoch && dateEpoch < today.endEpoch;
                    return date.isAfter(todayStart) && date.isBefore(todayEnd);
                  } catch (_) {
                    return false;
                  }
                })
                .map((p) => p["lazadaPrintedId"]?.toString() ?? "")
                .toSet();

            debugPrint("🔍 Lazada todayPrintedIds: $todayPrintedIds");
            debugPrint("🔍 Lazada order: ${orders.toString()}");

            shippingL = orders
                .where((o) => !printedIds.contains(o["order_id"]?.toString() ?? ""))
                .map((o) => Map<String, dynamic>.from(o))
                .toList();

            printedL = orders
                .where((o) => printedIds.contains(o["order_id"]?.toString() ?? ""))
                .map((o) => Map<String, dynamic>.from(o))
                .toList();

            printedTodayL = orders
                .where((o) => todayPrintedIds.contains(o["order_id"]?.toString() ?? ""))
                .map((o) => Map<String, dynamic>.from(o))
                .toList();

            processingLazada = orders.length - printedL.length;

            debugPrint("🔍 printedTodayL count: ${printedTodayL.length}");

            break;

          case "delivered":
            deliveredL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            break;

          case "returned":
            returnedL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            break;

          case "canceled":
            cancelledL = orders.map((o) => Map<String, dynamic>.from(o)).toList();
            break;

          default:
            debugPrint("Unknown Lazada status: $status");
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error in getLazadaList: $e");
    }
  }

/*  Future<void> getShopeeList(Map<String, dynamic> data) async {
    List<Map<String, dynamic>> allOrders = [];
    String currentCursor = "";
    bool hasMore = true;
    int pageCount = 0;

    try {
      while (hasMore) {
        pageCount++;

        final params = Map<String, dynamic>.from(data);
        if (currentCursor.isNotEmpty) {
          params["cursor"] = currentCursor;
        }

        final res = await Network().getDataShopee(params, '/api/dev/order/get-order-list');
        final body = json.decode(res.body);

        final bodyStr = body.toString();
        final preview = bodyStr.length > 200 ? "${bodyStr.substring(0, 200)}..." : bodyStr;

        if (body["error"] == "" && body["response"] != null) {
          final orders = List<Map<String, dynamic>>.from(body["response"]["order_list"] ?? []);

          allOrders.addAll(orders);

          hasMore = body["response"]["more"] == true;
          currentCursor = body["response"]["next_cursor"] ?? "";
        } else {
          hasMore = false;
        }
      }

      final status = data["orderStatus"];

      List<Map<String, dynamic>> printedList = [];
      Set<String> printedIds = {};

      try {
        final printedRes = await http.get(
          Uri.parse("https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/shopee/printedIds"),
        );

        if (printedRes.statusCode == 200) {
          printedList = List<Map<String, dynamic>>.from(json.decode(printedRes.body));
          printedIds = printedList.map((e) => e["shopeePrintedId"].toString()).toSet();
        }
      } catch (e) {
        debugPrint("⚠️ Error fetching printedIds: $e");
      }

      switch (status) {
        case "READY_TO_SHIP":
          readyToShipS = allOrders;
          break;

        case "PROCESSED":
          final userEmail = (LocalData.userEmail ?? "").toLowerCase();

          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final todayEnd = todayStart.add(const Duration(days: 1));

          final currentShopOrderIds = allOrders.map((o) => o["order_sn"]?.toString() ?? "").toSet();

          final todayPrintedIds = printedList
              .where((p) {
                final printedEmail = (p["email"]?.toString() ?? "").toLowerCase();
                if (printedEmail != userEmail) return false;

                final printedId = p["shopeePrintedId"]?.toString() ?? "";
                if (!currentShopOrderIds.contains(printedId)) return false;

                final raw = p["createdAt"];
                if (raw == null) return false;

                try {
                  final date = DateTime.parse(raw);
                  // final dateEpoch = date.millisecondsSinceEpoch ~/ 1000;
                  // return dateEpoch >= today.startEpoch && dateEpoch < today.endEpoch;
                  return date.isAfter(todayStart) && date.isBefore(todayEnd);
                } catch (_) {
                  return false;
                }
              })
              .map((p) => p["shopeePrintedId"]?.toString() ?? "")
              .toSet();

          debugPrint("🔍 Shopee todayPrintedIds: $todayPrintedIds");

          processS = allOrders.where((o) => !printedIds.contains(o["order_sn"]?.toString() ?? "")).toList();

          processPrintedS =
              allOrders.where((o) => printedIds.contains(o["order_sn"]?.toString() ?? "")).toList();

          printedTodayS =
              allOrders.where((o) => todayPrintedIds.contains(o["order_sn"]?.toString() ?? "")).toList();

          processingShopee = allOrders.length - processPrintedS.length;

          debugPrint("🔍 printedTodayS count: ${printedTodayS.length}");
          break;

        case "SHIPPED":
          onTheWayS = allOrders
              .where((o) => o["order_status"] == "SHIPPED")
              .map((o) => Map<String, dynamic>.from(o))
              .toList();

          shippingTodayS = [];
          for (var order in onTheWayS) {
            try {
              final orderId = order['order_sn'];
              final orderDetail = await Network().getShopeeOrderDetails(orderId);

              if (orderDetail != null) {
                final updateTime = orderDetail['update_time'];
                if (updateTime != null) {
                  final date = DateTime.fromMillisecondsSinceEpoch(updateTime * 1000).toLocal();
                  final now = DateTime.now();
                  final todayStart = DateTime(now.year, now.month, now.day);
                  final todayEnd = todayStart.add(const Duration(days: 1));

                  if (date.isAfter(todayStart) && date.isBefore(todayEnd)) {
                    order['update_time'] = updateTime;
                    shippingTodayS.add(order);
                  }
                }
              }
            } catch (e) {
              debugPrint("Error fetching details for order ${order['order_sn']}: $e");
            }
          }

          deliveredS = allOrders
              .where((o) => o["order_status"] == "TO_CONFIRM_RECEIVE")
              .map((o) => Map<String, dynamic>.from(o))
              .toList();


          break;

        case "COMPLETED":
          completedS = allOrders;
          break;

        case "CANCELLED":
          cancelledS = allOrders;
          break;
      }
    } catch (e) {
      debugPrint("❌ Error in getShopeeList: $e");
    }

    notifyListeners();
  }*/

  Future<void> getShopeeList(Map<String, dynamic> data) async {
    List<Map<String, dynamic>> allOrders = [];
    String currentCursor = "";
    bool hasMore = true;

    try {
      // Pagination loop - same as before
      while (hasMore) {
        final params = Map<String, dynamic>.from(data);
        if (currentCursor.isNotEmpty) {
          params["cursor"] = currentCursor;
        }

        final res = await Network().getDataShopee(params, '/api/dev/order/get-order-list');
        final body = json.decode(res.body);

        if (body["error"] == "" && body["response"] != null) {
          final orders = List<Map<String, dynamic>>.from(body["response"]["order_list"] ?? []);
          allOrders.addAll(orders);
          hasMore = body["response"]["more"] == true;
          currentCursor = body["response"]["next_cursor"] ?? "";
        } else {
          hasMore = false;
        }
      }

      // ✅ Fetch item details for ALL orders upfront
      for (var order in allOrders) {
        try {
          final orderId = order['order_sn'];
          final orderDetail = await Network().getShopeeOrderDetails(orderId);

          if (orderDetail != null) {
            order['item_list'] = orderDetail['item_list'] ?? [];
            order['item_count'] = (orderDetail['item_list'] as List?)?.length ?? 0;
            order['recipient_address'] = orderDetail['recipient_address'];
            order['total_amount'] = orderDetail['total_amount'];
            order['currency'] = orderDetail['currency'];
          } else {
            order['item_count'] = 0;
          }
        } catch (e) {
          order['item_count'] = 0;
          debugPrint("Error fetching details for ${order['order_sn']}: $e");
        }
      }

      final status = data["orderStatus"];

      // Fetch printed IDs - same as before
      List<Map<String, dynamic>> printedList = [];
      Set<String> printedIds = {};

      try {
        final printedRes = await http.get(
          Uri.parse("https://grozziie.zjweiting.com:3091/tiktokshop-print/api/dev/shopee/printedIds"),
        );

        if (printedRes.statusCode == 200) {
          printedList = List<Map<String, dynamic>>.from(json.decode(printedRes.body));
          printedIds = printedList.map((e) => e["shopeePrintedId"].toString()).toSet();
        }
      } catch (e) {
        debugPrint("⚠️ Error fetching printedIds: $e");
      }

      switch (status) {
        case "READY_TO_SHIP":
          readyToShipS = allOrders;
          break;

        case "PROCESSED":
          final userEmail = (LocalData.userEmail ?? "").toLowerCase();
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final todayEnd = todayStart.add(const Duration(days: 1));

          final currentShopOrderIds = allOrders.map((o) => o["order_sn"]?.toString() ?? "").toSet();

          final todayPrintedIds = printedList
              .where((p) {
                final printedEmail = (p["email"]?.toString() ?? "").toLowerCase();
                if (printedEmail != userEmail) return false;

                final printedId = p["shopeePrintedId"]?.toString() ?? "";
                if (!currentShopOrderIds.contains(printedId)) return false;

                final raw = p["createdAt"];
                if (raw == null) return false;

                try {
                  final date = DateTime.parse(raw);
                  return date.isAfter(todayStart) && date.isBefore(todayEnd);
                } catch (_) {
                  return false;
                }
              })
              .map((p) => p["shopeePrintedId"]?.toString() ?? "")
              .toSet();

          processS = allOrders.where((o) => !printedIds.contains(o["order_sn"]?.toString() ?? "")).toList();
          processPrintedS = allOrders.where((o) => printedIds.contains(o["order_sn"]?.toString() ?? "")).toList();
          printedTodayS = allOrders.where((o) => todayPrintedIds.contains(o["order_sn"]?.toString() ?? "")).toList();
          processingShopee = allOrders.length - processPrintedS.length;
          break;

        case "SHIPPED":
          onTheWayS = allOrders.where((o) => o["order_status"] == "SHIPPED").map((o) => Map<String, dynamic>.from(o)).toList();

          // Shipped today filter - already has details from above
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final todayEnd = todayStart.add(const Duration(days: 1));

          shippingTodayS = onTheWayS.where((order) {
            final updateTime = order['update_time'];
            if (updateTime == null) return false;

            final date = DateTime.fromMillisecondsSinceEpoch(
                    (updateTime is int ? updateTime : int.tryParse(updateTime.toString()) ?? 0) * 1000)
                .toLocal();

            return date.isAfter(todayStart) && date.isBefore(todayEnd);
          }).toList();

          deliveredS =
              allOrders.where((o) => o["order_status"] == "TO_CONFIRM_RECEIVE").map((o) => Map<String, dynamic>.from(o)).toList();
          break;

        case "COMPLETED":
          completedS = allOrders;
          break;

        case "CANCELLED":
          cancelledS = allOrders;
          break;
      }
    } catch (e) {
      debugPrint("❌ Error in getShopeeList: $e");
    }

    notifyListeners();
  }

  Future<Uint8List?> fetchShipPdfAsBitmap(String cipher, String packageId) async {
    try {
      final uri = Uri.https(
        "grozziie.zjweiting.com:3091",
        "/tiktokshop-partner-country/api/dev/package/ship-doc",
        {"cipher": cipher, "openId": LocalData.tiktokOpenId, "packageId": packageId},
      );

      final response = await http.get(uri);
      if (response.statusCode != 200) return null;

      final jsonBody = json.decode(response.body);
      final pdfUrl = jsonBody['code'] == 0 ? jsonBody['data']['docUrl'] as String? : null;
      if (pdfUrl == null) return null;

      final pdfResponse = await http.get(Uri.parse(pdfUrl));
      if (pdfResponse.statusCode != 200) return null;
      final pdfBytes = pdfResponse.bodyBytes;

      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$packageId.pdf');
      await tempFile.writeAsBytes(pdfBytes, flush: true);

      final renderer = PdfImageRenderer(path: tempFile.path);
      await renderer.open();

      final pageIndex = 0;
      await renderer.openPage(pageIndex: pageIndex);

      final size = await renderer.getPageSize(pageIndex: pageIndex);

      final bitmap = await renderer.renderPage(
        pageIndex: pageIndex,
        x: 0,
        y: 0,
        width: size.width,
        height: size.height,
        scale: 2.5,
        background: Colors.white,
      );

      await renderer.closePage(pageIndex: pageIndex);
      await renderer.close();

      return bitmap;
    } catch (e) {
      return null;
    }
  }

  Future<Uint8List?> fetchShipPdfAsBitmapForLazada(Map<String, dynamic> bodyParams) async {
    try {
      final uri = Uri.parse(
        "https://grozziie.zjweiting.com:3091/lazada-open-shop/fulfillment/print-awb",
      ).replace(queryParameters: {
        "account": LocalData.lazadaAccountId,
      });

      final res = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: json.encode(bodyParams),
      );

      final jsonBody = json.decode(res.body);
      final result = jsonBody['result'];
      final success = result['success'] == true;
      final pdfUrl = success ? (result['data']?['pdf_url'] as String?) : null;

      if (pdfUrl == null) return null;

      final pdfResponse = await http.get(Uri.parse(pdfUrl));
      if (pdfResponse.statusCode != 200) return null;
      final pdfBytes = pdfResponse.bodyBytes;

      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/lazada.pdf');
      await tempFile.writeAsBytes(pdfBytes, flush: true);

      final renderer = PdfImageRenderer(path: tempFile.path);
      await renderer.open();

      const pageIndex = 0;
      await renderer.openPage(pageIndex: pageIndex);

      final size = await renderer.getPageSize(pageIndex: pageIndex);

      final bitmap = await renderer.renderPage(
        pageIndex: pageIndex,
        x: 0,
        y: 0,
        width: size.width,
        height: size.height,
        scale: 2.5,
        background: Colors.white,
      );

      await renderer.closePage(pageIndex: pageIndex);
      await renderer.close();

      return bitmap;
    } catch (e) {
      return null;
    }
  }

  Future<Uint8List?> fetchShipPdfAsBitmapForShopee(String orderSn) async {
    try {
      final docTypePayload = {
        "order_list": [
          {"order_sn": orderSn}
        ]
      };

      final docTypeRes = await http.post(
        Uri.parse(
          "https://grozziie.zjweiting.com:3091/shopee-open-shop/api/dev/logistics/get-shipping-document-parameter?shopId=${LocalData.shopeeShopId}",
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(docTypePayload),
      );

      if (docTypeRes.statusCode != 200) {
        debugPrint("Failed to get document type: ${docTypeRes.body}");
        return null;
      }

      final docTypeData = jsonDecode(docTypeRes.body);
      final shippingDocType =
          docTypeData?['body']?['response']?['result_list']?[0]?['suggest_shipping_document_type'] ?? 'THERMAL';
      debugPrint("Shipping document type: $shippingDocType");

      final createPayload = {
        "order_list": [
          {"order_sn": orderSn, "shipping_document_type": shippingDocType}
        ]
      };

      final createRes = await http.post(
        Uri.parse(
          "https://grozziie.zjweiting.com:3091/shopee-open-shop/api/dev/logistics/create-shipping-document?shopId=${LocalData.shopeeShopId}",
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(createPayload),
      );

      if (createRes.statusCode != 200) {
        debugPrint("Failed to create shipping document: ${createRes.body}");
        return null;
      }

      await Future.delayed(const Duration(seconds: 2));

      final downloadPayload = {
        "shipping_document_type": shippingDocType,
        "order_list": [
          {"order_sn": orderSn}
        ]
      };

      final pdfRes = await http.post(
        Uri.parse(
          "https://grozziie.zjweiting.com:3091/shopee-open-shop/api/dev/logistics/download-shipping-document?shopId=${LocalData.shopeeShopId}",
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
        },
        body: jsonEncode(downloadPayload),
      );

      debugPrint("Status Code: ${pdfRes.statusCode}");

      // Parse JSON response and extract base64 PDF
      final jsonData = jsonDecode(utf8.decode(pdfRes.bodyBytes));

      // Handle both direct string and nested Map structure
      final dynamic bodyData = jsonData['body'];
      final String? base64Pdf;

      if (bodyData is String) {
        base64Pdf = bodyData;
      } else if (bodyData is Map) {
        // If body is a Map, try to get the PDF from common field names
        base64Pdf = bodyData['data'] ?? bodyData['pdf'] ?? bodyData['content'];
      } else {
        base64Pdf = null;
      }

      if (base64Pdf == null || base64Pdf.isEmpty) {
        debugPrint("❌ No PDF data found in response");
        return null;
      }

      debugPrint("✅ Decoding base64 PDF...");
      final pdfBytes = base64Decode(base64Pdf);
      debugPrint("✅ PDF decoded: ${pdfBytes.length} bytes");

      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$orderSn.pdf');
      await tempFile.writeAsBytes(pdfBytes, flush: true);
      debugPrint("✅ PDF saved to: ${tempFile.path}");

      final renderer = PdfImageRenderer(path: tempFile.path);
      await renderer.open();
      await renderer.openPage(pageIndex: 0);

      final size = await renderer.getPageSize(pageIndex: 0);
      final bitmap = await renderer.renderPage(
        pageIndex: 0,
        x: 0,
        y: 0,
        width: size.width.toInt(),
        height: size.height.toInt(),
        scale: 2.5,
        background: Colors.white,
      );

      await renderer.closePage(pageIndex: 0);
      await renderer.close();

      debugPrint("✅ PDF rendered to bitmap successfully for order $orderSn");

      return bitmap;
    } catch (e, st) {
      debugPrint("❌ fetchShipPdfAsBitmapForShopee error for order $orderSn: $e");
      debugPrint(st.toString());
      return null;
    }
  }

  Future<String?> fetchPackageId(String orderId) async {
    final uri = Uri.parse(
      "https://grozziie.zjweiting.com:3091/lazada-open-shop/api/dev/orders/items?orderId=$orderId&account=${LocalData.lazadaAccountId}",
    );

    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final jsonBody = json.decode(res.body);

      final String bodyString = jsonBody['body'];

      final bodyData = json.decode(bodyString);

      final List<dynamic> items = bodyData['data'] ?? [];

      if (items.isEmpty) return null;

      final packageId =
          items.map((e) => e['package_id']?.toString()).firstWhere((id) => id != null && id.isNotEmpty, orElse: () => null);

      return packageId?.isNotEmpty == true ? packageId : null;
    } else {
      return null;
    }
  }

  Future<void> fetchAllOrders({
    String cipher = '',
    required String selectedShop,
    DateTimeRange? dateRange,
  }) async {
    try {
      awaitingShipment.clear();
      shipping.clear();
      onTheWay.clear();
      printed.clear();
      delivered.clear();
      cancelled.clear();

      awaitingShipmentL.clear();
      packedL.clear();
      onTheWayL.clear();
      printedL.clear();
      shippingL.clear();
      deliveredL.clear();
      returnedL.clear();
      cancelledL.clear();

      readyToShipS.clear();
      processS.clear();
      processPrintedS.clear();
      onTheWayS.clear();
      deliveredS.clear();
      completedS.clear();
      cancelledS.clear();

      shippingToday.clear();
      shippingTodayL.clear();
      shippingTodayS.clear();

      printedToday.clear();
      printedTodayL.clear();
      printedTodayS.clear();

      processingTikTok = 0;
      processingLazada = 0;
      processingShopee = 0;

      // Get timestamps for API calls
      final timestamps = getApiTimestamps(currentShopRegion, dateRange: dateRange);

      debugPrint('═══════════════════════════════════════');
      debugPrint('Region: ${timestamps.region} (${timestamps.timezone})');
      debugPrint('From: ${timestamps.fromIso} → Epoch: ${timestamps.fromEpoch}');
      debugPrint('To: ${timestamps.toIso} → Epoch: ${timestamps.toEpoch}');
      debugPrint('═══════════════════════════════════════');

      if (selectedShop == "TikTok") {
        Map<String, dynamic> buildParams(String statusName) {
          return {
            "cipher": cipher,
            "pageSize": 100,
            "openId": LocalData.tiktokOpenId,
            "createTimeGe": timestamps.fromEpoch,
            "createTimeLt": timestamps.toEpoch,
            "updateTimeGe": timestamps.fromEpoch,
            "updateTimeLt": timestamps.toEpoch,
            "orderStatus": statusName,
            "isBuyerRequestCancel": false,
            "shippingType": selectedShop.toUpperCase(),
            "sortField": "create_time",
            "sortOrder": "DESC",
          };
        }

        await Future.wait([
          getTiktokList(buildParams("AWAITING_SHIPMENT"), cipher),
          getTiktokList(buildParams("AWAITING_COLLECTION"), cipher),
          getTiktokList(buildParams("DELIVERED"), cipher),
          getTiktokList(buildParams("CANCELLED"), cipher),
          getTiktokList(buildParams("IN_TRANSIT"), cipher),
        ]);
      } else if (selectedShop == "Lazada") {
        Map<String, dynamic> buildParams(String statusName) {
          return {
            "account": LocalData.lazadaAccountId,
            "limit": 100,
            "createdBefore": timestamps.toIso,
            "createdAfter": timestamps.fromIso,
            "updateBefore": timestamps.toIso,
            "updateAfter": timestamps.fromIso,
            "status": statusName,
            "sortBy": "updated_at",
            "sortDirection": "DESC",
          };
        }

        await Future.wait([
          getLazadaList(buildParams("pending")),
          getLazadaList(buildParams("packed")),
          getLazadaList(buildParams("shipped")),
          getLazadaList(buildParams("ready_to_ship")),
          getLazadaList(buildParams("delivered")),
          getLazadaList(buildParams("returned")),
          getLazadaList(buildParams("canceled")),
        ]);
      } else if (selectedShop == "Shopee") {
        Map<String, dynamic> buildParams(String statusName) {
          return {
            "pageSize": 100,
            "shopId": LocalData.shopeeShopId,
            "timeTo": timestamps.toEpoch,
            "timeFrom": timestamps.fromEpoch,
            "orderStatus": statusName,
          };
        }

        await Future.wait([
          getShopeeList(buildParams("READY_TO_SHIP")),
          getShopeeList(buildParams("PROCESSED")),
          getShopeeList(buildParams("SHIPPED")),
          getShopeeList(buildParams("COMPLETED")),
          getShopeeList(buildParams("CANCELLED")),
        ]);
      }

      debugPrint("✅ All orders fetched successfully for $selectedShop");
    } catch (e) {
      debugPrint("❌ Error in fetchAllOrders: $e");
    }

    notifyListeners();
  }

  List<Map<String, dynamic>> _filterToday(List<Map<String, dynamic>> orders, String shop) {
    final todayStart = getStartOfDayForRegion(currentShopRegion);
    final todayEnd = getEndOfDayForRegion(currentShopRegion);

    return orders.where((order) {
      try {
        DateTime date;
        final shopLower = shop.toLowerCase();

        if (shopLower == 'tiktok') {
          final raw = order['updateTime'] ?? order['update_time'];
          if (raw == null) return false;
          final ts = (raw is int) ? raw : int.tryParse(raw.toString());
          if (ts == null) return false;
          date = DateTime.fromMillisecondsSinceEpoch(ts * 1000, isUtc: true).toLocal();
        } else if (shopLower == 'lazada') {
          final raw = order['updated_at'];
          if (raw == null) return false;
          final rawStr = raw.toString();
          final cleanedDate = rawStr.replaceAll(RegExp(r'\s*[+-]\d{4}$'), '');
          date = DateTime.parse(cleanedDate);
        } else if (shopLower == 'shopee') {
          final raw = order['update_time'];
          if (raw == null) return false;
          if (raw is int) {
            date = DateTime.fromMillisecondsSinceEpoch(raw * 1000, isUtc: true).toLocal();
          } else {
            date = DateTime.parse(raw).toLocal();
          }
        } else {
          return false;
        }

        return date.isAfter(todayStart) && date.isBefore(todayEnd);
      } catch (e) {
        debugPrint('Error filtering order: $e');
        return false;
      }
    }).toList();
  }

  void updateFilteredOrders(int tabIndex, List<Map<String, dynamic>> filteredOrders, String selectedShop) {
    if (selectedShop == 'TikTok') {
      switch (tabIndex) {
        case 0:
          filteredAwaitingShipment = filteredOrders;
          break;
        case 1:
          filteredShipping = filteredOrders;
          break;
        case 2:
          filteredOnTheWay = filteredOrders;
          break;
        case 3:
          filteredPrinted = filteredOrders;
          break;
        case 4:
          filteredDelivered = filteredOrders;
          break;
        case 5:
          filteredCancelled = filteredOrders;
          break;
      }
    } else if (selectedShop == 'Lazada') {
      switch (tabIndex) {
        case 0:
          filteredAwaitingShipmentL = filteredOrders;
          break;
        case 1:
          filteredPackedL = filteredOrders;
          break;
        case 2:
          filteredOnTheWayL = filteredOrders;
          break;
        case 3:
          filteredPrintedL = filteredOrders;
          break;
        case 4:
          filteredShippingL = filteredOrders;
          break;
        case 5:
          filteredDeliveredL = filteredOrders;
          break;
        case 6:
          filteredReturnedL = filteredOrders;
          break;
        case 7:
          filteredCancelledL = filteredOrders;
          break;
      }
    }
    if (selectedShop == 'Shopee') {
      switch (tabIndex) {
        case 0:
          filteredReadyToShipS = filteredOrders;
          break;
        case 1:
          filteredProcessS = filteredOrders;
          break;
        case 2:
          filteredProcessPrintedS = filteredOrders;
          break;
        case 3:
          filteredOnTheWayS = filteredOrders;
          break;
        case 4:
          filteredDeliveredS = filteredOrders;
          break;
        case 5:
          filteredCompleteS = filteredOrders;
          break;
        case 6:
          filteredCancelledS = filteredOrders;
          break;
      }
    }
    notifyListeners();
  }

  void clearAllFilteredLists() {
    filteredAwaitingShipment.clear();
    filteredShipping.clear();
    filteredOnTheWay.clear();
    filteredPrinted.clear();
    filteredDelivered.clear();
    filteredCancelled.clear();

    filteredAwaitingShipmentL.clear();
    filteredOnTheWayL.clear();
    filteredPackedL.clear();
    filteredPrintedL.clear();
    filteredShippingL.clear();
    filteredDeliveredL.clear();
    filteredReturnedL.clear();
    filteredCancelledL.clear();

    filteredReadyToShipS.clear();
    filteredProcessS.clear();
    filteredProcessPrintedS.clear();
    filteredOnTheWayS.clear();
    filteredDeliveredS.clear();
    filteredCompleteS.clear();
    filteredCancelledS.clear();

    isSearching = false;
    notifyListeners();
  }

  Future<void> fetchShippingProviders(String deliveryOptionId, String cipher) async {
    try {
      final res = await http.get(
        Uri.parse(
            "https://grozziie.zjweiting.com:3091/tiktokshop-partner-country/api/dev/logistics/shipping-provider?deliveryOptionId=$deliveryOptionId&cipher=$cipher&openId=${LocalData.tiktokOpenId}"),
      );

      if (res.statusCode == 200) {
        final body = json.decode(res.body);

        if (body["code"] == 0 && body["data"] != null) {
          shippingProviders = List<Map<String, dynamic>>.from(body["data"]["shippingProviders"]);

          if (shippingProviders.isNotEmpty) {
            providerName = shippingProviders[0]["name"];
          }

          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Error fetching shipping providers: $e");
    }
  }
}
