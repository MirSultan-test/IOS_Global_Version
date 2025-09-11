import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/constants/global_variable.dart';

class LineProvide extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  void setShowLineWidget(bool flag) {
    showLineWidget = flag;
    showLineContainerFlag = flag;
    generateLineCode();
    notifyListeners();
  }

  void setIsDottedLineUpdateFlag(bool flag) {
    isDottedLineUpdate[selectedLineCodeIndex] = flag;
    notifyListeners();
  }

  void setSliderValue(double value) {
    updateSliderLineWidth[selectedLineCodeIndex] = value;
    notifyListeners();
  }

  void generateLineCode() {
    commonModel.generateBorderOff('line', true);
    lineCodes.add('Line');
    lineOffsets.add(Offset(0, (lineCodes.length * 5).toDouble()));
    isDottedLineUpdate.add(false);
    updateSliderLineWidth.add(2);
    lineCodesContainerRotations.add(0);
    updateLineWidth.add(100);
    selectedLineCodeIndex = lineCodes.length - 1;
    notifyListeners();
  }

  void handleResizeGesture(DragUpdateDetails details, int lineIndex) {
    if (selectedLineCodeIndex == lineIndex) {
      final newWidth = updateLineWidth[selectedLineCodeIndex] + details.delta.dx;
      const minWidth = 40.0;

      if (newWidth >= minWidth) {
        updateLineWidth[selectedLineCodeIndex] = newWidth;
      } else {
        updateLineWidth[selectedLineCodeIndex] = minWidth;
      }
    }
    notifyListeners();
  }

  void deleteLineCode(int lineIndex) {
    commonModel.clearAllContainerBorder();
    if (lineIndex >= 0 && lineIndex < lineCodes.length) {
      lineCodes.removeAt(lineIndex);
      lineOffsets.removeAt(lineIndex);

      if (lineIndex < lineCodesContainerRotations.length) {
        lineCodesContainerRotations.removeAt(lineIndex);
      }
      if (lineIndex < updateSliderLineWidth.length) {
        updateSliderLineWidth.removeAt(lineIndex);
      }
      if (lineIndex < isDottedLineUpdate.length) {
        isDottedLineUpdate.removeAt(lineIndex);
      }
      if (lineIndex < updateLineWidth.length) {
        updateLineWidth.removeAt(lineIndex);
      }
    }
    notifyListeners();
  }
}
