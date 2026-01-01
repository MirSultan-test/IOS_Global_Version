import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utility/local_storage/local_data.dart';

class Network {
  String url = 'https://grozziieget.zjweiting.com:8033/tht/';
  String tiktokUrl = 'https://grozziie.zjweiting.com:3091/tiktokshop-partner-country';
  String shopeeUrl = 'https://grozziie.zjweiting.com:3091/shopee-open-shop/';
  String websocket = "wss://grozziieget.zjweiting.com:3091/CustomerService-Chat/websocket";
  String chatBaseUrl = 'https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev/';
  static final http.Client httpClient = http.Client();

  postDataOpen(data, apiUrl) async {
    Uri fullUrl = Uri.parse(url + apiUrl);
    var res = await http.post(
      fullUrl,
      body: jsonEncode(data),
      headers: _setHeadersOpen(),
    );
    return res;
  }

  _setHeadersOpen() => {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      };

  postDataTiktok(Map<String, dynamic> params, apiUrl, chipper) async {
    final uri = Uri.https(
      "grozziie.zjweiting.com:3091",
      "tiktokshop-partner-country/api/dev/order/list/filter",
      params.map((k, v) => MapEntry(k, v.toString())),
    );
    final res = await httpClient.post(
      uri,
      headers: _setHeaders(chipper),
    );
    return res;
  }

  postPackageTiktok(Map<String, dynamic> params, apiUrl, chipper) async {
    final uri = Uri.https(
      "grozziie.zjweiting.com:3091",
      "/tiktokshop-partner-country/api/dev/package/ship-package",
      params.map((k, v) => MapEntry(k, v.toString())),
    );
    final res = await httpClient.post(
      uri,
      headers: _setHeaders(chipper),
    );
    return res;
  }

  postPackageLazada(Map<String, dynamic> params) async {
    final uri = Uri.parse("https://grozziie.zjweiting.com:3091/lazada-open-shop/fulfillment/ready-to-ship");

    final res = await httpClient.get(
      uri,
      headers: {
        "Content-Type": "application/json",
      },
      //body: json.encode(params),
    ).timeout(
      const Duration(seconds: 15),
      onTimeout: () => http.Response('Timeout', 408),
    );
    return res;
  }

  Future<http.Response?> getShippingParameter(Map<String, dynamic> params) async {
    final uri = Uri.https(
      "grozziie.zjweiting.com:3091",
      "/shopee-open-shop/api/dev/logistics/get-shipping-parameter",
      params.map((k, v) => MapEntry(k, v.toString())),
    );

    try {
      final res = await httpClient
          .get(
            uri,
            headers: _setHeadersAssessToken(),
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => http.Response('Timeout', 408),
          );

      print("📦 Shopee get-shipping-parameter Response:");
      print("➡️ URL: $uri");
      print("➡️ Status Code: ${res.statusCode}");
      print("➡️ Body: ${res.body}");

      return res;
    } catch (e, s) {
      debugPrint("❌ Exception in getShippingParameter: $e\n$s");
      return null;
    }
  }

  Future<bool> shipShopeeOrder({
    required String shopId,
    required String orderSn,
    required String packageNumber,
    required int pickupAddressId,
    required String pickupTimeId, // ✅ new
  }) async {
    final uri = Uri.https(
      "grozziie.zjweiting.com:3091",
      "/shopee-open-shop/api/dev/logistics/ship-order",
      {"shopId": shopId},
    );

    final body = {
      "order_sn": orderSn,
      "package_number": packageNumber,
      "pickup": {"address_id": pickupAddressId, "pickup_time_id": pickupTimeId, "tracking_number": ""},
    };

    try {
      final res = await httpClient.post(
        uri,
        headers: _setHeadersAssessToken(),
        body: json.encode(body),
      );

      print("📦 Shopee ship-order Response:");
      print("➡️ URL: $uri");
      print("➡️ Body: ${json.encode(body)}");
      print("➡️ Status Code: ${res.statusCode}");
      print("➡️ Response Body: ${res.body}");

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data["body"]?["error"] == "" || data["body"]?["error"] == null) {
          print("✅ Order shipped successfully!");
          return true;
        } else {
          print("⚠️ Shipping error: ${data["body"]["message"]}");
          return false;
        }
      } else {
        print("⚠️ Server returned ${res.statusCode}");
        return false;
      }
    } catch (e, s) {
      print("❌ Exception shipping order: $e\n$s");
      return false;
    }
  }

  Future<http.Response> getDataLazada(Map<String, dynamic> params, String apiUrl) async {
    final queryString =
        params.entries.map((e) => "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}").join('&');

    final uri = Uri.parse("https://grozziie.zjweiting.com:3091/lazada-open-shop$apiUrl?$queryString");
    final res = await httpClient.get(
      uri,
      headers: {"Content-Type": "application/json"},
    ).timeout(
      const Duration(seconds: 15),
      onTimeout: () => http.Response('Timeout', 408),
    );

    return res;
  }

  Future<http.Response> getDataShopee(Map<String, dynamic> params, String apiUrl) async {
    final uri = Uri.https(
      "grozziie.zjweiting.com:3091",
      "/shopee-open-shop$apiUrl",
      params.map((k, v) => MapEntry(k, v.toString())),
    );

    final res = await httpClient
        .get(
          uri,
          headers: _setHeadersAssessToken(),
        )
        .timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('Timeout', 408),
        );
    print("Status: ${res.statusCode}");
    print("Response shopee: ${res.body}");
    return res;
  }

  Future<List<dynamic>> getLazadaOrderItems(String orderId) async {
    try {
      final uri = Uri.parse(
        "https://grozziie.zjweiting.com:3091/lazada-open-shop/api/dev/orders/items",
      ).replace(queryParameters: {
        "orderId": orderId,
        "account": LocalData.lazadaAccountId,
      });

      final res = await httpClient.get(uri, headers: {'accept': '*/*'}).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('Timeout', 408),
      );

      final outer = json.decode(res.body);

      if (outer["code"] == "0") {
        final innerRaw = outer["body"];
        final innerFixed = utf8.decode(latin1.encode(innerRaw));

        final inner = json.decode(innerFixed);
        return inner["data"] ?? [];
      }
    } catch (e) {
      debugPrint("⚠ Error in getLazadaOrderItems: $e");
    }
    return [];
  }

  Future<Map<String, dynamic>?> getShopeeOrderDetails(String orderId) async {
    try {
      final uri = Uri.parse("https://grozziie.zjweiting.com:3091/shopee-open-shop/api/dev/order/get-order-details"
          "?shopId=${LocalData.shopeeShopId}&orderSnList=$orderId&request_order_status_pending=true&response_optional_fields=total_amount,recipient_address,item_list");

      final res = await httpClient.get(uri, headers: {'accept': '*/*'}).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('Timeout', 408),
      );
      final outer = json.decode(res.body);

      if (outer["response"]?["order_list"] is List) {
        final orderList = outer["response"]["order_list"];
        if (orderList.isNotEmpty) {
          return Map<String, dynamic>.from(orderList.first);
        }
      }
    } catch (e) {
      debugPrint("⚠ Error in getShopeeOrderDetails: $e");
    }
    return null;
  }

  getDataOpen(apiUrl) async {
    Uri fullUrl = Uri.parse(url + apiUrl);
    final res = await httpClient.get(fullUrl).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('Request timeout', 408),
        );

    return res;
  }

  getDataOpen2(apiUrl) async {
    Uri fullUrl = Uri.parse(tiktokUrl + apiUrl);
    final res = await httpClient.get(fullUrl).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('Request timeout', 408),
        );

    return res;
  }

  getDataOpenChat(apiUrl) async {
    Uri fullUrl = Uri.parse(chatBaseUrl + apiUrl);
    final res = await httpClient.get(fullUrl).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('Request timeout', 408),
        );

    return res;
  }

  _setHeaders(String chipper) => {
        'Content-type': 'application/json',
        'Accept': 'application/json',
        "cipher": chipper,
      };

  _setHeadersAssessToken() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        //'Authorization': 'Bearer $accessToken',
      };
}
