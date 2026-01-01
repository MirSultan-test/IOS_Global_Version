import 'package:flutter/material.dart';

class BarcodeState {
  final List<String> barCodes;
  final List<Offset> barCodeOffsets;
  final List<double> barCodesContainerRotations;
  final List<double> updateBarcodeWidth;
  final List<double> updateBarcodeHeight;
  final List<String> barEncodingType;
  final List<int> selectBarcodeTypeIndex;
  final List<bool> barTextBold;
  final List<bool> barTextItalic;
  final List<bool> barTextUnderline;
  final List<double> barTextFontSize;
  final List<TextEditingController> barcodeControllers;
  final List<bool> isBarcodeLock;
  final List<bool> drawText;

  // Serial Number
  final bool isCheckedBarSerialNumber;
  final List<String> prefixNumber;
  final List<String> suffixNumber;
  final List<int> incrementNumber;
  final List<int> endPageNumber;
  final List<TextEditingController> prefixController;
  final List<TextEditingController> suffixController;
  final List<TextEditingController> incrementController;
  final List<TextEditingController> endPageController;
  final int selectedBarcodeIndex;
  final bool showBarcodeWidget;
  final bool showBarcodeContainerFlag;

  BarcodeState({
    required this.barCodes,
    required this.barCodeOffsets,
    required this.barCodesContainerRotations,
    required this.updateBarcodeWidth,
    required this.updateBarcodeHeight,
    required this.barEncodingType,
    required this.selectBarcodeTypeIndex,
    required this.barTextBold,
    required this.barTextItalic,
    required this.barTextUnderline,
    required this.barcodeControllers,
    required this.barTextFontSize,
    required this.isBarcodeLock,
    required this.drawText,

    // Serial Number
    required this.isCheckedBarSerialNumber,
    required this.prefixNumber,
    required this.suffixNumber,
    required this.incrementNumber,
    required this.endPageNumber,
    required this.prefixController,
    required this.suffixController,
    required this.incrementController,
    required this.endPageController,
    required this.selectedBarcodeIndex,
    required this.showBarcodeWidget,
    required this.showBarcodeContainerFlag,
  });

  factory BarcodeState.empty() {
    return BarcodeState(
      barCodes: [],
      barCodeOffsets: [],
      barcodeControllers: [],
      barCodesContainerRotations: [],
      updateBarcodeWidth: [],
      updateBarcodeHeight: [],
      barEncodingType: [],
      selectBarcodeTypeIndex: [],
      barTextBold: [],
      barTextItalic: [],
      barTextUnderline: [],
      barTextFontSize: [],
      isBarcodeLock: [],
      drawText: [],

      // Serial Number
      prefixNumber: [],
      suffixNumber: [],
      incrementNumber: [],
      endPageNumber: [],
      prefixController: [],
      suffixController: [],
      incrementController: [],
      endPageController: [],
      selectedBarcodeIndex: -1,
      showBarcodeWidget: false,
      showBarcodeContainerFlag: false,
      isCheckedBarSerialNumber: false,
    );
  }

  BarcodeState copyWith({
    List<String>? barCodes,
    List<Offset>? barCodeOffsets,
    List<double>? barCodesContainerRotations,
    List<double>? updateBarcodeWidth,
    List<double>? updateBarcodeHeight,
    List<String>? barEncodingType,
    List<int>? selectBarcodeTypeIndex,
    List<bool>? barTextBold,
    List<bool>? barTextItalic,
    List<bool>? barTextUnderline,
    List<bool>? barTextStrikeThrough,
    List<double>? barTextFontSize,
    List<TextEditingController>? barcodeControllers,
    List<bool>? isBarcodeLock,
    List<bool>? drawText,

    // Serial Number
    List<String>? prefixNumber,
    List<String>? suffixNumber,
    List<int>? incrementNumber,
    List<int>? endPageNumber,
    List<TextEditingController>? prefixController,
    List<TextEditingController>? suffixController,
    List<TextEditingController>? incrementController,
    List<TextEditingController>? endPageController,
    int? selectedBarcodeIndex,
    bool? showBarcodeWidget,
    bool? showBarcodeContainerFlag,
    bool? isCheckedBarSerialNumber,
  }) {
    return BarcodeState(
      barCodes: barCodes ?? List.from(this.barCodes),
      barCodeOffsets: barCodeOffsets ?? List.from(this.barCodeOffsets),
      barCodesContainerRotations: barCodesContainerRotations ?? List.from(this.barCodesContainerRotations),
      updateBarcodeWidth: updateBarcodeWidth ?? List.from(this.updateBarcodeWidth),
      updateBarcodeHeight: updateBarcodeHeight ?? List.from(this.updateBarcodeHeight),
      barEncodingType: barEncodingType ?? List.from(this.barEncodingType),
      selectBarcodeTypeIndex: selectBarcodeTypeIndex ?? List.from(this.selectBarcodeTypeIndex),
      barTextBold: barTextBold ?? List.from(this.barTextBold),
      barTextItalic: barTextItalic ?? List.from(this.barTextItalic),
      barTextUnderline: barTextUnderline ?? List.from(this.barTextUnderline),
      barTextFontSize: barTextFontSize ?? List.from(this.barTextFontSize),
      barcodeControllers: barcodeControllers ?? List.from(this.barcodeControllers),
      isBarcodeLock: isBarcodeLock ?? List.from(this.isBarcodeLock),
      drawText: drawText ?? List.from(this.drawText),

      // Serial Number
      prefixNumber: prefixNumber ?? List.from(this.prefixNumber),
      suffixNumber: suffixNumber ?? List.from(this.suffixNumber),
      incrementNumber: incrementNumber ?? List.from(this.incrementNumber),
      endPageNumber: endPageNumber ?? List.from(this.endPageNumber),
      prefixController: prefixController ?? List.from(this.prefixController),
      suffixController: suffixController ?? List.from(this.suffixController),
      incrementController: incrementController ?? List.from(this.incrementController),
      endPageController: endPageController ?? List.from(this.endPageController),
      selectedBarcodeIndex: selectedBarcodeIndex ?? this.selectedBarcodeIndex,
      showBarcodeWidget: showBarcodeWidget ?? this.showBarcodeWidget,
      showBarcodeContainerFlag: showBarcodeContainerFlag ?? this.showBarcodeContainerFlag,
      isCheckedBarSerialNumber: isCheckedBarSerialNumber ?? this.isCheckedBarSerialNumber,
    );
  }
}
