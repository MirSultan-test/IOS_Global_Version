import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/att_bt_main.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_dashboard_screen.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/thermal_printer/dashboard_screen.dart';
import 'package:com.grozziie.printer/ui/widget/heading_column.dart';
import 'package:com.grozziie.printer/ui/widget/option_container.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/shop/model/product_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../attendance_machine/att_main.dart';
import '../attendance_machine/connect_device.dart';
import '../attendance_machine/connect_device_2.dart';
import '../attendance_machine/utils/blu_constant.dart';
import '../default/function_button.dart';
import '../default/toaster.dart';
import '../document_section/dot/ui/dot_image_screen.dart';
import '../document_section/dot/ui/dot_pdf_screen.dart';
import '../document_section/thermal/ui/image_view_screen.dart';
import '../document_section/thermal/ui/pdf_view_screen.dart';
import '../power_bank/connect_device_2_power.dart';
import '../power_bank/connect_device_power.dart';
import '../power_bank/power_main.dart';
import '../shop/product_details.dart';
import '../shop/provider/product_provider.dart';
import '../shop/web_view_screen.dart';
import '../updated_app_version/updated_app_version.dart';
import '../updated_app_version/userbase_send_data.dart';
import '../userDataModel/UserData.dart';
import '../utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as api;
import 'package:dio/dio.dart';
import '../utility/bluetooth_permission/bluetooth_permission.dart';
import '../utility/get_receive_path/get_receive_path.dart';
import '../utility/luncher.dart';
import '../utility/payment/payment_service.dart';
import '../utility/url_lancher.dart';

class BaseScreen extends StatefulWidget {
  static const routeName = '/baseScreen';
  const BaseScreen({super.key});
  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  bool isLoading = false;
  final ScrollController _scrollController = ScrollController();
  final UpdatedAppVersion appVersion = UpdatedAppVersion();
  final userBaseSendData = UserBaseSendData();

  Future<void> getData() async {
    await context.read<ProductProvider>().getEventProduct();
    await context.read<ProductProvider>().getFeatureVideos();
    await context.read<ProductProvider>().getAllProduct();
  }

  @override
  void initState() {
    //get file path to direct open
    GlobalFilePath().getFilePath(context);
    if (isCheckUpdate) appVersion.checkForUpdate(context);
    userBaseSendData.sendUserInformationToServer();
    userBaseSendData.getPrinterName();

    getData();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar(),
      body: SingleChildScrollView(
          controller: _scrollController,
          child: Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              return Padding(
                padding: REdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Slider Image
                    PresentationSliderDot(
                        imageUrls: productProvider.homeSliderImage, sliderImageProductLinks: productProvider.homeSliderLinkImage),
                    SizedBox(height: 12.h),

                    /// Option Section
                    SizedBox(
                      height: 180.h,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // get start option
                              CustomCard(
                                imagePath: 'assets/home/start.png',
                                title: AppLocalizations.of(context)!.getStarted,
                                onTap: () async{
                                  await DUrlLauncherHelper.launchWebsite("https://www.wowomart.com/pages/apps-helps");
                                },
                              ),

                              // thermal option
                              CustomCard(
                                imagePath: 'assets/home/thermal.png',
                                title: AppLocalizations.of(context)!.thermalPrinter,
                                onTap: () {
                                  BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () {
                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20.0),
                                          topRight: Radius.circular(20.0),
                                        ),
                                      ),
                                      builder: (context) {
                                        return HeadingColumn(
                                            headingText: AppLocalizations.of(context)!.thermalPrinter,
                                            child: Row(
                                              children: [
                                                OptionContainer(
                                                    image: const AssetImage('assets/home/document.png'),
                                                    labelText: AppLocalizations.of(context)!.documentPrint,
                                                    onTap: () {
                                                      Navigator.pop(context);
                                                      showCustomDialog(
                                                          context: context,
                                                          onPressed: (allowMultiple) async {
                                                            await pickFile(allowMultiple, 'THERMAL');
                                                          });
                                                    }),
                                                const SizedBox(width: 10),
                                                OptionContainer(
                                                    image: const AssetImage('assets/home/label.png'),
                                                    labelText: AppLocalizations.of(context)!.labelPrint,
                                                    onTap: () {
                                                      Navigator.pushNamed(context, DashboardScreen.routeName);
                                                    }),
                                                const SizedBox(width: 10),
                                              ],
                                            ));
                                      },
                                    );
                                  });
                                },
                              ),

                              // dot option
                              CustomCard(
                                imagePath: 'assets/home/dot.png',
                                title: AppLocalizations.of(context)!.dotPrinter,
                                onTap: () {
                                  BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () {
                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20.0),
                                          topRight: Radius.circular(20.0),
                                        ),
                                      ),
                                      builder: (context) {
                                        return HeadingColumn(
                                          headingText: AppLocalizations.of(context)!.dotPrinter,
                                          child: Row(
                                            children: [
                                              OptionContainer(
                                                  image: const AssetImage('assets/home/document.png'),
                                                  labelText: AppLocalizations.of(context)!.documentPrint,
                                                  onTap: () async {
                                                    Navigator.pop(context);
                                                    showCustomDialog(
                                                        context: context,
                                                        onPressed: (allowMultiple) async {
                                                          await pickFile(allowMultiple, 'DOT');
                                                        });
                                                  }),
                                              const SizedBox(width: 10),
                                              OptionContainer(
                                                  image: const AssetImage('assets/home/label.png'),
                                                  labelText: AppLocalizations.of(context)!.labelPrint,
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) => const DotDashboardScreen(),
                                                      ),
                                                    );
                                                  }),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // video option
                              CustomCard(
                                imagePath: 'assets/home/videos.png',
                                title: AppLocalizations.of(context)!.videos,
                                onTap: () {
                                  Navigator.pushNamed(context, '/videoScreen');
                                },
                              ),

                              CustomCard(
                                imagePath: 'assets/home/attendance.png',
                                title: AppLocalizations.of(context)!.attendanceMachine,
                                onTap: () {
                                  BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () {
                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20.0),
                                          topRight: Radius.circular(20.0),
                                        ),
                                      ),
                                      builder: (context) {
                                        return Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            HeadingColumn(
                                              headingText: AppLocalizations.of(context)!.attendanceMachine,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  OptionContainer(
                                                    image: const AssetImage('assets/icons/attnull.png'),
                                                    labelText: 'M880',
                                                    onTap: () {
                                                      Navigator.pop(context);
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) => const AttMain(),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  const SizedBox(width: 10),
                                                  OptionContainer(
                                                    image: const AssetImage('assets/icons/attblue.png'),
                                                    labelText: 'BT M880',
                                                    onTap: () {
                                                      Navigator.pop(context);
                                                      BluetoothConstants.isConnected
                                                          ? Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (context) => const AttBtMain(),
                                                              ),
                                                            )
                                                          : _showBtM880OptionsDialog(context);
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  });
                                },
                              ),
                              // Power Bank
                              CustomCard(
                                imagePath: 'assets/home/powerBank.png',
                                title: AppLocalizations.of(context)!.powerBank,
                                onTap: () async {
                                  BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                    final prefs = await SharedPreferences.getInstance();
                                    String? savedPassword = prefs.getString('savedPasswordPower');

                                    if (savedPassword == null) {
                                      showModalBottomSheet(
                                        context: context,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(20.0),
                                            topRight: Radius.circular(20.0),
                                          ),
                                        ),
                                        builder: (context) {
                                          return Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              HeadingColumn(
                                                headingText: AppLocalizations.of(context)!.powerBank,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    const SizedBox(width: 10),
                                                    OptionContainer(
                                                      image: const AssetImage('assets/home/powerBank.png'),
                                                      labelText: AppLocalizations.of(context)!.bTPowerBank,
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                        _showBtPowerBankOptionsDialog(context);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PowerMain(),
                                        ),
                                      );
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),

                    /// Recommended product
                    Column(
                      children: [
                        // Product Tittle
                        SizedBox(
                          height: 30.w,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.recommendedProduct,
                                style: TextStyle(
                                    fontSize: 18.sp, fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: Colors.black87),
                              ),
                              Lottie.asset('assets/animation/down.json')
                            ],
                          ),
                        ),
                        SizedBox(height: 4.h),

                        // product card
                        SizedBox(
                          width: double.infinity,
                          child: ListView(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: recommendProduct(context),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              );
            },
          )),
    );
  }

  List<GestureDetector> recommendProduct(BuildContext context) {
    List<GestureDetector> allProduct = [];
    final products = context.read<ProductProvider>().eventProductSliderLinkImage;
    for (ProductModel product in products) {
      allProduct.add(GestureDetector(
        onTap: () {
          if (product.mark == 0) {
            Navigator.pushNamed(
              context,
              ProductDetails.routeName,
              arguments: product,
            );
          } else if (product.mark == 1) {
            print("call");
            final url = product.link?.toString() ?? '';
            Navigator.push(context, MaterialPageRoute(builder: (context) => DWebViewPageShopify(url: url)));
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xffFFFFFF),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                height: 88.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // image section
                    SizedBox(height: 88.h, child: Image.network(product.productImg!)),
                    SizedBox(width: 12.w),

                    // description section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(height: 4.h),
                          Text(
                            '${AppLocalizations.of(context)!.model} : ${product.modelNumber!}',
                            style: TextStyle(
                              color: const Color(0xff000000).withOpacity(0.7),
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            product.productDescription!,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                //'${AppLocalizations.of(context)!.currency}${product.productPrice}',
                                '${product.productPrice}',
                                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                              ),
                              Text(
                                '${product.productOriginalPrice}',
                                //'${AppLocalizations.of(context)!.currency}',
                                style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ));
    }
    return allProduct;
  }

  void _showBtM880OptionsDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                AppLocalizations.of(context)!.scanMood,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              content: SizedBox(
                height: MediaQuery.of(context).size.height * 0.22,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ConnectDevice2(), // Manual Scan
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Image.asset(
                                      'assets/home/scan.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.qrCode,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color: Theme.of(context).primaryColor,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ConnectDevice(), // Manual Scan
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Image.asset(
                                      'assets/home/input.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.search,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        overflow: TextOverflow.ellipsis,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// payment Section
  Future<void> showCustomDialog({required BuildContext context, required Function(bool allowMultiple) onPressed}) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
              child: Text(AppLocalizations.of(context)!.selectPDF,
                  style: bodyMedium.copyWith(fontSize: 18.sp, color: primaryBlue, fontWeight: FontWeight.normal))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ReusableButton(
                width: 200.w,
                height: 35.h,
                buttonColor: primaryBlue,
                textModify:
                    Text(AppLocalizations.of(context)!.singleDocument, style: TextStyle(fontFamily: pBold, fontSize: 15.sp)),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  onPressed(false);
                },
              ),
              SizedBox(height: 10.h),
              ReusableButton(
                width: 200.w,
                height: 35.h,
                buttonColor: primaryBlue,
                textModify: Text('Multiple Document', style: TextStyle(fontFamily: pBold, fontSize: 15.sp)),
                onPressed: () async {
                  final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'pdfPayment/1');
                  if (result['allowMarkPdf'] == 1){
                    bool isValid =
                    await PaymentService.instance.isPaymentValid(endPoint: "/paymentInfo/", userEmail: UserData.userEmail);

                    if (isValid) {
                      if (mounted) Navigator.pop(dialogContext);
                      onPressed(true);
                    } else {
                      var connectivityResult = await Connectivity().checkConnectivity();
                      if (connectivityResult == ConnectivityResult.none) {
                        Toaster.error('please connect the internet');
                      } else {
                        if (mounted) {
                          await PaymentService.instance
                              .showPaymentDialog(context: dialogContext, pdfAmount: result['pdfAmount']!, userEmail: UserData.userEmail);
                        }
                      }
                    }
                  } else{
                    if (mounted) Navigator.pop(dialogContext);
                    onPressed(true);
                  }


                },
              ),
              SizedBox(height: 10.h),
              SizedBox(
                width: 200.w,
                height: 35.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Colors.white),
                    foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
                    elevation: MaterialStateProperty.all<double>(0),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.cancel,
                    style: TextStyle(fontFamily: pBold, fontSize: 15.sp),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> pickFile(bool allowMultiple, String selectPrinterType) async {
    try {
      int fileIndex = 1;
      List<String> imagePaths = [];
      List<String> pdfPaths = [];
      List<String> allowedExtensions = ['pdf', 'xlsx', 'xls', 'docx', 'png', 'jpg', 'jpeg'];

      // Allow user to pick multiple files
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );

      if (result != null) {
        imagePaths.clear();
        pdfPaths.clear();

        for (var file in result.files) {
          String? filePath = file.path;
          if (filePath == null) continue;

          String extension = filePath.split('.').last.toLowerCase();

          if (['doc', 'docx', 'xlsx', 'xls'].contains(extension)) {
            try {
              String convertedPdfPath = await convertDocxToPdf(filePath, fileIndex);
              pdfPaths.add(convertedPdfPath);
              fileIndex++;
            } catch (e) {
              debugPrint('Failed to convert $filePath to PDF: $e');
            }
          } else if (['png', 'jpg', 'jpeg'].contains(extension)) {
            imagePaths.add(filePath);
          } else if (extension == 'pdf') {
            pdfPaths.add(filePath);
          }
        }

        // Navigate to the appropriate screen
        if (selectPrinterType == 'THERMAL') {
          if (imagePaths.isNotEmpty) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ThermalImageViewScreen(imagePaths: imagePaths),
                ),
              );
            }
          } else if (pdfPaths.isNotEmpty) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ThermalPdfScreen(pdfPaths: pdfPaths),
                ),
              );
            }
          } else {
            debugPrint('No valid files selected.');
          }
        } else if (selectPrinterType == 'DOT') {
          if (imagePaths.isNotEmpty) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DotImageScreen(imagePaths: imagePaths),
                ),
              );
            }
          } else if (pdfPaths.isNotEmpty) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DotPdfScreen(pdfPaths: pdfPaths),
                ),
              );
            }
          } else {
            debugPrint('No valid files selected.');
          }
        }
      } else {
        debugPrint('User canceled the file selection.');
      }
    } catch (e) {
      debugPrint('Error occurred while picking the files: $e');
    }
  }

  Future<String> convertDocxToPdf(String docxFilePath, int fileIndex) async {
    try {
      isLoading = true;
      setState(() {});

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Dialog(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 20),
                  Text("Converting..."),
                ],
              ),
            ),
          );
        },
      );

      var uri = Uri.parse("https://grozziieget.zjweiting.com:3091/ToPDF-API-dev/pdf/upload");
      var request = http.MultipartRequest('POST', uri);

      File file = File(docxFilePath);
      request.files.add(
        http.MultipartFile(
          'file',
          file.readAsBytes().asStream(),
          file.lengthSync(),
          filename: api.basename(file.path),
        ),
      );

      var response = await request.send();
      if (response.statusCode == 200) {
        debugPrint("Uploaded successfully");
        final responseBody = await response.stream.transform(utf8.decoder).join();
        Map<String, dynamic> result = jsonDecode(responseBody);

        if (result.containsKey('link: ') && result['link: '] != null) {
          String fileUrl = result['link: '];

          Dio dio = Dio();
          var dir = await getApplicationDocumentsDirectory();

          // Create a unique file name using the fileIndex
          String localPath = "${dir.path}/convertedFile_$fileIndex.pdf";

          await dio.download(fileUrl, localPath, onReceiveProgress: (rec, total) {
            debugPrint("Rec: $rec , Total: $total");
          });

          return localPath;
        } else {
          throw Exception("The link key does not exist or is null");
        }
      } else {
        throw Exception("Upload failed - Server error");
      }
    } catch (e) {
      debugPrint('Error occurred while converting DOCX to PDF: $e');
      rethrow;
    } finally {
      setState(() {
        isLoading = false;
        Navigator.pop(context);
      });
    }
  }

  void _showBtPowerBankOptionsDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                AppLocalizations.of(context)!.scanMood,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              content: SizedBox(
                height: MediaQuery.of(context).size.height * 0.22,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ConnectDevice2Power(), // Manual Scan
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Image.asset(
                                      'assets/home/scan.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.qrCode,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color: Theme.of(context).primaryColor,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ConnectDevicePower(), // Manual Scan
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Image.asset(
                                      'assets/home/input.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.search,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        overflow: TextOverflow.ellipsis,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
