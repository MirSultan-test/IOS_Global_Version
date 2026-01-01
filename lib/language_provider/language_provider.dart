import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shop/provider/product_provider.dart';

class LanguageProvider with ChangeNotifier {
  Locale? _appLocale;
  Locale? get appLocale => _appLocale;

  Future<void> changeCountry(String country, BuildContext context) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    switch (country) {
      case 'en-US':
        _appLocale = const Locale('en');
        await sharedPreferences.setString('language_code', 'en-US');
        LocalData.languageCode = 'en-US';
        await fetchData(context);
        break;

      case 'zh-CN':
        _appLocale = const Locale('zh');
        await sharedPreferences.setString('language_code', 'zh-CN');
        LocalData.languageCode = 'zh-CN';
        await fetchData(context);

        break;
      case 'th-TH':
        _appLocale = const Locale('th');
        await sharedPreferences.setString('language_code', 'th-TH');
        LocalData.languageCode = 'th-TH';
        await fetchData(context);
        break;
      case 'fil-PH':
        _appLocale = const Locale('fil');
        await sharedPreferences.setString('language_code', 'fil-PH');
        LocalData.languageCode = 'fil-PH';
        await fetchData(context);

        break;
      case 'vi-VN':
        _appLocale = const Locale('vi');
        await sharedPreferences.setString('language_code', 'vi-VN');
        LocalData.languageCode = 'vi-VN';
        await fetchData(context);
        break;
      case 'ms-MY':
        _appLocale = const Locale('ms');
        await sharedPreferences.setString('language_code', 'ms-MY');
        LocalData.languageCode = 'ms-MY';
        await fetchData(context);
        break;

      case 'id-ID':
        _appLocale = const Locale('id');
        await sharedPreferences.setString('language_code', 'id-ID');
        LocalData.languageCode = 'id-ID';
        await fetchData(context);
        break;

      case 'ja-JP':
        _appLocale = const Locale('ja');
        await sharedPreferences.setString('language_code', 'ja-JP');
        LocalData.languageCode = 'ja-JP';
        await fetchData(context);
        break;

      case 'pt-BR':
        _appLocale = const Locale('pt');
        await sharedPreferences.setString('language_code', 'pt-BR');
        LocalData.languageCode = 'pt-BR';
        await fetchData(context);
        break;

      case 'en-SG':
        _appLocale = const Locale('en-SG');
        await sharedPreferences.setString('language_code', 'en-SG');
        LocalData.languageCode = 'en-SG';
        await fetchData(context);
        break;

      default:
        _appLocale = const Locale('en-SG');
        await sharedPreferences.setString('language_code', 'en-SG');
        LocalData.languageCode = 'en-SG';
        await fetchData(context);
        break;
    }

    notifyListeners();
  }

  Future<void> changeCountryWithoutFetchData(String country, BuildContext context) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    switch (country) {
      case 'en-US':
        _appLocale = const Locale('en');
        await sharedPreferences.setString('language_code', 'en-US');
        LocalData.languageCode = 'en-US';
        break;

      case 'zh-CN':
        _appLocale = const Locale('zh');
        await sharedPreferences.setString('language_code', 'zh-CN');
        LocalData.languageCode = 'zh-CN';
        break;

      case 'th-TH':
        _appLocale = const Locale('th');
        await sharedPreferences.setString('language_code', 'th-TH');
        LocalData.languageCode = 'th-TH';
        break;

      case 'fil-PH':
        _appLocale = const Locale('fil');
        await sharedPreferences.setString('language_code', 'fil-PH');
        LocalData.languageCode = 'fil-PH';
        break;

      case 'vi-VN':
        _appLocale = const Locale('vi');
        await sharedPreferences.setString('language_code', 'vi-VN');
        LocalData.languageCode = 'vi-VN';
        break;

      case 'ms-MY':
        _appLocale = const Locale('ms');
        await sharedPreferences.setString('language_code', 'ms-MY');
        LocalData.languageCode = 'ms-MY';
        break;

      case 'id-ID':
        _appLocale = const Locale('id');
        await sharedPreferences.setString('language_code', 'id-ID');
        LocalData.languageCode = 'id-ID';
        break;

      case 'ja-JP':
        _appLocale = const Locale('ja');
        await sharedPreferences.setString('language_code', 'ja-JP');
        LocalData.languageCode = 'ja-JP';
        break;

      case 'pt-BR':
        _appLocale = const Locale('pt');
        await sharedPreferences.setString('language_code', 'pt-BR');
        LocalData.languageCode = 'pt-BR';
        break;

      case 'en-SG':
        _appLocale = const Locale('en-SG');
        await sharedPreferences.setString('language_code', 'en-SG');
        LocalData.languageCode = 'en-SG';
        break;

      default:
        _appLocale = const Locale('en-SG');
        await sharedPreferences.setString('language_code', 'en-SG');
        LocalData.languageCode = 'en-SG';
        break;
    }

    notifyListeners();
  }

  Future<void> fetchData(BuildContext context) async {
    await context.productRepository.initData();
    await context.read<ProductProvider>().getFeatureVideos();
  }
}
