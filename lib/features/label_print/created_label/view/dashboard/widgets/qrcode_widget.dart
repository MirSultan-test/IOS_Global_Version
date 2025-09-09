import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../../utility/constants/image_string.dart';
import '../../../../../../utility/constants/global_variable.dart';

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
          decoration: BoxDecoration(
            border: Border.all(color: isSelected ? Colors.blue : Colors.transparent, width: 3),
          ),
          child: QrImageView(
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
              context.qrcodeProvider.handleResizeGesture(details, qrIndex);
            },
            child: Visibility(
              visible: !isMultiSelectEnabled && (selectedQRCodeIndex == qrIndex && qrcodeBorder),
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset(DImages.widgetZoomIcon),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
