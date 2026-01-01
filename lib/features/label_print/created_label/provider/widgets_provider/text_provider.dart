import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../data_layer/local/model/redo_undo_model/text_editing_state.dart';
import '../../../../../utility/constants/global_variable.dart';
import '../../../../../utility/global_context.dart';
import '../common_provider.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';

class TextEditingProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  int _pasteCount = 0;

  /// ================== Undo / Redo Core ==================
  void saveCurrentTextWidgetState() {
    final context = GlobalContext.context;
    if (context == null) {
      debugPrint("❌ [TextEditingProvider] Global context is null. Cannot save state.");
      return;
    }

    final snapshot = TextEditingState(
      textCodes: List.from(textCodes),
      textCodeOffsets: List.from(textCodeOffsets),
      textControllers: List.from(textControllers),
      textContainerRotations: List.from(textContainerRotations),
      updateTextBold: List.from(updateTextBold),
      updateTextItalic: List.from(updateTextItalic),
      updateTextUnderline: List.from(updateTextUnderline),
      updateTextAlignment: List.from(updateTextAlignment),
      updateTextFontSize: List.from(updateTextFontSize),
      updateTextWidthSize: List.from(updateTextWidthSize),
      updateTextHeightSize: List.from(updateTextHeightSize),
      textSelectedFontFamily: List.from(textSelectedFontFamily),
      checkTextIdentifyWidget: List.from(checkTextIdentifyWidget),
      isTextLock: List.from(isTextLock),

      // serial number
      prefixNumber: List.from(prefixNumber),
      suffixNumber: List.from(suffixNumber),
      incrementNumber: List.from(incrementNumber),
      endPageNumber: List.from(endPageNumber),
      showTextEditingWidget: showTextEditingWidget,
      showTextEditingContainerFlag: showTextEditingContainerFlag,
      selectedTextIndex: selectedTextIndex,
      showDateContainerFlag: showDateContainerFlag,
      showSerialContainerFlag: showSerialContainerFlag,
    );

    context.undoRedoProvider.addAction(ActionState(
      type: "text",
      state: snapshot,
      restore: (textState) => _restoreTextEditingState(textState),
    ));
  }

  void _restoreTextEditingState(TextEditingState state) {
    showBorderContainerFlag('text', true, state.selectedTextIndex);
    textCodes = List.from(state.textCodes);
    textCodeOffsets = List.from(state.textCodeOffsets);
    textControllers = List.from(state.textControllers);
    textContainerRotations = List.from(state.textContainerRotations);
    updateTextBold = List.from(state.updateTextBold);
    updateTextItalic = List.from(state.updateTextItalic);
    updateTextUnderline = List.from(state.updateTextUnderline);
    updateTextAlignment = List.from(state.updateTextAlignment);
    updateTextFontSize = List.from(state.updateTextFontSize);
    updateTextWidthSize = List.from(state.updateTextWidthSize);
    updateTextHeightSize = List.from(state.updateTextHeightSize);
    textSelectedFontFamily = List.from(state.textSelectedFontFamily);
    checkTextIdentifyWidget = List.from(state.checkTextIdentifyWidget);
    isTextLock = List.from(state.isTextLock);
    // serial number
    prefixNumber = List.from(state.prefixNumber);
    suffixNumber = List.from(state.suffixNumber);
    incrementNumber = List.from(state.incrementNumber);
    endPageNumber = List.from(state.endPageNumber);
    showTextEditingWidget = state.showTextEditingWidget;
    showTextEditingContainerFlag = state.showTextEditingContainerFlag;
    showDateContainerFlag = state.showDateContainerFlag;
    showSerialContainerFlag = state.showSerialContainerFlag;

    notifyListeners();
  }

  /// ================== COPY / PASTE =====================
  Future<void> copyTextWidget() async {
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = TextEditingState(
      textCodes: [textCodes[selectedTextIndex]],
      textCodeOffsets: [textCodeOffsets[selectedTextIndex]],
      textControllers: [textControllers[selectedTextIndex]],
      textContainerRotations: [textContainerRotations[selectedTextIndex]],

      updateTextBold: [updateTextBold[selectedTextIndex]],
      updateTextItalic: [updateTextItalic[selectedTextIndex]],
      updateTextUnderline: [updateTextUnderline[selectedTextIndex]],
      updateTextAlignment: [updateTextAlignment[selectedTextIndex]],
      updateTextFontSize: [updateTextFontSize[selectedTextIndex]],
      updateTextWidthSize: [updateTextWidthSize[selectedTextIndex]],
      updateTextHeightSize: [updateTextHeightSize[selectedTextIndex]],
      textSelectedFontFamily: [textSelectedFontFamily[selectedTextIndex]],
      checkTextIdentifyWidget: [checkTextIdentifyWidget[selectedTextIndex]],
      isTextLock: [isTextLock[selectedTextIndex]],
      // serial number
      prefixNumber: [prefixNumber[selectedTextIndex]],
      suffixNumber: [suffixNumber[selectedTextIndex]],
      incrementNumber: [incrementNumber[selectedTextIndex]],
      endPageNumber: [endPageNumber[selectedTextIndex]],

      showTextEditingWidget: showTextEditingWidget,
      showTextEditingContainerFlag: showTextEditingContainerFlag,
      showDateContainerFlag: showDateContainerFlag,
      showSerialContainerFlag: showSerialContainerFlag,
      selectedTextIndex: 0,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "text", state: snapshot));
  }

  Future<void> pasteTextWidget(ClipboardItem clipboard) async {
    commonModel.clearAllBorder();
    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! TextEditingState) return;
    final pastedState = clipboard.state as TextEditingState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    textCodes.addAll(pastedState.textCodes);
    textCodeOffsets.addAll(pastedState.textCodeOffsets.map((offset) => offset + shift).toList());
    textControllers.addAll(pastedState.textControllers);
    textContainerRotations.addAll(pastedState.textContainerRotations);
    updateTextBold.addAll(pastedState.updateTextBold);
    updateTextItalic.addAll(pastedState.updateTextItalic);
    updateTextUnderline.addAll(pastedState.updateTextUnderline);
    updateTextAlignment.addAll(pastedState.updateTextAlignment);
    updateTextFontSize.addAll(pastedState.updateTextFontSize);
    updateTextWidthSize.addAll(pastedState.updateTextWidthSize);
    updateTextHeightSize.addAll(pastedState.updateTextHeightSize);
    textSelectedFontFamily.addAll(pastedState.textSelectedFontFamily);
    checkTextIdentifyWidget.addAll(pastedState.checkTextIdentifyWidget);
    isTextLock.add(false);
    // serial number
    prefixNumber.addAll(pastedState.prefixNumber);
    suffixNumber.addAll(pastedState.suffixNumber);
    incrementNumber.addAll(pastedState.incrementNumber);
    endPageNumber.addAll(pastedState.endPageNumber);

    showTextEditingWidget = pastedState.showTextEditingWidget;
    showTextEditingContainerFlag = pastedState.showTextEditingContainerFlag;
    showDateContainerFlag = pastedState.showDateContainerFlag;
    showSerialContainerFlag = pastedState.showSerialContainerFlag;
    textBorder = true;
    selectedTextIndex = textCodes.length - 1;

    saveCurrentTextWidgetState();
    notifyListeners();
  }

  /// ================= Text Code Generation ================
  void setTextEditing(bool flag, String inputData) {
    saveCurrentTextWidgetState();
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
    textControllers.add(TextEditingController());
    updateTextBold.add(false);
    updateTextItalic.add(false);
    updateTextUnderline.add(false);
    updateTextAlignment.add(TextAlign.left);
    updateTextFontSize.add(defaultFontSize);
    textContainerRotations.add(0.0);
    updateTextWidthSize.add(200);
    updateTextHeightSize.add(30);
    textSelectedFontFamily.add(fontKey ?? defaultFont);
    isTextLock.add(false);

    //serial number
    prefixNumber.add('');
    suffixNumber.add('');
    incrementNumber.add(1);
    endPageNumber.add(5);
    prefixController.add(TextEditingController());
    suffixController.add(TextEditingController());
    incrementController.add(TextEditingController());
    endPageController.add(TextEditingController());

    saveCurrentTextWidgetState();
  }

  void deleteTextCode(int textIndex) {
    commonModel.clearAllBorder();

    if (textIndex >= 0 && textIndex < textCodes.length) {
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
      if (textIndex < textSelectedFontFamily.length) {
        textSelectedFontFamily.removeAt(textIndex);
      }
      if (textIndex < isTextLock.length) {
        isTextLock.removeAt(textIndex);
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

      saveCurrentTextWidgetState();
      notifyListeners();
    }
  }

  /// ==================== RESIZE HANDLING ====================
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

  /// ================== TEXT EDITING SECTION ==================
  void inoutText(String text) {
    if (text.isEmpty) {
      textCodes[selectedTextIndex] = "Double click here";
    } else {
      textCodes[selectedTextIndex] = text;
    }

    notifyListeners();
  }

}
