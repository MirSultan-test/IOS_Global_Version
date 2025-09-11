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
    final shouldSendData = await _fetchUserStatus(userId);

    if (shouldSendData) {
      // Check if a day has passed since the last API call
      final lastCallTime = await LocalData.getLocalData<int>('lastApiCallTime') ?? 0;
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      const oneDay = 24 * 60 * 60 * 1000; //covert milliseconds

      if (currentTime - lastCallTime < oneDay) {
        debugPrint("API call already made today. Skipping.");
        return;
      }

      await _sendBitmapData(userId, bitmap);

      // Update the last API call time to local storage after successful data sending
      await LocalData.saveLocalData<int>('lastApiCallTime', currentTime);
    } else {
      debugPrint("User status check returned false. Not sending data.");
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

/*  Future<void> sendUserInformationToServer() async {
    List<CompanyProductModel> sharedDataList = await _callForSharedData();

    if (sharedDataList.isNotEmpty) {
      final firstItem = sharedDataList[0];
      if (firstItem.printerName.isNotEmpty && firstItem.flag.isNotEmpty) {
        await LocalData.saveLocalData<String>(
            'nativePrinterName', firstItem.printerName);
        await LocalData.saveLocalData<String>('nativeFlag', firstItem.flag);
        await LocalData.saveLocalData<String>('nativeTime', firstItem.time);
      }
    } else {
      debugPrint("Shared data list is empty. No data to save locally.");
    }

    int userId = LocalData.userId.isNotEmpty
        ? int.tryParse(LocalData.userId) ?? 0
        : 0;
    String deviceType = Platform.isAndroid
        ? "Android"
        : Platform.isIOS
            ? "iOS"
            : "Unknown";
    String country = LocalData.country;
    String printerModel = LocalData.nativePrinterName;

    if (printerModel.isNotEmpty) {
      await _sendDeviceInformationIfNeeded(
          userId: userId,
          deviceType: deviceType,
          country: country,
          printerModel: printerModel);
    } else {
      debugPrint("Device model is null or empty. Skipping API call.");
    }
  }

  Future<List<CompanyProductModel>> _callForSharedData() async {
    try {
      final List<dynamic> result =
          await nativePlatform.invokeMethod('callforSharedData');
      return result
          .map((item) =>
              CompanyProductModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint("Error calling shared data method: $e");
      return [];
    }
  }*/
}
