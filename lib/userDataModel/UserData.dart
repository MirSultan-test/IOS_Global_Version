import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  static bool isLogin = false;
  static bool isLoading = false;

  static String userId = '';
  static String userName = '';
  static String userEmail = '';
  static String password = '';
  static String photo = '';
  static String systemLanguage = '';
  static String country = '';
  static String languageCode = '';

  /// save Native data
  static String nativePrinterName = '';
  static String nativeFlag = 'A9999';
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

  /// PowerBank
  static String powerPassword = '000000';

  static Future<void> init() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();
    try {
      isLogin = localStorage.getBool('isLogin') ?? false;
      userId = localStorage.getInt('AngenlKeyUserID').toString() ?? '';
      userName = localStorage.getString('userName') ?? '';
      userEmail = localStorage.getString('userEmail') ?? '';
      password = localStorage.getString('password') ?? '';
      photo = localStorage.getString('photo') ?? '';
      languageCode = localStorage.getString('language_code') ?? 'en-US';
      country = localStorage.getString('country') ?? '';
      systemLanguage = localStorage.getString('system_language') ?? '';

      /// save Native data
      nativePrinterName = localStorage.getString('nativePrinterName') ?? '';
      nativeFlag = localStorage.getString('nativeFlag') ?? 'A9999';
      nativeTime = localStorage.getString('nativeTime') ?? '';

      /// Thermal Printer
      thSharedIsDone = localStorage.getBool('thSharedIsDone') ?? true;
      thSharedPaperWidth = localStorage.getDouble('thSharedPaperWidth') ?? 100;
      thSharedPaperHeight = localStorage.getDouble('thSharedPaperHeight') ?? 150;

      /// Dot Printer
      connectionType = localStorage.getInt('connectionType') ?? 0;
      selectedPaperIndex = localStorage.getInt('selectedPaperIndex') ?? 0;
      dotSharedIsDone = localStorage.getBool('dotSharedIsDone') ?? true;
      dotSharedPaperWidth = localStorage.getDouble('dotSharedPaperWidth') ?? 203;
      dotSharedPaperHeight = localStorage.getDouble('dotSharedPaperHeight') ?? 279;

      ///Attendance
      scanTime = localStorage.getInt('scanTime') ?? 1;
      printBorder = localStorage.getBool('printBorder') ?? false;

      isLoginCheck = localStorage.getBool('isLoginCheck') ?? false;

      ///power Bank
      powerPassword = localStorage.getString('savedPasswordPower') ?? '0000000';
    } catch (e) {
      isLogin = false;
    }
  }

  static Future<void> destroyer() async {
    UserData.isLogin = false;
    SharedPreferences localStorage = await SharedPreferences.getInstance();
    localStorage.remove('isLogin');
    localStorage.remove('AngenlKeyUserID');
    localStorage.remove('userName');
    localStorage.remove('userEmail');
    localStorage.remove('password');
    localStorage.remove('photo');
    localStorage.remove('language_code');
    localStorage.remove('country');

    /// save Native data
    localStorage.remove('nativePrinterName');
    localStorage.remove('nativeFlag');
    localStorage.remove('nativeTime');

    /// Thermal Printer
    localStorage.remove('sharedIsDone');
    localStorage.remove('sharedPaperWidth');
    localStorage.remove('sharedPaperHeight');

    /// Dot Printer
    localStorage.remove('selectedPaperIndex');
    localStorage.remove('connectionType');
    localStorage.remove('dotSharedIsDone');
    localStorage.remove('dotSharedPaperWidth');
    localStorage.remove('dotSharedPaperHeight');

    ///Attendance
    localStorage.remove('scanTime');

    localStorage.remove('isLoginCheck');

    localStorage.remove('cookies');
  }
}