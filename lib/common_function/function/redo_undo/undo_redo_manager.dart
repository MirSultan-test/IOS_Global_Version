import 'package:flutter/material.dart';
import '../../../utility/constants/global_variable.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';

class ActionState {
  final String type;
  final dynamic state;
  final Function(dynamic) restore;

  ActionState({
    required this.type,
    required this.state,
    required this.restore,
  });
}

class GlobalUndoRedoManager extends ChangeNotifier {
  final int maxStates;
  final List<ActionState> undoStack = [];
  final List<ActionState> redoStack = [];
  ActionState? _lastSavedAction;

  /// Getters
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  /// Constructor
  GlobalUndoRedoManager({this.maxStates = 50});

  /// Add Action Methods
  void addAction(ActionState action) {
    if (_lastSavedAction != null && _lastSavedAction!.type == action.type && _lastSavedAction!.state == action.state) {
      debugPrint("⚠️ Skipped saving duplicate state: ${action.type}");
      return;
    }

    undoStack.add(action);
    redoStack.clear();
    _lastSavedAction = action;

    // Enforce capacity
    if (undoStack.length > maxStates) {
      undoStack.removeAt(0);
      //DSnackBar.informationSnackBar(title: '您已超过最大状态');
    }

    debugPrint("✅ State saved: ${action.type}, stack=${undoStack.length}");
    notifyListeners();
  }

  /// Undo  Methods
  void undo() {
    if (undoStack.isNotEmpty) {
      final lastAction = undoStack.removeLast();
      redoStack.add(lastAction);
      lastAction.restore(lastAction.state);
      _lastSavedAction = lastAction;
      debugPrint("↩️ undo done. stack=${undoStack.length}, redo=${redoStack.length}");
      notifyListeners();
    } else {
      debugPrint("⚠️ No actions to undo.");
    }
  }

  /// Redo Methods
  void redo() {
    if (redoStack.isNotEmpty) {
      final nextAction = redoStack.removeLast();
      undoStack.add(nextAction);
      nextAction.restore(nextAction.state);
      _lastSavedAction = nextAction;
      debugPrint("↪️ redo done. stack=${undoStack.length}, redo=${redoStack.length}");
      notifyListeners();
    } else {
      debugPrint("⚠️ No actions to redo.");
    }
  }

  /// Clear History Methods
  void clearHistory() {
    undoStack.clear();
    redoStack.clear();
    _lastSavedAction = null;
    debugPrint("undo/redo history cleared");
  }
}

Future<void> showBorderContainerFlag(String flagToSet, bool value, int index) async {
  switch (flagToSet) {
    case 'text':
      selectedTextIndex = index;
      textBorder = value;
      showTextEditingContainerFlag = value;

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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
      break;

    case 'barcode':
      selectedBarCodeIndex = index;
      barcodeBorder = value;
      showBarcodeContainerFlag = value;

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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
      break;

    case 'qrcode':
      selectedQRCodeIndex = index;
      qrcodeBorder = value;
      showQrcodeContainerFlag = value;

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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      tableCellBorderOff();

      /// Container Widget Flag
      showTextEditingContainerFlag = false;
      showBarcodeContainerFlag = false;
      showQrcodeContainerFlag = false;
      showTableContainerFlag = false;
      showImageContainerFlag = false;
      showShapeContainerFlag = false;
      showDateContainerFlag = false;
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
      break;

    case 'line':
      selectedLineIndex = index;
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
      showBackgroundImageContainerFlag = false;
      showLocalBackgroundImageContainerFlag = false;
      break;
  }
}

void tableCellBorderOff() {
  for (int j = 0; j < tablesCells.length; j++) {
    for (var cell in tablesCells[j]) {
      cell.isTapped = false;
      cell.isLongPressed = false;
    }
    tablesSelectedCells[j].clear();
  }
}
