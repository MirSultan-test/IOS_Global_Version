import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:provider/provider.dart';
import '../default/app_bar.dart';
import '../shop/provider/product_provider.dart';
import '../utility/app_style.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SoftwareDownloadPage extends StatefulWidget {
  static const routeName = '/softwareScreen';

  const SoftwareDownloadPage({super.key});

  @override
  _SoftwareDownloadPageState createState() => _SoftwareDownloadPageState();
}

class _SoftwareDownloadPageState extends State<SoftwareDownloadPage> {
  List<String> images = [
    'thermal_printer_driver_image.png',
    'dot_printer_image.png',
    'bluetooth_thermal_printer.png',
    'label_software_android.png',
    'windows_software.png',
    'label_software_ios.png',
  ];

  List<String> urls = [
    'https://zjweiting.com/nobel/apk/Driver230110.exe',
    'https://zjweiting.com/nobel/apk/Driver230110.exe',
    'https://zjweiting.com/nobel/apk/PDFPrint230131.apk',
    'https://zjweiting.com/nobel/apk/Dlabel%E4%BA%91%E6%A0%87%E7%AD%BE.apk',
    'https://zjweiting.com/nobel/apk/Dlabel_PC.exe'
  ];

  int? selectedDownloadIndex;
  String fileName = "";
  Dio dio = Dio();
  List<bool> isDownloading = List.generate(6, (index) => false);
  List<double> downloadProgress = List.generate(6, (index) => 0.0);
  List<bool> canCancelDownload = List.generate(6, (index) => false);
  List<CancelToken?> cancelTokens = List.generate(6, (index) => null);
  List<bool> showProgressText = List.generate(6, (index) => true);

/*
  Future<String> getFilePath(String url) async {
    Directory? externalDir = await getExternalStorageDirectory();
    fileName = basename(url);
    return '${externalDir?.path}/Download/$fileName';
  }
 */

  Future<String> getFilePath(String url) async {
    Directory? appDocDir = await getApplicationDocumentsDirectory();
    String fileName = basename(url);
    return '${appDocDir?.path}/$fileName';
  }

  Future<void> startDownload(int selectIndex, BuildContext context) async {
    do {
      // Check and request storage permission
      var storageStatus = await Permission.storage.status;
      if (storageStatus.isDenied || storageStatus.isPermanentlyDenied) {
        var requestStatus = await Permission.storage.request();
        if (!requestStatus.isGranted) {
          // If permission is still not granted, continue the loop
          continue;
        }
      }

      setState(() {
        isDownloading[selectIndex] = true;
        downloadProgress[selectIndex] = 0.0;
        showProgressText[selectIndex] = true;
      });

      String url = urls[selectIndex];
      String savePath = await getFilePath(url);

      try {
        CancelToken cancelToken = CancelToken();

        cancelTokens[selectIndex] = cancelToken;

        await dio.download(
          url,
          savePath,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              setState(() {
                downloadProgress[selectIndex] = (received / total);
              });
            }
          },
        );

        if (downloadProgress[selectIndex] == 1.0) {
          setState(() {
            canCancelDownload[selectIndex] = false;
          });

          Toaster.success(AppLocalizations.of(context)!.downloadSuccessful);
        }
      } catch (e) {
        Toaster.error("${AppLocalizations.of(context)!.failedToPick}");
      } finally {
        setState(() {
          isDownloading[selectIndex] = false;
          showProgressText[selectIndex] = false;
        });
      }

      break;
    } while (true);
  }




  Future<void> cancelDownload(int selectIndex) async {
    if (isDownloading[selectIndex]) {
      // Retrieve the cancel token associated with this download
      CancelToken? cancelToken = cancelTokens[selectIndex];

      if (cancelToken != null) {
        cancelToken.cancel();
      }

      setState(() {
        isDownloading[selectIndex] = false;
        downloadProgress[selectIndex] = 0.0;
        showProgressText[selectIndex] = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> texts = [
      AppLocalizations.of(context)!.thermalPrinterDriver,
      '${AppLocalizations.of(context)!.dotPrinter} \n ${AppLocalizations.of(context)!.driver}',
      AppLocalizations.of(context)!.bluetoothThermalPrinter,
      AppLocalizations.of(context)!.labelSoftwareAndroid,
      AppLocalizations.of(context)!.windowsLabelSoftware,
      AppLocalizations.of(context)!.labelSoftwareIos,
    ];
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.softwareDownload, context),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          PresentationSliderDot(
            imageUrls: context.read<ProductProvider>().labelPageSliderImage,
            sliderImageProductLinks:
                context.read<ProductProvider>().labelPageSliderLinkImage,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      if (index == 5) {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WebViewScreen(),
                            ));
                      } else {
                        setState(() {
                          if (selectedDownloadIndex != index && index < 5) {
                            if (selectedDownloadIndex != null &&
                                selectedDownloadIndex! >= 0 &&
                                selectedDownloadIndex! < 6) {
                              if (isDownloading[selectedDownloadIndex ?? 0]) {
                                cancelDownload(selectedDownloadIndex ?? 0);
                                canCancelDownload[selectedDownloadIndex ?? 0] =
                                    false;
                              }
                            }
                            selectedDownloadIndex = index;
                            startDownload(selectedDownloadIndex!, context);
                            canCancelDownload[index] = true;
                          }
                        });
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.6),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/images/${images[index]}',
                                height: 30,
                                width: 50,
                              ),
                              if (isDownloading[index] &&
                                  downloadProgress[index] < 1.0)
                                CircularProgressIndicator(
                                  value: downloadProgress[index],
                                ),
                              SizedBox(height: 5.h),
                              if (selectedDownloadIndex == index &&
                                  showProgressText[index])
                                Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Text(
                                    '${(downloadProgress[index] * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                          Center(
                            child: Text(
                              texts[index],
                              style: TextStyle(fontSize: 12.sp),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          for (int i = 0; i < 5; i++)
            if (isDownloading[i])
              Padding(
                padding: REdgeInsets.only(bottom: 20),
                child: Center(
                    child: Text(
                        '${AppLocalizations.of(context)!.downloadingFile}: $fileName')),
              ),
          for (int i = 0; i < 5; i++)
            if (canCancelDownload[i])
              Padding(
                padding: REdgeInsets.only(bottom: 20),
                child: ReusableButton(
                    text: AppLocalizations.of(context)!.cancel,
                    width: 145.w,
                    height: 35.h,
                    buttonColor: primaryBlue,
                    onPressed: () {
                      cancelDownload(i);
                      canCancelDownload[i] = false;
                    }),
              )
        ],
      ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({Key? key}) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  double _progress = 0;
  late InAppWebViewController inAppWebViewController;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        var isLastPage = await inAppWebViewController.canGoBack();

        if (isLastPage) {
          inAppWebViewController.goBack();
          return false;
        }

        return true;
      },
      child: Scaffold(
        appBar:
            appBar2(AppLocalizations.of(context)!.softwareDownload, context),
        body: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(
                  url: Uri.parse("https://apps.apple.com/cn/app/id1397719437")),
              onWebViewCreated: (InAppWebViewController controller) {
                inAppWebViewController = controller;
              },
              onProgressChanged:
                  (InAppWebViewController controller, int progress) {
                setState(() {
                  _progress = progress / 100;
                });
              },
            ),
            _progress < 1
                ? LinearProgressIndicator(
                    value: _progress,
                  )
                : const SizedBox()
          ],
        ),
      ),
    );
  }
}
