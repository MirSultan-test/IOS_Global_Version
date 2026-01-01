import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../route/route_name.dart';
import '../../../../utility/global_context.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../utility/internet_manager/network_manager.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import '../../../../data_layer/server/repository/updated_app_version/updated_app_version.dart';

class SplashProvider extends ChangeNotifier {
  bool isConnected = true;
  final context = GlobalContext.context;
  late String localLanguageCode;
  final UpdatedAppVersion appVersion = UpdatedAppVersion();
  String appVersionUi = 'V:';

  SplashProvider() {
    initializeLocalData();
  }

  /// Initialize all local data
  void initializeLocalData() async {
    LocalData.initDataToVariable();
    localLanguageCode = await LocalData.getLocalData<String>('language_code') ?? '';
    _checkInternetAndProceed();
    _fetchAppVersion();
    appVersion.checkForUpdate(context!);
  }

  /// Get Version
  Future<void> _fetchAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = packageInfo.version;
    //appVersionUi = 'V: $version($testVersion)';
    appVersionUi = 'V: $version';
    notifyListeners();
  }

  /// Check internet connection and proceed
  void _checkInternetAndProceed() async {
    isConnected = await InternetManager.instance.isConnected();

    if (isConnected) {
      _handleLanguageSetup(context!);
    } else {
      _handleOfflineLogin(context!);
    }
  }

  /// Handle language setup based on local data or API
  Future<void> _handleLanguageSetup(BuildContext context) async {
    try {
      if (localLanguageCode.isEmpty) {
        await _fetchAndSaveLanguageFromAPI(context);
      } else {
        _setLanguageFromLocalData(context, localLanguageCode);
      }
    } catch (err) {
      debugPrint('Cannot Get Your Country: ${err.toString()}');
    }
  }

  /// Fetch language data from API and save it locally
  Future<void> _fetchAndSaveLanguageFromAPI(BuildContext context) async {
    try {
      final response = await http.get(Uri.parse('http://ip-api.com/json'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final Map<String, String> countryLocaleMapping = {
          'China': 'zh-CN',
          'Hong Kong': 'zh-CN',
          'Vietnam': 'vi-VN',
          'Indonesia': 'id-ID',
          'Philippines': 'fil-PH',
          'Malaysia': 'ms-MY',
          'Thailand': 'th-TH',
          'Japan': 'ja-JP',
          'Singapore': 'en-SG',
        };

        final String country = data['country']?.toString() ?? 'Unknown';
        final String languageCode = countryLocaleMapping[country] ?? 'en-SG';

        await LocalData.saveLocalData('language_code', languageCode);
        await LocalData.saveLocalData('country', country);

        if (!context.mounted) return;
        _setLanguageFromLocalData(context, languageCode);
      } else {
        if (!context.mounted) return;
        _fallbackToDeviceLocale(context);
      }
    } catch (e, stack) {
      debugPrint("❌ Language fetch failed: $e\n$stack");
      _fallbackToDeviceLocale(context);
    }
  }

  void _fallbackToDeviceLocale(BuildContext context) {
    String localLanguage() {
      final systemLocale = PlatformDispatcher.instance.locale;
      final lang = systemLocale.languageCode.toLowerCase();

      switch (lang) {
        case 'zh': // China
          return 'zh-CN';

        case 'th': // Thailand
          return 'th-TH';

        case 'id': // Indonesia
          return 'id-ID';

        case 'fil': // Philippines (Filipino)
          return 'fil-PH';

        case 'en': // English us
          return 'en-US';

        case 'ja': // Japan
          return 'ja-JP';

        case 'vi': // Vietnam
          return 'vi-VN';

        case 'ms': // Malaysia
          return 'ms-MY';

        default:
          return 'en-SG';
      }
    }

    final getSystemLanguage = localLanguage();
    _setLanguageFromLocalData(context, getSystemLanguage);
  }

  /// Set language from local data
  void _setLanguageFromLocalData(BuildContext context, String languageCode) {
    context.languageProvider.changeCountryWithoutFetchData(languageCode, context);
    _checkLoginStatus(context);
  }

  /// Handle offline login
  void _handleOfflineLogin(BuildContext context) {
    Future.delayed(const Duration(seconds: 3), () {
      if (localLanguageCode.isNotEmpty) {
        if (!context.mounted) return;
        _setLanguageFromLocalData(context, localLanguageCode);
      } else {
        if (!context.mounted) return;
        _setLanguageFromLocalData(context, 'en-US');
      }
    });
  }

  Future<void> _checkLoginStatus(BuildContext context) async {
    try {
      if (!LocalData.isLogin) {
        Navigator.pushNamedAndRemoveUntil(context, RouteNames.signInScreen, (route) => false);
      } else {
        // Fetch shared files
        List<SharedMediaFile> sharedFiles = await ReceiveSharingIntent.instance.getInitialMedia();
        if (sharedFiles.isNotEmpty) {
          final pdfFiles = sharedFiles
              .where((file) =>
                  file.type == SharedMediaType.file &&
                  (file.path.endsWith('.pdf') || file.mimeType == 'application/pdf'))
              .toList();

          if (pdfFiles.isNotEmpty) {
            final pdfPaths = pdfFiles.map((file) => file.path).toList();

            if (!context.mounted) return;
            Navigator.pushNamedAndRemoveUntil(context, RouteNames.thermalDocumentScreen, (route) => false,
                arguments: pdfPaths);
            return;
          }
          ReceiveSharingIntent.instance.reset();
        }

        if (!context.mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, RouteNames.mainScreen, (route) => false);
      }
    } catch (e) {
      debugPrint("Error while handling shared files: $e");
    } finally {
      ReceiveSharingIntent.instance.reset();
    }
  }
}
