import 'dart:convert';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common_function/style/app_bar/app_bar.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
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
    //_appVersion = 'V: $version($testVersion)';
    _appVersion = 'V: $version ';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.aboutUs),
      body: SingleChildScrollView(
        child: Padding(
          padding: REdgeInsets.all(DSizes.paddingMd),
          child: Column(
            children: [
              Center(
                child: Container(
                  height: 250.h,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Image(image: AssetImage('assets/icons/app_logo.png'), width: 100.w),
                      Text(_appVersion,
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: DColors.primary)),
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
