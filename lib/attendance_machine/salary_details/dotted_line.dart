import 'dart:math';
import 'package:flutter/material.dart';

class DashedTableBorder extends TableBorder {
  final double dashWidth;
  final double dashSpace;

  DashedTableBorder({
    this.dashWidth = 4.0,
    this.dashSpace = 4.0,
    BorderSide top = BorderSide.none,
    BorderSide left = BorderSide.none,
    BorderSide right = BorderSide.none,
    BorderSide bottom = BorderSide.none,
    BorderSide horizontalInside = BorderSide.none,
    BorderSide verticalInside = BorderSide.none,
  }) : super(
          top: top,
          left: left,
          right: right,
          bottom: bottom,
          horizontalInside: horizontalInside,
          verticalInside: verticalInside,
        );

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    required Iterable<double> columns,
    required Iterable<double> rows,
  }) {
    // 绘制外边框
    if (top.style == BorderStyle.solid) {
      _drawDashedLine(canvas, Offset(rect.left, rect.top), Offset(rect.right, rect.top), top);
    }
    if (bottom.style == BorderStyle.solid) {
      _drawDashedLine(canvas, Offset(rect.left, rect.bottom), Offset(rect.right, rect.bottom), bottom);
    }
    if (left.style == BorderStyle.solid) {
      _drawDashedLine(canvas, Offset(rect.left, rect.top), Offset(rect.left, rect.bottom), left);
    }
    if (right.style == BorderStyle.solid) {
      _drawDashedLine(canvas, Offset(rect.right, rect.top), Offset(rect.right, rect.bottom), right);
    }

    // 绘制内部水平线
    if (horizontalInside.style == BorderStyle.solid) {
      for (final row in rows) {
        _drawDashedLine(
            canvas, Offset(rect.left, rect.top + row), Offset(rect.right, rect.top + row), horizontalInside);
      }
    }

    // 绘制内部垂直线
    if (verticalInside.style == BorderStyle.solid) {
      for (final column in columns) {
        _drawDashedLine(
            canvas, Offset(rect.left + column, rect.top), Offset(rect.left + column, rect.bottom), verticalInside);
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, BorderSide side) {
    final paint = side.toPaint();
    final totalLength = (start - end).distance;

    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final magnitude = sqrt(dx * dx + dy * dy);
    final direction = Offset(dx / magnitude, dy / magnitude);

    double distance = 0;
    while (distance < totalLength) {
      final currentStart = start + direction * distance;
      final segmentLength = dashWidth;
      distance += segmentLength;

      if (distance > totalLength) {
        distance = totalLength;
      }

      final currentEnd = start + direction * distance;
      canvas.drawLine(currentStart, currentEnd, paint);
      distance += dashSpace;
    }
  }
}
