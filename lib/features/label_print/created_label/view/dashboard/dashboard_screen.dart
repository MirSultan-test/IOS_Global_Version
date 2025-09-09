import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'widgets/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'widgets/text_editing_widget.dart';
import '../../common_function/label_inputfield_dialog.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/line_widget.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/emoji_widget.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/shape_widget.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/table_widget.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/qrcode_widget.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/ruler_scale/ruler_scale.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/dashboard/widgets/image_take_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.paperWidth, required this.paperHeight});
  final int paperWidth;
  final int paperHeight;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.dashBoardProvider
          .calculateLabelDimensions(context: context, paperWidth: widget.paperWidth, paperHeight: widget.paperHeight);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final widgets = getAllWidgets(context);
    return Consumer<DashboardProvider>(
      builder: (context, dshProvider, child) {
        return SizedBox(
          height: 0.52.sh,
          child: Stack(
            children: [
              /// Background
              Container(color: Colors.grey.shade100),

              /// Canvas Area
              Padding(
                padding: REdgeInsets.symmetric(horizontal: 22),
                child: Center(
                  child: context.dataSaveProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : RepaintBoundary(
                          key: dshProvider.globalKey,
                          child: InkWell(
                            onTap: () => context.commonProvider.clearAllContainerBorder(),
                            child: Container(
                              width: dshProvider.selectWidth,
                              height: dshProvider.selectHeight,
                              decoration: const BoxDecoration(color: Colors.white),
                              child: Stack(
                                children: [
                                  /// show server background image
                                  if (showBackgroundImageWidget)
                                    Container(
                                        width: dshProvider.selectWidth,
                                        height: dshProvider.selectHeight,
                                        color: Colors.transparent,
                                        padding: EdgeInsets.all(4),
                                        child: selectedImage != null ? Image.memory(selectedImage!, fit: BoxFit.cover) : null),

                                  /// show local background image
                                  if (showLocalBackgroundImageWidget)
                                    Container(
                                        width: dshProvider.selectWidth,
                                        height: dshProvider.selectHeight,
                                        color: Colors.transparent,
                                        padding: EdgeInsets.all(4),
                                        child: localBackgroundImage != null
                                            ? Image.memory(localBackgroundImage!, fit: BoxFit.cover)
                                            : null),

                                  /// show line data
                                  if (showLineWidget)
                                    for (var i = 0; i < lineCodes.length; i++) lineWidgetDataModel(context, i),

                                  /// Shape widget data
                                  if (showShapeWidget)
                                    for (var i = 0; i < shapeCodes.length; i++) shapeWidgetDataModel(context, i),

                                  /// Emoji widget data
                                  if (showEmojiWidget)
                                    for (var i = 0; i < emojiCodes.length; i++) emojiWidgetDataModel(context, i),

                                  /// Table widget data
                                  if (showTableWidget)
                                    for (var i = 0; i < tableCodes.length; i++) tableWidgetDataModel(context, i),

                                  /// Image widget data
                                  if (showImageWidget)
                                    for (var i = 0; i < imageCodes.length; i++) imageWidgetDataModel(context, i),

                                  /// Qrcode widget data
                                  if (showQrcodeWidget)
                                    for (var i = 0; i < qrCodes.length; i++) qrcodeWidgetDataModel(context, i),

                                  /// Barcode widget Data
                                  if (showBarcodeWidget)
                                    for (var i = 0; i < barCodes.length; i++) barcodeWidgetDataModel(context, i),

                                  /// Text widget Data
                                  if (showTextEditingWidget)
                                    for (var i = 0; i < textCodes.length; i++) textWidgetDataModel(context, i),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              // Top Horizontal Ruler
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 24,
                  padding: EdgeInsets.only(right: 2),
                  width: dshProvider.scaleWidth,
                  child: CustomPaint(
                    painter: HorizontalRulerPainter(
                      widgets: widgets,
                      paperWidth: mainPaperWidth.toDouble(),
                      canvasWidth: dshProvider.scaleWidth,
                    ),
                  ),
                ),
              ),

              /// Left Vertical Ruler
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 24,
                  padding: EdgeInsets.only(right: 2),
                  //height: dshProvider.scaleHeight,
                  height: dshProvider.selectHeight,
                  child: CustomPaint(
                    painter: VerticalRulerPainter(
                      widgets: widgets,
                      paperHeight: mainPaperHeight.toDouble(),
                      //canvasHeight: dshProvider.scaleHeight,
                      canvasHeight: dshProvider.selectHeight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Text Widget
  Positioned textWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: textCodeOffsets[index].dx,
      top: textCodeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          if (checkTextIdentifyWidget[index] == "text") {
            context.commonProvider.showBorderContainerFlag('text', true, index);
          } else if (checkTextIdentifyWidget[index] == "time") {
            context.commonProvider.showBorderContainerFlag('time', true, index);
          } else if (checkTextIdentifyWidget[index] == "serial") {
            context.commonProvider.showBorderContainerFlag('serial', true, index);
          }
        },
        onDoubleTap: () {
          if (textBorder == true) {
            if (checkTextIdentifyWidget[index] == "text") {
              inputFieldDialog(
                context: context,
                inputControllers: textControllers,
                selectIndex: selectedTextIndex,
                listCodes: textCodes,
                onChanged: (value) {
                  context.textProvider.inoutText(value);
                },
              );
            }
          }
        },
        child: Transform.rotate(
          angle: -textContainerRotations[index],
          child: TextWidgetClass(
            textIndex: index,
            labelText: "${prefixNumber[index]} ${textCodes[index]} ${suffixNumber[index]}",
            textWidthSize: updateTextWidthSize[index],
            textHeightSize: updateTextHeightSize[index],
            isBold: updateTextBold[index],
            isItalic: updateTextItalic[index],
            isUnderline: updateTextUnderline[index],
            textAlignment: updateTextAlignment[index],
            textFontSize: updateTextFontSize[index],
            fontFamily: textSelectedFontFamily[index],
          ),
        ),
      ),
    );
  }

  /// Barcode widget
  Positioned barcodeWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: barCodeOffsets[index].dx,
      top: barCodeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('barcode', true, index);
        },
        onDoubleTap: () {
          if (barcodeBorder == true) {
            !context.barcodeProvider.isCheckedBarSerialNumber
                ? inputFieldDialog(
                    context: context,
                    inputControllers: barcodeControllers,
                    selectIndex: selectedBarCodeIndex,
                    listCodes: barCodes,
                    onChanged: (value) {
                      context.barcodeProvider.updateBarcodeInputData(value: value);
                    },
                  )
                : DSnackBar.informationSnackBar(title: "Serial and general barcode can't use together select anyone.");
          }
        },
        child: Transform.rotate(
          angle: -barCodesContainerRotations[index],
          child: BarcodeWidgetClass(
            barcodeData: context.barcodeProvider.isCheckedBarSerialNumber
                ? "${prefixNumber[index]} ${barCodes[index]} ${suffixNumber[index]}"
                : barCodes[index],
            brIndex: index,
            encodingType: barEncodingType[index],
            barcodeWidth: updateBarcodeWidth[index],
            barcodeHeight: updateBarcodeHeight[index],
            barTextFontSize: barTextFontSize[index],
            barIsBold: barTextBold[index],
            barIsItalic: barTextItalic[index],
            barIsUnderline: barTextUnderline[index],
          ),
        ),
      ),
    );
  }

  /// Qrcode widget
  Positioned qrcodeWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: qrCodeOffsets[index].dx,
      top: qrCodeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('qrcode', true, index);
        },
        onDoubleTap: () {
          if (qrcodeBorder == true) {
            inputFieldDialog(
              context: context,
              inputControllers: qrcodeControllers,
              selectIndex: selectedQRCodeIndex,
              listCodes: qrCodes,
              onChanged: (value) {
                context.qrcodeProvider.updateQrcodeInputData(value);
              },
            );
          }
        },
        child: QrcodeWidgetClass(
          qrIndex: index,
          qrcodeData: qrCodes[index],
          qrSize: updateQrcodeSize[index],
        ),
      ),
    );
  }

  /// Table widget
  Positioned tableWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: tableOffsets[index].dx,
      top: tableOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        child: TableWidgetClass(
          tableIndex: index,
        ),
      ),
    );
  }

  /// Image widget
  Positioned imageWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: imageOffsets[index].dx,
      top: imageOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('image', true, index);
        },
        child: Transform.rotate(
          angle: -imageCodesContainerRotations[index],
          child: ImagesTakeWidgetClass(
            imageIndex: index,
            imageDate: imageCodes[index],
          ),
        ),
      ),
    );
  }

  /// Emoji section
  Positioned emojiWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: emojiCodeOffsets[index].dx,
      top: emojiCodeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('emoji', true, index);
        },
        child: Transform.rotate(
          angle: -emojiCodesContainerRotations[index],
          child: EmojiWidgetClass(iconIndex: index),
        ),
      ),
    );
  }

  /// Shape section
  Positioned shapeWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: shapeOffsets[index].dx,
      top: shapeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('shape', true, index);
        },
        child: Transform.rotate(
          angle: -shapeCodesContainerRotations[index],
          child: ShapeWidgetClass(
            shapeIndex: index,
            figureLineWidth: updateShapeLineWidthSize[index],
            isSquare: isSquareUpdate[index],
            isRoundSquare: isRoundSquareUpdate[index],
            isCircular: isCircularUpdate[index],
            isOvalCircular: isOvalCircularUpdate[index],
          ),
        ),
      ),
    );
  }

  /// Line section
  Widget lineWidgetDataModel(BuildContext context, int index) {
    return Positioned(
      left: lineOffsets[index].dx,
      top: lineOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          context.commonProvider.movingWidget(details);
        },
        onTapDown: (details) async {
          context.commonProvider.showBorderContainerFlag('line', true, index);
        },
        child: Transform.rotate(
          angle: -lineCodesContainerRotations[index],
          child: LineWidgetContainerClass(
            selectIndex: index,
            borderLineWidth: updateSliderLineWidth[index],
            isDottedLine: isDottedLineUpdate[index],
          ),
        ),
      ),
    );
  }
}
