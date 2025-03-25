import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:com.grozziie.printer/created_label_widgets/TextEditingContainer.dart';
import 'package:com.grozziie.printer/created_label_widgets/barcode_editing_container.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/thermal_printer/created_level_main.dart';
import 'package:com.grozziie.printer/created_label_widgets/qrcode_editing_container.dart';

//TextEditingController globalController = TextEditingController();
FocusNode globalFocusNode = FocusNode();
String barcodeScanRes = '';
bool showTextResult = false;
bool showBarcode = false;
bool showQRCode = false;
Widget? resultWidget;

class ScannerContainer extends StatefulWidget {
  int scanIndex;

  ScannerContainer({super.key, required this.scanIndex});

  @override
  ScannerContainerState createState() => ScannerContainerState();
}

class ScannerContainerState extends State<ScannerContainer> {
  double scanContainerWidth = 100.0;
  double scanContainerHeight = 100.0;

  // Minimum height & width for the barcode
  double minScanContainerWidth = 50.0;
  double minScanContainerHeight = 50.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextEditingContainer(
            labelText: barcodeScanRes,
            isBold: isBold,
            isItalic: isItalic,
            isUnderline: isUnderline,
            textAlignment: textAlignment,
            textFontSize: textFontSize),
        BarcodeContainer(
          barcodeData: barcodeScanRes,
        ),
        QrcodeContainer(
          qrcodeData: barcodeScanRes,
        )
      ],
    );
  }

  Widget buildResultWidget() {
    String trimmedScanRes = barcodeScanRes.length > 20 ? barcodeScanRes.substring(0, 20) : barcodeScanRes;
    if (showBarcode) {
      return Container(
        height: scanContainerHeight,
        width: scanContainerWidth,
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: Colors.blue, width: 2),
        ),
        child: BarcodeWidget(
          barcode: Barcode.code128(),
          data: trimmedScanRes, // Use the trimmedScanRes here
          width: scanContainerHeight,
          height: scanContainerHeight,
          style: bodySmall,
        ),
      );
    } else if (showQRCode) {
      return Container(
        height: scanContainerHeight,
        width: scanContainerHeight,
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: Colors.blue, width: 2),
        ),
        child: BarcodeWidget(
          barcode: Barcode.qrCode(),
          data: barcodeScanRes,
          width: scanContainerHeight,
          height: scanContainerHeight,
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        height: 150,
        width: 250,
        child: SingleChildScrollView(
          child: Center(
            child: Text(
              barcodeScanRes,
              style: bodySmall,
            ),
          ),
        ),
      );
    }
  }
}
