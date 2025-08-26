import '../common_provider.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/constants/global_variable.dart';

class QrCodeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();
  String qrcodeData = '';
  double minQrcodeSize = 50.0;
  bool isQrCodesTextCleared = true;

  void setShowQrcodeWidget(bool flag, String qrData) {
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
    qrFocusNodes.add(FocusNode());
    qrcodeControllers.add(TextEditingController());
    qrFocusNodes[selectedQRCodeIndex].requestFocus();
  }

  void handleResizeGesture(DragUpdateDetails details, int? qrIndex) {
    if (selectedQRCodeIndex == qrIndex) {
      final newQrcodeSize = updateQrcodeSize[selectedQRCodeIndex] + details.delta.dx;

      updateQrcodeSize[selectedQRCodeIndex] = newQrcodeSize >= minQrcodeSize ? newQrcodeSize : minQrcodeSize;
    }
    notifyListeners();
  }

  void updateQrcodeInputData(String value) {
    qrCodes[selectedQRCodeIndex] = value;
    notifyListeners();
  }

  void deleteQRCode(int qrCodeIndex) {
    commonModel.clearAllContainerBorder();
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

      if (qrCodeIndex < qrFocusNodes.length) {
        qrFocusNodes.removeAt(qrCodeIndex);
      }
      qrcodeBorder = false;
    }
    notifyListeners();
  }
}
