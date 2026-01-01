import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';

class UserBaseSendData {
  Future<void> sendPrintDataToServer({required int userId, required Uint8List imageData}) async {
    String base64Image = base64Encode(imageData);
    await _checkAndSendBitmapData(userId, base64Image);
  }

  Future<bool> _fetchUserStatus(int userId) async {
    final url = Uri.parse('${Env.pBaseUrl}/api/dev/user/device/bitmap/flag/$userId');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as bool;
      } else {
        debugPrint('Failed to fetch user status. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error fetching user status: $e');
      return false;
    }
  }

  Future<void> _sendBitmapData(int userId, String bitmap) async {
    final url = Uri.parse('${Env.pBaseUrl}/api/dev/user/device/bitmap/add/$userId');

    try {
      final data = {"bitmap": bitmap};

      final response = await http.put(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode(data));

      if (response.statusCode == 200) {
        debugPrint('Data sent successfully: ${response.body}');
      } else {
        debugPrint('Failed to send data. Status code: ${response.statusCode}');
        debugPrint('Error: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error sending data: $e');
    }
  }

  Future<void> _checkAndSendBitmapData(int userId, String bitmap) async {
    //print("come in 1");

    final lastCallTime = await LocalData.getLocalData<int>('lastApiCallTime') ?? 0;
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    const oneDay = 24 * 60 * 60 * 1000; // 1 day in milliseconds
    //print("come in 2");

    // first time OR 1 day over
    bool shouldSendData = false;
    if (lastCallTime == 0 || currentTime - lastCallTime >= oneDay) {
      //print("calling _fetchUserStatus...");
      shouldSendData = await _fetchUserStatus(userId);
      await LocalData.saveLocalData<int>('lastApiCallTime', currentTime);
    } else {
      debugPrint("Already checked within 24h. Skipping _fetchUserStatus.");
    }

    // only send bitmap if user eligible
    if (shouldSendData) {
      await _sendBitmapData(userId, bitmap);
    } else {
      debugPrint("Not eligible, bitmap not sent.");
    }
  }

  Future<void> _sendDeviceInformationIfNeeded({
    required int userId,
    required String deviceType,
    required String country,
    required String printerModel,
  }) async {
    final oneTimeHit = await LocalData.getLocalData<int>('oneTimeHit') ?? 0;

    // Only call API if `oneTimeHit` is 0
    if (oneTimeHit == 0) {
      final url = Uri.parse('${Env.pBaseUrl}/api/dev/user/device/information');

      try {
        final data = {"userId": userId, "deviceType": deviceType, "country": country, "printerModel": printerModel};

        final response = await http.put(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode(data));

        if (response.statusCode == 200) {
          debugPrint('Device information sent successfully: ${response.body}');

          // Update `oneTimeHit` to 1 after successful API call
          await LocalData.saveLocalData<int>('oneTimeHit', 1);
        } else {
          debugPrint('Failed to send device information. Status code: ${response.statusCode}');
          debugPrint('Error: ${response.body}');
        }
      } catch (e) {
        debugPrint('Error sending device information: $e');
      }
    } else {
      debugPrint("Device information has already been sent. Skipping.");
    }
  }
}
