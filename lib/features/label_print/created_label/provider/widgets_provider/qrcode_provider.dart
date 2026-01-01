import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/global_context.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../../data_layer/local/model/redo_undo_model/qrcode_state.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';

class QrCodeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();
  String qrcodeData = '';
  double minQrcodeSize = 50.0;
  bool isQrCodesTextCleared = true;

  int _pasteCount = 0;

  /// ==================== UNDO / REDO ====================
  void saveCurrentQrcodeState() {
    final context = GlobalContext.context;
    if (context == null) return;

    final snapshot = QrcodeState(
      qrCodes: List.from(qrCodes),
      qrCodeOffsets: List.from(qrCodeOffsets),
      qrcodeControllers: List.from(qrcodeControllers),
      updateQrcodeSize: List.from(updateQrcodeSize),
      isQrcodeLock: List.from(isQrcodeLock),
      showQrcodeWidget: showQrcodeWidget,
      showQrcodeContainerFlag: showQrcodeContainerFlag,
      selectedQRCodeIndex: selectedQRCodeIndex,
    );

    context.undoRedoProvider.addAction(ActionState(
      type: "Qrcode",
      state: snapshot,
      restore: (state) => _restoreQrcodeState(state),
    ));
  }

  void _restoreQrcodeState(QrcodeState state) {
    showBorderContainerFlag('qrcode', true, state.selectedQRCodeIndex);
    qrCodes = List.from(state.qrCodes);
    qrCodeOffsets = List.from(state.qrCodeOffsets);
    qrcodeControllers = List.from(state.qrcodeControllers);
    updateQrcodeSize = List.from(state.updateQrcodeSize);
    isQrcodeLock = List.from(state.isQrcodeLock);
    showQrcodeWidget = state.showQrcodeWidget;
    showQrcodeContainerFlag = state.showQrcodeContainerFlag;
    notifyListeners();
  }

  /// ==================== COPY / PASTE ====================
  Future<void> copyQrcodeWidget() async {
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = QrcodeState(
      qrCodes: [qrCodes[selectedQRCodeIndex]],
      qrCodeOffsets: [qrCodeOffsets[selectedQRCodeIndex]],
      qrcodeControllers: [qrcodeControllers[selectedQRCodeIndex]],
      updateQrcodeSize: [updateQrcodeSize[selectedQRCodeIndex]],
      isQrcodeLock: [isQrcodeLock[selectedQRCodeIndex]],
      showQrcodeWidget: true,
      showQrcodeContainerFlag: true,
      selectedQRCodeIndex: 0,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "qrcode", state: snapshot));
  }

  Future<void> pasteQrcodeWidget(ClipboardItem clipboard) async {
    commonModel.clearAllBorder();

    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! QrcodeState) return;
    final pastedState = clipboard.state as QrcodeState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    qrCodes.addAll(pastedState.qrCodes);
    qrCodeOffsets.addAll(pastedState.qrCodeOffsets.map((offset) => offset + shift).toList());
    qrcodeControllers.addAll(pastedState.qrcodeControllers);
    updateQrcodeSize.addAll(pastedState.updateQrcodeSize);
    isQrcodeLock.add(false);

    showQrcodeWidget = pastedState.showQrcodeWidget;
    showQrcodeContainerFlag = pastedState.showQrcodeContainerFlag;
    qrcodeBorder = true;
    selectedQRCodeIndex = qrCodes.length - 1;

    saveCurrentQrcodeState();
    notifyListeners();
  }

  /// ==================== CORE ACTIONS ====================
  void setShowQrcodeWidget(bool flag, String qrData) {
    saveCurrentQrcodeState();

    showQrcodeWidget = flag;
    showQrcodeContainerFlag = flag;
    generateQRCode(qrData);
    notifyListeners();
  }

  void generateQRCode(String qrData) {
    commonModel.generateBorderOff('qrcode', true);
    qrCodes.add(qrData);
    qrCodeOffsets.add(Offset(0, (qrCodes.length * 5).toDouble()));
    selectedQRCodeIndex = qrCodes.length - 1;
    updateQrcodeSize.add(100);
    qrcodeControllers.add(TextEditingController());
    isQrcodeLock.add(false);

    saveCurrentQrcodeState();
  }

  void deleteQRCode(int qrCodeIndex) {
    commonModel.clearAllBorder();
    if (qrCodeIndex >= 0 && qrCodeIndex < qrCodes.length) {
      qrCodes.removeAt(qrCodeIndex);

      if (qrCodeIndex < qrCodeOffsets.length) {
        qrCodeOffsets.removeAt(qrCodeIndex);
      }

      if (qrCodeIndex < qrcodeControllers.length) {
        qrcodeControllers.removeAt(qrCodeIndex);
      }

      if (qrCodeIndex < updateQrcodeSize.length) {
        updateQrcodeSize.removeAt(qrCodeIndex);
      }

      if (qrCodeIndex < isQrcodeLock.length) {
        isQrcodeLock.removeAt(qrCodeIndex);
      }
    }

    saveCurrentQrcodeState();
    notifyListeners();
  }

  void updateQrcodeInputData(String value) {
    if (selectedQRCodeIndex < 0 || selectedQRCodeIndex >= qrCodes.length) return;
    qrCodes[selectedQRCodeIndex] = value;

    notifyListeners();
  }

  /// ==================== RESIZE HANDLING ====================
  void handleResizeGesture(DragUpdateDetails details, int? qrIndex) {
    if (selectedQRCodeIndex == qrIndex) {
      final newQrcodeSize = updateQrcodeSize[selectedQRCodeIndex] + details.delta.dx;

      updateQrcodeSize[selectedQRCodeIndex] = newQrcodeSize >= minQrcodeSize ? newQrcodeSize : minQrcodeSize;
    }
    notifyListeners();
  }
}
