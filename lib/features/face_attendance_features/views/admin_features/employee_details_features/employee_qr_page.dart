import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../utility/constants/colors.dart';

class EmployeeQrPage extends StatefulWidget {
  String empId;
  bool show;
  String? data;

  EmployeeQrPage(
      {required this.empId, required this.show, this.data, super.key});

  @override
  State<EmployeeQrPage> createState() => _EmployeeQrPageState();
}

class _EmployeeQrPageState extends State<EmployeeQrPage> {
  GlobalKey _qrKey = GlobalKey();

  // Function to generate QR code from string, save to directory and share
  Future<void> generateAndShareQRCode(
      BuildContext context, String qrData) async {
    try {
      // Add a small delay to ensure the widget is fully rendered
      await Future.delayed(Duration(milliseconds: 20));

      // Capture the QR code from the widget
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception("Failed to generate QR code image");
      }

      final pngBytes = byteData.buffer.asUint8List();

      // Save the QR code to file
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/qrcode_${widget.empId}.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      print('file write complete');
      final box = context.findRenderObject() as RenderBox?;

      // Share the file using ShareParams and SharePlus.instance
      final params = ShareParams(
        text: 'QR Code for: $qrData',
        subject: 'Shared QR Code',
        files: [XFile(file.path)],
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,

      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        print('QR code successfully shared');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('Share dialog was dismissed');
      }
    } catch (e) {
      print('Error sharing QR code: $e');
      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
    }
  }

  Future<void> _saveLocalImage() async {
    // Request storage permission if on Android
    if (await Permission.storage.request().isGranted) {
      try {
        // Add a small delay to ensure the widget is fully rendered
        await Future.delayed(Duration(milliseconds: 20));

        RenderRepaintBoundary boundary =
            _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

        // Increase the pixel ratio for better quality
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);

        // Make sure we're using PNG format for transparency support
        ByteData? byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);

        if (byteData != null) {
          final result = await ImageGallerySaverPlus.saveImage(
            byteData.buffer.asUint8List(),
            quality: 100,
            name: "qr_${widget.empId}",
          );

          DSnackBar.successSnackBar(
              title: '${AppLocalizations.of(context)!.saveToGallery}');
        }
      } catch (e) {
        print('Error saving image: $e');
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
      } finally {
        Navigator.pop(context);
      }
    } else {
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.permissionDenied}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          actions: [
            IconButton(
              icon: Icon(Icons.close, color: DColors.warning, size: 25.h),
              onPressed: () {
                Navigator.pop(context); // or your custom logic
              },
            ),
            SizedBox(
              width: 10.w,
            ),
          ],
        ),
        body: Column(
          spacing: 60,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                "${AppLocalizations.of(context)!.successfullyAddedANewEmployeeAddedQrCodeGenerated}.",
                style: TextStyle(fontSize: 16.sp),
                textAlign: TextAlign.center,
              ),
            ),
            // SvgPicture.asset(
            //   "assets/icons/employee_profile/qr-code.svg",
            //   height: 194.sp,
            //   width: 194.sp,
            // ),
            // In build method, modify the QR code section:
            Container(
              color: Colors.white, // Ensure white background
              padding: EdgeInsets.all(10.sp),
              child: RepaintBoundary(
                key: _qrKey,
                child: QrImageView(
                  data: widget.data ?? "${AppLocalizations.of(context)!.testing}..",
                  version: QrVersions.auto,
                  size: 200.sp,
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.all(10),
                ),
              ),
            ),

            Text(
              "${AppLocalizations.of(context)!.shareThisQrCodeWithNewEmployee}",
              style: TextStyle(fontSize: 16.sp),
            ),
            Spacer(),
            if (widget.show)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: CancelButton(
                        height: 45,
                        tittle: "${AppLocalizations.of(context)!.save}",
                        onPressed: _saveLocalImage,
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: PrimaryButton(
                          height: 45,
                          onPressed: () async {
                            await generateAndShareQRCode(context, widget.data!);
                          },
                          tittleText: Text("${AppLocalizations.of(context)!.share}")),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
