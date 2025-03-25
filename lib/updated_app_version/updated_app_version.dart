import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utility/app_style.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

bool isCheckUpdate = true;

class UpdatedAppVersion {
  final String updateUrl = 'https://grozziieget.zjweiting.com:8033/tht/version';

  Future<String> getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    print('packageInfo: $packageInfo');
    final appVersion = packageInfo.version;
    return appVersion;
  }

  fetchVersionInfo() async {
    final response = await Dio().get(updateUrl);
    if (response.statusCode == 200) {
      final data = response.data;
      if (data is List && data.isNotEmpty) {
        return data[1];
      } else {
        return [];
      }
    } else {
      return [];
    }
  }

  int compareVersions(String version1, String version2) {
    List<int> v1Parts = version1.split('.').map(int.parse).toList();
    List<int> v2Parts = version2.split('.').map(int.parse).toList();

    for (int i = 0; i < v1Parts.length; i++) {
      if (v1Parts[i] > v2Parts[i]) {
        return 1; // version1 is greater
      } else if (v1Parts[i] < v2Parts[i]) {
        return -1;
      }
    }

    return 0;
  }

  void checkForUpdate(BuildContext context) async {
    String currentVersion = await getAppVersion();
    final versionInfo = await fetchVersionInfo();
    final latestVersion = versionInfo['appVersion'];
    if (compareVersions(currentVersion, latestVersion) < 0) {
      showUpdateDialog(context, versionInfo);
    } else {
      debugPrint("App is up to date. No needed to again check.");
    }
  }

  Future<void> showUpdateDialog(BuildContext context, Map<String, dynamic> versionInfo) async {
    final releaseNotes = versionInfo['releaseNotes'];
    final downloadUrl = versionInfo['downloadUrl'];
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return DownloadDialog(downloadUrl: downloadUrl, releaseNotes: releaseNotes);
      },
    );
  }
}

class DownloadDialog extends StatefulWidget {
  final String downloadUrl;
  final String releaseNotes;
  const DownloadDialog({Key? key, required this.downloadUrl, required this.releaseNotes}) : super(key: key);

  @override
  State<DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<DownloadDialog> {
  late final Uri url;

  @override
  void initState() {
    url = Uri.parse(widget.downloadUrl);
    super.initState();
  }

  Future<void> _launchUrl() async {
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      actionsPadding: const EdgeInsets.only(bottom: 25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      title: Center(
        child: Text(
          'Update Available',
          style: TextStyle(
            fontFamily: pMedium,
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
            color: Colors.black,
          ),
        ),
      ),
      content: SizedBox(
        height: 90.h,
        child: SingleChildScrollView(
          child: Text(
            widget.releaseNotes,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: pLight,
              fontSize: 15.sp,
              color: const Color(0xff9f9b9b),
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              ReusableButton(
                width: 115.w,
                height: 35.h,
                buttonColor: primaryBlue,
                text: AppLocalizations.of(context)!.update,
                onPressed: () async {
                  _launchUrl();
                },
              ),
              SizedBox(width: 10.w),
              Center(
                child: ReusableButton(
                  width: 115.w,
                  height: 35.h,
                  buttonColor: const Color(0xffE6EBF1),
                  text: AppLocalizations.of(context)!.cancel,
                  textColor: primaryBlue,
                  onPressed: () async {
                    Navigator.pop(context);
                    isCheckUpdate = false;
                  },
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}
