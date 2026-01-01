import 'package:flutter/material.dart';

class TextEditingState {
  final List<String> textCodes;
  final List<Offset> textCodeOffsets;
  final List<TextEditingController> textControllers;
  final List<double> textContainerRotations;
  final List<bool> updateTextBold;
  final List<bool> updateTextItalic;
  final List<bool> updateTextUnderline;
  final List<TextAlign> updateTextAlignment;
  final List<double> updateTextFontSize;
  final List<double> updateTextWidthSize;
  final List<double> updateTextHeightSize;
  final List<String> textSelectedFontFamily;
  final List<bool> isTextLock;

  // serial number
  final List<String> prefixNumber;
  final List<String> suffixNumber;
  final List<int> incrementNumber;
  final List<int> endPageNumber;
  final List<String> checkTextIdentifyWidget;
  final bool showTextEditingWidget;
  final bool showTextEditingContainerFlag;
  final int selectedTextIndex;
  bool showDateContainerFlag;
  bool showSerialContainerFlag;

  TextEditingState({
    required this.textCodes,
    required this.textCodeOffsets,
    required this.textControllers,
    required this.textContainerRotations,
    required this.updateTextBold,
    required this.updateTextItalic,
    required this.updateTextUnderline,
    required this.updateTextAlignment,
    required this.updateTextFontSize,
    required this.updateTextWidthSize,
    required this.updateTextHeightSize,
    required this.textSelectedFontFamily,
    required this.checkTextIdentifyWidget,
    required this.isTextLock,

    // serial number
    required this.prefixNumber,
    required this.suffixNumber,
    required this.incrementNumber,
    required this.endPageNumber,
    required this.showTextEditingWidget,
    required this.showTextEditingContainerFlag,
    required this.selectedTextIndex,
    required this.showDateContainerFlag,
    required this.showSerialContainerFlag,
  });

  factory TextEditingState.empty() {
    return TextEditingState(
      textCodes: [],
      textCodeOffsets: [],
      textControllers: [],
      textContainerRotations: [],
      updateTextBold: [],
      updateTextItalic: [],
      updateTextUnderline: [],
      updateTextAlignment: [],
      updateTextFontSize: [],
      updateTextWidthSize: [],
      updateTextHeightSize: [],
      textSelectedFontFamily: [],
      checkTextIdentifyWidget: [],
      isTextLock: [],
      // serial number
      prefixNumber: [],
      suffixNumber: [],
      incrementNumber: [],
      endPageNumber: [],
      showTextEditingWidget: false,
      showTextEditingContainerFlag: false,
      selectedTextIndex: -1,
      showDateContainerFlag: false,
      showSerialContainerFlag: false,
    );
  }

  TextEditingState copyWith({
    List<String>? textCodes,
    List<Offset>? textCodeOffsets,
    List<TextEditingController>? textControllers,
    List<double>? textContainerRotations,
    List<bool>? updateTextBold,
    List<bool>? updateTextItalic,
    List<bool>? updateTextUnderline,
    List<bool>? updateTextStrikeThrough,
    List<TextAlign>? updateTextAlignment,
    List<bool>? alignLeft,
    List<bool>? alignCenter,
    List<bool>? alignRight,
    List<bool>? alignStraight,
    List<double>? updateTextFontSize,
    List<double>? updateTextWidthSize,
    List<double>? updateTextHeightSize,
    List<String>? textSelectedFontFamily,
    List<String>? checkTextIdentifyWidget,
    List<bool>? isTextLock,

    // serial number
    List<String>? prefixNumber,
    List<String>? suffixNumber,
    List<int>? incrementNumber,
    List<int>? endPageNumber,
    bool? showTextEditingWidget,
    bool? showTextEditingContainerFlag,
    int? selectedTextIndex,
    bool? showDateContainerFlag,
    bool? showSerialContainerFlag,

    List<int>? selectedWidgetIndices,
  }) {
    return TextEditingState(
      textCodes: textCodes ?? List.from(this.textCodes),
      textCodeOffsets: textCodeOffsets ?? List.from(this.textCodeOffsets),
      textControllers: textControllers ?? List.from(this.textControllers),
      textContainerRotations: textContainerRotations ?? List.from(this.textContainerRotations),
      updateTextBold: updateTextBold ?? List.from(this.updateTextBold),
      updateTextItalic: updateTextItalic ?? List.from(this.updateTextItalic),
      updateTextUnderline: updateTextUnderline ?? List.from(this.updateTextUnderline),
      updateTextAlignment: updateTextAlignment ?? List.from(this.updateTextAlignment),
      updateTextFontSize: updateTextFontSize ?? List.from(this.updateTextFontSize),
      updateTextWidthSize: updateTextWidthSize ?? List.from(this.updateTextWidthSize),
      updateTextHeightSize: updateTextHeightSize ?? List.from(this.updateTextHeightSize),
      textSelectedFontFamily: textSelectedFontFamily ?? List.from(this.textSelectedFontFamily),
      checkTextIdentifyWidget: checkTextIdentifyWidget ?? List.from(this.checkTextIdentifyWidget),
      isTextLock: isTextLock ?? List.from(this.isTextLock),
      // serial number
      prefixNumber: prefixNumber ?? List.from(this.prefixNumber),
      suffixNumber: suffixNumber ?? List.from(this.suffixNumber),
      incrementNumber: incrementNumber ?? List.from(this.incrementNumber),
      endPageNumber: endPageNumber ?? List.from(this.endPageNumber),
      showTextEditingWidget: showTextEditingWidget ?? this.showTextEditingWidget,
      showTextEditingContainerFlag: showTextEditingContainerFlag ?? this.showTextEditingContainerFlag,
      selectedTextIndex: selectedTextIndex ?? this.selectedTextIndex,
      showDateContainerFlag: showDateContainerFlag ?? this.showDateContainerFlag,
      showSerialContainerFlag: showSerialContainerFlag ?? this.showSerialContainerFlag,
    );
  }
}
