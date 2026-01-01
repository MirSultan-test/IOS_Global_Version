import 'package:flutter/material.dart';
import '../../../../../utility/global_context.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../data_layer/local/model/redo_undo_model/barcode_state.dart';
import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/common_provider.dart';

class BarcodeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  final List<String> barcodeTypes = [
    'Code128',
    'UPC-A',
    'EAN-8',
    'EAN-13',
    'Code93',
    'Code39',
    'CodeBar',
  ];

  double minWidthBarcode4Chars = 100.0;
  double maxWidthFor28Chars = 500.0;
  double minBarcodeHeight = 50.0;
  bool isCheckedBarSerialNumber = false;

  bool barcodeTextStyle = false;
  int _pasteCount = 0;

  /// ================== UNDO / REDO ====================
  void saveCurrentBarcodeState() {
    final context = GlobalContext.context;
    if (context == null) return;

    final snapshot = BarcodeState(
      barCodes: List.from(barCodes),
      barCodeOffsets: List.from(barCodeOffsets),
      barCodesContainerRotations: List.from(barCodesContainerRotations),
      updateBarcodeWidth: List.from(updateBarcodeWidth),
      updateBarcodeHeight: List.from(updateBarcodeHeight),
      barEncodingType: List.from(barEncodingType),
      selectBarcodeTypeIndex: List.from(selectBarcodeTypeIndex),
      barTextBold: List.from(barTextBold),
      barTextItalic: List.from(barTextItalic),
      barTextUnderline: List.from(barTextUnderline),
      barTextFontSize: List.from(barTextFontSize),
      barcodeControllers: List.from(barcodeControllers),
      isBarcodeLock: List.from(isBarcodeLock),
      drawText: List.from(drawText),

      // Serial Number
      prefixNumber: List.from(prefixNumber),
      suffixNumber: List.from(suffixNumber),
      incrementNumber: List.from(incrementNumber),
      endPageNumber: List.from(endPageNumber),
      prefixController: List.from(prefixController),
      suffixController: List.from(suffixController),
      incrementController: List.from(incrementController),
      endPageController: List.from(endPageController),
      selectedBarcodeIndex: selectedBarCodeIndex,
      showBarcodeWidget: showBarcodeWidget,
      showBarcodeContainerFlag: showBarcodeContainerFlag,
      isCheckedBarSerialNumber: isCheckedBarSerialNumber,
    );

    context.undoRedoProvider.addAction(
      ActionState(
        type: "Barcode",
        state: snapshot,
        restore: (barState) => _restoreBarcodeState(barState),
      ),
    );
  }

  void _restoreBarcodeState(BarcodeState state) {
    showBorderContainerFlag('barcode', true, state.selectedBarcodeIndex);

    barCodes = List.from(state.barCodes);
    barCodeOffsets = List.from(state.barCodeOffsets);
    barCodesContainerRotations = List.from(state.barCodesContainerRotations);
    updateBarcodeWidth = List.from(state.updateBarcodeWidth);
    updateBarcodeHeight = List.from(state.updateBarcodeHeight);
    barEncodingType = List.from(state.barEncodingType);
    selectBarcodeTypeIndex = List.from(state.selectBarcodeTypeIndex);
    barTextBold = List.from(state.barTextBold);
    barTextItalic = List.from(state.barTextItalic);
    barTextUnderline = List.from(state.barTextUnderline);
    barTextFontSize = List.from(state.barTextFontSize);
    barcodeControllers = List.from(state.barcodeControllers);
    isBarcodeLock = List.from(state.isBarcodeLock);
    drawText = List.from(state.drawText);

    // Serial Number
    prefixNumber = List.from(state.prefixNumber);
    suffixNumber = List.from(state.suffixNumber);
    incrementNumber = List.from(state.incrementNumber);
    endPageNumber = List.from(state.endPageNumber);
    prefixController = List.from(state.prefixController);
    suffixController = List.from(state.suffixController);
    incrementController = List.from(state.incrementController);
    endPageController = List.from(state.endPageController);
    showBarcodeWidget = state.showBarcodeWidget;
    showBarcodeContainerFlag = state.showBarcodeContainerFlag;
    isCheckedBarSerialNumber = state.isCheckedBarSerialNumber;

    notifyListeners();
  }

  /// ================== COPY / PASTE =====================
  Future<void> copyBarcodeWidget() async {
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = BarcodeState(
      barCodes: [barCodes[selectedBarCodeIndex]],
      barCodeOffsets: [barCodeOffsets[selectedBarCodeIndex]],
      barCodesContainerRotations: [barCodesContainerRotations[selectedBarCodeIndex]],
      updateBarcodeWidth: [updateBarcodeWidth[selectedBarCodeIndex]],
      updateBarcodeHeight: [updateBarcodeHeight[selectedBarCodeIndex]],
      barEncodingType: [barEncodingType[selectedBarCodeIndex]],
      selectBarcodeTypeIndex: [selectBarcodeTypeIndex[selectedBarCodeIndex]],
      barTextBold: [barTextBold[selectedBarCodeIndex]],
      barTextItalic: [barTextItalic[selectedBarCodeIndex]],
      barTextUnderline: [barTextUnderline[selectedBarCodeIndex]],
      barTextFontSize: [barTextFontSize[selectedBarCodeIndex]],
      barcodeControllers: [barcodeControllers[selectedBarCodeIndex]],
      isBarcodeLock: [isBarcodeLock[selectedBarCodeIndex]],
      drawText: [drawText[selectedBarCodeIndex]],

      // Serial Number
      prefixNumber: [prefixNumber[selectedBarCodeIndex]],
      suffixNumber: [suffixNumber[selectedBarCodeIndex]],
      incrementNumber: [incrementNumber[selectedBarCodeIndex]],
      endPageNumber: [endPageNumber[selectedBarCodeIndex]],
      prefixController: [prefixController[selectedBarCodeIndex]],
      suffixController: [suffixController[selectedBarCodeIndex]],
      incrementController: [incrementController[selectedBarCodeIndex]],
      endPageController: [endPageController[selectedBarCodeIndex]],
      selectedBarcodeIndex: 0,
      showBarcodeWidget: true,
      showBarcodeContainerFlag: true,
      isCheckedBarSerialNumber: isCheckedBarSerialNumber,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "barcode", state: snapshot));
  }

  Future<void> pasteBarcodeWidget(ClipboardItem clipboard) async {
    commonModel.clearAllBorder();
    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! BarcodeState) return;
    final pastedState = clipboard.state as BarcodeState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    barCodes.addAll(pastedState.barCodes);
    barCodeOffsets.addAll(pastedState.barCodeOffsets.map((offset) => offset + shift).toList());
    updateBarcodeWidth.addAll(pastedState.updateBarcodeWidth);
    updateBarcodeHeight.addAll(pastedState.updateBarcodeHeight);
    barCodesContainerRotations.addAll(pastedState.barCodesContainerRotations);
    barTextFontSize.addAll(pastedState.barTextFontSize);
    barEncodingType.addAll(pastedState.barEncodingType);
    selectBarcodeTypeIndex.addAll(pastedState.selectBarcodeTypeIndex);
    barTextBold.addAll(pastedState.barTextBold);
    barTextItalic.addAll(pastedState.barTextItalic);
    barTextUnderline.addAll(pastedState.barTextUnderline);
    barcodeControllers.addAll(pastedState.barcodeControllers);
    isBarcodeLock.add(false);
    drawText.addAll(pastedState.drawText);

    isCheckedBarSerialNumber = pastedState.isCheckedBarSerialNumber;
    prefixNumber.addAll(pastedState.prefixNumber);
    suffixNumber.addAll(pastedState.suffixNumber);
    incrementNumber.addAll(pastedState.incrementNumber);
    endPageNumber.addAll(pastedState.endPageNumber);
    prefixController.addAll(pastedState.prefixController);
    suffixController.addAll(pastedState.suffixController);
    incrementController.addAll(pastedState.incrementController);
    endPageController.addAll(pastedState.endPageController);

    showBarcodeWidget = pastedState.showBarcodeWidget;
    showBarcodeContainerFlag = pastedState.showBarcodeContainerFlag;
    barcodeBorder = true;
    selectedBarCodeIndex = barCodes.length - 1;

    saveCurrentBarcodeState();
    notifyListeners();
  }

  /// ================== BARCODE GENERATED ====================
  void setShowBarcodeWidget(bool flag, String barcodeData) {
    saveCurrentBarcodeState();

    showBarcodeWidget = flag;
    showBarcodeContainerFlag = flag;
    barcodeTextStyle = false;
    generateBarCode(barcodeData);
    notifyListeners();
  }

  void generateBarCode(String barcodeData) {
    commonModel.generateBorderOff('barcode', true);

    isCheckedBarSerialNumber ? barCodes.add('1') : barCodes.add(barcodeData);
    barCodeOffsets.add(Offset(0, (barCodes.length * 10).toDouble()));
    selectedBarCodeIndex = barCodes.length - 1;
    updateBarcodeWidth.add(100);
    updateBarcodeHeight.add(80);
    barCodesContainerRotations.add(0.0);
    barcodeControllers.add(TextEditingController());
    barTextFontSize.add(25);
    barEncodingType.add('Code128');
    selectBarcodeTypeIndex.add(0);
    barTextBold.add(true);
    barTextItalic.add(false);
    barTextUnderline.add(false);
    isBarcodeLock.add(false);
    drawText.add(true);

    //serial number
    prefixNumber.add('');
    suffixNumber.add('');
    incrementNumber.add(1);
    endPageNumber.add(5);
    prefixController.add(TextEditingController());
    suffixController.add(TextEditingController());
    incrementController.add(TextEditingController());
    endPageController.add(TextEditingController());

    saveCurrentBarcodeState();
  }

  void deleteBarCode(int barcodeIndex) {
    commonModel.clearAllBorder();

    if (barcodeIndex >= 0 && barcodeIndex < barCodes.length) {
      barCodes.removeAt(barcodeIndex);
      if (barcodeIndex < barCodeOffsets.length) {
        barCodeOffsets.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barcodeControllers.length) {
        barcodeControllers.removeAt(barcodeIndex);
      }
      if (barcodeIndex < updateBarcodeWidth.length) {
        updateBarcodeWidth.removeAt(barcodeIndex);
      }
      if (barcodeIndex < updateBarcodeHeight.length) {
        updateBarcodeHeight.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barEncodingType.length) {
        barEncodingType.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barTextFontSize.length) {
        barTextFontSize.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barTextBold.length) {
        barTextBold.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barTextItalic.length) {
        barTextItalic.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barTextUnderline.length) {
        barTextUnderline.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barCodesContainerRotations.length) {
        barCodesContainerRotations.removeAt(barcodeIndex);
      }
      if (barcodeIndex < isBarcodeLock.length) {
        isBarcodeLock.removeAt(barcodeIndex);
      }
      if (barcodeIndex < drawText.length) {
        drawText.removeAt(barcodeIndex);
      }

      // serial number
      if (isCheckedBarSerialNumber) {
        if (barcodeIndex < prefixNumber.length) {
          prefixNumber.removeAt(barcodeIndex);
        }
        if (barcodeIndex < suffixNumber.length) {
          suffixNumber.removeAt(barcodeIndex);
        }
        if (barcodeIndex < incrementNumber.length) {
          incrementNumber.removeAt(barcodeIndex);
        }
        if (barcodeIndex < endPageNumber.length) {
          endPageNumber.removeAt(barcodeIndex);
        }
        if (barcodeIndex < prefixController.length) {
          prefixController.removeAt(barcodeIndex);
        }
        if (barcodeIndex < suffixController.length) {
          suffixController.removeAt(barcodeIndex);
        }
        if (barcodeIndex < incrementController.length) {
          incrementController.removeAt(barcodeIndex);
        }
        if (barcodeIndex < endPageController.length) {
          endPageController.removeAt(barcodeIndex);
        }
      }
    }

    saveCurrentBarcodeState();
    notifyListeners();
  }

  /// ==================== RESIZE BARCODE WIDTH & HEIGHT ====================
  void handleResizeGesture(DragUpdateDetails details, int? brIndex) {
    if (selectedBarCodeIndex == brIndex) {
      final newWidth = updateBarcodeWidth[selectedBarCodeIndex] + details.delta.dx;

      final newHeight = updateBarcodeHeight[selectedBarCodeIndex] + details.delta.dy;

      // Ensure that the new width is greater than or equal to the minimum barcode width
      if (newWidth >= minWidthBarcode4Chars) {
        updateBarcodeWidth[selectedBarCodeIndex] = newWidth;
      }

      // Ensure that the new height is greater than or equal to the minimum barcode height
      if (newHeight >= minBarcodeHeight) {
        updateBarcodeHeight[selectedBarCodeIndex] = newHeight;
      }
    }
    notifyListeners();
  }

  /// ==================== BARCODE INPUT SECTION====================
  void updateBarcodeInputData({String? inputFlag, required String value}) {
    if (!isCheckedBarSerialNumber) {
      barCodes[selectedBarCodeIndex] = value;
    } else {
      if (inputFlag == 'prefix') {
        prefixNumber[selectedBarCodeIndex] = value;
      } else if (inputFlag == 'suffix') {
        suffixNumber[selectedBarCodeIndex] = value;
      }
    }

    // Calculate width based on the length of barcode data
    int dataLength = value.length;
    double widthPerCharacter = (maxWidthFor28Chars - minWidthBarcode4Chars) / (28 - 4);

    // Calculate the width needed for the current barcode data
    double calculatedWidth = minWidthBarcode4Chars + (dataLength * widthPerCharacter);

    // Make sure the width does not exceed the maximum for 20 characters
    calculatedWidth = calculatedWidth > maxWidthFor28Chars ? maxWidthFor28Chars : calculatedWidth;

    // Update the width if it's greater than the minimum width required
    if (calculatedWidth > minWidthBarcode4Chars) {
      updateBarcodeWidth[selectedBarCodeIndex] = calculatedWidth;
    }

    notifyListeners();
  }

  void serialInput({required String inputFlag, required String value}) {
    if (inputFlag == 'startValue') {
      barCodes[selectedBarCodeIndex] = value;
    } else if (inputFlag == 'increment') {
      int? parsedValue = int.tryParse(value);
      if (parsedValue != null) {
        incrementNumber[selectedBarCodeIndex] = parsedValue;
      }
    } else if (inputFlag == 'endPage') {
      int? parsedValue = int.tryParse(value);
      if (parsedValue != null) {
        endPageNumber[selectedBarCodeIndex] = parsedValue;
      }
    }

    saveCurrentBarcodeState();
    notifyListeners();
  }

  /// ==================== BARCODE STYLE SECTION====================
  Barcode getBarcode(String encodingType) {
    switch (encodingType) {
      case 'Code128':
        return Barcode.code128();

      case 'UPC-A':
        return Barcode.upcA();

      case 'EAN-8':
        return Barcode.ean8();

      case 'EAN-13':
        return Barcode.ean13();

      case 'Code93':
        return Barcode.code93();

      case 'Code39':
        return Barcode.code39();

      case 'CodeBar':
        return Barcode.codabar();

      default:
        return Barcode.code128();
    }
  }

  void setEncodingType(newType) {
    barEncodingType[selectedBarCodeIndex] = newType;
    getBarcode(newType);

    saveCurrentBarcodeState();
    notifyListeners();
  }

  void setToggleFlag(int index) {
    drawText[selectedBarCodeIndex] = (index == 0);

    saveCurrentBarcodeState();
    notifyListeners();
  }

  void setBarcodeTextStyle(bool flag) {
    barcodeTextStyle = flag;
    notifyListeners();
  }

  void toggleCheckbox(bool value) {
    isCheckedBarSerialNumber = value;
    isCheckedBarSerialNumber ? barCodes[selectedBarCodeIndex] = "1" : barCodes[selectedBarCodeIndex] = "1234";

    saveCurrentBarcodeState();
    notifyListeners();
  }
}
