
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'barcode_editing_container.dart';
import 'main/thermal_printer/created_level_main.dart';

class QrcodeContainer extends StatefulWidget {
  final String qrcodeData;
  int? qrIndex;

  QrcodeContainer({super.key, required this.qrcodeData, this.qrIndex});

  @override
  State<QrcodeContainer> createState() => _QrcodeContainerState();
}

class _QrcodeContainerState extends State<QrcodeContainer> {
  double qrcodeSize = 100.0;
  double minQrcodeSize = 50.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              border: qrcodeBorderWidget
                  ? Border.all(
                  color: selectedQRCodeIndex == widget.qrIndex
                      ? Colors.blue
                      : Colors.transparent,
                  width: 2.0)
                  : null),
          child: QrImageView(
            data: widget.qrcodeData,
            backgroundColor: Colors.transparent,
            version: QrVersions.auto,
            //size: qrcodeSize,
            size: updateQrcodeSize[widget.qrIndex!],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.qrIndex);
            },
            child: Visibility(
              visible: selectedQRCodeIndex == widget.qrIndex
                  ? qrcodeBorderWidget
                  : false,
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset('assets/icons/zoom_icon.png'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleResizeGesture(DragUpdateDetails details, int? qrIndex) {
    if (selectedQRCodeIndex == qrIndex) {
      setState(() {
        final newQrcodeSize =
            updateQrcodeSize[selectedQRCodeIndex] + details.delta.dx;

        updateQrcodeSize[selectedQRCodeIndex] =
        newQrcodeSize >= minQrcodeSize ? newQrcodeSize : minQrcodeSize;
      });
    }
  }
}