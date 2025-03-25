import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';

class FigureContainer extends StatefulWidget {
  double figureLineWidth;
  int selectIndex;
  bool isRectangale;
  bool isRoundRectangale;
  bool isCircularFixed;
  bool isCircularNotFixed;
  FigureContainer({super.key,required this.figureLineWidth,required this.selectIndex,required this.isRectangale,
    required this.isRoundRectangale,required this.isCircularFixed,required this.isCircularNotFixed,});

  @override
  State<FigureContainer> createState() => _FigureContainerState();
}

class _FigureContainerState extends State<FigureContainer> {

  /*double figureLineWidth = 60;
  double figureLineHeight = 60;*/

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      if (widget.isRectangale)
        Container(
          margin:  REdgeInsets.all(5),
          decoration: BoxDecoration(
            border: figureBorderWidget
                ? Border.all(
                color: selectedFigureCodeIndex == widget.selectIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 3.0) : null) ,
          child: Container(
            width: updateFigureWidth[widget.selectIndex],
            height: fixedFigureSize ? updateFigureWidth[widget.selectIndex] :  updateFigureHeight[widget.selectIndex],
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              border: Border.all(color: Colors.black, width: widget.figureLineWidth),
            ),
          ),
        ),
      if (widget.isRoundRectangale)
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            border: figureBorderWidget
                ? Border.all(
                color: selectedFigureCodeIndex == widget.selectIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 3.0) : null) ,
          child: Container(
            width: updateFigureWidth[widget.selectIndex],
            height: fixedFigureSize ? updateFigureWidth[widget.selectIndex] : updateFigureHeight[widget.selectIndex],
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: widget.figureLineWidth),
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      if (widget.isCircularFixed)
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            border:figureBorderWidget
                ? Border.all(
                color: selectedFigureCodeIndex == widget.selectIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 3.0) : null) ,
          child: Container(
            width: updateFigureWidth[widget.selectIndex],
            height: updateFigureWidth[widget.selectIndex],
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: widget.figureLineWidth),
            ),
          ),
        ),
      if (widget.isCircularNotFixed)
        Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            border:figureBorderWidget
                ? Border.all(
                color: selectedFigureCodeIndex == widget.selectIndex
                    ? Colors.blue
                    : Colors.transparent,
                width: 3.0) : null) ,
          child: Container(
            width: updateFigureWidth[widget.selectIndex],
            height: updateFigureHeight[widget.selectIndex],
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.all(Radius.elliptical(updateFigureWidth[widget.selectIndex], updateFigureHeight[widget.selectIndex])),
              border: Border.all(color: Colors.black, width: widget.figureLineWidth),
            ),
          ),
        ),
      Positioned(
        right: 0,
        bottom: 0,
        child: GestureDetector(
          onPanUpdate: _handleResizeGesture,
          child: SizedBox(
            width: 20,
            height: 20,
            child: figureBorderWidget ?
            selectedFigureCodeIndex == widget.selectIndex ? Image.asset('assets/icons/zoom_icon.png') : null:null,
          ),
        ),
      ),
    ]);
  }

  void _handleResizeGesture(DragUpdateDetails details) {
    setState(() {
      final newWidth = updateFigureWidth[selectedFigureCodeIndex] + details.delta.dx;
      final newHeight = updateFigureHeight[selectedFigureCodeIndex] + details.delta.dy;
      const minWidth = 3.0;
      const minHeight = 3.0;

      if (newWidth >= minWidth) {
        updateFigureWidth[selectedFigureCodeIndex] = newWidth;
      } else {
        updateFigureWidth[selectedFigureCodeIndex] = minWidth;
      }

      if (newHeight >= minHeight) {
        updateFigureHeight[selectedFigureCodeIndex] = newHeight;
      } else {
        updateFigureHeight[selectedFigureCodeIndex] = minHeight;
      }
    });
  }
}
