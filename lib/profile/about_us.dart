import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class AboutUs extends StatefulWidget {
  static const String routeName = '/aboutUsScreen';
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  var resultText;
  bool isLoading = true;
  String _appVersion = 'V:';

  @override
  void initState() {
    _fetchAppVersion();
    super.initState();
  }

  /// Get Version
  Future<void> _fetchAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = packageInfo.version;
    String testVersion = packageInfo.buildNumber;
    setState(() {
      _appVersion = 'V: $version';
    });
  }

  Future<void> getBusiness() async {
    Uri fullUrl = Uri.parse('https://grozziieget.zjweiting.com:8033/tht/about');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    var body = json.decode(res.body);
    resultText = body[0]['about'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.aboutUs, context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Center(
                child: Container(
                  height: 130.h,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      const Image(image: AssetImage('assets/icons/app_logo.png'), width: 100),
                      Text(_appVersion, style: const TextStyle(color: Color(0xFF004368))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
