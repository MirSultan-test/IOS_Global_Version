import '../../../../../utility/constants/global_variable.dart';
import '../common_provider.dart';
import 'package:flutter/material.dart';

class ShapeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  List<bool> isSelected = [false, true];

  void fixedFigureSizeSwitch(int index) {
    isSelected = [false, false];
    isSelected[index] = true;
    isFixedFigureSize[selectedShapeIndex] = index == 0;
    notifyListeners();
  }

  void setShowFigureWidget(bool flag) {
    showShapeWidget = flag;
    showShapeContainerFlag = flag;
    generateShapeCode();
    notifyListeners();
  }

  void onCallFunction(String flagToSet) {
    if (flagToSet == 'Square') {
      isSquareUpdate[selectedShapeIndex] = true;
      isRoundSquareUpdate[selectedShapeIndex] = false;
      isCircularUpdate[selectedShapeIndex] = false;
      isOvalCircularUpdate[selectedShapeIndex] = false;
    } else if (flagToSet == 'Round Shape') {
      isRoundSquareUpdate[selectedShapeIndex] = true;
      isSquareUpdate[selectedShapeIndex] = false;
      isCircularUpdate[selectedShapeIndex] = false;
      isOvalCircularUpdate[selectedShapeIndex] = false;
    } else if (flagToSet == 'Circular') {
      isCircularUpdate[selectedShapeIndex] = true;
      isSquareUpdate[selectedShapeIndex] = false;
      isRoundSquareUpdate[selectedShapeIndex] = false;
      isOvalCircularUpdate[selectedShapeIndex] = false;
    } else if (flagToSet == 'Oval Circular') {
      isOvalCircularUpdate[selectedShapeIndex] = true;
      isSquareUpdate[selectedShapeIndex] = false;
      isRoundSquareUpdate[selectedShapeIndex] = false;
      isCircularUpdate[selectedShapeIndex] = false;
    }
    notifyListeners();
  }

  void setSliderValue(double value) {
    updateShapeLineWidthSize[selectedShapeIndex] = value;
    notifyListeners();
  }

  void generateShapeCode() {
    commonModel.generateBorderOff('shape', true);

    shapeCodes.add('Shape');
    shapeOffsets.add(Offset(0, (shapeCodes.length * 5).toDouble()));
    shapeTypes.add('Square');
    isSquareUpdate.add(true);
    isRoundSquareUpdate.add(false);
    isCircularUpdate.add(false);
    isOvalCircularUpdate.add(false);
    updateShapeLineWidthSize.add(2);
    updateShapeWidth.add(60);
    updateShapeHeight.add(60);
    trueShapeWidth.add(60);
    trueShapeHeight.add(60);
    shapeCodesContainerRotations.add(0);
    isFixedFigureSize.add(false);
    selectedShapeIndex = shapeCodes.length - 1;
    notifyListeners();
  }

  void handleResizeGesture(DragUpdateDetails details) {
    final double newWidth;
    final double newHeight;

    // Check if fixed size is enabled for the current shape
    if (isFixedFigureSize[selectedShapeIndex]) {
      newWidth = trueShapeHeight[selectedShapeIndex] + details.delta.dx;
      newHeight = trueShapeHeight[selectedShapeIndex] + details.delta.dy;

      // Ensure minimum size constraints
      const minWidth = 10.0;
      const minHeight = 10.0;

      if (newWidth >= minWidth) {
        trueShapeWidth[selectedShapeIndex] = newWidth;
      } else {
        trueShapeWidth[selectedShapeIndex] = minWidth;
      }

      if (newHeight >= minHeight) {
        trueShapeHeight[selectedShapeIndex] = newHeight;
      } else {
        trueShapeHeight[selectedShapeIndex] = minHeight;
      }
    } else {
      newWidth = updateShapeWidth[selectedShapeIndex] + details.delta.dx;
      newHeight = updateShapeHeight[selectedShapeIndex] + details.delta.dy;

      // Ensure minimum size constraints
      const minWidth = 10.0;
      const minHeight = 10.0;

      if (newWidth >= minWidth) {
        updateShapeWidth[selectedShapeIndex] = newWidth;
      } else {
        updateShapeWidth[selectedShapeIndex] = minWidth;
      }

      if (newHeight >= minHeight) {
        updateShapeHeight[selectedShapeIndex] = newHeight;
      } else {
        updateShapeHeight[selectedShapeIndex] = minHeight;
      }
    }

    notifyListeners();
  }

  void deleteShapeCode(int figureIndex) {
    commonModel.clearAllContainerBorder();
    if (figureIndex >= 0 && figureIndex < shapeCodes.length) {
      shapeCodes.removeAt(figureIndex);
      shapeBorder = false;
      if (figureIndex < shapeOffsets.length) {
        shapeOffsets.removeAt(figureIndex);
      }
      if (figureIndex < shapeTypes.length) {
        shapeTypes.removeAt(figureIndex);
      }
      if (figureIndex < isSquareUpdate.length) {
        isSquareUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isRoundSquareUpdate.length) {
        isRoundSquareUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isCircularUpdate.length) {
        isCircularUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isOvalCircularUpdate.length) {
        isOvalCircularUpdate.removeAt(figureIndex);
      }
      if (figureIndex < updateShapeLineWidthSize.length) {
        updateShapeLineWidthSize.removeAt(figureIndex);
      }
      if (figureIndex < updateShapeWidth.length) {
        updateShapeWidth.removeAt(figureIndex);
      }
      if (figureIndex < updateShapeHeight.length) {
        updateShapeHeight.removeAt(figureIndex);
      }
      if (figureIndex < isFixedFigureSize.length) {
        isFixedFigureSize.removeAt(figureIndex);
      }
      if (figureIndex < trueShapeWidth.length) {
        trueShapeWidth.removeAt(figureIndex);
      }
      if (figureIndex < trueShapeHeight.length) {
        trueShapeHeight.removeAt(figureIndex);
      }
      if (figureIndex < shapeCodesContainerRotations.length) {
        shapeCodesContainerRotations.removeAt(figureIndex);
      }
    }
    notifyListeners();
  }
}
