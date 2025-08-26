import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../../../../../utility/constants/global_variable.dart';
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

  bool drawText = true;
  bool barcodeTextStyle = false;
  List<bool> isSelected = [true, false];

  void setShowBarcodeWidget(bool flag, String barcodeData) {
    showBarcodeWidget = flag;
    showBarcodeContainerFlag = flag;
    barcodeTextStyle = false;
    generateBarCode(barcodeData);
    notifyListeners();
  }

  void generateBarCode(String barcodeData) {
    // only border and container off function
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
    brFocusNodes.add(FocusNode());
    brFocusNodes[selectedBarCodeIndex].requestFocus();

    //serial number
    prefixNumber.add('');
    suffixNumber.add('');
    incrementNumber.add(1);
    endPageNumber.add(5);
    prefixController.add(TextEditingController());
    suffixController.add(TextEditingController());
    incrementController.add(TextEditingController());
    endPageController.add(TextEditingController());
  }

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
    notifyListeners();
  }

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
    notifyListeners();
  }

  void setToggleFlag(int index) {
    isSelected = [false, false];
    isSelected[index] = true;
    drawText = index == 0;
    notifyListeners();
  }

  void setBarcodeTextStyle(bool flag) {
    barcodeTextStyle = flag;
    notifyListeners();
  }

  void toggleCheckbox(bool value) {
    isCheckedBarSerialNumber = value;
    //LocalData.saveLocalData<bool>('isCheckedBarSerialNumber', value);
    isCheckedBarSerialNumber ? barCodes[selectedBarCodeIndex] = "1" : barCodes[selectedBarCodeIndex] = "1234";
    notifyListeners();
  }

  void deleteBarCode(int barcodeIndex) {
    commonModel.clearAllContainerBorder();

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
      if (barcodeIndex < brFocusNodes.length) {
        brFocusNodes.removeAt(barcodeIndex);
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
    notifyListeners();
  }
}
