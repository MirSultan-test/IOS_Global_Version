import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../created_label_widgets/variable.dart';
import '../profile/profile_screen.dart';
import 'model_class/company_product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';

class UserBaseSendData {
  Future<bool> _fetchUserStatus(int userId) async {
    final url = Uri.parse('https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev/user/device/bitmap/flag/$userId');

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
    final url = Uri.parse('https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev/user/device/bitmap/add/$userId');

    try {
      final data = {
        "bitmap": bitmap,
      };

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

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
    final prefs = await SharedPreferences.getInstance();
    final shouldSendData = await _fetchUserStatus(userId);

    if (shouldSendData) {
      // Check if a day has passed since the last API call
      final lastCallTime = prefs.getInt('lastApiCallTime') ?? 0;
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      const oneDay = 24 * 60 * 60 * 1000; //covert milliseconds

      if (currentTime - lastCallTime < oneDay) {
        debugPrint("API call already made today. Skipping.");
        return;
      }

      await _sendBitmapData(userId, bitmap);

      // Update the last API call time to local storage after successful data sending
      await prefs.setInt('lastApiCallTime', currentTime);
    } else {
      debugPrint("User status check returned false. Not sending data.");
    }
  }

  Future<void> sendPrintDataToServer({required int userId, required Uint8List imageData}) async {
    String base64Image = base64Encode(imageData);
    await _checkAndSendBitmapData(userId, base64Image);
  }

  Future<void> sendDeviceInformationIfNeeded(
      {required int userId, required String deviceType, required String country, required String printerModel}) async {
    final prefs = await SharedPreferences.getInstance();
    final oneTimeHit = prefs.getInt('oneTimeHit') ?? 0;

    // Only call API if `oneTimeHit` is 0
    if (oneTimeHit == 0) {
      final url = Uri.parse('https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev/user/device/information');

      try {
        final data = {
          "userId": userId,
          "deviceType": deviceType,
          "country": country,
          "printerModel": printerModel,
        };

        final response = await http.put(
          url,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        );

        if (response.statusCode == 200) {
          debugPrint('Device information sent successfully: ${response.body}');

          // Update `oneTimeHit` to 1 after successful API call
          await prefs.setInt('oneTimeHit', 1);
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

  Future<void> sendUserInformationToServer() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();
    List<CompanyProductModel> sharedDataList = await _callForSharedData();

    if (sharedDataList.isNotEmpty) {
      final firstItem = sharedDataList[0];
      if (firstItem.printerName.isNotEmpty && firstItem.flag.isNotEmpty) {
        await localStorage.setString('nativePrinterName', firstItem.printerName);
        if (firstItem.flag == '9999') firstItem.flag = 'A9999';
        await localStorage.setString('nativeFlag', firstItem.flag);
        await localStorage.setString('nativeTime', firstItem.time);
      }
    } else {
      debugPrint("Shared data list is empty. No data to save locally.");
    }

    int userId = int.parse(UserData.userId);
    String deviceType = Platform.isAndroid
        ? "Android"
        : Platform.isIOS
            ? "iOS"
            : "Unknown";
    String country = UserData.country;
    String printerModel = UserData.nativePrinterName;

    if (printerModel.isNotEmpty) {
      await sendDeviceInformationIfNeeded(userId: userId, deviceType: deviceType, country: country, printerModel: printerModel);
    } else {
      debugPrint("Device model is null or empty. Skipping API call.");
    }
  }

  Future<List<CompanyProductModel>> _callForSharedData() async {
    try {
      final List<dynamic> result = await platform.invokeMethod('callforSharedData');
      return result.map((item) => CompanyProductModel.fromJson(Map<String, dynamic>.from(item))).toList();
    } catch (e) {
      debugPrint("Error calling shared data method: $e");
      return [];
    }
  }

  // getDevice model name
  Future<String> _getDeviceModel() async {
    try {
      // Call the API to fetch data
      final response = await http.get(Uri.parse('https://grozziie.zjweiting.com:8033/tht/allModelInfo'));

      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);

        // Find the first object where sliderImageMark matches nativePrinterName
        Map<String, dynamic>? matchedModel = jsonResponse.firstWhere(
          (model) => model['sliderImageMark'] == UserData.nativePrinterName,
          orElse: () => null,
        );

        if (matchedModel != null) return matchedModel['modelNo'] ?? "none";

        return "none";
      } else {
        return "none";
      }
    } catch (e) {
      debugPrint('Failed to load model info from API: $e');
      return "none";
    }
  }

  Future<void> getPrinterName() async {
    printModelName = await _getDeviceModel();
  }
}
