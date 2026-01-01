import 'package:flutter/material.dart';

class QrcodeState {
  final List<String> qrCodes;
  final List<Offset> qrCodeOffsets;
  final List<TextEditingController> qrcodeControllers;
  final List<double> updateQrcodeSize;
  final List<bool> isQrcodeLock;
  final bool showQrcodeWidget;
  final bool showQrcodeContainerFlag;
  final int selectedQRCodeIndex;

  QrcodeState({
    required this.qrCodes,
    required this.qrCodeOffsets,
    required this.qrcodeControllers,
    required this.updateQrcodeSize,
    required this.isQrcodeLock,
    required this.showQrcodeWidget,
    required this.showQrcodeContainerFlag,
    required this.selectedQRCodeIndex,
  });

  factory QrcodeState.empty() {
    return QrcodeState(
      qrCodes: [],
      qrCodeOffsets: [],
      qrcodeControllers: [],
      updateQrcodeSize: [],
      isQrcodeLock: [],
      showQrcodeWidget: false,
      showQrcodeContainerFlag: false,
      selectedQRCodeIndex: -1,
    );
  }

  QrcodeState copyWith({
    List<String>? qrCodes,
    List<Offset>? qrCodeOffsets,
    List<FocusNode>? qrFocusNodes,
    List<TextEditingController>? qrcodeControllers,
    List<double>? updateQrcodeSize,
    List<bool>? isQrcodeLock,
    bool? showQrcodeWidget,
    bool? showQrcodeContainerFlag,
    bool? qrcodeBorder,
    int? selectedQRCodeIndex,
  }) {
    return QrcodeState(
      qrCodes: qrCodes ?? List.from(this.qrCodes),
      qrCodeOffsets: qrCodeOffsets ?? List.from(this.qrCodeOffsets),
      qrcodeControllers: qrcodeControllers ?? List.from(this.qrcodeControllers),
      updateQrcodeSize: updateQrcodeSize ?? List.from(this.updateQrcodeSize),
      isQrcodeLock: isQrcodeLock ?? List.from(this.isQrcodeLock),
      showQrcodeWidget: showQrcodeWidget ?? this.showQrcodeWidget,
      showQrcodeContainerFlag: showQrcodeContainerFlag ?? this.showQrcodeContainerFlag,
      selectedQRCodeIndex: selectedQRCodeIndex ?? this.selectedQRCodeIndex,
    );
  }
}
