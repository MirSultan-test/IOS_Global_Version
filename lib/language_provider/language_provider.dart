import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shop/provider/product_provider.dart';

class LanguageProvider with ChangeNotifier {
  Locale? _appLocale;
  Locale? get appLocale => _appLocale;

  // void changeLanguage(String type) async {
  //   SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  //
  //   switch (type) {
  //     case 'en':
  //       _appLocale = const Locale('en');
  //       sharedPreferences.setString('system_language', 'en');
  //       UserData.systemLanguage = 'en';
  //       break;
  //     case 'zh':
  //       _appLocale = const Locale('zh');
  //       sharedPreferences.setString('system_language', 'zh');
  //       UserData.systemLanguage = 'zh';
  //       break;
  //     case 'th':
  //       _appLocale = const Locale('th');
  //       sharedPreferences.setString('system_language', 'th');
  //       UserData.systemLanguage = 'th';
  //       break;
  //     case 'fil':
  //       _appLocale = const Locale('fil');
  //       sharedPreferences.setString('system_language', 'fil');
  //       UserData.systemLanguage = 'fil';
  //       break;
  //     case 'vi':
  //       _appLocale = const Locale('vi');
  //       sharedPreferences.setString('system_language', 'vi');
  //       UserData.systemLanguage = 'vi';
  //       break;
  //     case 'ms':
  //       _appLocale = const Locale('ms');
  //       sharedPreferences.setString('system_language', 'ms');
  //       UserData.systemLanguage = 'ms';
  //       break;
  //     case 'id':
  //       _appLocale = const Locale('id');
  //       sharedPreferences.setString('system_language', 'id');
  //       UserData.systemLanguage = 'id';
  //       break;
  //     default:
  //       // Default case, set to English
  //       _appLocale = const Locale('en');
  //       sharedPreferences.setString('system_language', 'en');
  //       UserData.systemLanguage = 'en';
  //       break;
  //   }
  //
  //   notifyListeners();
  // }

  Future<void> changeCountry(String country, BuildContext context) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    switch (country) {
      case 'en-US':
        _appLocale = const Locale('en');
        // await sharedPreferences.setString('system_language', 'en');
        // UserData.systemLanguage = 'en';

        await sharedPreferences.setString('language_code', 'en-US');
        UserData.languageCode = 'en-US';
        await fetchData(context);
        break;

      case 'zh-CN':
        _appLocale = const Locale('zh');
        // await sharedPreferences.setString('system_language', 'zh');
        // UserData.systemLanguage = 'zh';

        await sharedPreferences.setString('language_code', 'zh-CN');
        UserData.languageCode = 'zh-CN';
        await fetchData(context);

        break;
      case 'th-TH':
        _appLocale = const Locale('th');
        // await sharedPreferences.setString('system_language', 'th');
        // UserData.systemLanguage = 'th';

        await sharedPreferences.setString('language_code', 'th-TH');
        UserData.languageCode = 'th-TH';
        await fetchData(context);
        break;
      case 'fil-PH':
        _appLocale = const Locale('fil');
        // await sharedPreferences.setString('system_language', 'fil');
        // UserData.systemLanguage = 'fil';

        await sharedPreferences.setString('language_code', 'fil-PH');
        UserData.languageCode = 'fil-PH';
        await fetchData(context);

        break;
      case 'vi-VN':
        _appLocale = const Locale('vi');
        // await sharedPreferences.setString('system_language', 'vi');
        // UserData.systemLanguage = 'vi';

        await sharedPreferences.setString('language_code', 'vi-VN');
        UserData.languageCode = 'vi-VN';
        await fetchData(context);
        break;
      case 'ms-MY':
        _appLocale = const Locale('ms');
        // await sharedPreferences.setString('system_language', 'ms');
        // UserData.systemLanguage = 'ms';

        await sharedPreferences.setString('language_code', 'ms-MY');
        UserData.languageCode = 'ms-MY';
        await fetchData(context);
        break;
      case 'id-ID':
        _appLocale = const Locale('id');
        // await sharedPreferences.setString('system_language', 'id');
        // UserData.systemLanguage = 'id';

        await sharedPreferences.setString('language_code', 'id-ID');
        UserData.languageCode = 'id-ID';
        await fetchData(context);

        break;
      default:
        _appLocale = const Locale('en');
        // await sharedPreferences.setString('system_language', 'en');
        // UserData.systemLanguage = 'en';

        await sharedPreferences.setString('language_code', 'en-US');
        UserData.languageCode = 'en-US';
        await fetchData(context);
        break;
    }

    notifyListeners();
  }

  Future<void> changeCountryWithoutFetch(
      String country, BuildContext context) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    switch (country) {
      case 'en-US':
        _appLocale = const Locale('en');
        await sharedPreferences.setString('language_code', 'en-US');
        UserData.languageCode = 'en-US';
        break;

      case 'zh-CN':
        _appLocale = const Locale('zh');
        await sharedPreferences.setString('language_code', 'zh-CN');
        UserData.languageCode = 'zh-CN';

        break;
      case 'th-TH':
        _appLocale = const Locale('th');
        await sharedPreferences.setString('language_code', 'th-TH');
        UserData.languageCode = 'th-TH';

        break;
      case 'fil-PH':
        _appLocale = const Locale('fil');
        await sharedPreferences.setString('language_code', 'fil-PH');
        UserData.languageCode = 'fil-PH';

        break;
      case 'vi-VN':
        _appLocale = const Locale('vi');
        await sharedPreferences.setString('language_code', 'vi-VN');
        UserData.languageCode = 'vi-VN';

        break;
      case 'ms-MY':
        _appLocale = const Locale('ms');
        await sharedPreferences.setString('language_code', 'ms-MY');
        UserData.languageCode = 'ms-MY';

        break;
      case 'id-ID':
        _appLocale = const Locale('id');
        await sharedPreferences.setString('language_code', 'id-ID');
        UserData.languageCode = 'id-ID';

        break;
      default:
        _appLocale = const Locale('en');
        await sharedPreferences.setString('language_code', 'en-US');
        UserData.languageCode = 'en-US';
        break;
    }

    notifyListeners();
  }

  Future<void> fetchData(BuildContext context) async {
    await context.read<ProductProvider>().getEventProduct();
    await context.read<ProductProvider>().getFeatureVideos();
    await context.read<ProductProvider>().getAllProduct();
  }
}
