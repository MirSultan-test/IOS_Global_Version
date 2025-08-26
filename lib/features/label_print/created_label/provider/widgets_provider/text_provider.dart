import 'dart:math';

import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';

import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';

class TextEditingProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  void setTextEditing(bool flag, String inputData) {
    showTextEditingWidget = flag;
    showTextEditingContainerFlag = flag;
    generateTextCode(inputData, 'text');
    notifyListeners();
  }

  void generateTextCode(String inputData, String type) async {
    final double defaultFontSize = selectPrinter == "SDot" ? 15 : 20;
    final fontKey = await LocalData.getLocalData<String>("FontFamily");
    final String defaultFont = selectPrinter == "SDot" ? "Poppins" : "Poppins";

    // only Border disable function
    if (type == 'text') {
      checkTextIdentifyWidget.add('text');
      commonModel.generateBorderOff('text', true);
    } else if (type == 'time') {
      checkTextIdentifyWidget.add('time');
      commonModel.generateBorderOff('time', true);
    } else if (type == 'serial') {
      checkTextIdentifyWidget.add('serial');
      commonModel.generateBorderOff('serial', true);
    }

    textCodes.add(inputData);
    textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
    selectedTextIndex = textCodes.length - 1;
    textFocusNodes.add(FocusNode());
    textControllers.add(TextEditingController());
    textFocusNodes[selectedTextIndex].requestFocus();
    updateTextBold.add(false);
    updateTextItalic.add(false);
    updateTextUnderline.add(false);
    updateTextAlignment.add(TextAlign.left);
    updateTextFontSize.add(defaultFontSize);
    textContainerRotations.add(0.0);
    updateTextWidthSize.add(200);
    updateTextHeightSize.add(30);

    //serial number
    prefixNumber.add('');
    suffixNumber.add('');
    incrementNumber.add(1);
    endPageNumber.add(5);
    prefixController.add(TextEditingController());
    suffixController.add(TextEditingController());
    incrementController.add(TextEditingController());
    endPageController.add(TextEditingController());
    textSelectedFontFamily.add(fontKey ?? defaultFont);
  }

  /*void handleResizeGesture(DragUpdateDetails details, int textIndex) {
    if (selectedTextIndex == textIndex) {
      final newWidth = updateTextWidthSize[selectedTextIndex] + details.delta.dx;
      const minWidth = 10.0;
      if (newWidth >= minWidth) {
        updateTextWidthSize[selectedTextIndex] = newWidth;
      } else {
        updateTextWidthSize[selectedTextIndex] = minWidth;
      }
    }
    notifyListeners();
  }*/

  /*void handleResizeGesture(DragUpdateDetails details, int textIndex) {
    if (selectedTextIndex == textIndex) {
      const minWidth = 10.0;
      const minHeight = 10.0;
      const minFontSize = 6.0;
      const maxFontSize = 100.0;

      const dragSensitivity = 1;

      // Apply scaled drag delta
      double newWidth = updateTextWidthSize[selectedTextIndex] + (details.delta.dx * dragSensitivity);
      double newHeight = updateTextHeightSize[selectedTextIndex] + (details.delta.dy * dragSensitivity);

      newWidth = newWidth < minWidth ? minWidth : newWidth;
      newHeight = newHeight < minHeight ? minHeight : newHeight;

      updateTextWidthSize[selectedTextIndex] = newWidth;
      updateTextHeightSize[selectedTextIndex] = newHeight;

      double area = newWidth * newHeight;
      double newFontSize = sqrt(area) * 0.2;

      newFontSize = newFontSize.clamp(minFontSize, maxFontSize);

      updateTextFontSize[selectedTextIndex] = newFontSize;
    }

    notifyListeners();
  }*/

  void handleResizeGesture(DragUpdateDetails details, int textIndex) {
    if (selectedTextIndex == textIndex) {
      final newWidth = updateTextWidthSize[selectedTextIndex] + details.delta.dx;
      final newHeight = updateTextHeightSize[selectedTextIndex] + details.delta.dy;

      const minWidth = 5.0;
      const minHeight = 5.0;

      if (newWidth >= minWidth) {
        updateTextWidthSize[selectedTextIndex] = newWidth;
      } else {
        updateTextWidthSize[selectedTextIndex] = minWidth;
      }

      if (newHeight >= minHeight) {
        updateTextHeightSize[selectedTextIndex] = newHeight;
      } else {
        updateTextHeightSize[selectedTextIndex] = minHeight;
      }
    }
    notifyListeners();
  }

  void inoutText(String text) {
    if (text.isEmpty) {
      textCodes[selectedTextIndex] = "Double click here";
    } else {
      textCodes[selectedTextIndex] = text;
    }

    notifyListeners();
  }

  void onConfirmButton(BuildContext context) {
    if (textControllers.isEmpty) {
      textCodes[selectedTextIndex] = "Double click here";
    }
    Navigator.pop(context);
    notifyListeners();
  }

  void deleteTextCode(int textIndex) {
    commonModel.clearAllContainerBorder();

    if (textIndex >= 0 && textIndex < textCodes.length) {
      textBorder = false;
      textCodes.removeAt(textIndex);
      if (textIndex < textCodeOffsets.length) {
        textCodeOffsets.removeAt(textIndex);
      }

      if (textIndex < textControllers.length) {
        textControllers.removeAt(textIndex);
      }

      if (textIndex < checkTextIdentifyWidget.length) {
        checkTextIdentifyWidget.removeAt(textIndex);
      }

      if (textIndex < updateTextBold.length) {
        updateTextBold.removeAt(textIndex);
      }
      if (textIndex < updateTextItalic.length) {
        updateTextItalic.removeAt(textIndex);
      }
      if (textIndex < updateTextUnderline.length) {
        updateTextUnderline.removeAt(textIndex);
      }
      if (textIndex < updateTextFontSize.length) {
        updateTextFontSize.removeAt(textIndex);
      }
      if (textIndex < updateTextAlignment.length) {
        updateTextAlignment.removeAt(textIndex);
      }
      if (textIndex < textContainerRotations.length) {
        textContainerRotations.removeAt(textIndex);
      }
      if (textIndex < updateTextWidthSize.length) {
        updateTextWidthSize.removeAt(textIndex);
      }

      if (textIndex < updateTextHeightSize.length) {
        updateTextHeightSize.removeAt(textIndex);
      }

      if (textIndex < textFocusNodes.length) {
        textFocusNodes.removeAt(textIndex);
      }
      // serial number
      if (textIndex < prefixNumber.length) {
        prefixNumber.removeAt(textIndex);
      }
      if (textIndex < suffixNumber.length) {
        suffixNumber.removeAt(textIndex);
      }
      if (textIndex < incrementNumber.length) {
        incrementNumber.removeAt(textIndex);
      }
      if (textIndex < endPageNumber.length) {
        endPageNumber.removeAt(textIndex);
      }
      if (textIndex < prefixController.length) {
        prefixController.removeAt(textIndex);
      }
      if (textIndex < suffixController.length) {
        suffixController.removeAt(textIndex);
      }
      if (textIndex < incrementController.length) {
        incrementController.removeAt(textIndex);
      }
      if (textIndex < endPageController.length) {
        endPageController.removeAt(textIndex);
      }

      if (textIndex < textSelectedFontFamily.length) {
        textSelectedFontFamily.removeAt(textIndex);
      }

      notifyListeners();
    }
  }
}
