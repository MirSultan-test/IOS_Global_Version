import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../common_function/style/button/cancel_button.dart';
import '../../../provider/admin_navigation_provider.dart';

class AddEmployeeNextPage extends StatefulWidget {
  String empId;

  String? data;

  AddEmployeeNextPage({required this.empId, this.data, super.key});

  @override
  State<AddEmployeeNextPage> createState() => _AddEmployeeNextPageState();
}

class _AddEmployeeNextPageState extends State<AddEmployeeNextPage> {
  GlobalKey _qrKey = GlobalKey();

  // Function to generate QR code from string, save to directory and share
  Future<void> generateAndShareQRCode(
      BuildContext context, String qrData) async {
    // Create a QR painting for conversion to image
    final qrPainter = QrPainter(
      data: qrData,
      version: QrVersions.auto,
      color: Colors.black,
      emptyColor: Colors.white,
      gapless: true,
    );

    // Generate the QR code as an image
    final qrSize = 320.0;
    final imageSize = Size(qrSize, qrSize);
    final imageRecorder = ui.PictureRecorder();
    final canvas = Canvas(imageRecorder);

    // Paint white background and the QR code
    canvas.drawColor(Colors.white, BlendMode.src);
    qrPainter.paint(canvas, imageSize);

    // Convert to image
    final picture = imageRecorder.endRecording();
    final img = await picture.toImage(qrSize.toInt(), qrSize.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception("Failed to generate QR code image");
    }

    final pngBytes = byteData.buffer.asUint8List();

    // Save the QR code to file
    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/qrcode_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(filePath);
    await file.writeAsBytes(pngBytes);

    // Show success message
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('QR code saved to: $filePath')),
    // );

    // Share the file using ShareParams and SharePlus.instance
    try {
      final params = ShareParams(
        text: 'QR Code for: $qrData',
        subject: 'Shared QR Code',
        files: [XFile(file.path)],
      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        print('QR code successfully shared');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('Share dialog was dismissed');
      }
    } catch (e) {
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)?.errorSharingQrCode}');
    }
  }

  void NavigateToEmployeeList() {
    Provider.of<AdminNavigationProvider>(context, listen: false).setIndex(3);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleasePressContinueOrShare);
        return false; // block back
      },
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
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
              RepaintBoundary(
                key: _qrKey,
                child: QrImageView(
                  data: widget.data ?? "${AppLocalizations.of(context)!.testing}..",
                  version: QrVersions.auto,
                  size: 190.sp,
                ),
              ),

              Text(
                AppLocalizations.of(context)!.shareThisQrCodeWithNewEmployee,
                style: TextStyle(fontSize: 16.sp),
              ),
              Spacer(),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: CancelButton(
                        height: 45,
                        tittle: AppLocalizations.of(context)!.contu,
                        onPressed: NavigateToEmployeeList,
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
                          tittleText: Text(AppLocalizations.of(context)!.share)),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 10.h,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
