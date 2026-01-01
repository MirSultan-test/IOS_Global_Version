import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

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
  final bool drawText;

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
    required this.drawText,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(brIndex + textCodeOffsets.length)
        : selectedBarCodeIndex == brIndex && barcodeBorder;

    return RotatedBox(
      quarterTurns: barCodesContainerRotations[brIndex].toInt(),
      child: Stack(
        children: [
          BarcodeWidget(
            margin: const EdgeInsets.all(5),
            padding: const EdgeInsets.all(5),
            decoration:
                BoxDecoration(border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2)),
            barcode: context.barcodeProvider.getBarcode(encodingType!),
            data: barcodeData,
            style: TextStyle(
              color: Colors.black,
              fontWeight: barIsBold ? FontWeight.bold : FontWeight.normal,
              fontStyle: barIsItalic ? FontStyle.italic : FontStyle.normal,
              decoration: barIsUnderline ? TextDecoration.underline : null,
              fontSize: barTextFontSize,
            ),
            drawText: drawText,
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
                if (isBarcodeLock[brIndex]) return;
                context.barcodeProvider.handleResizeGesture(details, brIndex);
              },
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Visibility(
                  visible: !isMultiSelectEnabled && (selectedBarCodeIndex == brIndex && barcodeBorder),
                  child: isBarcodeLock[brIndex]
                      ? SvgPicture.asset(DIcons.lockWidget, width: 20, height: 20)
                      : Image.asset(DImages.widgetZoomIcon, width: 24, height: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget barcodeErrorBuilder(BuildContext context, String error) {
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
