import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class QrcodeWidgetClass extends StatelessWidget {
  final String qrcodeData;
  final double qrSize;
  final int qrIndex;

  const QrcodeWidgetClass({
    super.key,
    required this.qrcodeData,
    required this.qrIndex,
    required this.qrSize,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMultiSelectEnabled
        ? selectedWidgetIndices.contains(qrIndex + textCodeOffsets.length + barCodeOffsets.length)
        : selectedQRCodeIndex == qrIndex && qrcodeBorder;

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 2)),
          child: QrImageView(
            padding: const EdgeInsets.all(5),
            data: qrcodeData,
            backgroundColor: Colors.transparent,
            size: qrSize,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              if (isQrcodeLock[qrIndex]) return;
              context.qrCodeProvider.handleResizeGesture(details, qrIndex);
            },
            onPanEnd: (_) => context.qrCodeProvider.saveCurrentQrcodeState(),
            child: Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
              child: Visibility(
                visible: !isMultiSelectEnabled && (selectedQRCodeIndex == qrIndex && qrcodeBorder),
                child: isQrcodeLock[qrIndex]
                    ? SvgPicture.asset(DIcons.lockWidget, width: 20, height: 20)
                    : Image.asset(DImages.widgetZoomIcon, width: 24, height: 24),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
