import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/global_variable.dart';

class LineWidgetContainerClass extends StatelessWidget {
  final double borderLineWidth;
  final bool isDottedLine;
  final int selectIndex;
  const LineWidgetContainerClass({
    super.key,
    required this.selectIndex,
    required this.borderLineWidth,
    required this.isDottedLine,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: updateLineWidth[selectIndex],
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: lineBorder
                  ? Border.all(
                  color: selectedLineCodeIndex == selectIndex ? Colors.blue : Colors.transparent, width: 2.0)
                  : null),
          child: isDottedLine
              ? DottedLine(
            lineThickness: borderLineWidth,
            alignment: WrapAlignment.start,
            dashColor: Colors.black,
            lineLength: updateLineWidth[selectIndex],
          )
              : Divider(
            color: Colors.black,
            thickness: borderLineWidth,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 5,
          child: GestureDetector(
            onPanUpdate: (details) {
              context.lineProvider.handleResizeGesture(details, selectIndex);
            },
            child: SizedBox(
              width: 24.w,
              height: 24.h,
              child: lineBorder
                  ? selectedLineCodeIndex == selectIndex
                  ? Image.asset('assets/icons/zoom_icon.png')
                  : null
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
