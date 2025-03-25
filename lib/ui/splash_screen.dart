import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/ui/signin_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bottom_nav_bar.dart';
import '../default/toaster.dart';
import '../language_provider/language_provider.dart';
import '../shop/provider/product_provider.dart';
import '../userDataModel/UserData.dart';
import '../utility/app_style.dart';
import 'package:http/http.dart' as http;

import '../utility/get_receive_path/get_receive_path.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  bool _isConnected = true;

  /// Function to check internet connection
  _checkInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        _isConnected = false;
        Future.delayed(const Duration(seconds: 3), () {
          checkLogin(context);
        });
      });
    } else {
      _isConnected = true;
      _navigateToNextScreen();
      setState(() {});
    }
  }

  /// Navigation to nex page
  _navigateToNextScreen() async {
    try {
      await getLocation(context);
      await getPowerBankVoltageAndSave();
      await checkLogin(context);
    } catch (e) {
      debugPrint('Internal server error : ${e.toString()}');
      await checkLogin(context);
    }
  }

  @override
  void initState() {
    super.initState();
    _checkInternetConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(sPlashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Text widget
            _isConnected
                ? const Text('')
                : Text(
                    'No Internet',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 15.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),

            // Padding for the button or loading indicator
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: _isConnected
                    ? SizedBox(
                        height: 30,
                        width: 30,
                        child: CircularProgressIndicator(
                          color: primaryBlue,
                          backgroundColor: Colors.grey.shade200,
                          strokeWidth: 2,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> getLocation(BuildContext context) async {
    try {
      SharedPreferences localStorage = await SharedPreferences.getInstance();
      String? languageCode = localStorage.getString('language_code');

      /// Get Country Code
      if (languageCode == null || languageCode.isEmpty) {
        final response = await http.get(Uri.parse('http://ip-api.com/json'));
        if (response.statusCode == 200) {
          Map<String, String> countryLocaleMapping = {
            'China': 'zh-CN',
            'Hong Kong': 'zh-CN',
            'Vietnam': 'vi-VN',
            'Indonesia': 'id-ID',
            'Philippines': 'fil-PH',
            'Malaysia': 'ms-MY',
            'Thailand': 'th-TH',
          };

          String country = json.decode(response.body)['country'].toString();
          languageCode = countryLocaleMapping[country] ?? 'en-US';
          await localStorage.setString('language_code', languageCode);
          await localStorage.setString('country', country);
          await context.read<LanguageProvider>().changeCountryWithoutFetch(languageCode, context);
        } else {
          throw Exception('Failed to fetch location data');
        }
      }

      /// Get Data from Local Storage
      else {
        await context.read<LanguageProvider>().changeCountryWithoutFetch(languageCode, context);
        debugPrint('Language code from local storage: $languageCode');
      }
    } catch (err) {
      Toaster.error('Can not get Your Country: ${err.toString()}');
    }
  }

  Future<void> checkLogin(BuildContext context) async {
    try {
      await UserData.init();
      if (UserData.isLogin) {
        //get file path to direct open
        if (!mounted) return;
        GlobalFilePath().getFilePath(context);

        // not get path
        Navigator.pushReplacementNamed(context, BottomNavBar.routeName);
      } else {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, SignInScreen.routeName);
      }
    } catch (e) {
      debugPrint('You first time use the app do not have local data pls first retrieve your data form server');
    }
  }

  Future<List<String>> fetchPowerBankModels() async {
    final response = await http.get(Uri.parse('https://grozziieget.zjweiting.com:8033/tht/powerBankModels'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];
      List<String> models = [];
      for (var item in data) {
        models.add(item['model_number']);
      }
      return models;
    } else {
      throw Exception('Failed to load power bank models');
    }
  }

  Future<void> getPowerBankVoltageAndSave() async {
    try {
      // Fetch the list of model names asynchronously
      List<String> modelNames = await fetchPowerBankModels();

      for (int i = 0; i < modelNames.length; i++) {
        final modelName = modelNames[i];

        // Call the second API with the model name
        final response = await http.get(Uri.parse('https://grozziieget.zjweiting.com:8033/tht/voltageDetails/$modelName'));

        if (response.statusCode == 200) {
          final data = json.decode(response.body)['data'];

          // Save the data to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(modelName, json.encode(data));

          print('Battery data saved for $modelName');
        } else {
          throw Exception('Failed to load battery data for $modelName');
        }
      }
    } catch (e) {
      print('Error fetching battery data: $e');
    }
  }
}
