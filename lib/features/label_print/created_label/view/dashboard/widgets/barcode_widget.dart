import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';

class BarcodeWidgetClass extends StatelessWidget {
  final String barcodeData;
  final String? encodingType;
  final double barcodeWidth;
  final double barcodeHeight;
  final int brIndex;
  final double barTextFontSize;
  final bool barIsBold;
  final bool barIsItalic;
  final bool barIsUnderline;

  const BarcodeWidgetClass({
    super.key,
    required this.barcodeData,
    required this.encodingType,
    required this.brIndex,
    required this.barcodeWidth,
    required this.barcodeHeight,
    required this.barTextFontSize,
    required this.barIsBold,
    required this.barIsItalic,
    required this.barIsUnderline,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(brIndex + textCodeOffsets.length)
        : selectedBarCodeIndex == brIndex && barcodeBorder;

    return Stack(
      children: [
        BarcodeWidget(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 3)),
          barcode: context.barcodeProvider.getBarcode(encodingType!),
          data: barcodeData,
          style: TextStyle(
            color: Colors.black,
            fontWeight: barIsBold ? FontWeight.bold : FontWeight.normal,
            fontStyle: barIsItalic ? FontStyle.italic : FontStyle.normal,
            decoration: barIsUnderline ? TextDecoration.underline : null,
            fontSize: barTextFontSize,
          ),
          drawText: context.barcodeProvider.drawText,
          color: Colors.black,
          width: barcodeWidth,
          height: barcodeHeight,
          errorBuilder: barcodeErrorBuilder,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              context.barcodeProvider.handleResizeGesture(details, brIndex);
            },
            child: Visibility(
              visible: !isMultiSelectEnabled && (selectedBarCodeIndex == brIndex && barcodeBorder),
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset(DImages.widgetZoomIcon),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget barcodeErrorBuilder(BuildContext context, String error) {
    // SchedulerBinding.instance.addPostFrameCallback((_) {
    //   DSnackBar.errorSnackBar(title: 'Format Exception', message: error);
    // });

    return Stack(
      children: [
        BarcodeWidget(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(5),
          barcode: Barcode.code128(),
          data: barcodeData,
          drawText: true,
          color: Colors.black,
          width: barcodeWidth,
          height: barcodeHeight,
        ),
        Center(
          child: Text("unsupportedBarcodeType", style: Theme.of(context).textTheme.bodyLarge!.apply(color: Colors.red)),
        ),
      ],
    );
  }
}
