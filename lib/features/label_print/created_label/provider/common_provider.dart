import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../common_function/function/font_load.dart';
import '../../../../data_layer/local/model/font_family_model.dart';
import '../../../../utility/constants/global_variable.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class CommonFunctionProvider extends ChangeNotifier {
  bool isBold = false;
  bool isItalic = false;
  bool isUnderline = false;
  bool isStrikeThrough = false;
  double textFontSize = 25.0;

  final Map<String, String> fontTranslations = {
    "JosefinSans_Regular": "JosefinSans",
    "Arimo_Regular": "Arimo",
    "BebasNeue-Regular": "BebasNeue",
    "Comfortaa-Regular": "Comfortaa",
    "DMSans_18pt-Regular": "DMSans",
    "Figtree-Regular": "Figtree",
    "FjallaOne-Regular": "FjallaOne",
    "Inter_18pt-Regular": "Inter",
    "Jost-Regular": "Jost",
    "Lato-Regular": "Lato",
    "Manrope-Regular": "Manrope",
    "Montserrat-Regular": "Montserrat",
    "NotoSans-Regular": "NotoSans",
    "OpenSans-Regular": "OpenSans"
  };

  /// Lock Button
  void lockWidget(bool isEnabled) async {
    isMultiSelectEnabled = isEnabled;
    selectedWidgetIndices.clear();
    await clearAllContainerBorder();
    notifyListeners();
  }

  /// Moving widget function
  void movingWidget(DragUpdateDetails details) {
    final delta = details.delta;
    if (selectedTextIndex != -1 && textBorder == true) {
      textCodeOffsets[selectedTextIndex] = Offset(
        textCodeOffsets[selectedTextIndex].dx + delta.dx,
        textCodeOffsets[selectedTextIndex].dy + delta.dy,
      );
    } else if (selectedBarCodeIndex != -1 && barcodeBorder == true) {
      barCodeOffsets[selectedBarCodeIndex] = Offset(
        barCodeOffsets[selectedBarCodeIndex].dx + delta.dx,
        barCodeOffsets[selectedBarCodeIndex].dy + delta.dy,
      );
    } else if (selectedQRCodeIndex != -1 && qrcodeBorder == true) {
      qrCodeOffsets[selectedQRCodeIndex] = Offset(
        qrCodeOffsets[selectedQRCodeIndex].dx + delta.dx,
        qrCodeOffsets[selectedQRCodeIndex].dy + delta.dy,
      );
    } else if (selectedImageIndex != -1 && imageBorder == true) {
      imageOffsets[selectedImageIndex] = Offset(
        imageOffsets[selectedImageIndex].dx + delta.dx,
        imageOffsets[selectedImageIndex].dy + delta.dy,
      );
    } else if (selectedShapeIndex != -1 && shapeBorder == true) {
      shapeOffsets[selectedShapeIndex] = Offset(
        shapeOffsets[selectedShapeIndex].dx + delta.dx,
        shapeOffsets[selectedShapeIndex].dy + delta.dy,
      );
    } else if (selectedEmojiIndex != -1 && emojiBorder == true) {
      emojiCodeOffsets[selectedEmojiIndex] = Offset(
        emojiCodeOffsets[selectedEmojiIndex].dx + delta.dx,
        emojiCodeOffsets[selectedEmojiIndex].dy + delta.dy,
      );
    } else if (selectedTableIndex != -1 && tableBorder == true) {
      tableOffsets[selectedTableIndex] = Offset(
        tableOffsets[selectedTableIndex].dx + delta.dx,
        tableOffsets[selectedTableIndex].dy + delta.dy,
      );
    } else if (selectedLineCodeIndex != -1 && lineBorder == true) {
      lineOffsets[selectedLineCodeIndex] = Offset(
        lineOffsets[selectedLineCodeIndex].dx + delta.dx,
        lineOffsets[selectedLineCodeIndex].dy + delta.dy,
      );
    }
    notifyListeners();
  }

  /// show widget border and data input container flag
  Future<void> showBorderContainerFlag(String flagToSet, bool value, int index) async {
    switch (flagToSet) {
      case 'text':
        selectedTextIndex = index;
        textBorder = value;
        showTextEditingContainerFlag = value;
        textFocusNodes[index].requestFocus();

        // Border all
        barcodeBorder = false;
        qrcodeBorder = false;
        imageBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showBarcodeContainerFlag = false;
        showQrcodeContainerFlag = false;
        showTableContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'barcode':
        selectedBarCodeIndex = index;
        barcodeBorder = value;
        showBarcodeContainerFlag = value;
        brFocusNodes[index].requestFocus();

        // Border all
        textBorder = false;
        qrcodeBorder = false;
        imageBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showQrcodeContainerFlag = false;
        showTableContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'qrcode':
        selectedQRCodeIndex = index;
        qrcodeBorder = value;
        showQrcodeContainerFlag = value;
        qrFocusNodes[index].requestFocus();

        // Border all
        textBorder = false;
        barcodeBorder = false;
        imageBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'table':
        selectedTableIndex = index;
        tableBorder = value;
        showTableContainerFlag = value;

        // Border all
        textBorder = false;
        barcodeBorder = false;
        imageBorder = false;
        shapeBorder = false;
        qrcodeBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showQrcodeContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'image':
        selectedImageIndex = index;
        imageBorder = value;
        showImageContainerFlag = value;

        // Border all
        textBorder = false;
        barcodeBorder = false;
        qrcodeBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showQrcodeContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'time':
        selectedTextIndex = index;
        showDateContainerFlag = value;
        textBorder = value;

        // Border all
        barcodeBorder = false;
        qrcodeBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showQrcodeContainerFlag = false;
        showImageContainerFlag = false;
        showEmojiContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'emoji':
        selectedEmojiIndex = index;
        emojiBorder = value;
        showEmojiContainerFlag = value;

        // Border all
        barcodeBorder = false;
        qrcodeBorder = false;
        shapeBorder = false;
        tableBorder = false;
        textBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showQrcodeContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showLineContainerFlag = false;
        showShapeContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'serial':
        selectedTextIndex = index;
        textBorder = value;
        showSerialContainerFlag = value;

        barcodeBorder = false;
        qrcodeBorder = false;
        imageBorder = false;
        shapeBorder = false;
        tableBorder = false;
        emojiBorder = false;

        /// Container Widget Flag
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showQrcodeContainerFlag = false;
        showTableContainerFlag = false;
        showImageContainerFlag = false;
        showShapeContainerFlag = false;
        showDateContainerFlag = false;
        tableCellBorderOff();
        break;

      case 'shape':
        selectedShapeIndex = index;
        shapeBorder = value;
        showShapeContainerFlag = value;

        // Border all
        barcodeBorder = false;
        qrcodeBorder = false;
        emojiBorder = false;
        tableBorder = false;
        textBorder = false;
        lineBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showQrcodeContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showLineContainerFlag = false;
        showEmojiContainerFlag = false;
        showSerialContainerFlag = false;
        break;

      case 'line':
        selectedLineCodeIndex = index;
        lineBorder = value;
        showLineContainerFlag = value;

        // Border all
        barcodeBorder = false;
        qrcodeBorder = false;
        emojiBorder = false;
        tableBorder = false;
        textBorder = false;
        shapeBorder = false;
        tableCellBorderOff();

        // container all
        showTextEditingContainerFlag = false;
        showBarcodeContainerFlag = false;
        showTableContainerFlag = false;
        showQrcodeContainerFlag = false;
        showImageContainerFlag = false;
        showDateContainerFlag = false;
        showEmojiContainerFlag = false;
        showSerialContainerFlag = false;
        showShapeContainerFlag = false;
        break;
    }

    notifyListeners();
  }

  /// Widget Border Section
  Future<void> generateBorderOff(String flagToSet, bool value) async {
    isMultiSelectEnabled = false;
    selectedWidgetIndices.clear();
    if (flagToSet == 'text') {
      textBorder = value;
      showTextEditingContainerFlag = value;

      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showBarcodeContainerFlag = false;
      showQrcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'barcode') {
      barcodeBorder = value;
      showBarcodeContainerFlag = value;

      textBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showQrcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'qrcode') {
      qrcodeBorder = value;
      showQrcodeContainerFlag = value;

      textBorder = false;
      barcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'table') {
      tableBorder = value;
      showTableContainerFlag = value;

      textBorder = false;
      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
    } else if (flagToSet == 'image') {
      imageBorder = value;
      showImageContainerFlag = value;

      textBorder = false;
      barcodeBorder = false;
      qrcodeBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showTableContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'time') {
      textBorder = value;
      showDateContainerFlag = value;

      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showQrcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'emoji') {
      emojiBorder = value;

      textBorder = false;
      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      tableCellBorderOff();
    } else if (flagToSet == 'serial') {
      textBorder = value;
      showSerialContainerFlag = value;

      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      shapeBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showQrcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showDateContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'shape') {
      shapeBorder = value;
      showShapeContainerFlag = value;

      textBorder = false;
      barcodeBorder = false;
      qrcodeBorder = false;
      imageBorder = false;
      tableBorder = false;
      emojiBorder = false;

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showSerialContainerFlag = false;
      tableCellBorderOff();
    } else if (flagToSet == 'line') {
      lineBorder = value;
      showLineContainerFlag = value;

      // Border all
      barcodeBorder = false;
      qrcodeBorder = false;
      emojiBorder = false;
      tableBorder = false;
      textBorder = false;
      shapeBorder = false;
      tableCellBorderOff();

      // container all
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showTableContainerFlag = false;
      showQrcodeContainerFlag = false;
      showImageContainerFlag = false;
      showDateContainerFlag = false;
      showEmojiContainerFlag = false;
      showSerialContainerFlag = false;
      showShapeContainerFlag = false;
      showSerialContainerFlag = false;
    }
    notifyListeners();
  }

  /// Table selected border off
  void tableCellBorderOff() {
    for (int j = 0; j < tablesCells.length; j++) {
      for (var cell in tablesCells[j]) {
        cell.isTapped = false;
        cell.isLongPressed = false;
      }
      tablesSelectedCells[j].clear();
    }
  }

  /// Font Change Section
  void changeFontSize({required double fontValue, required List<double> selectListTextFontSize, required int selectIndex}) {
    selectListTextFontSize[selectIndex] = fontValue;
    notifyListeners();
  }

  /// Text Bold section
  void toggleBold({required List<bool> selectListTextBold, required int selectedIndex}) {
    isBold = !isBold;
    if (isBold) {
      selectListTextBold[selectedIndex] = true;
    } else {
      selectListTextBold[selectedIndex] = false;
    }
    notifyListeners();
  }

  /// Text Italic Section
  void toggleItalic({required List<bool> selectListTextItalic, required int selectedIndex}) {
    isItalic = !isItalic;
    if (isItalic) {
      selectListTextItalic[selectedIndex] = true;
    } else {
      selectListTextItalic[selectedIndex] = false;
    }
    notifyListeners();
  }

  /// Text Underline Section
  void toggleTextUnderline({
    required List<bool> selectListTestUnderline,
    required int selectedIndex,
  }) {
    isUnderline = !isUnderline;
    if (isUnderline) {
      selectListTestUnderline[selectedIndex] = true;
    } else {
      selectListTestUnderline[selectedIndex] = false;
    }
    notifyListeners();
  }

  /// Text Strike Section
  void toggleStrikeThrough({
    required List<bool> selectListTextStrikeThrough,
    required List<bool> selectListTestUnderline,
    required int selectedIndex,
  }) {
    if (isStrikeThrough) {
      selectListTextStrikeThrough[selectedIndex] = true;
      selectListTestUnderline[selectedIndex] = false;
    } else {
      selectListTextStrikeThrough[selectedIndex] = false;
    }
    notifyListeners();
  }

  /// Text Alignment
  void changeAlignment(List<TextAlign> updateTextAlignment, int selectedTextCodeIndex, TextAlign alignment) {
    updateTextAlignment[selectedTextCodeIndex] = alignment;
    notifyListeners();
  }

  /// Text position left
  void textPositionLeft({required int index, required List<Offset> currentOffset}) {
    currentOffset[index] = Offset(
      currentOffset[index].dx - 1,
      currentOffset[index].dy,
    );
    notifyListeners();
  }

  /// Text position right
  void textPositionRight({required int index, required List<Offset> currentOffset}) {
    currentOffset[index] = Offset(
      currentOffset[index].dx + 1,
      currentOffset[index].dy,
    );
    notifyListeners();
  }

  /// Text position top
  void textPositionTop({required int index, required List<Offset> currentOffset}) {
    final newDy = currentOffset[index].dy - 1;
    currentOffset[index] = Offset(
      currentOffset[index].dx,
      newDy < 1 ? 1 : newDy,
    );
    notifyListeners();
  }

  /// Text position top
  void textPositionBottom({required int index, required List<Offset> currentOffset}) {
    // Get the maximum allowed position for the bottom boundary
    final maxDy = 0.46.sh - 1;

    // Incrementally move down by 5 units
    final newDy = currentOffset[index].dy + 1;
    currentOffset[index] = Offset(
      currentOffset[index].dx,
      newDy > maxDy ? maxDy : newDy,
    );
    notifyListeners();
  }

  /// Text font family
  void changeFontFamily(String? newFont, List<String> textSelectedFontFamily, int selectedTextIndex) async {
    if (newFont != null) {
      try {
        final selected = allFonts.firstWhere(
          (f) => f.name == newFont,
          orElse: () {
            debugPrint('❌ Font not found: $newFont');
            return FontData(name: '', ext: '');
          },
        );
        if (selected.name.isEmpty || selected.ext.isEmpty) return;
        await loadFontFromJson(selected);
        textSelectedFontFamily[selectedTextIndex] = newFont;
        notifyListeners();
      } catch (e) {
        debugPrint('Error changing font: $e');
      }
    }
  }

  String getTranslatedFontValueForDropdown(String? internalKey, Map<String, String> translations) {
    return translations[internalKey] ?? translations.values.first;
  }

  /// Widget Rotation Section
  void rotateFunction(List<double> rotations, int selectedIndex) {
    if (rotations[selectedIndex] == 0.0) {
      rotations[selectedIndex] = -90 * pi / 180;
    } else if (rotations[selectedIndex] == -90 * pi / 180) {
      rotations[selectedIndex] = pi; // 180 degrees
    } else if (rotations[selectedIndex] == pi) {
      rotations[selectedIndex] = 90 * pi / 180;
    } else if (rotations[selectedIndex] == 90 * pi / 180) {
      rotations[selectedIndex] = 0.0;
    }
    notifyListeners();
  }

  /// Clear all widget border
  Future<void> clearAllContainerBorder() async {
    /// All border
    textBorder = false;
    barcodeBorder = false;
    qrcodeBorder = false;
    imageBorder = false;
    shapeBorder = false;
    tableBorder = false;
    emojiBorder = false;
    lineBorder = false;
    tableCellBorderOff();

    /// all container flag
    showTextEditingContainerFlag = false;
    showBarcodeContainerFlag = false;
    showQrcodeContainerFlag = false;
    showTableContainerFlag = false;
    showImageContainerFlag = false;
    showDateContainerFlag = false;
    showEmojiContainerFlag = false;
    showLineContainerFlag = false;
    showShapeContainerFlag = false;
    showSerialContainerFlag = false;
    showBackgroundImageContainerFlag = false;
    showLocalBackgroundImageContainerFlag = false;
    selectedWidgetIndices.clear();
    notifyListeners();
  }

  /// Clear all widget border
  Future<void> printAllContainerBorder() async {
    /// All border
    textBorder = false;
    barcodeBorder = false;
    qrcodeBorder = false;
    imageBorder = false;
    shapeBorder = false;
    tableBorder = false;
    emojiBorder = false;
    lineBorder = false;
    tableCellBorderOff();
    showBackgroundImageWidget = false;
    showLocalBackgroundImageWidget = false;

    /// all container flag
    showTextEditingContainerFlag = false;
    showBarcodeContainerFlag = false;
    showQrcodeContainerFlag = false;
    showTableContainerFlag = false;
    showImageContainerFlag = false;
    showDateContainerFlag = false;
    showEmojiContainerFlag = false;
    showLineContainerFlag = false;
    showShapeContainerFlag = false;
    showSerialContainerFlag = false;
    showBackgroundImageContainerFlag = false;
    showLocalBackgroundImageContainerFlag = false;
    selectedWidgetIndices.clear();
    notifyListeners();
  }
}
