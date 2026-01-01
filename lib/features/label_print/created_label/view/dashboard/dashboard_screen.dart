import 'widgets/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'widgets/text_editing_widget.dart';
import '../../provider/multiple_widget_provider.dart';
import '../../common_function/label_inputfield_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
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
      context.dashBoardProvider.calculateLabelDimensions(
          context: context, paperWidth: widget.paperWidth, paperHeight: widget.paperHeight);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final widgets = getAllWidgets(context);
    return Consumer<DashboardProvider>(
      builder: (context, dshProvider, child) {
        return SizedBox(
          height: 0.50.sh,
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
                            onTap: () => context.commonProvider.clearAllBorder(),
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
                                        child: selectedImage != null
                                            ? Image.memory(selectedImage!, fit: BoxFit.cover)
                                            : null),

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

                                  /// Image widget data
                                  if (showImageWidget)
                                    for (var i = 0; i < imageCodes.length; i++)
                                      imageWidgetDataModel(context, i),

                                  /// Shape widget data
                                  if (showShapeWidget)
                                    for (var i = 0; i < shapeCodes.length; i++)
                                      shapeWidgetDataModel(context, i),

                                  /// Emoji widget data
                                  if (showEmojiWidget)
                                    for (var i = 0; i < emojiCodes.length; i++)
                                      emojiWidgetDataModel(context, i),

                                  /// Table widget data
                                  if (showTableWidget)
                                    for (var i = 0; i < tableCodes.length; i++)
                                      tableWidgetDataModel(context, i),

                                  /// show line data
                                  if (showLineWidget)
                                    for (var i = 0; i < lineCodes.length; i++)
                                      lineWidgetDataModel(context, i),

                                  /// Qrcode widget data
                                  if (showQrcodeWidget)
                                    for (var i = 0; i < qrCodes.length; i++)
                                      qrcodeWidgetDataModel(context, i),

                                  /// Barcode widget Data
                                  if (showBarcodeWidget)
                                    for (var i = 0; i < barCodes.length; i++)
                                      barcodeWidgetDataModel(context, i),

                                  /// Text widget Data
                                  if (showTextEditingWidget)
                                    for (var i = 0; i < textCodes.length; i++)
                                      textWidgetDataModel(context, i),

                                  /// For group selection
                                  if (isMultiSelectEnabled && selectedWidgetIndices.isNotEmpty) ...[
                                    Consumer<MultipleWidgetProvider>(
                                      builder: (context, provider, _) {
                                        final boundingBox = provider.getMultiSelectBoundingBox();
                                        if (boundingBox == null) return SizedBox.shrink();

                                        return Positioned(
                                          left: boundingBox.left,
                                          top: boundingBox.top,
                                          child: IgnorePointer(
                                            child: Container(
                                              width: boundingBox.width,
                                              height: boundingBox.height,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: DColors.primary,
                                                  width: 2,
                                                  strokeAlign: BorderSide.strokeAlignOutside,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              /// Top Horizontal Ruler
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
    final rotation = textContainerRotations[index];
    final pos = getPositionByRotation(rotation: rotation, offset: textCodeOffsets[index]);
    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isTextLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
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
                  context.textEditingProvider.inoutText(value);
                },
              );
            }
          }
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            if (checkTextIdentifyWidget[index] == "text") {
              context.commonProvider.showBorderContainerFlag('text', true, index);
            } else if (checkTextIdentifyWidget[index] == "time") {
              context.commonProvider.showBorderContainerFlag('time', true, index);
            } else if (checkTextIdentifyWidget[index] == "serial") {
              context.commonProvider.showBorderContainerFlag('serial', true, index);
            }
          }
        },
        onPanEnd: (_) => context.textEditingProvider.saveCurrentTextWidgetState(),
        child: TextWidgetClass(
          textIndex: index,
          labelText:
              "${prefixNumber.isNotEmpty ? prefixNumber[index] : ""} ${textCodes.isNotEmpty ? textCodes[index] : ""} ${suffixNumber.isNotEmpty ? suffixNumber[index] : ""}",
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
    );
  }

  /// Barcode widget
  Positioned barcodeWidgetDataModel(BuildContext context, int index) {
    final rotation = barCodesContainerRotations[index];
    final pos = getPositionByRotation(rotation: rotation, offset: barCodeOffsets[index]);
    final globalIndex = textCodeOffsets.length + index;

    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isBarcodeLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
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
                : DSnackBar.informationSnackBar(
                    title: "Serial and general barcode can't use together select anyone.");
          }
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('barcode', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.barcodeProvider.saveCurrentBarcodeState(),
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
          drawText: drawText[index],
        ),
      ),
    );
  }

  /// Qrcode widget
  Positioned qrcodeWidgetDataModel(BuildContext context, int index) {
    final globalIndex = textCodeOffsets.length + barCodeOffsets.length + index;
    return Positioned(
      left: qrCodeOffsets[index].dx,
      top: qrCodeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isQrcodeLock[index]) return;
          context.commonProvider.movingWidget(details: details);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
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
                context.qrCodeProvider.updateQrcodeInputData(value);
              },
            );
          }
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('qrcode', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.qrCodeProvider.saveCurrentQrcodeState(),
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
    final rotation = (index < tableContainerRotations.length) ? tableContainerRotations[index] : 0.0;
    final pos = getPositionByRotation(rotation: rotation, offset: tableOffsets[index]);
    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isTableLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
          context.commonProvider.showBorderContainerFlag('table', true, index);
        },
        onPanEnd: (_) => context.tableProvider.saveCurrentTableState(),
        child: TableWidgetClass(tableIndex: index),
      ),
    );
  }

  /// Image widget
  Positioned imageWidgetDataModel(BuildContext context, int index) {
    final rotation = imageCodesContainerRotations[index];
    final pos = getPositionByRotation(rotation: rotation, offset: imageOffsets[index]);
    final globalIndex =
        textCodeOffsets.length + barCodeOffsets.length + qrCodeOffsets.length + tableOffsets.length + index;

    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isImageLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
          context.commonProvider.showBorderContainerFlag('image', true, index);
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('image', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.imageTakeProvider.saveCurrentImageState(),
        child: ImagesTakeWidgetClass(
          imageIndex: index,
          imageDate: imageCodes[index],
        ),
      ),
    );
  }

  /// Emoji section
  Positioned emojiWidgetDataModel(BuildContext context, int index) {
    final rotation = emojiCodesContainerRotations[index];
    final pos = getPositionByRotation(rotation: rotation, offset: emojiCodeOffsets[index]);
    final globalIndex = textCodeOffsets.length +
        barCodeOffsets.length +
        qrCodeOffsets.length +
        tableOffsets.length +
        imageOffsets.length +
        index;

    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isEmojiLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
          context.commonProvider.showBorderContainerFlag('emoji', true, index);
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('emoji', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.emojiProvider.saveCurrentEmojiState(),
        child: EmojiWidgetClass(iconIndex: index),
      ),
    );
  }

  /// Shape section
  Positioned shapeWidgetDataModel(BuildContext context, int index) {
    final globalIndex = textCodeOffsets.length +
        barCodeOffsets.length +
        qrCodeOffsets.length +
        tableOffsets.length +
        imageOffsets.length +
        emojiCodeOffsets.length +
        index;
    return Positioned(
      left: shapeOffsets[index].dx,
      top: shapeOffsets[index].dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isShapeLock[index]) return;
          context.commonProvider.movingWidget(details: details);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
          context.commonProvider.showBorderContainerFlag('shape', true, index);
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('shape', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.shapeProvider.saveCurrentShapeState(),
        child: ShapeWidgetClass(
          shapeIndex: index,
          figureLineWidth: updateShapeLineWidthSize[index],
          isSquare: isSquareUpdate[index],
          isRoundSquare: isRoundSquareUpdate[index],
          isCircular: isCircularUpdate[index],
          isOvalCircular: isOvalCircularUpdate[index],
        ),
      ),
    );
  }

  /// Line section
  Widget lineWidgetDataModel(BuildContext context, int index) {
    final rotation = lineCodesContainerRotations[index];
    final pos = getPositionByRotation(rotation: rotation, offset: lineOffsets[index]);
    final globalIndex = textCodeOffsets.length +
        barCodeOffsets.length +
        qrCodeOffsets.length +
        tableOffsets.length +
        imageOffsets.length +
        emojiCodeOffsets.length +
        shapeOffsets.length +
        index;

    return Positioned(
      top: pos["top"],
      left: pos["left"],
      right: pos["right"],
      bottom: pos["bottom"],
      child: GestureDetector(
        onPanUpdate: (details) {
          if (isLineLock[index]) return;
          context.commonProvider.movingWidget(details: details, rotation: rotation);
        },
        onTapDown: (details) {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) return;
          context.commonProvider.showBorderContainerFlag('line', true, index);
        },
        onTap: () {
          if (isMultiSelectEnabled || selectedWidgetIndices.isNotEmpty) {
            context.commonProvider.showBorderContainerFlag('line', true, globalIndex);
          }
        },
        onPanEnd: (_) => context.lineProvider.saveCurrentLineWidgetState(),
        child: LineWidgetContainerClass(
          lineIndex: index,
          borderLineWidth: updateSliderLineWidth[index],
          isDottedLine: isDottedLineUpdate[index],
        ),
      ),
    );
  }

  /// Return position
  Map<String, double?> getPositionByRotation({required double rotation, required Offset offset}) {
    double? top, left, right, bottom;

    switch (rotation) {
      case 0:
        top = offset.dy;
        left = offset.dx;
        break;
      case 1:
        top = offset.dy;
        right = offset.dx;
        break;
      case 2:
        right = offset.dx;
        bottom = offset.dy;
        break;
      case 3:
        bottom = offset.dy;
        left = offset.dx;
        break;
    }

    return {
      "top": top,
      "left": left,
      "right": right,
      "bottom": bottom,
    };
  }
}
