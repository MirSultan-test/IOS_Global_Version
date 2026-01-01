import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../utility/constants/global_variable.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../utility/url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import '../../../../common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';

bool isCheckUpdate = true;

class UpdatedAppVersion {
  final String updateUrl = '${Env.zBaseUrl}/version';

  Future<String> getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = packageInfo.version;
    return appVersion;
  }

  fetchVersionInfo() async {
    final response = await Dio().get(updateUrl);
    if (response.statusCode == 200) {
      final data = response.data;
      if (data is List && data.isNotEmpty) {
        return data[0];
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
      if (!context.mounted) return;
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
        return Env.googlePlayVersion
            ? GooglePlayVersion(downloadUrl: downloadUrl, releaseNotes: releaseNotes)
            : DownloadDialog(downloadUrl: downloadUrl, releaseNotes: releaseNotes);
      },
    );
  }
}

/// Automatic download from user
class DownloadDialog extends StatefulWidget {
  final String downloadUrl;
  final String releaseNotes;

  const DownloadDialog({super.key, required this.downloadUrl, required this.releaseNotes});

  @override
  State<DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<DownloadDialog> {
  double _progress = 0.0;
  bool isDownloading = false;

  Future<void> _startDownload() async {
    setState(() => isDownloading = true);
    final dio = Dio();
    try {
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/update.apk';

      await dio.download(
        widget.downloadUrl,
        filePath,
        onReceiveProgress: (received, total) {
          setState(() {
            _progress = received / total;
          });
        },
      );
      _installApk(filePath);
    } catch (e) {
      setState(() => isDownloading = false);
      DSnackBar.errorSnackBar(title: "Download failed: $e");
    }
  }

  Future<void> _installApk(String filePath) async {
    await _requestInstallPermission();
    try {
      debugPrint('filePath: $filePath');
      final result = await nativePlatform.invokeMethod('installApk', {"filePath": filePath});
      debugPrint('APK Install Result: $result');
    } on PlatformException catch (e) {
      debugPrint("Failed to install APK: '${e.message}'");
    }
  }

  Future<void> _requestInstallPermission() async {
    if (await Permission.requestInstallPackages.isDenied) {
      await Permission.requestInstallPackages.request();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      actionsPadding: const EdgeInsets.only(bottom: 25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      title: isDownloading
          ? Center(
              child: Text('Installing', style: Theme.of(context).textTheme.titleSmall),
            )
          : Center(
              child: Text('Update Available', style: Theme.of(context).textTheme.titleSmall),
            ),
      content: isDownloading
          ? SizedBox(
              height: 100,
              width: 100,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                      height: 100,
                      width: 100,
                      child: CircularProgressIndicator(
                          value: 1.0, strokeWidth: 8, valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade300))),

                  // Foreground progress indicator
                  SizedBox(
                      height: 100,
                      width: 100,
                      child: CircularProgressIndicator(
                          value: _progress,
                          strokeWidth: 8,
                          valueColor: const AlwaysStoppedAnimation<Color>(DColors.primary),
                          backgroundColor: Colors.transparent)),

                  // Percentage text in the center
                  Center(
                    child: Text(
                      '${(_progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox(
              height: 90.h,
              child: SingleChildScrollView(
                  child: Text(widget.releaseNotes,
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge))),
      actions: [
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isDownloading
                  ? const SizedBox.shrink()
                  : Flexible(
                      child: PrimaryButton(
                          height: DSizes.buttonHeight,
                          onPressed: () async {
                            await _startDownload();
                          },
                          tittleText: Text(AppLocalizations.of(context)!.update))),
              isDownloading ? SizedBox.shrink() : SizedBox(width: 10.w),
              Flexible(
                child: CancelButton(
                    height: DSizes.buttonHeight,
                    onPressed: () {
                      Navigator.pop(context);
                      isCheckUpdate = false;
                    }),
              )
            ],
          ),
        )
      ],
    );
  }
}

/// download from google play store
class GooglePlayVersion extends StatelessWidget {
  final String downloadUrl;
  final String releaseNotes;

  const GooglePlayVersion({super.key, required this.downloadUrl, required this.releaseNotes});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      actionsPadding: const EdgeInsets.only(bottom: 25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      title: Center(
        child: Text('Update Available', style: Theme.of(context).textTheme.titleSmall),
      ),
      content: SizedBox(
        height: 90.h,
        child: SingleChildScrollView(
          child: Text(releaseNotes, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
      actions: [
        Padding(
            padding: REdgeInsets.symmetric(horizontal: 20),
            child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: () async {
                await DUrlLauncherHelper.launchWebsite(downloadUrl, mode: LaunchMode.inAppBrowserView);
              },
              tittleText: Text(AppLocalizations.of(context)!.update),
            ))
      ],
    );
  }
}
