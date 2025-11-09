import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/global_context.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../../data_layer/local/model/redo_undo_model/shape_state.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';

class ShapeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  List<bool> isSelected = [false, true];
  int _pasteCount = 0;

  /// ================== Undo / Redo ==================
  void saveCurrentShapeState() {
    final context = GlobalContext.context;
    if (context == null) return;

    final snapshot = ShapeState(
      shapeCodes: List.from(shapeCodes),
      shapeOffsets: List.from(shapeOffsets),
      updateShapeWidth: List.from(updateShapeWidth),
      updateShapeHeight: List.from(updateShapeHeight),
      isSquareUpdate: List.from(isSquareUpdate),
      isRoundSquareUpdate: List.from(isRoundSquareUpdate),
      isCircularUpdate: List.from(isCircularUpdate),
      isOvalCircularUpdate: List.from(isOvalCircularUpdate),
      shapeTypes: List.from(shapeTypes),
      updateShapeLineWidthSize: List.from(updateShapeLineWidthSize),
      shapeCodesContainerRotations: List.from(shapeCodesContainerRotations),
      isFixedFigureSize: List.from(isFixedFigureSize),
      trueShapeWidth: List.from(trueShapeWidth),
      trueShapeHeight: List.from(trueShapeHeight),
      isShapeLock: List.from(isShapeLock),
      fixedShapeSize: fixedShapeSize,
      showShapeWidget: showShapeWidget,
      showShapeContainerFlag: showShapeContainerFlag,
      selectedShapeIndex: selectedShapeIndex,
    );

    context.undoRedoProvider.addAction(
      ActionState(
        type: "Shape",
        state: snapshot,
        restore: (s) => _restoreShapeState(s as ShapeState),
      ),
    );
  }

  void _restoreShapeState(ShapeState state) {
    showBorderContainerFlag('shape', true, state.selectedShapeIndex);

    shapeCodes = List.from(state.shapeCodes);
    shapeOffsets = List.from(state.shapeOffsets);
    updateShapeWidth = List.from(state.updateShapeWidth);
    updateShapeHeight = List.from(state.updateShapeHeight);
    isSquareUpdate = List.from(state.isSquareUpdate);
    isRoundSquareUpdate = List.from(state.isRoundSquareUpdate);
    isCircularUpdate = List.from(state.isCircularUpdate);
    isOvalCircularUpdate = List.from(state.isOvalCircularUpdate);
    shapeTypes = List.from(state.shapeTypes);
    updateShapeLineWidthSize = List.from(state.updateShapeLineWidthSize);
    shapeCodesContainerRotations = List.from(state.shapeCodesContainerRotations);
    isFixedFigureSize = List.from(state.isFixedFigureSize);
    trueShapeWidth = List.from(state.trueShapeWidth);
    trueShapeHeight = List.from(state.trueShapeHeight);
    isShapeLock = List.from(state.isShapeLock);
    fixedShapeSize = state.fixedShapeSize;
    showShapeWidget = state.showShapeWidget;
    showShapeContainerFlag = state.showShapeContainerFlag;

    notifyListeners();
  }

  /// ==================== COPY / PASTE ====================
  Future<void> copyShapeWidget() async{
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = ShapeState(
      shapeCodes: [shapeCodes[selectedShapeIndex]],
      shapeOffsets: [shapeOffsets[selectedShapeIndex]],
      updateShapeWidth: [updateShapeWidth[selectedShapeIndex]],
      updateShapeHeight: [updateShapeHeight[selectedShapeIndex]],
      isSquareUpdate: [isSquareUpdate[selectedShapeIndex]],
      isRoundSquareUpdate: [isRoundSquareUpdate[selectedShapeIndex]],
      isCircularUpdate: [isCircularUpdate[selectedShapeIndex]],
      isOvalCircularUpdate: [isOvalCircularUpdate[selectedShapeIndex]],
      shapeTypes: [shapeTypes[selectedShapeIndex]],
      updateShapeLineWidthSize: [updateShapeLineWidthSize[selectedShapeIndex]],
      shapeCodesContainerRotations: [shapeCodesContainerRotations[selectedShapeIndex]],
      isFixedFigureSize: [isFixedFigureSize[selectedShapeIndex]],
      trueShapeWidth: [trueShapeWidth[selectedShapeIndex]],
      trueShapeHeight: [trueShapeHeight[selectedShapeIndex]],
      isShapeLock: [isShapeLock[selectedShapeIndex]],
      fixedShapeSize: fixedShapeSize,
      showShapeWidget: true,
      showShapeContainerFlag: true,
      selectedShapeIndex: 0,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "shape", state: snapshot));
  }

  Future<void> pasteShapeWidget(ClipboardItem clipboard) async{
    commonModel.clearAllBorder();
    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! ShapeState) return;
    final pastedState = clipboard.state as ShapeState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    shapeCodes.addAll(pastedState.shapeCodes);
    shapeOffsets.addAll(pastedState.shapeOffsets.map((offset) => offset + shift));
    updateShapeWidth.addAll(pastedState.updateShapeWidth);
    updateShapeHeight.addAll(pastedState.updateShapeHeight);
    isSquareUpdate.addAll(pastedState.isSquareUpdate);
    isRoundSquareUpdate.addAll(pastedState.isRoundSquareUpdate);
    isCircularUpdate.addAll(pastedState.isCircularUpdate);
    isOvalCircularUpdate.addAll(pastedState.isOvalCircularUpdate);
    shapeTypes.addAll(pastedState.shapeTypes);
    updateShapeLineWidthSize.addAll(pastedState.updateShapeLineWidthSize);
    shapeCodesContainerRotations.addAll(pastedState.shapeCodesContainerRotations);
    isFixedFigureSize.addAll(pastedState.isFixedFigureSize);
    trueShapeWidth.addAll(pastedState.trueShapeWidth);
    trueShapeHeight.addAll(pastedState.trueShapeHeight);
    isShapeLock.add(false);
    fixedShapeSize = pastedState.fixedShapeSize;
    showShapeWidget = pastedState.showShapeWidget;
    showShapeContainerFlag = pastedState.showShapeContainerFlag;
    shapeBorder = true;
    selectedShapeIndex = shapeCodes.length - 1;

    saveCurrentShapeState();
    notifyListeners();
  }

  /// ================== Shape Functions ==================
  void setShowFigureWidget(bool flag) {
    saveCurrentShapeState();

    showShapeWidget = flag;
    showShapeContainerFlag = flag;
    generateShapeCode();
    notifyListeners();
  }

  void fixedFigureSizeSwitch(int index) {
    isSelected = [false, false];
    isSelected[index] = true;
    isFixedFigureSize[selectedShapeIndex] = index == 0;
    saveCurrentShapeState();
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

    saveCurrentShapeState();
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
    isShapeLock.add(false);
    selectedShapeIndex = shapeCodes.length - 1;

    saveCurrentShapeState();
    notifyListeners();
  }

  void deleteShapeCode(int figureIndex) {
    commonModel.clearAllBorder();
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
      if (figureIndex < isShapeLock.length) {
        isShapeLock.removeAt(figureIndex);
      }
    }

    saveCurrentShapeState();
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
}
