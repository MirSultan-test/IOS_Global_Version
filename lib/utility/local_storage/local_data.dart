import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalData {
  LocalData._();

  static bool isLogin = false;
  static String userId = '';
  static String userName = '';
  static String userEmail = '';
  static String alternateEmail = '';
  static bool emailVerified = false;
  static String password = '';
  static String photo = '';
  static String systemLanguage = '';
  static String country = '';
  static String languageCode = '';

  static String nativePrinterName = '';
  static String nativeFlag = '';
  static String nativeTime = '';
  static bool thSharedIsDone = true;
  static double thSharedPaperWidth = 100;
  static double thSharedPaperHeight = 150;
  static bool dotSharedIsDone = true;
  static int connectionType = 0;
  static int selectedPaperIndex = 0;
  static double dotSharedPaperWidth = 203;
  static double dotSharedPaperHeight = 279;
  static int scanTime = 1;
  static bool printBorder = false;
  static bool isLoginCheck = false;
  static String powerPassword = '000000';
  static bool usaModel = false;
  static String facePassword = '000000';
  static String? faceAttendanceEmployeeId;
  static String? faceAttendanceEmployeeDeviceId;
  static String shopeeShopId = '';
  static String lazadaAccountId = '';
  static String tiktokOpenId = '';

  /// Save any type of data automatically
  static Future<void> saveLocalData<T>(String key, T value) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      debugPrint('Saving data: $key = $value');

      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is List<String>) {
        await prefs.setStringList(key, value);
      } else {
        throw Exception("Unsupported data type: ${value.runtimeType}");
      }
    } catch (e) {
      debugPrint("Error saving data: $e");
    }
  }

  /// Retrieve data safely
  static Future<T?> getLocalData<T>(String key) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var value = prefs.get(key);
      return value is T ? value : null;
    } catch (e) {
      debugPrint("Error retrieving data: $e");
      return null;
    }
  }

  /// Initialize all local data
  static Future<void> initDataToVariable() async {
    try {
      debugPrint('Initializing local data...');
      isLogin = await getLocalData<bool>('isLogin') ?? false;
      userId = await getLocalData<String>('userID') ?? '';
      userName = await getLocalData<String>('userName') ?? '';
      userEmail = await getLocalData<String>('userEmail') ?? '';
      alternateEmail = await getLocalData<String>('alternateEmail') ?? '';
      emailVerified = await getLocalData<bool>('emailVerified') ?? false;
      password = await getLocalData<String>('password') ?? '';
      photo = await getLocalData<String>('photo') ?? '';
      languageCode = await getLocalData<String>('language_code') ?? 'en-US';
      country = await getLocalData<String>('country') ?? '';
      systemLanguage = await getLocalData<String>('system_language') ?? '';
      nativePrinterName = await getLocalData<String>('nativePrinterName') ?? '';
      nativeFlag = await getLocalData<String>('nativeFlag') ?? 'A9999';
      nativeTime = await getLocalData<String>('nativeTime') ?? '';
      thSharedIsDone = await getLocalData<bool>('thSharedIsDone') ?? true;
      thSharedPaperWidth = await getLocalData<double>('thSharedPaperWidth') ?? 100.0;
      thSharedPaperHeight = await getLocalData<double>('thSharedPaperHeight') ?? 150.0;
      connectionType = await getLocalData<int>('connectionType') ?? 0;
      selectedPaperIndex = await getLocalData<int>('selectedPaperIndex') ?? 0;
      dotSharedIsDone = await getLocalData<bool>('dotSharedIsDone') ?? true;
      dotSharedPaperWidth = await getLocalData<double>('dotSharedPaperWidth') ?? 203.0;
      dotSharedPaperHeight = await getLocalData<double>('dotSharedPaperHeight') ?? 279.0;
      scanTime = await getLocalData<int>('scanTime') ?? 1;
      printBorder = await getLocalData<bool>('printBorder') ?? false;
      powerPassword = await getLocalData<String>('savedPasswordPower') ?? '0000000';
      facePassword = await getLocalData<String>('savedPasswordFace') ?? '0000000';
      isLoginCheck = await getLocalData<bool>('isLoginCheck') ?? false;
      usaModel = await getLocalData<bool>('usaModel') ?? false;
      shopeeShopId = await getLocalData<String>('shopee_shop_id') ?? '';
      lazadaAccountId = await getLocalData<String>('lazada_account_id') ?? '';
      tiktokOpenId = await getLocalData<String>('tiktok_open_id') ?? '';
    } catch (e) {
      debugPrint("Error initializing local data: $e");
    }
  }

  /// Clear all local data safely
  static Future<void> destroyer() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await LocalData.destroyerLocal();
      Future.delayed(Duration(seconds: 3));
      debugPrint("All local data cleared successfully.");
    } catch (e) {
      debugPrint("Error clearing local data: $e");
    }
  }

  static Future<void> clearLocalData(String key) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      debugPrint("Removed data for key: $key");
    } catch (e) {
      debugPrint("Error removing data: $e");
    }
  }

  static Future<void> destroyerLocal() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Reset in-memory variables
      isLogin = false;
      userId = '';
      userName = '';
      userEmail = '';
      password = '';
      photo = '';
      systemLanguage = '';
      country = '';
      languageCode = '';
      nativePrinterName = '';
      nativeFlag = '';
      nativeTime = '';
      thSharedIsDone = true;
      thSharedPaperWidth = 100;
      thSharedPaperHeight = 150;
      dotSharedIsDone = true;
      connectionType = 0;
      selectedPaperIndex = 0;
      dotSharedPaperWidth = 203;
      dotSharedPaperHeight = 279;
      scanTime = 1;
      printBorder = false;
      isLoginCheck = false;
      powerPassword = '000000';
      usaModel = false;

      shopeeShopId = '';
      lazadaAccountId = '';
      tiktokOpenId = '';

      debugPrint("✅ Local data cleared successfully.");
    } catch (e) {
      debugPrint("❌ Error clearing local data: $e");
    }
  }
}
