import 'package:flutter/material.dart';
import '../../../../../../utility/constants/global_variable.dart';

class WidgetTracker {
  final String type;
  final int index;
  final Offset position;
  final Size size;
  final bool isSelected;
  final bool showBorder;

  WidgetTracker({
    required this.type,
    required this.index,
    required this.position,
    required this.size,
    required this.isSelected,
    required this.showBorder,
  });
}

class HorizontalRulerPainter extends CustomPainter {
  final List<WidgetTracker> widgets;
  final double paperWidth;
  final double canvasWidth;

  HorizontalRulerPainter({required this.widgets, required this.paperWidth, required this.canvasWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;

    // scale text number
    final textPainter = TextPainter(textAlign: TextAlign.center, textDirection: TextDirection.ltr);

    //  Draw main ruler ticks scale line
    final double scale = canvasWidth / paperWidth;

    for (double x = 0; x <= paperWidth; x += 1) {
      final pixelX = x * scale;
      final isMajor = x % 10 == 0;

      // Tick line (major = 10px, minor = 5px)
      canvas.drawLine(Offset(pixelX, size.height), Offset(pixelX, size.height - (isMajor ? 10 : 5)), paint);

      if (isMajor) {
        textPainter.text = TextSpan(
          text: (x.toInt() % 100).toString(),
          //text: x.toInt().toString(),
          style: const TextStyle(fontSize: 10, color: Colors.black),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(pixelX - textPainter.width / 2, size.height - 20),
        );
      }
    }

    // Draw guide lines for all selected widgets
    for (final widget in widgets) {
      if (widget.isSelected && widget.showBorder) {
        final guidePaint = Paint()
          ..color = Colors.blue
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

        final left = widget.position.dx;
        final right = left + widget.size.width;

        // Left vertical line
        canvas.drawLine(Offset(left + 5, 0), Offset(left + 5, size.height), guidePaint);

        // Right vertical line
        canvas.drawLine(Offset(right + 5, 0), Offset(right + 5, size.height), guidePaint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class VerticalRulerPainter extends CustomPainter {
  final List<WidgetTracker> widgets;
  final double paperHeight;
  final double canvasHeight;

  VerticalRulerPainter({required this.widgets, required this.paperHeight, required this.canvasHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;

    // scale text number
    final textPainter = TextPainter(textAlign: TextAlign.center, textDirection: TextDirection.ltr);

    //  Draw main ruler ticks scale line
    final double scale = canvasHeight / paperHeight;

    for (double y = 0; y <= paperHeight; y += 1) {
      final pixelY = y * scale;
      final isMajor = y % 10 == 0;

      // Tick line (major = 10px, minor = 5px)
      canvas.drawLine(Offset(size.width, pixelY), Offset(size.width - (isMajor ? 10 : 5), pixelY), paint);

      if (isMajor) {
        textPainter.text = TextSpan(
          text: y.toInt().toString(),
          style: const TextStyle(fontSize: 10, color: Colors.black),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(size.width - textPainter.width - 8, pixelY - textPainter.height / 2),
        );
      }
    }

    // Draw guide lines for all selected widgets
    for (final widget in widgets) {
      if (widget.isSelected && widget.showBorder) {
        final guidePaint = Paint()
          ..color = Colors.blue
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

        final top = widget.position.dy;
        final bottom = top + widget.size.height;

        // Top horizontal line
        canvas.drawLine(Offset(0, top + 5), Offset(size.width, top + 5), guidePaint);

        // Bottom horizontal line
        canvas.drawLine(Offset(0, bottom + 5), Offset(size.width, bottom + 5), guidePaint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

List<WidgetTracker> getAllWidgets(BuildContext context) {
  final widgets = <WidgetTracker>[];

  // Text widgets
  for (var i = 0; i < textCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'text',
      index: i,
      position: textCodeOffsets[i],
      size: Size(updateTextWidthSize[i] - 2, updateTextHeightSize[i] - 2),
      isSelected: selectedTextIndex == i,
      showBorder: textBorder,
    ));
  }

  // Barcode widgets
  for (var i = 0; i < barCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'barcode',
      index: i,
      position: barCodeOffsets[i],
      size: Size(updateBarcodeWidth[i] - 2, updateBarcodeHeight[i] - 2),
      isSelected: selectedBarCodeIndex == i,
      showBorder: barcodeBorder,
    ));
  }

  // QR Code widgets
  for (var i = 0; i < qrCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'qrcode',
      index: i,
      position: qrCodeOffsets[i],
      size: Size(updateQrcodeSize[i] + 2, updateQrcodeSize[i] + 2),
      isSelected: selectedQRCodeIndex == i,
      showBorder: qrcodeBorder,
    ));
  }

  // Image widgets
  for (var i = 0; i < imageCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'image',
      index: i,
      position: imageOffsets[i],
      size: Size(updateImageSize[i] - 2, updateImageSize[i] - 2),
      isSelected: selectedImageIndex == i,
      showBorder: imageBorder,
    ));
  }

  // Shape widgets
  for (var i = 0; i < shapeCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'shape',
      index: i,
      position: shapeOffsets[i],
      size: Size(updateShapeWidth[i] + 2, updateShapeHeight[i] + 2),
      isSelected: selectedShapeIndex == i,
      showBorder: shapeBorder,
    ));
  }

  // Emoji widgets
  for (var i = 0; i < emojiCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'emoji',
      index: i,
      position: emojiCodeOffsets[i],
      size: Size(updatedEmojiWidth[i] - 2, updatedEmojiWidth[i] - 2),
      isSelected: selectedEmojiIndex == i,
      showBorder: emojiBorder,
    ));
  }

  // Table widgets
  for (var i = 0; i < tableCodes.length; i++) {
    // Calculate total table width
    double totalTableWidth = 0;
    for (var colWidth in tablesColumnWidths[i]) {
      totalTableWidth += colWidth;
    }

    // Calculate total table height
    double totalTableHeight = 0;
    for (var rowHeight in tablesRowHeights[i]) {
      totalTableHeight += rowHeight;
    }

    widgets.add(WidgetTracker(
      type: 'table',
      index: i,
      position: tableOffsets[i],
      size: Size(totalTableWidth + 2, totalTableHeight + 2),
      isSelected: selectedTableIndex == i,
      showBorder: tableBorder,
    ));
  }

  // Line widgets
  for (var i = 0; i < lineCodes.length; i++) {
    widgets.add(WidgetTracker(
      type: 'line',
      index: i,
      position: lineOffsets[i],
      size: Size(updateLineWidth[i] + 5, updateSliderLineWidth[i]),
      isSelected: selectedLineCodeIndex == i,
      showBorder: lineBorder,
    ));
  }

  return widgets;
}
