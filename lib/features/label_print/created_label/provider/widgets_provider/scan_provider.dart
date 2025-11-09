import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart' as b;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';

class ScanProvider extends ChangeNotifier {
  bool showText = true;
  bool showBarcode = false;
  bool showQRCode = false;

  Future<void> scanTextBarcodeQrcode(BuildContext context) async {
    /*await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Center(child: Text(AppLocalizations.of(context)!.scanning)),
          content: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) async {
                final List<Barcode> barcodes = capture.barcodes;
                final Barcode? barcode = barcodes.isNotEmpty ? barcodes.first : null;

                if (barcode != null && barcode.rawValue != null) {
                  Navigator.of(context).pop();
                  await showScanDialog(context, barcode.rawValue!);
                }
              },
            ),
          ),
          actions: [CancelButton(height: 44.h)],
        );
      },
    );*/

    final scanResult = await FlutterBarcodeScanner.scanBarcode('#ff6666', 'Cancel', true, ScanMode.QR);
    if (context.mounted) await showScanDialog(context, scanResult);
  }

  Future<void> showScanDialog(BuildContext context, String scanResult) async {
    PrimaryBottomSheet.showBottomSheet(
      context: context,
      bottomTitle: Text(AppLocalizations.of(context)!.scanningResult, style: Theme.of(context).textTheme.titleSmall),
      widget: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 200.w,
                height: 100.h,
                child: Center(
                  child: Stack(
                    children: [
                      if (showText)
                        Text(
                          scanResult,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      if (showBarcode)
                        b.BarcodeWidget(
                            barcode: b.Barcode.code128(), data: scanResult, style: Theme.of(context).textTheme.bodyLarge),
                      if (showQRCode)
                        b.BarcodeWidget(
                            barcode: b.Barcode.qrCode(), data: scanResult, style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DSizes.spaceBtwItems),

              /// select option
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      showText = true;
                      showBarcode = false;
                      showQRCode = false;
                      setState(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.text,
                        style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: showText ? DColors.primary : Colors.grey,
                            fontWeight: showText ? FontWeight.bold : FontWeight.normal)),
                  ),
                  TextButton(
                    onPressed: () {
                      showBarcode = true;
                      showText = false;
                      showQRCode = false;
                      setState(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.barcode,
                        style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: showBarcode ? DColors.primary : Colors.grey,
                            fontWeight: showBarcode ? FontWeight.bold : FontWeight.normal)),
                  ),
                  TextButton(
                    onPressed: () {
                      showQRCode = true;
                      showBarcode = false;
                      showText = false;
                      setState(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.qrCode,
                        style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: showQRCode ? DColors.primary : Colors.grey,
                            fontWeight: showQRCode ? FontWeight.bold : FontWeight.normal)),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.spaceBtwItems),

              /// confirm button
              Row(
                children: [
                  Flexible(flex: 1, child: CancelButton(height: 44.h)),
                  const SizedBox(width: DSizes.spaceBtwItems),
                  Flexible(
                    flex: 1,
                    child: PrimaryButton(
                      height: 44.h,
                      onPressed: () {
                        Navigator.pop(context);
                        if (showBarcode) {
                          context.barcodeProvider.setShowBarcodeWidget(true, scanResult);
                        } else if (showQRCode) {
                          context.qrCodeProvider.setShowQrcodeWidget(true, scanResult);
                        } else {
                          context.textEditingProvider.setTextEditing(true, scanResult);
                        }
                      },
                      tittleText: Text(AppLocalizations.of(context)!.confirm, style: Theme.of(context).textTheme.labelLarge),
                    ),
                  )
                ],
              )
            ],
          );
        },
      ),
    );
  }
}
