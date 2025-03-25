import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

final List<String> supportedEncodingTypes = [
  'Code128',
  'UPC-A',
  'EAN-8',
  'EAN-13',
  'Code93',
  'Code39',
  'CodeBar',
];

// ignore: must_be_immutable
class BarcodeContainer extends StatefulWidget {
  final String barcodeData;
  final String? encodingType;
  final double? fontSize;
  int? brIndex;

  BarcodeContainer({
    super.key,
    required this.barcodeData,
    this.encodingType,
    this.fontSize,
    this.brIndex,
  });

  @override
  State<BarcodeContainer> createState() => _BarcodeContainerState();
}

class _BarcodeContainerState extends State<BarcodeContainer> {
  double minWidthBarcode4Chars = 100.0;
  double maxWidthFor28Chars = 330.0;
  double minBarcodeHeight = 50.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              border: barcodeBorderWidget
                  ? Border.all(
                      color: selectedBarCodeIndex == widget.brIndex
                          ? Colors.blue
                          : Colors.transparent,
                      width: 2.0)
                  : null),
          child: !isSupportedType
              ? UnsupportedBarcode(
                  barcodeWidth: updateBarcodeWidth[widget.brIndex ?? 0],
                  barcodeHeight: updateBarcodeHeight[widget.brIndex ?? 0],
                  barcodeData: barcodeData,
                )
              : Column(
                  children: [
                    BarcodeWidget(
                      barcode: getBarcode(widget.encodingType!),
                      data: widget.barcodeData,
                      drawText: false,
                      color: Colors.black,
                      width: updateBarcodeWidth[widget.brIndex ?? 0],
                      height: updateBarcodeHeight[widget.brIndex ?? 0],
                    ),
                    const SizedBox(height: 5),
                    if (showBarData)
                      Text(
                        widget.barcodeData,
                        style: TextStyle(
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.brIndex);
            },
            child: Visibility(
              visible: selectedBarCodeIndex == widget.brIndex
                  ? barcodeBorderWidget
                  : false,
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset('assets/icons/zoom_icon.png'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  _handleResizeGesture(DragUpdateDetails details, int? brIndex) {
    if (selectedBarCodeIndex == brIndex) {
      setState(() {
        final newWidth =
            updateBarcodeWidth[selectedBarCodeIndex] + details.delta.dx;

        // Ensure that the new width is greater than or equal to the minimum barcode width
        if (newWidth >= calculatedWidth[selectedBarCodeIndex]) {
          updateBarcodeWidth[selectedBarCodeIndex] = newWidth;
        }

        final newHeight =
            updateBarcodeHeight[selectedBarCodeIndex] + details.delta.dy;

        // Ensure that the new height is greater than or equal to the minimum barcode height
        if (newHeight >= minBarcodeHeight) {
          updateBarcodeHeight[selectedBarCodeIndex] = newHeight;
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant BarcodeContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.barcodeData != oldWidget.barcodeData) {
      _updateBarcodeWidthBasedOnData();
    }
  }

  void _updateBarcodeWidthBasedOnData() {
    // Calculate width based on the length of barcode data
    int dataLength = widget.barcodeData.length;
    double widthPerCharacter =
        (maxWidthFor28Chars - minWidthBarcode4Chars) / (28 - 4);

    // Calculate the width needed for the current barcode data
    calculatedWidth[selectedBarCodeIndex] =
        minWidthBarcode4Chars + ((dataLength - 4) * widthPerCharacter);

    // Make sure the width does not exceed the maximum for 20 characters
    calculatedWidth[selectedBarCodeIndex] =
        calculatedWidth[selectedBarCodeIndex] > maxWidthFor28Chars
            ? maxWidthFor28Chars
            : calculatedWidth[selectedBarCodeIndex];

    // Update the width if it's greater than the minimum width required
    if (calculatedWidth[selectedBarCodeIndex] > minWidthBarcode4Chars) {
      setState(() {
        updateBarcodeWidth[widget.brIndex ?? 0] =
            calculatedWidth[selectedBarCodeIndex];
      });
    }
  }
}

final codeBarRegex = RegExp(r'^[0-9]+$');

final code39Regex = RegExp(r'^[0-9A-Za-z \-\.$/+%*]+$');

Barcode getBarcode(String encodingType) {
  switch (encodingType) {
    case 'Code128':
      isSupportedType = true;
      return Barcode.code128();
    case 'UPC-A':
      if (barcodeData.length == 12) {
        isSupportedType = true;
        return Barcode.upcA();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    case 'EAN-8':
      if (barcodeData.length == 8) {
        isSupportedType = true;
        return Barcode.ean8();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    case 'EAN-13':
      if (barcodeData.length == 13) {
        isSupportedType = true;
        return Barcode.ean13();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    case 'Code93':
      if (code39Regex.hasMatch(barcodeData)) {
        isSupportedType = true;
        return Barcode.code93();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    case 'Code39':
      if (code39Regex.hasMatch(barcodeData)) {
        isSupportedType = true;
        return Barcode.code39();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    case 'CodeBar':
      if (codeBarRegex.hasMatch(barcodeData)) {
        isSupportedType = true;
        return Barcode.codabar();
      } else {
        isSupportedType = false;
        return Barcode.code128();
      }
    default:
      isSupportedType = false;
      return Barcode.code128();
  }
}

// ignore: must_be_immutable
class UnsupportedBarcode extends StatelessWidget {
  final double barcodeWidth;
  final double barcodeHeight;
  String barcodeData;

  UnsupportedBarcode({
    super.key,
    required this.barcodeWidth,
    required this.barcodeHeight,
    required this.barcodeData,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BarcodeWidget(
          barcode: Barcode.code128(),
          data: barcodeData,
          drawText: true,
          color: Colors.black,
          width: barcodeWidth,
          height: barcodeHeight,
        ),
        Positioned.fill(
          child: Center(
            child: Container(
              height: 20,
              width: 100,
              color: Colors.white,
              child: Text(
                AppLocalizations.of(context)!.unsupportedType,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class EncodingTypePicker extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String> onConfirm;
  final List<String> supportedTypes;

  const EncodingTypePicker({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.onConfirm,
    required this.supportedTypes,
    required confirmButtonText,
    required cancelButtonText,
  });

  void _showPicker(BuildContext context) {
    Picker(
      adapter: PickerDataAdapter<String>(pickerData: supportedTypes),
      hideHeader: true,
      selecteds: [supportedTypes.indexOf(selectedType)],
      title: Text(AppLocalizations.of(context)!.selectEncodingType),
      onConfirm: (Picker picker, List<int> value) {
        final selectedValue = supportedTypes[value.first];
        onConfirm(selectedValue);
      },
      confirmText: AppLocalizations.of(context)!.confirm,
      cancelText: AppLocalizations.of(context)!.cancel,
    ).showDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 50),
      child: InkWell(
        onTap: () => _showPicker(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Center(child: Text(selectedType)),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
