import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_dashboard_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/created_label_widgets/line_container.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/local_database/insert_local_data_class.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/local_database/template_database_helper.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/model_class/local_main_widget_container_model.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/model_class/local_widget_container_model.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';
import 'package:sn_progress_dialog/progress_dialog.dart';
import 'dart:ui' as ui;
import '../../../ui/signin_screen.dart';
import '../../../utility/app_style.dart';
import '../../../ui/print_page_size.dart';
import '../../TextEditingContainer.dart';
import '../../background_image/api_integration.dart';
import '../../barcode_editing_container.dart';
import '../../custome_slider.dart';
import '../../figure_container.dart';
import '../../icon_section/icon_api_integration.dart';
import '../../icon_section/icon_database_helper.dart';
import '../../icon_section/icon_model_class.dart';
import '../../icon_section/show_emoji_container.dart';
import '../../images_take_container.dart';
import '../../qrcode_editing_container.dart';
import '../../save_function/model_class/server_main_container_model.dart';
import '../../save_function/server_function/insert_server_class.dart';
import '../../save_function/server_function/server_api_integration.dart';
import '../../save_reuseable_button.dart';
import '../../scanner.dart';
import '../../serial_number_container.dart';
import '../../variable.dart';
import '../../variable.dart' as v_image;
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../table_editing_container.dart';
import 'dot_model_page.dart';
import 'package:image/image.dart' as img;

class DotLevelPrinter extends StatefulWidget {
  final int? mainContainerId;
  final String? selectPlatform;
  final double? getContainerWidth;
  final double? getContainerHeight;

  const DotLevelPrinter({
    super.key,
    this.mainContainerId,
    this.selectPlatform,
    this.getContainerWidth,
    this.getContainerHeight,
  });

  @override
  DotLevelPrinterState createState() => DotLevelPrinterState();
}

class DotLevelPrinterState extends State<DotLevelPrinter> {
  static const platform = MethodChannel('com.github.Arifuljava:GrozziieBlutoothSDk:v1.0.1');

  final TextEditingController widthController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  GlobalKey globalKey = GlobalKey();

  Uint8List? imageData;
  String value = "";

  int sdkPaperSizeWidth = 10;
  int sdkPaperSizeHeight = 10;
  double getLabelWidth = 0;
  double getLabelHeight = 0;
  double nowLabelWidth = 0;

  double showLabelWidth = 0;
  double showLabelHeight = 0;

  double screenHeightL = 0;

  void _getHeightWidth(int paperSizeWidth, int paperSizeHeight, double limitationX) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenHeightHalf = (screenHeight - screenHeight * 0.2) / 2;
    int screenWidthInt = screenWidth.floor();
    sdkPaperSizeWidth = paperSizeWidth;
    sdkPaperSizeHeight = paperSizeHeight;
    nowLabelWidth = screenWidthInt - 10;
    double limitation = limitationX;
    double nowLabelHeight = 100;
    double zoomX = paperSizeWidth / paperSizeHeight;
    nowLabelHeight = (nowLabelWidth / zoomX);
    if (nowLabelHeight > limitation * nowLabelWidth) {
      nowLabelHeight = (limitation * nowLabelWidth);
      nowLabelWidth = (nowLabelHeight * zoomX);
    }
    if (nowLabelHeight > screenHeightHalf) {
      nowLabelHeight = screenHeightHalf;
      nowLabelWidth = nowLabelHeight * zoomX;
    }
    getLabelWidth = nowLabelWidth;
    getLabelHeight = nowLabelHeight;
  }

  @override
  Widget build(BuildContext context) {
    screenHeightL = MediaQuery.of(context).size.height;

    double screenWidth = ScreenUtil().screenWidth;
    _getHeightWidth(getLabelWidth.toInt(), getLabelHeight.toInt(), 1);
    return WillPopScope(
      onWillPop: () async {
        return backButton();
      },
      child: Scaffold(
        backgroundColor: const Color(0xffFFFFFF),
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              child: Stack(
                children: [
                  Container(
                    color: Colors.grey.shade200,
                  ),
                  Positioned(
                    child: Center(child: _createdLabelContainer(getLabelWidth, getLabelHeight, context)),
                  ),
                ],
              ),
            ),
            Expanded(child: _chooseContainer(screenWidth, context))
          ],
        ),
        bottomNavigationBar: buildBottomAppBarButton(screenWidth),
      ),
    );
  }

  Widget _chooseContainer(double screenWidth, BuildContext context) {
    if (showTextEditingContainerFlag) {
      return _showTextEditingContainer(screenWidth);
    } else if (showBarcodeContainerFlag) {
      return _showBarcodeContainer(screenWidth);
    } else if (showQrcodeContainerFlag) {
      return _showQrcodeContainer(screenWidth);
    } else if (showTableContainerFlag) {
      return _showTableContainer(screenWidth);
    } else if (showImageContainerFlag) {
      return _showImageContainer(screenWidth);
    } else if (showDateContainerFlag) {
      return _showDateContainer(screenWidth, context);
    } else if (showEmojiContainerFlag) {
      return _showEmojiContainer(screenWidth);
    } else if (showSerialContainerFlag) {
      return _showSerialContainer(screenWidth);
    } else if (showFigureContainerFlag) {
      return _showFigureContainer(screenWidth);
    } else if (showLineContainerFlag) {
      return _showLineContainer(screenWidth);
    } else if (showBackgroundImageContainerFlag) {
      return _showBackgroundImageContainer(screenWidth);
    } else {
      return _buildOptionsContainer(context, screenWidth);
    }
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xffFFFFFF),
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () async {
              await backButton();
            },
            icon: const Icon(Icons.arrow_back_ios),
            color: Colors.grey,
          ),
          Text(
            '${showLabelWidth.toInt()} X ${showLabelHeight.toInt()} mm',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontSize: 16.sp,
                ),
            textAlign: TextAlign.center,
          ),
          IconButton(
            onPressed: () async {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    actionsPadding: REdgeInsets.only(bottom: 25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    title: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.editSize,
                          style: TextStyle(
                            fontFamily: pMedium,
                            fontWeight: FontWeight.w700,
                            fontSize: 25.sp,
                            color: primaryBlue,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(AppLocalizations.of(context)!.width),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                Container(
                                  height: 40.h,
                                  width: 170.w,
                                  color: const Color(0xffEEF9FF),
                                  child: TextFormField(
                                    maxLines: 1,
                                    maxLength: 3,
                                    controller: widthController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
                                    textAlign: TextAlign.center,
                                    onChanged: (value) {
                                      int enteredWidth = int.tryParse(value) ?? 0;
                                      if (enteredWidth > 203) {
                                        widthController.text = '203';
                                        widthController.selection =
                                            TextSelection.fromPosition(TextPosition(offset: widthController.text.length));
                                        Toaster.error('You can not input above the 203');
                                      } else {
                                        showLabelWidth = double.tryParse(value) ?? showLabelWidth;
                                        getLabelWidth = double.tryParse(value) ?? getLabelWidth;
                                        getLabelHeight = showLabelHeight;
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                const Text('mm')
                              ],
                            ),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(AppLocalizations.of(context)!.height),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                Container(
                                  height: 40.h,
                                  width: 170.w,
                                  color: const Color(0xffEEF9FF),
                                  child: TextFormField(
                                    maxLines: 1,
                                    maxLength: 3,
                                    controller: heightController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
                                    textAlign: TextAlign.center,
                                    onChanged: (value) {
                                      int enteredHeight = int.tryParse(value) ?? 0;
                                      if (enteredHeight > 279) {
                                        heightController.text = '279';
                                        heightController.selection =
                                            TextSelection.fromPosition(TextPosition(offset: heightController.text.length));
                                        Toaster.error('You can not input above the 279');
                                      } else {
                                        showLabelHeight = double.tryParse(value) ?? showLabelHeight;
                                        getLabelHeight = double.tryParse(value) ?? showLabelHeight;
                                        getLabelWidth = showLabelWidth;
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                const Text('mm')
                              ],
                            ),
                          ]),
                        ),
                      ],
                    ),
                    actions: [
                      Padding(
                        padding: REdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 110.w,
                              height: 35.h,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(const Color(0xffEEF9FF)),
                                  foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
                                  elevation: MaterialStateProperty.all<double>(0),
                                ),
                                child: Text(
                                  AppLocalizations.of(context)!.cancel,
                                  style: TextStyle(color: primaryBlue, fontFamily: pBold, fontSize: 20.sp),
                                  maxLines: 1,
                                  softWrap: true,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            SizedBox(width: 20.w),
                            ReusableButton(
                              width: 110.w,
                              height: 35.h,
                              buttonColor: primaryBlue,
                              text: AppLocalizations.of(context)!.save,
                              onPressed: () async {
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      )
                    ],
                  );
                },
              );
            },
            icon: const Icon(Icons.edit),
            color: Colors.grey,
          ),
        ],
      ),
    );
  }

  BottomAppBar buildBottomAppBarButton(double screenWidth) {
    return BottomAppBar(
      child: Container(
        width: screenWidth,
        height: 60.h,
        color: const Color(0xff5DBCFF).withOpacity(0.13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  textBorderWidget = false;
                  barcodeBorderWidget = false;
                  qrcodeBorderWidget = false;
                  imageBorderWidget = false;
                  emojiIconBorderWidget = false;
                  timeBorderWidget = false;
                  tableBorderWidget = false;
                  figureBorderWidget = false;
                  lineBorderWidget = false;
                });

                await showSaveFunctionBottomDialog(context, isAdmin: isAdmin);
              },
              style: ElevatedButton.styleFrom(
                  alignment: Alignment.center,
                  backgroundColor: const Color(0xff004368),
                  padding: REdgeInsets.symmetric(vertical: 11, horizontal: 50),
                  textStyle: TextStyle(fontSize: ScreenUtil().setSp(20), fontWeight: FontWeight.bold)),
              child: Text(AppLocalizations.of(context)!.save),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  showBackgroundImageContainerWidget = false;
                  textBorderWidget = false;
                  barcodeBorderWidget = false;
                  qrcodeBorderWidget = false;
                  imageBorderWidget = false;
                  emojiIconBorderWidget = false;
                  timeBorderWidget = false;
                  tableBorderWidget = false;
                  figureBorderWidget = false;
                  serialBorderWidget = false;
                  lineBorderWidget = false;
                });
                await Future.delayed(const Duration(milliseconds: 50));
                await printContent();
              },
              style: ElevatedButton.styleFrom(
                  alignment: Alignment.center,
                  backgroundColor: const Color(0xff004368),
                  padding: REdgeInsets.symmetric(vertical: 11, horizontal: 50),
                  textStyle: TextStyle(fontSize: ScreenUtil().setSp(20), fontWeight: FontWeight.bold)),
              child: Text(
                AppLocalizations.of(context)!.print,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> backButton() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsPadding: REdgeInsets.only(bottom: 25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Column(
            children: [
              Icon(
                Icons.warning_rounded,
                size: 60,
                color: const Color(0xff004368).withOpacity(0.8),
              ),
              Text(
                AppLocalizations.of(context)!.areYouSure,
                style: TextStyle(
                  fontFamily: pMedium,
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          content: Text(
            AppLocalizations.of(context)!.lMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: pLight, fontSize: 15.sp),
          ),
          actions: [
            Padding(
              padding: REdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ReusableButton(
                      width: 115.w,
                      height: 35.h,
                      buttonColor: primaryBlue,
                      text: AppLocalizations.of(context)!.discard,
                      onPressed: () async {
                        Navigator.pop(context);
                        await widgetListClean('Do not Save');
                      }),
                  SizedBox(
                    width: 115.w,
                    height: 35.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all<Color>(const Color(0xff004368).withOpacity(0.1)),
                        foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
                        elevation: MaterialStateProperty.all<double>(0),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: TextStyle(color: primaryBlue, fontFamily: pBold, fontSize: 20.sp),
                        maxLines: 1,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        );
      },
    ).then((value) => value ?? false);
  }

  /// created level
  Widget _createdLabelContainer(double containerWidth, double containerHeight, BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          textBorderWidget = false;
          barcodeBorderWidget = false;
          qrcodeBorderWidget = false;
          tableBorderWidget = false;
          imageBorderWidget = false;
          timeBorderWidget = false;
          emojiIconBorderWidget = false;
          lineBorderWidget = false;
          serialBorderWidget = false;
          figureBorderWidget = false;
          tableCellColor = false;
        });
      },
      child: RepaintBoundary(
        key: globalKey,
        child: Container(
          width: containerWidth,
          height: containerHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: showBackgroundImageContainerWidget ? BorderRadius.circular(16) : null,
          ),
          child: Stack(
            children: [
              if (showBackgroundImageContainerWidget)
                Container(
                  height: containerHeight,
                  width: containerWidth,
                  color: Colors.transparent,
                  child: selectedImage != null
                      ? Image.network(
                          selectedImage!,
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
              if (showFigureWidget)
                for (var i = 0; i < figureCodes.length; i++)
                  Positioned(
                    left: figureOffsets[i].dx,
                    top: figureOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        if (figureBorderWidget == true && selectedFigureCodeIndex == i) {
                          setState(() {
                            figureOffsets[i] = Offset(
                              figureOffsets[i].dx + details.delta.dx,
                              figureOffsets[i].dy + details.delta.dy,
                            );
                          });
                        }
                      },
                      onTapDown: (details) {
                        setState(() {
                          figureBorderWidget = true;
                          showFigureContainerFlag = true;

                          showTextEditingContainerFlag = false;
                          showBarcodeContainerFlag = false;
                          showQrcodeContainerFlag = false;
                          showTableContainerFlag = false;
                          showImageContainerFlag = false;
                          showEmojiContainerFlag = false;
                          showSerialContainerFlag = false;
                          showDateContainerFlag = false;
                          showLineContainerFlag = false;

                          textBorderWidget = false;
                          barcodeBorderWidget = false;
                          qrcodeBorderWidget = false;
                          imageBorderWidget = false;
                          timeBorderWidget = false;
                          tableBorderWidget = false;
                          emojiIconBorderWidget = false;
                          serialBorderWidget = false;
                          lineBorderWidget = false;

                          selectedFigureCodeIndex = i;
                        });
                      },
                      child: Transform.rotate(
                        angle: -figureCodesContainerRotations[i],
                        child: InkWell(
                          onTap: () {
                            figureBorderWidget = true;
                            selectedFigureCodeIndex = i;
                          },
                          child: FigureContainer(
                            figureLineWidth: updateFigureLineWidthSize[i],
                            selectIndex: i,
                            isRectangale: isRectangaleUpdate[i],
                            isRoundRectangale: isRoundRectangaleUpdate[i],
                            isCircularFixed: isCircularFixedUpdate[i],
                            isCircularNotFixed: isCircularNotFixedUpdate[i],
                          ),
                        ),
                      ),
                    ),
                  ),
              if (showLineWidget)
                for (var i = 0; i < lineCodes.length; i++)
                  Positioned(
                    left: lineOffsets[i].dx,
                    top: lineOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        if (lineBorderWidget == true && selectedLineCodeIndex == i) {
                          setState(() {
                            lineOffsets[i] = Offset(
                              lineOffsets[i].dx + details.delta.dx,
                              lineOffsets[i].dy + details.delta.dy,
                            );
                          });
                        }
                      },
                      onTapDown: (details) {
                        setState(() {
                          lineBorderWidget = true;
                          showLineContainerFlag = true;

                          showTextEditingContainerFlag = false;
                          showBarcodeContainerFlag = false;
                          showQrcodeContainerFlag = false;
                          showTableContainerFlag = false;
                          showImageContainerFlag = false;
                          showEmojiContainerFlag = false;
                          showSerialContainerFlag = false;
                          showDateContainerFlag = false;
                          showFigureContainerFlag = false;

                          textBorderWidget = false;
                          barcodeBorderWidget = false;
                          qrcodeBorderWidget = false;
                          imageBorderWidget = false;
                          timeBorderWidget = false;
                          tableBorderWidget = false;
                          emojiIconBorderWidget = false;
                          serialBorderWidget = false;
                          figureBorderWidget = false;

                          selectedLineCodeIndex = i;
                        });
                      },
                      child: Transform.rotate(
                        angle: -lineCodesContainerRotations[i],
                        child: InkWell(
                          onTap: () {
                            lineBorderWidget = true;
                            selectedLineCodeIndex = i;
                          },
                          child: LineContainer(
                            selectIndex: i,
                            borderLineWidth: updateSliderLineWidth[i],
                            isDottedLine: isDottedLineUpdate[i],
                          ),
                        ),
                      ),
                    ),
                  ),
              if (showImageWidget)
                for (var i = 0; i < imageCodes.length; i++)
                  if (imageCodes[i] != 'demoImage')
                    Positioned(
                      left: imageOffsets[i].dx,
                      top: imageOffsets[i].dy,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            if (imageBorderWidget == true && selectedImageCodeIndex == i) {
                              imageOffsets[i] = Offset(
                                imageOffsets[i].dx + details.delta.dx,
                                imageOffsets[i].dy + details.delta.dy,
                              );
                            }
                          });
                        },
                        child: InkWell(
                            onTapDown: (details) {
                              setState(() {
                                showImageContainerFlag = true;
                                imageBorderWidget = true;

                                showTextEditingContainerFlag = false;
                                showBarcodeContainerFlag = false;
                                showQrcodeContainerFlag = false;
                                showTableContainerFlag = false;
                                showEmojiContainerFlag = false;
                                showSerialContainerFlag = false;
                                showDateContainerFlag = false;
                                showFigureContainerFlag = false;
                                showLineContainerFlag = false;

                                textBorderWidget = false;
                                barcodeBorderWidget = false;
                                qrcodeBorderWidget = false;
                                timeBorderWidget = false;
                                tableBorderWidget = false;
                                emojiIconBorderWidget = false;
                                serialBorderWidget = false;
                                figureBorderWidget = false;
                                lineBorderWidget = false;

                                selectedImageCodeIndex = i;
                              });
                            },
                            child: Transform.rotate(
                              angle: -imageCodesContainerRotations[i],
                              child: ImagesTakeContainer(
                                imageIndex: i,
                                imageDate: Image.file(
                                  File(imageCodes[i]),
                                ),
                              ),
                            )),
                      ), // Include the TableContainer widget here
                    ),
              if (showTableWidget)
                for (var i = 0; i < tableCodes.length; i++)
                  Positioned(
                    left: tableOffsets[i].dx,
                    top: tableOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        if (tableBorderWidget == true && selectedTableCodeIndex == i) {
                          setState(() {
                            tableOffsets[i] = Offset(
                              tableOffsets[i].dx + details.delta.dx,
                              tableOffsets[i].dy + details.delta.dy,
                            );
                          });
                        }
                      },
                      onTapDown: (details) {
                        setState(() {
                          tableBorderWidget = true;
                          showTableContainerFlag = true;

                          showTextEditingContainerFlag = false;
                          showBarcodeContainerFlag = false;
                          showQrcodeContainerFlag = false;
                          showImageContainerFlag = false;
                          showEmojiContainerFlag = false;
                          showSerialContainerFlag = false;
                          showDateContainerFlag = false;
                          showFigureContainerFlag = false;
                          showLineContainerFlag = false;
                          textBorderWidget = false;
                          barcodeBorderWidget = false;
                          qrcodeBorderWidget = false;
                          imageBorderWidget = false;
                          emojiIconBorderWidget = false;
                          serialBorderWidget = false;
                          figureBorderWidget = false;
                          lineBorderWidget = false;

                          tableCellColor = false;

                          selectedTableCodeIndex = i;
                        });
                      },
                      child: TableWidgetClass(
                        context: context,
                        tableIndex: i,
                        columnSliderValueChange: (double newValue) {
                          setState(() {
                            columnWidths[i][selectedColIndex[i]] = newValue;
                          });
                        },
                        rowSliderValueChange: (double newValue) {
                          setState(() {
                            rowHeights[i][selectedRowIndex[i]] = newValue;
                          });
                        },
                      ),
                    ),
                  ),
              if (showBarcodeWidget)
                for (var i = 0; i < barCodes.length; i++)
                  Positioned(
                    left: barCodeOffsets[i].dx,
                    top: barCodeOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        if (barcodeBorderWidget == true && selectedBarCodeIndex == i) {
                          setState(() {
                            barCodeOffsets[i] = Offset(
                              barCodeOffsets[i].dx + details.delta.dx,
                              barCodeOffsets[i].dy + details.delta.dy,
                            );
                          });
                        }
                      },
                      child: GestureDetector(
                        onTapDown: (details) {
                          setState(() {
                            barcodeBorderWidget = true;
                            showBarcodeContainerFlag = true;

                            showTextEditingContainerFlag = false;
                            showQrcodeContainerFlag = false;
                            showTableContainerFlag = false;
                            showImageContainerFlag = false;
                            showEmojiContainerFlag = false;
                            showSerialContainerFlag = false;
                            showDateContainerFlag = false;
                            showFigureContainerFlag = false;
                            showLineContainerFlag = false;

                            textBorderWidget = false;
                            qrcodeBorderWidget = false;
                            imageBorderWidget = false;
                            timeBorderWidget = false;
                            tableBorderWidget = false;
                            emojiIconBorderWidget = false;
                            serialBorderWidget = false;
                            figureBorderWidget = false;
                            lineBorderWidget = false;

                            selectedBarCodeIndex = i;
                          });
                        },
                        onDoubleTap: () {
                          setState(() {
                            selectedBarCodeIndex = i;
                            _showBarcodeInputDialog(selectedBarCodeIndex, context);
                          });
                        },
                        child: Transform.rotate(
                            angle: -barCodesContainerRotations[i],
                            child: BarcodeContainer(
                              barcodeData: barCodes[i],
                              encodingType: encodingType,
                              fontSize: brFontSizeData[i],
                              brIndex: i,
                            )),
                      ),
                    ),
                  ),
              if (showQrcodeWidget)
                for (var i = 0; i < qrCodes.length; i++)
                  Positioned(
                    left: qrCodeOffsets[i].dx,
                    top: qrCodeOffsets[i].dy,
                    child: GestureDetector(
                        onPanUpdate: (details) {
                          if (qrcodeBorderWidget == true && selectedQRCodeIndex == i) {
                            setState(() {
                              qrCodeOffsets[i] = Offset(
                                qrCodeOffsets[i].dx + details.delta.dx,
                                qrCodeOffsets[i].dy + details.delta.dy,
                              );
                            });
                          }
                        },
                        onTapDown: (details) {
                          setState(() {
                            qrcodeBorderWidget = true;
                            showQrcodeContainerFlag = true;

                            showTextEditingContainerFlag = false;
                            showBarcodeContainerFlag = false;
                            showTableContainerFlag = false;
                            showImageContainerFlag = false;
                            showEmojiContainerFlag = false;
                            showSerialContainerFlag = false;
                            showDateContainerFlag = false;
                            showFigureContainerFlag = false;
                            showLineContainerFlag = false;

                            textBorderWidget = false;
                            barcodeBorderWidget = false;
                            imageBorderWidget = false;
                            timeBorderWidget = false;
                            tableBorderWidget = false;
                            emojiIconBorderWidget = false;
                            serialBorderWidget = false;
                            figureBorderWidget = false;
                            lineBorderWidget = false;

                            selectedQRCodeIndex = i;
                          });
                        },
                        onDoubleTap: () {
                          setState(() {
                            selectedQRCodeIndex = i;
                            _showQrcodeInputDialog(selectedQRCodeIndex, context);
                          });
                        },
                        child: Transform.rotate(
                          angle: -qrCodesContainerRotations[i],
                          child: QrcodeContainer(
                            qrcodeData: qrCodes[i],
                            qrIndex: i,
                          ),
                        )),
                  ),
              if (showScanWidget || showQrcodeWidget || showBarcodeWidget || showTextEditingWidget)
                for (var i = 0; i < scanCodes.length; i++)
                  Positioned(
                    left: scanCodeOffsets[i].dx,
                    top: scanCodeOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        Offset newPosition = Offset(
                          scanCodeOffsets[i].dx + details.delta.dx,
                          scanCodeOffsets[i].dy + details.delta.dy,
                        );
                        updateScanCodeOffset(i, newPosition);
                      },
                      child: InkWell(
                          onTapDown: (details) {
                            qrcodeBorderWidget = true;
                            barcodeBorderWidget = true;
                            textBorderWidget = false;
                            imageBorderWidget = false;
                            emojiIconBorderWidget = false;
                            timeBorderWidget = false;
                            lineBorderWidget = false;
                            figureBorderWidget = false;
                            selectedScanCodeIndex = i;
                          },
                          child: ScannerContainer(
                            scanIndex: i,
                          )),
                    ),
                  ),
              if (showEmojiWidget)
                for (var i = 0; i < emojiCodes.length; i++)
                  Positioned(
                    left: emojiCodeOffsets[i].dx,
                    top: emojiCodeOffsets[i].dy,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        if (emojiIconBorderWidget == true && selectedEmojiCodeIndex == i) {
                          setState(() {
                            emojiCodeOffsets[i] = Offset(
                              emojiCodeOffsets[i].dx + details.delta.dx,
                              emojiCodeOffsets[i].dy + details.delta.dy,
                            );
                          });
                        }
                      },
                      onTapDown: (details) {
                        setState(() {
                          emojiIconBorderWidget = true;
                          showEmojiContainerFlag = true;

                          showTextEditingContainerFlag = false;
                          showBarcodeContainerFlag = false;
                          showQrcodeContainerFlag = false;
                          showTableContainerFlag = false;
                          showImageContainerFlag = false;
                          showSerialContainerFlag = false;
                          showDateContainerFlag = false;
                          showFigureContainerFlag = false;
                          showLineContainerFlag = false;

                          textBorderWidget = false;
                          barcodeBorderWidget = false;
                          qrcodeBorderWidget = false;
                          imageBorderWidget = false;
                          timeBorderWidget = false;
                          tableBorderWidget = false;
                          serialBorderWidget = false;
                          figureBorderWidget = false;
                          lineBorderWidget = false;

                          selectedEmojiCodeIndex = i;
                        });
                      },
                      child: Transform.rotate(
                        angle: -emojiCodesContainerRotations[i],
                        child: EmojiContainer(
                          iconIndex: i,
                        ),
                      ),
                    ),
                  ),
              if (showTextEditingWidget || showDateContainerWidget)
                for (var i = 0; i < textCodes.length; i++)
                  Positioned(
                    left: textCodeOffsets[i].dx,
                    top: textCodeOffsets[i].dy,
                    child: GestureDetector(
                        onPanUpdate: (details) {
                          if (textBorderWidget == true && selectedTextCodeIndex == i) {
                            setState(() {
                              textCodeOffsets[i] = Offset(
                                textCodeOffsets[i].dx + details.delta.dx,
                                textCodeOffsets[i].dy + details.delta.dy,
                              );
                            });
                          }
                        },
                        onTapDown: (details) {
                          setState(() {
                            textBorderWidget = true;
                            barcodeBorderWidget = false;
                            qrcodeBorderWidget = false;
                            imageBorderWidget = false;
                            emojiIconBorderWidget = false;
                            timeBorderWidget = false;
                            tableBorderWidget = false;
                            lineBorderWidget = false;
                            lineBorderWidget = false;
                            figureBorderWidget = false;
                            serialBorderWidget = false;
                            selectedTextCodeIndex = i;
                            selectedTimeCodeIndex = i;
                            if (selectTimeTextScanInt[i] == 1) {
                              showTextEditingContainerFlag = true;
                              showBarcodeContainerFlag = false;
                              showQrcodeContainerFlag = false;
                              showTableContainerFlag = false;
                              showImageContainerFlag = false;
                              showEmojiContainerFlag = false;
                              showSerialContainerFlag = false;
                              showDateContainerFlag = false;
                              showFigureContainerFlag = false;
                              showLineContainerFlag = false;
                            } else if (selectTimeTextScanInt[i] == 2) {
                              showTextEditingContainerFlag = true;
                              showBarcodeContainerFlag = false;
                              showQrcodeContainerFlag = false;
                              showTableContainerFlag = false;
                              showImageContainerFlag = false;
                              showEmojiContainerFlag = false;
                              showSerialContainerFlag = false;
                              showDateContainerFlag = false;
                              showFigureContainerFlag = false;
                              showLineContainerFlag = false;
                            } else if (selectTimeTextScanInt[i] == 3) {
                              showDateContainerFlag = true;
                              showTextEditingContainerFlag = false;
                              showBarcodeContainerFlag = false;
                              showQrcodeContainerFlag = false;
                              showTableContainerFlag = false;
                              showImageContainerFlag = false;
                              showEmojiContainerFlag = false;
                              showSerialContainerFlag = false;
                              showFigureContainerFlag = false;
                              showLineContainerFlag = false;
                            }
                          });
                        },
                        child: InkWell(
                          onDoubleTap: () {
                            if (selectTimeTextScanInt[i] == 1) {
                              _showTextInputDialog(selectedTextCodeIndex, context);
                            } else if (selectTimeTextScanInt[i] == 2) {
                              _showTextInputDialog(selectedTextCodeIndex, context);
                            }
                          },
                          child: TextEditingContainer(
                            labelText: textCodes[i],
                            textIndex: i,
                            isBold: updateTextBold[i],
                            isItalic: updateTextItalic[i],
                            isUnderline: updateTextUnderline[i],
                            textAlignment: updateTextAlignment[i],
                            textFontSize: updateTextFontSize[i],
                          ),
                        )),
                  ),
              if (showSerialWidget)
                for (var i = 0; i < startingValue.length; i++)
                  Positioned(
                    left: serialOffsets[i].dx,
                    top: serialOffsets[i].dy,
                    child: GestureDetector(
                        onPanUpdate: (details) {
                          if (serialBorderWidget == true && selectedSerialCodeIndex == i) {
                            setState(() {
                              serialOffsets[i] = Offset(
                                serialOffsets[i].dx + details.delta.dx,
                                serialOffsets[i].dy + details.delta.dy,
                              );
                            });
                          }
                        },
                        onTapDown: (details) {
                          setState(() {
                            serialBorderWidget = true;
                            showSerialContainerFlag = true;

                            showTextEditingContainerFlag = false;
                            showBarcodeContainerFlag = false;
                            showQrcodeContainerFlag = false;
                            showTableContainerFlag = false;
                            showImageContainerFlag = false;
                            showEmojiContainerFlag = false;
                            showDateContainerFlag = false;
                            showFigureContainerFlag = false;
                            showLineContainerFlag = false;

                            textBorderWidget = false;
                            barcodeBorderWidget = false;
                            qrcodeBorderWidget = false;
                            imageBorderWidget = false;
                            timeBorderWidget = false;
                            tableBorderWidget = false;
                            emojiIconBorderWidget = false;
                            figureBorderWidget = false;
                            lineBorderWidget = false;

                            selectedSerialCodeIndex = i;
                          });
                        },
                        child: SerialNumberContainer(
                          labelText: prefixNumber[i] + startingValue[i].toString() + suffixNumber[i],
                          textIndex: i,
                          isBold: updateSerialBold[i],
                          isItalic: updateSerialItalic[i],
                          isUnderline: updateSerialUnderline[i],
                          textAlignment: updateSerialAlignment[i],
                          textFontSize: updateSerialFontSize[i],
                        )),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsContainer(BuildContext context, double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 10.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () {
                  setState(() {
                    showTextEditingContainerFlag = false;
                  });
                }),
                const SizedBox(
                  width: 260,
                )
                /*Image.asset('assets/images/line_c.png'),
                SizedBox(width: 100,)*/
                /*_buildIconButton('assets/icons/empty.png', 'Empty', () {}),
                _buildIconButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildIconButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildIconButton('assets/icons/redo.png', 'Redo', () {}),*/
              ],
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: SingleChildScrollView(
                child: _buildOptions(context, screenWidth),
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildOptions(context, screenWidth) {
    return Container(
      height: 232.h,
      width: screenWidth,
      color: Colors.white,
      padding: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        children: [
          _buildOptionRow(
            [
              _buildIconButton('assets/icons/text.png', AppLocalizations.of(context)!.text, () {
                setState(() {
                  showTextEditingWidget = true;
                  showTextEditingContainerFlag = true;
                  generateTextCode('Double Click here', 1);
                });
              }),
              _buildIconButton('assets/icons/barcode.png', AppLocalizations.of(context)!.barcode, () {
                setState(() {
                  showBarcodeContainerFlag = true;
                  showBarcodeWidget = true;
                  generateBarCode('1234', 1);
                });
              }),
              _buildIconButton('assets/icons/qrcode.png', AppLocalizations.of(context)!.qrCode, () {
                setState(() {
                  showQrcodeWidget = true;
                  showQrcodeContainerFlag = true;
                  generateQRCode("5678", 1);
                });
              }),
              _buildIconButton('assets/icons/table.png', AppLocalizations.of(context)!.table, () {
                setState(() {
                  showTableContainerFlag = true;
                  showTableWidget = true;
                  generateTableCode();
                });
              }),
            ],
          ),
          SizedBox(height: 15.h),
          _buildOptionRow(
            [
              _buildIconButton('assets/icons/images.png', AppLocalizations.of(context)!.image, () {
                setState(() {
                  showImageContainerFlag = true;
                  showImageWidget = true;
                });
              }),
              _buildIconButton('assets/icons/scan.png', AppLocalizations.of(context)!.scan, () {
                setState(() {
                  scanTextBarcodeQrcode(context);
                });
              }),
              _buildIconButton('assets/icons/time.png', AppLocalizations.of(context)!.time, () {
                setState(() {
                  showDateContainerWidget = true;
                  showDateContainerFlag = true;
                  generateTextCode(getFormattedDateTime(), 3);
                });
              }),
              _buildIconButton('assets/icons/emoji_icon.png', AppLocalizations.of(context)!.emoji, () {
                setState(() {
                  showEmojiWidget = true;
                  showEmojiContainerFlag = true;
                });
              }),
            ],
          ),
          SizedBox(height: 15.h),
          _buildOptionRow([
            _buildIconButton('assets/icons/serial_number.png', AppLocalizations.of(context)!.serialNumber, () {
              showSerialWidget = true;
              showSerialContainerFlag = true;
              generateSerialTextCode();
            }),
            _buildIconButton('assets/icons/shape.png', AppLocalizations.of(context)!.shape, () {
              showFigureWidget = true;
              showFigureContainerFlag = true;
              generateFigureCode();
            }),
            _buildIconButton('assets/icons/line.png', AppLocalizations.of(context)!.line, () {
              setState(() {
                showLineWidget = true;
                showLineContainerFlag = true;
                generateLineCode();
              });
            }),
            _buildIconButton('assets/images/background_image.png', AppLocalizations.of(context)!.backgroundImage, () {
              setState(() {
                showBackgroundImageContainerFlag = true;
              });
            }),
            //SizedBox(width: 50.w,)
          ]),
        ],
      ),
    );
  }

  Widget _buildOptionRow(List<Widget> children) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: children,
    );
  }

  Widget _buildIconButton(String imagePath, String label, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        width: 60.w,
        child: Column(
          children: [
            IconButton(
              onPressed: onPressed,
              icon: Image.asset(
                imagePath,
                width: 24.w,
                height: 24.h,
              ),
              color: Colors.grey,
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(12),
                color: Colors.black45,
                fontFamily: 'Poppins-Regular',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// save local data function
  Future<dynamic> showSaveFunctionBottomDialog(BuildContext context, {required bool isAdmin}) async {
    bool showSaveButton = widget.selectPlatform != 'Local' && widget.selectPlatform != 'Server';
    bool showSaveButton2 = !isAdmin && widget.selectPlatform == 'Server';

    // Set the heights based on the condition
    double containerHeight = showSaveButton || showSaveButton2 ? 60.h : 110.h;
    double bottomSheetHeight = showSaveButton || showSaveButton2 ? 200.h : 255.h;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: bottomSheetHeight,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  height: containerHeight,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    children: [
                      // local call platform
                      if (widget.selectPlatform == 'Local')
                        Column(
                          children: [
                            SaveReusableButton(
                              text: AppLocalizations.of(context)!.update,
                              iconData: Icons.update,
                              iconColor: Colors.green,
                              onTap: () async {
                                Navigator.pop(context);
                                await localUpdateContainerData(widget.mainContainerId ?? 0);
                              },
                            ),
                            Divider(color: Colors.grey, height: 4.h),
                            SaveReusableButton(
                              text: AppLocalizations.of(context)!.saveAs,
                              iconData: Icons.save,
                              iconColor: Colors.green,
                              onTap: () async {
                                Navigator.pop(context);
                                await localSaveContainerData();
                              },
                            )
                          ],
                        ),

                      // Server call platform
                      isAdmin && widget.selectPlatform == 'Server'
                          ? Column(
                              children: [
                                SaveReusableButton(
                                  text: 'Update',
                                  iconData: Icons.update,
                                  iconColor: Colors.green,
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await serverUpdateContainerData(widget.mainContainerId ?? 0);
                                  },
                                ),
                                Divider(color: Colors.grey, height: 4.h),
                                SaveReusableButton(
                                  text: AppLocalizations.of(context)!.saveAs,
                                  iconData: Icons.online_prediction,
                                  iconColor: Colors.green,
                                  onTap: () async {
                                    await showPickerServerCategories(context);
                                  },
                                )
                              ],
                            )
                          : widget.selectPlatform == 'Server'
                              ? SaveReusableButton(
                                  text: AppLocalizations.of(context)!.save,
                                  iconData: Icons.save,
                                  iconColor: Colors.green,
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await localSaveContainerData();
                                  },
                                )
                              : Container(),

                      // Save call platform
                      widget.selectPlatform != 'Local' && widget.selectPlatform != 'Server'
                          ? !isAdmin
                              ? SaveReusableButton(
                                  text: AppLocalizations.of(context)!.save,
                                  iconData: Icons.save,
                                  iconColor: Colors.green,
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await localSaveContainerData();
                                  },
                                )
                              : SaveReusableButton(
                                  text: AppLocalizations.of(context)!.saveInServer,
                                  iconData: Icons.online_prediction,
                                  iconColor: Colors.green,
                                  onTap: () async {
                                    await showPickerServerCategories(context);
                                  },
                                )
                          : Container(),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              // Always show this button
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  height: 101.h,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    children: [
                      SizedBox(height: 3.h),
                      SaveReusableButton(
                        text: AppLocalizations.of(context)!.doNotSave,
                        iconPath: 'assets/icons/close_button.png',
                        onTap: () async {
                          Navigator.pop(context);
                          await widgetListClean('Do not Save');
                        },
                      ),
                      SizedBox(height: 5.h),
                      Divider(color: Colors.grey, height: 4.h),
                      SizedBox(height: 3.h),
                      SaveReusableButton(
                        text: AppLocalizations.of(context)!.cancel,
                        iconPath: 'assets/icons/close_p.png',
                        onTap: () async {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> localSaveContainerData() async {
    ProgressDialog? pd;
    pd = ProgressDialog(context: context);

    ui.Image? saveBitmapImage;

    try {
      // Capture saveBitmapImage first
      saveBitmapImage = await convertWidgetToImage();

      if (saveBitmapImage == null) {
        debugPrint("Error converting widget to ui.Image");
        return;
      }

      String? containerName = await _saveInputDialog();

      if (containerName == null || containerName.trim().isEmpty) {
        return;
      }

      bool exists = await TemplateDatabaseHelper.doesContainerNameExist(containerName);

      if (exists) {
        Toaster.error(AppLocalizations.of(context)!.containerNameAlreadyExists);
        return;
      }

      pd.show(max: 100, msg: '${AppLocalizations.of(context)!.labelSaving}...');

      Uint8List? saveBitmapImageData = await convertImageToData(saveBitmapImage);

      if (saveBitmapImageData == null) {
        debugPrint("Error converting image to Uint8List");
        return;
      }

      int? mainContainerId = await LocalDataBaseSave.insertMainContainer(
          containerName, showLabelWidth.toInt(), showLabelHeight.toInt(), saveBitmapImageData, 'Dot');

      if (mainContainerId <= 0) {
        debugPrint("Error inserting into MainContainerTable");
        return;
      }

      bool success = await LocalDataBaseSave.insertWidgetContainer(mainContainerId);

      if (!success) {
        debugPrint("Error inserting into WidgetContainerTable");
        pd.close();
        //return;
      } else {
        await Future.delayed(const Duration(milliseconds: 200));
        Toaster.success("${AppLocalizations.of(context)!.dataSavedSuccessfully}!");
        pd.close();
        await widgetListClean('Local');
      }
    } catch (e) {
      debugPrint("Error saving container data: $e");
      pd.close();
    }
  }

  Future<void> localUpdateContainerData(int existingContainerId) async {
    ProgressDialog? pd;

    try {
      pd = ProgressDialog(context: context);
      pd.show(max: 100, msg: '${AppLocalizations.of(context)!.labelUpdating}...');

      ui.Image? saveBitmapImage = await convertWidgetToImage();

      if (saveBitmapImage != null) {
        Uint8List? saveBitmapImageData = await convertImageToData(saveBitmapImage);

        if (saveBitmapImageData != null) {
          MainContainerModelClass? existingContainer = await LocalDataBaseSave.getMainContainerById(existingContainerId);

          if (existingContainer != null) {
            MainContainerModelClass containerToUpdate = MainContainerModelClass(
              id: existingContainer.id,
              containerName: existingContainer.containerName,
              containerWidth: showLabelWidth.toInt(),
              containerHeight: showLabelHeight.toInt(),
              containerImageBitmapData: saveBitmapImageData,
              printerType: existingContainer.printerType,
            );
            await LocalDataBaseSave.updateMainContainer(containerToUpdate);
          } else {
            debugPrint("Error: Main container with ID $existingContainerId not found");
          }
        }
      }
      List<WidgetContainerModelClass> widgetsToUpdate = await LocalDataBaseSave.retrieveAllWidgetContainers(existingContainerId);

      for (var widget in widgetsToUpdate) {
        await LocalDataBaseSave.deleteWidgetContainer(widget.id ?? 0);
        debugPrint('Delete successfully: ${widget.id ?? 0}');
      }

      bool success = await LocalDataBaseSave.insertWidgetContainer(existingContainerId);

      if (success) {
        await Future.delayed(const Duration(milliseconds: 500));
        Toaster.success("${AppLocalizations.of(context)!.dataSavedSuccessfully}!");
        pd.close();
        await widgetListClean('Local');
      } else {
        Toaster.error("Error updating data!");
      }
    } catch (e) {
      debugPrint("Error updating container data: $e");
      Toaster.error("${AppLocalizations.of(context)!.errorUpdatingData}!");
    }
  }

  /// save Server data function
  String selectItem = "General";

  List<String> serverSaveCategoriesList = [
    'General',
    'Retail',
    'Home',
    "Office",
    "Communication",
  ];

  Future<void> showPickerServerCategories(BuildContext context) async {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(10.r), topRight: Radius.circular(10.r))),
      context: context,
      builder: (BuildContext builder) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: REdgeInsets.only(left: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      // Close the showPickerServerCategories bottom sheet
                      Navigator.pop(context);
                      // Close the showSaveFunctionBottomDialog bottom sheet
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.black,
                    ),
                  ),
                  Padding(
                    padding: REdgeInsets.only(left: 5),
                    child: Text(
                      AppLocalizations.of(context)!.selectCategories,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      await serverSaveContainerData();
                    },
                    child: const SizedBox(
                      height: 50,
                      width: 50,
                      child: Icon(
                        Icons.done,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: REdgeInsets.symmetric(horizontal: 10),
              height: 300.0,
              child: CupertinoPicker(
                itemExtent: 50,
                onSelectedItemChanged: (int index) {
                  setState(() {
                    selectItem = serverSaveCategoriesList[index];
                  });
                },
                children: serverSaveCategoriesList.map((String item) {
                  return Container(
                    margin: const EdgeInsets.only(top: 5, left: 10, right: 10),
                    child: Text(
                      item,
                      style: const TextStyle(color: Colors.black, fontSize: 20),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  ///server save function
  Future<void> serverSaveContainerData() async {
    ProgressDialog? pd = ProgressDialog(context: context);

    try {
      ui.Image? saveBitmapImage = await convertWidgetToImage();
      if (saveBitmapImage == null) {
        debugPrint("Error converting widget to ui.Image");
        return;
      }

      String? containerName = await _saveInputDialog();
      if (containerName == null || containerName.trim().isEmpty) {
        return;
      }

      pd.show(max: 100, msg: '${AppLocalizations.of(context)!.serverLabelSaving}...');

      Uint8List? saveBitmapImageData = await convertImageToData(saveBitmapImage);

      Uint8List? compressedBitmapData = await compressBitmapData(saveBitmapImageData);

      int? mainContainerId = await ServerSaveFunction().insertMainContainer(
          containerName, showLabelWidth.toInt(), showLabelHeight.toInt(), compressedBitmapData!, selectItem, 'Dot');

      if (mainContainerId == null || mainContainerId <= 0) {
        debugPrint("Error Server creating main container!");
        pd.close();
        return;
      }

      bool success = await ServerSaveFunction.insertWidgetContainer(mainContainerId);
      if (!success) {
        debugPrint("Error inserting into WidgetContainerTable");
        pd.close();
        return;
      }
      Toaster.success("${AppLocalizations.of(context)!.dataSavedSuccessfully}!");
      pd.close();
      await widgetListClean('Server');
    } catch (e) {
      debugPrint("Error Server saving container data: $e");
    } finally {
      pd.close();
    }
  }

  ///server Update function
  Future<void> serverUpdateContainerData(int existingContainerId) async {
    ProgressDialog? pd;

    try {
      pd = ProgressDialog(context: context);
      pd.show(max: 100, msg: '${AppLocalizations.of(context)!.serverLabelUpdating}...');

      ui.Image? saveBitmapImage = await convertWidgetToImage();

      if (saveBitmapImage == null) {
        throw Exception("Failed to convert widget to image");
      }

      Uint8List? saveBitmapImageData = await convertImageToData(saveBitmapImage);
      Uint8List? compressedBitmapData = await compressBitmapData(saveBitmapImageData);

      if (saveBitmapImageData == null) {
        throw Exception("Failed to convert image to data");
      }

      List<ServerContainerModel>? existingContainers = await ServerApiIntegration().getMainContainerById(existingContainerId);

      if (existingContainers == null || existingContainers.isEmpty) {
        throw Exception("Main container with ID $existingContainerId not found");
      }

      ServerContainerModel? existingContainer = existingContainers.first;

      int? id = existingContainer.id != null ? existingContainer.id!.toInt() : null;
      MainContainerModelClass containerToUpdate = MainContainerModelClass(
          id: id,
          containerName: existingContainer.containerName!,
          containerWidth: existingContainer.containerWidth!.toInt(),
          containerHeight: existingContainer.containerHeight!.toInt(),
          containerImageBitmapData: compressedBitmapData,
          subCategories: existingContainer.subCategories,
          printerType: existingContainer.printerType);
      await ServerApiIntegration().updateMainContainer(containerToUpdate);

      await ServerApiIntegration().deleteWidgetContainerItem(existingContainerId);

      bool success = await ServerSaveFunction.insertWidgetContainer(existingContainerId);

      if (!success) {
        throw Exception("Error updating data");
      }

      await Future.delayed(const Duration(milliseconds: 500));
      Toaster.success("${AppLocalizations.of(context)!.dataSavedSuccessfully}!");
    } catch (e) {
      debugPrint("Error updating Server container data: $e");
      Toaster.error("Error updating data!");
    } finally {
      pd?.close();
      await widgetListClean('Server');
    }
  }

  final TextEditingController inputSaveController = TextEditingController();

  Future<String?> _saveInputDialog() async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop(null);
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: REdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: REdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.65,
                    child: TextField(
                      textAlign: TextAlign.center,
                      autofocus: true,
                      controller: inputSaveController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeContainerTextHere,
                      ),
                      onChanged: (value) {
                        setState(() {
                          isBarcodeTextCleared = value.isEmpty;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.08,
                    child: const Text(
                      '(30)',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(inputSaveController.text);
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Image Compress function
  Future<Uint8List?> compressBitmapData(Uint8List? bitmapData) async {
    try {
      var result = await FlutterImageCompress.compressWithList(
        bitmapData!,
        minHeight: 200,
        minWidth: 500,
        quality: 10,
      );
      return result;
    } catch (e) {
      debugPrint('Error compressing bitmap data: $e');
      return null;
    }
  }

  /// Clean List
  Future<void> widgetListClean(String selectPlatform) async {
    // text code clean
    textBorderWidget = false;
    textCodes.clear();
    textCodeOffsets.clear();
    updateTextBold.clear();
    updateTextUnderline.clear();
    updateTextItalic.clear();
    updateTextFontSize.clear();
    updateTextAlignment.clear();
    textContainerRotations.clear();
    updateTextWidthSize.clear();
    selectTimeTextScanInt.clear();

    // barcode list clean
    barcodeBorderWidget = false;
    barCodes.clear();
    brFontSizeData.clear();
    calculatedWidth.clear();
    barCodeOffsets.clear();
    updateBarcodeHeight.clear();
    updateBarcodeWidth.clear();
    barCodesContainerRotations.clear();

    // qr code list clean
    qrcodeBorderWidget = false;
    qrCodes.clear();
    qrCodeOffsets.clear();
    qrCodesContainerRotations.clear();
    updateQrcodeSize.clear();

    // table list clean
    tableBorderWidget = false;
    tableCellColor = false;
    tableCodes.clear();
    tableOffsets.clear();
    updateTableRow.clear();
    updateTableColumn.clear();
    columnWidths.clear();
    rowHeights.clear();
    updateTableCellWidth.clear();
    selectedRowIndex.clear();
    selectedColIndex.clear();
    cellTexts.clear();
    tableTextAlignment.clear();
    tableTextBold.clear();
    tableTextUnderline.clear();
    tableTextItalic.clear();
    tableTextFontSize.clear();

    // image list clean
    imageBorderWidget = false;
    imageCodes.clear();
    imageOffsets.clear();
    updateImageSize.clear();
    imageCodesContainerRotations.clear();

    //scan list clean
    scanCodes.clear();
    scanCodeOffsets.clear();

    // emoji list clean
    emojiIconBorderWidget = false;
    emojiCodes.clear();
    emojiCodeOffsets.clear();
    selectedEmojiIcons.clear();
    updateEmojiWidth.clear();
    storeEmojiIcon.clear();
    emojiCodesContainerRotations.clear();

    //serial number list
    serialBorderWidget = false;
    prefixNumber.clear();
    suffixNumber.clear();
    startingValue.clear();
    incrementNumber.clear();
    serialOffsets.clear();
    updateSerialBold.clear();
    updateSerialUnderline.clear();
    updateSerialItalic.clear();
    updateSerialFontSize.clear();
    updateSerialAlignment.clear();
    serialContainerRotations.clear();
    updateSerialWidthSize.clear();

    //figure Figure clean
    figureBorderWidget = false;
    figureCodes.clear();
    figureOffsets.clear();
    isRectangaleUpdate.clear();
    isRoundRectangaleUpdate.clear();
    isCircularFixedUpdate.clear();
    isCircularNotFixedUpdate.clear();
    updateFigureLineWidthSize.clear();
    updateFigureWidth.clear();
    updateFigureHeight.clear();
    figureCodesContainerRotations.clear();

    //line list clean
    lineBorderWidget = false;
    lineCodes.clear();
    lineOffsets.clear();
    lineCodesContainerRotations.clear();
    updateSliderLineWidth.clear();
    isDottedLineUpdate.clear();
    updateLineWidth.clear();
    updateSliderLineWidth.clear();
    updateSerialFontSize.clear();
    updateSerialAlignment.clear();
    serialContainerRotations.clear();
    updateSerialWidthSize.clear();

    //background image List clean
    fetchedCategories.clear();
    fetchedImages.clear();

    showTextEditingContainerFlag = false;
    showBarcodeContainerFlag = false;
    showQrcodeContainerFlag = false;
    showTableContainerFlag = false;
    showImageContainerFlag = false;
    showDateContainerFlag = false;
    showEmojiContainerFlag = false;
    showSerialContainerFlag = false;
    showFigureContainerFlag = false;
    showLineContainerFlag = false;
    showBackgroundImageContainerWidget = false;
    showBackgroundImageContainerFlag = false;

    if (selectPlatform == 'Local') {
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DotDashboardScreen(),
          ));
    } else if (selectPlatform == 'Server') {
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DotModelScreen(),
          ));
    } else if (selectPlatform == 'Do not Save') {
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    getLabelWidth = widget.getContainerWidth!;
    getLabelHeight = widget.getContainerHeight!;
    showLabelWidth = widget.getContainerWidth!;
    showLabelHeight = widget.getContainerHeight!;
    widthController.text = showLabelWidth.toString();
    heightController.text = showLabelHeight.toString();
    IconDatabaseHelper.database;
    selectTime = TimeOfDay.now();
    selectFormat = TimeOfDayFormatD.h_colon_mm_space_a;
    selectDate = DateTime.now();
    selectedFormatDate = DateFormat('MMMM d, yyyy');
    loadInitialEmojiIconData();
    loadInitialData();
    //getLocalServerRetrieveFunction();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getLocalServerRetrieveFunction();
    });
  }

  @override
  void dispose() {
    startingValue.clear();
    incrementNumber.clear();
    inputFocusNode.dispose();
    for (var controller in textControllers.values) {
      controller.dispose();
    }
    for (var controller in serialTextControllers.values) {
      controller.dispose();
    }
    for (var controller in barCodesControllers.values) {
      controller.dispose();
    }
    for (var controller in qrCodesControllers.values) {
      controller.dispose();
    }
    inputSaveController.dispose();
    widthController.dispose();
    heightController.dispose();
    IconDatabaseHelper.closeDatabase();
    super.dispose();
  }

  /// local and server retrieve function
  Future<void> getLocalServerRetrieveFunction() async {
    if (widget.selectPlatform == 'Local') {
      await retrieveLocalAllWidgetContainers(widget.mainContainerId ?? 0, '${widget.selectPlatform}');
    } else if (widget.selectPlatform == 'Server') {
      await retrieveServerAllWidgetContainers(widget.mainContainerId ?? 0, '${widget.selectPlatform}');
    }
  }

  /// local retrieve function
  Future<void> retrieveLocalAllWidgetContainers(int mainContainerId, String checkDatabase) async {
    try {
      final containerId = mainContainerId;

      List<WidgetContainerModelClass> widgetContainers = await LocalDataBaseSave.retrieveAllWidgetContainers(containerId);

      if (widgetContainers.isNotEmpty) {
        for (var widgetData in widgetContainers) {
          final getAddData = widgetData.contentData;
          final getRotation = widgetData.rotation ?? 0;
          TextAlign stringToTextAlign(String alignment) {
            switch (alignment) {
              case 'TextAlign.left':
                return TextAlign.left;
              case 'TextAlign.center':
                return TextAlign.center;
              case 'TextAlign.right':
                return TextAlign.right;
              default:
                return TextAlign.left;
            }
          }

          final getOffset = Offset(widgetData.offsetDx, widgetData.offsetDy);
          final getWidgetWidth = widgetData.widthSize;
          final getWidgetHeight = widgetData.height ?? 0;

          switch (widgetData.type) {
            case 'Text':
              showTextEditingWidget = true;
              showDateContainerWidget = true;
              showScanWidget = true;
              textCodes.add(getAddData);
              textCodeOffsets.add(getOffset);
              updateTextBold.add(bool.parse(widgetData.isBold.toString()));
              updateTextItalic.add(bool.parse(widgetData.isItalic.toString()));
              updateTextUnderline.add(bool.parse(widgetData.isUnderline.toString()));
              updateTextAlignment.add(stringToTextAlign(widgetData.alignment ?? 'left'));
              updateTextFontSize.add(widgetData.fontSize!);
              textContainerRotations.add(getRotation);
              updateTextWidthSize.add(getWidgetWidth);
              prefixNumber.add(widgetData.prefix ?? "");
              suffixNumber.add(widgetData.suffix ?? "");
              selectTimeTextScanInt.add(widgetData.selectTimeTextScanInt ?? 0);
              break;

            case 'Barcode':
              showBarcodeWidget = true;
              barCodes.add(getAddData);
              barCodeOffsets.add(getOffset);
              brFontSizeData.add(20);
              barCodesContainerRotations.add(getRotation);
              updateBarcodeWidth.add(getWidgetWidth);
              updateBarcodeHeight.add(getWidgetHeight);
              calculatedWidth.add(widgetData.fontSize!);
              break;

            case 'Qrcode':
              showQrcodeWidget = true;
              qrCodes.add(getAddData);
              qrCodeOffsets.add(getOffset);
              qrCodesContainerRotations.add(getRotation);
              updateQrcodeSize.add(getWidgetWidth);
              break;

            case 'Table':
              showTableWidget = true;
              tableCodes.add(getAddData);
              tableOffsets.add(getOffset);

              int rowCount = widgetData.rowCount ?? 0;
              int columnCount = widgetData.columnCount ?? 0;
              updateTableRow.add(rowCount);
              updateTableColumn.add(columnCount);

              columnWidths.add(widgetData.columnWidths ?? List.filled(columnCount, 0.0));
              rowHeights.add(widgetData.rowHeights ?? List.filled(rowCount, 0.0));
              updateTableCellWidth.add(widgetData.widthSize);
              selectedRowIndex.add(widgetData.selectTimeTextScanInt ?? 0);
              selectedColIndex.add(widgetData.height?.toInt() ?? 0);

              cellTexts.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.cellTexts != null && widgetData.cellTexts!.length > i && widgetData.cellTexts![i].length > j
                      ? widgetData.cellTexts![i][j]
                      : '',
                ),
              ));

              tableTextAlignment.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextAlignment != null &&
                          widgetData.tableTextAlignment!.length > i &&
                          widgetData.tableTextAlignment![i].length > j
                      ? widgetData.tableTextAlignment![i][j]
                      : Alignment.centerLeft,
                ),
              ));

              tableTextBold.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextBold != null &&
                          widgetData.tableTextBold!.length > i &&
                          widgetData.tableTextBold![i].length > j
                      ? widgetData.tableTextBold![i][j]
                      : false,
                ),
              ));

              tableTextUnderline.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextUnderline != null &&
                          widgetData.tableTextUnderline!.length > i &&
                          widgetData.tableTextUnderline![i].length > j
                      ? widgetData.tableTextUnderline![i][j]
                      : false,
                ),
              ));

              tableTextItalic.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextItalic != null &&
                          widgetData.tableTextItalic!.length > i &&
                          widgetData.tableTextItalic![i].length > j
                      ? widgetData.tableTextItalic![i][j]
                      : false,
                ),
              ));

              tableTextFontSize.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextFontSize != null &&
                          widgetData.tableTextFontSize!.length > i &&
                          widgetData.tableTextFontSize![i].length > j
                      ? widgetData.tableTextFontSize![i][j]
                      : 0.0,
                ),
              ));
              break;

            case 'Image':
              showImageWidget = true;
              imageCodes.add(getAddData);
              imageOffsets.add(getOffset);
              imageCodesContainerRotations.add(getRotation);
              updateImageSize.add(getWidgetWidth);
              break;

            case 'Emoji':
              showEmojiWidget = true;
              emojiCodes.add(getAddData);
              emojiCodeOffsets.add(getOffset);
              selectedEmojiIcons.add(widgetData.selectedEmojiIcons);
              emojiCodesContainerRotations.add(getRotation);
              updateEmojiWidth.add(getWidgetWidth);
              break;

            case 'Figure':
              showFigureWidget = true;
              figureCodes.add(getAddData);
              figureOffsets.add(getOffset);
              isRectangaleUpdate.add(bool.parse(widgetData.isRectangale.toString()));
              isRoundRectangaleUpdate.add(bool.parse(widgetData.isRoundRectangale.toString()));
              isCircularFixedUpdate.add(bool.parse(widgetData.isCircularFixed.toString()));
              isCircularNotFixedUpdate.add(bool.parse(widgetData.isCircularNotFixed.toString()));
              updateFigureLineWidthSize.add(widgetData.sliderLineWidth!);
              updateFigureWidth.add(getWidgetWidth);
              updateFigureHeight.add(getWidgetHeight);
              figureCodesContainerRotations.add(getRotation);
              break;

            case 'Line':
              showLineWidget = true;
              lineCodes.add(getAddData);
              lineOffsets.add(getOffset);
              updateLineWidth.add(getWidgetWidth);
              isDottedLineUpdate.add(bool.parse(widgetData.isDottedLine.toString()));
              updateSliderLineWidth.add(widgetData.sliderLineWidth!);
              lineCodesContainerRotations.add(getRotation);
              updateSliderLineWidth.add(widgetData.sliderLineWidth!);
              break;

            case 'Background Image':
              showBackgroundImageContainerWidget = true;
              selectedImage = getAddData;
              break;
          }
        }
      } else {
        if (kDebugMode) {
          print('No widget containers found for Main Container ID: $containerId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error retrieving containers: $e');
      }
    }
  }

  /// server retrieve function
  Future<void> retrieveServerAllWidgetContainers(int mainContainerId, String checkDatabase) async {
    try {
      final containerId = mainContainerId;

      var widgetContainers = await ServerApiIntegration().getWidgetContainers(mainContainerId);

      if (widgetContainers!.isNotEmpty) {
        for (var widgetData in widgetContainers) {
          final getAddData = widgetData.contentData!;
          final getRotation = widgetData.rotation?.toDouble() ?? 0.0;
          TextAlign stringToTextAlign(String alignment) {
            switch (alignment) {
              case 'TextAlign.left':
                return TextAlign.left;
              case 'TextAlign.center':
                return TextAlign.center;
              case 'TextAlign.right':
                return TextAlign.right;
              default:
                return TextAlign.left;
            }
          }

          Alignment mapToAlignment(Map<String, double> map) {
            return Alignment(map['x'] ?? 0.0, map['y'] ?? 0.0);
          }

          /// General widget
          final dx = widgetData.offsetDx?.toDouble() ?? 0.0;
          final dy = widgetData.offsetDy?.toDouble() ?? 0.0;
          final getOffset = Offset(dx, dy);
          final getWidgetWidth = widgetData.widthSize?.toDouble() ?? 0.0;
          final getWidgetHeight = widgetData.height?.toDouble() ?? 0.0;

          /* for (int i = 0; i < widgetData.columnWidths!.length; i++) {
            widgetData.columnWidths![i] = widgetData.columnWidths![i].w / 1.2;
          }
          for (int i = 0; i < widgetData.rowHeights!.length; i++) {
            widgetData.rowHeights![i] = widgetData.rowHeights![i].h / 1.2;
          }

          /// Screen unit widget
          final dx = (widgetData.offsetDx?.toDouble() ?? 0.0).w / 1.5;
          final dy = (widgetData.offsetDy?.toDouble() ?? 0.0).h / 1.9;
          final getOffset = Offset(dx, dy);
          final getWidgetWidth = (widgetData.widthSize?.toDouble() ?? 0.0).w / 1.2;
          final getWidgetHeight = (widgetData.height?.toDouble() ?? 0.0).h / 1.2;

          print('================= General Value ========================');
          print('Model dx: ${widgetData.offsetDx?.toDouble() ?? 0.0}');
          print('Model dy: ${widgetData.offsetDy?.toDouble() ?? 0.0}');
          print('Model Width: ${(widgetData.widthSize?.toDouble() ?? 0.0)}');
          print('Model Height: ${widgetData.height}');
          print('Model columnWidth: ${widgetData.columnWidths}');
          print('Model rowHeight: ${widgetData.rowHeights}');
          print('\n');

          print('================= Responsive ScreenUnit Value ========================');
          print('Responsive dx: ${(widgetData.offsetDx?.toDouble() ?? 0.0).w}');
          print('Responsive dy: ${(widgetData.offsetDy?.toDouble() ?? 0.0).h}');
          print('Responsive width: $getWidgetWidth');
          print('Responsive height: $getWidgetHeight');
          print('Responsive columnWidth: ${widgetData.columnWidths}');
          print('Responsive rowHeight: ${widgetData.rowHeights}');*/

          switch (widgetData.type) {
            case 'Text':
              showTextEditingWidget = true;
              showDateContainerWidget = true;
              textCodes.add(getAddData);
              textCodeOffsets.add(getOffset);
              updateTextBold.add(bool.parse(widgetData.isBold.toString()));
              updateTextItalic.add(bool.parse(widgetData.isItalic.toString()));
              updateTextUnderline.add(bool.parse(widgetData.isUnderline.toString()));
              updateTextAlignment.add(stringToTextAlign(widgetData.alignment ?? 'left'));
              updateTextFontSize.add(widgetData.fontSize!);
              textContainerRotations.add(getRotation);
              updateTextWidthSize.add(getWidgetWidth);
              prefixNumber.add(widgetData.prefix ?? "");
              suffixNumber.add(widgetData.suffix ?? "");
              selectTimeTextScanInt.add(widgetData.selectTimeTextScanInt ?? 0);
              break;

            case 'Barcode':
              showBarcodeWidget = true;
              barCodes.add(getAddData);
              barCodeOffsets.add(getOffset);
              brFontSizeData.add(20);
              barCodesContainerRotations.add(getRotation);
              updateBarcodeWidth.add(getWidgetWidth);
              updateBarcodeHeight.add(getWidgetHeight);
              calculatedWidth.add(widgetData.fontSize!);
              break;

            case 'Qrcode':
              showQrcodeWidget = true;
              qrCodes.add(getAddData);
              qrCodeOffsets.add(getOffset);
              qrCodesContainerRotations.add(getRotation);
              updateQrcodeSize.add(getWidgetWidth);
              break;

            case 'Table':
              showTableWidget = true;
              tableCodes.add(getAddData);
              tableOffsets.add(getOffset);
              int rowCount = widgetData.rowCount ?? 0;
              int columnCount = widgetData.columnCount ?? 0;
              updateTableRow.add(rowCount);
              updateTableColumn.add(columnCount);

              columnWidths.add(widgetData.columnWidths ?? List.filled(columnCount, 0.0));
              rowHeights.add(widgetData.rowHeights ?? List.filled(rowCount, 0.0));

              updateTableCellWidth.add(widgetData.widthSize!);
              selectedRowIndex.add(widgetData.selectTimeTextScanInt ?? 0);
              selectedColIndex.add(widgetData.height?.toInt() ?? 0);
              cellTexts.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.cellTexts != null && widgetData.cellTexts!.length > i && widgetData.cellTexts![i].length > j
                      ? widgetData.cellTexts![i][j]
                      : '',
                ),
              ));
              tableTextAlignment.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextAlignment != null &&
                          widgetData.tableTextAlignment!.length > i &&
                          widgetData.tableTextAlignment![i].length > j
                      ? mapToAlignment(widgetData.tableTextAlignment![i][j])
                      : Alignment.centerLeft,
                ),
              ));
              tableTextBold.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextBold != null &&
                          widgetData.tableTextBold!.length > i &&
                          widgetData.tableTextBold![i].length > j
                      ? widgetData.tableTextBold![i][j]
                      : false,
                ),
              ));
              tableTextUnderline.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextUnderline != null &&
                          widgetData.tableTextUnderline!.length > i &&
                          widgetData.tableTextUnderline![i].length > j
                      ? widgetData.tableTextUnderline![i][j]
                      : false,
                ),
              ));
              tableTextItalic.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextItalic != null &&
                          widgetData.tableTextItalic!.length > i &&
                          widgetData.tableTextItalic![i].length > j
                      ? widgetData.tableTextItalic![i][j]
                      : false,
                ),
              ));
              tableTextFontSize.add(List.generate(
                rowCount,
                (i) => List.generate(
                  columnCount,
                  (j) => widgetData.tableTextFontSize != null &&
                          widgetData.tableTextFontSize!.length > i &&
                          widgetData.tableTextFontSize![i].length > j
                      ? widgetData.tableTextFontSize![i][j]
                      : 0.0,
                ),
              ));
              break;

            case 'Image':
              showImageWidget = true;
              imageCodes.add(getAddData);
              imageOffsets.add(getOffset);
              imageCodesContainerRotations.add(getRotation);
              updateImageSize.add(getWidgetWidth);
              break;

            case 'Emoji':
              showEmojiWidget = true;
              emojiCodes.add(getAddData);
              emojiCodeOffsets.add(getOffset);
              selectedEmojiIcons.add(widgetData.selectedEmojiIcons);
              emojiCodesContainerRotations.add(getRotation);
              updateEmojiWidth.add(getWidgetWidth);
              break;

            case 'Figure':
              showFigureWidget = true;
              figureCodes.add(getAddData);
              figureOffsets.add(getOffset);
              isRectangaleUpdate.add(bool.parse(widgetData.isRectangale.toString()));
              isRoundRectangaleUpdate.add(bool.parse(widgetData.isRoundRectangale.toString()));
              isCircularFixedUpdate.add(bool.parse(widgetData.isCircularFixed.toString()));
              isCircularNotFixedUpdate.add(bool.parse(widgetData.isCircularNotFixed.toString()));
              updateFigureLineWidthSize.add(widgetData.sliderLineWidth!);
              updateFigureWidth.add(getWidgetWidth);
              updateFigureHeight.add(getWidgetHeight);
              figureCodesContainerRotations.add(getRotation);
              break;

            case 'Line':
              showLineWidget = true;
              lineCodes.add(getAddData);
              lineOffsets.add(getOffset);
              updateLineWidth.add(getWidgetWidth);
              isDottedLineUpdate.add(bool.parse(widgetData.isDottedLine.toString()));
              updateSliderLineWidth.add(widgetData.sliderLineWidth!);
              lineCodesContainerRotations.add(getRotation);
              updateSliderLineWidth.add(widgetData.sliderLineWidth!);
              break;

            case 'Background Image':
              showBackgroundImageContainerWidget = true;
              selectedImage = getAddData;
              break;
          }
        }
        setState(() {});
      } else {
        if (kDebugMode) {
          print('No widget containers found for Main Container ID: $containerId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error retrieving containers: $e');
      }
    }
  }

  /// All Widget Container
  Future<void> clearContainerFlag() async {
    showTextEditingContainerFlag = false;
    showBarcodeContainerFlag = false;
    showQrcodeContainerFlag = false;
    showTableContainerFlag = false;
    showImageContainerFlag = false;
    showDateContainerFlag = false;
    showEmojiContainerFlag = false;
    showLineContainerFlag = false;
    showFigureContainerFlag = false;
    showSerialContainerFlag = false;
    showBackgroundImageContainerFlag = false;
  }

  /// show text editing container
  Widget _showTextEditingContainer(double screenWidth) {
    return SingleChildScrollView(
      child: Stack(children: [
        Container(
          padding: REdgeInsets.only(bottom: 30.h),
          margin: REdgeInsets.only(top: 10.h),
          alignment: Alignment.topCenter,
          child: Image.asset('assets/icons/rectangle.png'),
        ),
        Container(
          margin: REdgeInsets.only(top: 15.h),
          width: screenWidth,
          decoration: BoxDecoration(
            color: const Color(0xff5DBCFF).withOpacity(0.13),
            borderRadius: BorderRadius.all(Radius.circular(13.w)),
          ),
          child: Column(
            children: [
              _buildOptionRow(
                [
                  _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                    setState(() {
                      showTextEditingWidget = true;
                      textBorderWidget = false;
                    });
                    await clearContainerFlag();
                  }),
                  Image.asset('assets/images/line_c.png'),
                  _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                    setState(() {
                      showTextEditingContainerFlag = false;
                      deleteTextCode(selectedTextCodeIndex);
                    });
                  }),
                  /*_buildTextIonButton(
                      'assets/icons/multiple.png', 'Multiple', () {}),
                  _buildTextIonButton(
                      'assets/icons/mirroring_icon.png', 'Mirroring', () {}),
                  _buildTextIonButton(
                      'assets/icons/lock_icon.png', 'Lock', () {}),*/
                  _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                    setState(() {
                      if (textContainerRotations[selectedTextCodeIndex] == 0.0) {
                        // Rotate to vertical
                        textContainerRotations[selectedTextCodeIndex] = -90 * pi / 180;
                      } else if (textContainerRotations[selectedTextCodeIndex] == -90 * pi / 180) {
                        // Rotate to horizontal
                        textContainerRotations[selectedTextCodeIndex] = pi;
                      } else if (textContainerRotations[selectedTextCodeIndex] == pi) {
                        // Rotate back to vertical
                        textContainerRotations[selectedTextCodeIndex] = 90 * pi / 180;
                      } else if (textContainerRotations[selectedTextCodeIndex] == 90 * pi / 180) {
                        // Rotate to horizontal
                        textContainerRotations[selectedTextCodeIndex] = 0.0;
                      }
                    });
                  }),
                ],
              ),
              SizedBox(height: 10.h),
              Container(height: 180.h, color: Colors.white, child: _textEditingOptions(context, screenWidth)),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _textEditingOptions(context, screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        //SizedBox(height: 60.h),
        _textEditingOptionRow([
          IconButton(
            onPressed: () {
              _toggleBold(updateTextBold, selectedTextCodeIndex);
            },
            icon: Icon(
              updateTextBold[selectedTextCodeIndex] ? Icons.format_bold : Icons.format_bold,
              color: updateTextBold[selectedTextCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _toggleUnderline(updateTextUnderline, selectedTextCodeIndex);
            },
            icon: Icon(
              updateTextUnderline[selectedTextCodeIndex] ? Icons.format_underline : Icons.format_underline,
              color: updateTextUnderline[selectedTextCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
              onPressed: () {
                _toggleItalic(updateTextItalic, selectedTextCodeIndex);
              },
              icon: Icon(
                updateTextItalic[selectedTextCodeIndex] ? Icons.format_italic : Icons.format_italic,
                color: updateTextItalic[selectedTextCodeIndex] ? Colors.black : Colors.grey,
              )),
          SizedBox(width: 60.w),
          IconButton(
            onPressed: () {
              _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.left);
              updateTextAlignment[selectedTextCodeIndex] = TextAlign.left;
            },
            icon: Icon(
              selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
                  ? Icons.format_align_left
                  : Icons.error,
              color: updateTextAlignment[selectedTextCodeIndex] == TextAlign.left ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.center);
              updateTextAlignment[selectedTextCodeIndex] = TextAlign.center;
            },
            icon: Icon(
              selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
                  ? Icons.format_align_center
                  : Icons.error,
              color: TextAlign.center == updateTextAlignment[selectedTextCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.right);
              updateTextAlignment[selectedTextCodeIndex] = TextAlign.right;
            },
            icon: Icon(
              selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
                  ? Icons.format_align_right
                  : Icons.error,
              color: TextAlign.right == updateTextAlignment[selectedTextCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
        ]),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.textFontSize, style: bodySmall.copyWith(fontFamily: pMedium)),
              Slider(
                min: 8,
                max: 100,
                value: updateTextFontSize[selectedTextCodeIndex],
                onChanged: (value) {
                  setState(() {
                    updateTextFontSize[selectedTextCodeIndex] = value;
                  });
                },
              ),
              Container(
                height: 20,
                width: 32,
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
                child: Center(
                  child: Text(
                    updateTextFontSize[selectedTextCodeIndex].toString(),
                    style: const TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 65.h),
        /*Padding(
          padding: REdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Character arrangement',
                  style: bodySmall.copyWith(fontFamily: pMedium)),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset(
                    'assets/icons/horizontal_icon.png',
                  )),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset('assets/icons/vertical_icon.png')),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset('assets/icons/curved_icon.png')),
            ],
          ),
        ),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Wrap by word', style: bodySmall),
              GestureDetector(
                onTap: warpByWordSwitch,
                child: Container(
                  width: 60,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: _wrapByWord ? Colors.green : Colors.grey,
                  ),
                  child: Row(
                    mainAxisAlignment: _wrapByWord
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reverse Type', style: bodySmall),
              GestureDetector(
                onTap: reverseTypeSwitch,
                child: Container(
                  width: 60,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: _reverseType ? Colors.green : Colors.grey,
                  ),
                  child: Row(
                    mainAxisAlignment: _reverseType
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),*/
      ],
    );
  }

  Widget _serialTextEditingOptions(context, screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        //SizedBox(height: 60.h),
        _textEditingOptionRow([
          IconButton(
            onPressed: () {
              _toggleBold(updateSerialBold, selectedSerialCodeIndex);
            },
            icon: Icon(
              updateSerialBold[selectedSerialCodeIndex] ? Icons.format_bold : Icons.format_bold,
              color: updateSerialBold[selectedSerialCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _toggleUnderline(updateSerialUnderline, selectedSerialCodeIndex);
            },
            icon: Icon(
              updateSerialUnderline[selectedSerialCodeIndex] ? Icons.format_underline : Icons.format_underline,
              color: updateSerialUnderline[selectedSerialCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
              onPressed: () {
                _toggleItalic(updateSerialItalic, selectedSerialCodeIndex);
              },
              icon: Icon(
                updateSerialItalic[selectedSerialCodeIndex] ? Icons.format_italic : Icons.format_italic,
                color: updateSerialItalic[selectedSerialCodeIndex] ? Colors.black : Colors.grey,
              )),
          SizedBox(width: 60.w),
          IconButton(
            onPressed: () {
              _changeAlignment(updateSerialAlignment, selectedSerialCodeIndex, TextAlign.left);
              updateSerialAlignment[selectedSerialCodeIndex] = TextAlign.left;
            },
            icon: Icon(
              selectedSerialCodeIndex >= 0 && selectedSerialCodeIndex < updateSerialAlignment.length
                  ? Icons.format_align_left
                  : Icons.error,
              color: updateSerialAlignment[selectedSerialCodeIndex] == TextAlign.left ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _changeAlignment(updateSerialAlignment, selectedSerialCodeIndex, TextAlign.center);
              updateSerialAlignment[selectedSerialCodeIndex] = TextAlign.center;
            },
            icon: Icon(
              selectedSerialCodeIndex >= 0 && selectedSerialCodeIndex < updateSerialAlignment.length
                  ? Icons.format_align_center
                  : Icons.error,
              color: TextAlign.center == updateSerialAlignment[selectedSerialCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
          IconButton(
            onPressed: () {
              _changeAlignment(updateSerialAlignment, selectedSerialCodeIndex, TextAlign.right);
              updateSerialAlignment[selectedSerialCodeIndex] = TextAlign.right;
            },
            icon: Icon(
              selectedSerialCodeIndex >= 0 && selectedSerialCodeIndex < updateSerialAlignment.length
                  ? Icons.format_align_right
                  : Icons.error,
              color: TextAlign.right == updateSerialAlignment[selectedSerialCodeIndex] ? Colors.black : Colors.grey,
            ),
          ),
        ]),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.textFontSize, style: bodySmall.copyWith(fontFamily: pMedium)),
              Slider(
                min: 15,
                max: 100,
                value: updateSerialFontSize[selectedSerialCodeIndex],
                onChanged: (value) {
                  setState(() {
                    updateSerialFontSize[selectedSerialCodeIndex] = value;
                  });
                },
              ),
              Container(
                height: 20,
                width: 32,
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
                child: Center(
                  child: Text(
                    updateSerialFontSize[selectedSerialCodeIndex].toString(),
                    style: const TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 65.h),
        /*Padding(
          padding: REdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Character arrangement',
                  style: bodySmall.copyWith(fontFamily: pMedium)),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset(
                    'assets/icons/horizontal_icon.png',
                  )),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset('assets/icons/vertical_icon.png')),
              IconButton(
                  onPressed: () {},
                  icon: Image.asset('assets/icons/curved_icon.png')),
            ],
          ),
        ),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Wrap by word', style: bodySmall),
              GestureDetector(
                onTap: warpByWordSwitch,
                child: Container(
                  width: 60,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: _wrapByWord ? Colors.green : Colors.grey,
                  ),
                  child: Row(
                    mainAxisAlignment: _wrapByWord
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reverse Type', style: bodySmall),
              GestureDetector(
                onTap: reverseTypeSwitch,
                child: Container(
                  width: 60,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: _reverseType ? Colors.green : Colors.grey,
                  ),
                  child: Row(
                    mainAxisAlignment: _reverseType
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),*/
      ],
    );
  }

  Widget _buildTextIonButton(String imagePath, String label, VoidCallback onPressed) {
    return SizedBox(
      child: Column(
        children: [
          IconButton(
            onPressed: onPressed,
            icon: Image.asset(
              imagePath,
              width: 24.w,
              height: 24.h,
            ),
            color: Colors.grey,
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(12),
              color: Colors.black45,
              fontFamily: 'Poppins-Regular',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textEditingOptionRow(List<Widget> children) {
    return Row(
      children: children,
    );
  }

  /// textCode functionality
  void _toggleBold(List<bool> updateTextBold, int selectedTextCodeIndex) {
    setState(() {
      final previousText = textEditingController.text;
      isBold = !isBold;
      if (isBold) {
        updateTextBold[selectedTextCodeIndex] = true;
      } else {
        updateTextBold[selectedTextCodeIndex] = false;
      }
      undoStack.add(previousText);
      _applyChanges();
    });
  }

  void _toggleUnderline(List<bool> updateTextUnderline, int selectedTextCodeIndex) {
    setState(() {
      final previousText = textEditingController.text;
      isUnderline = !isUnderline;
      if (isUnderline) {
        updateTextUnderline[selectedTextCodeIndex] = true;
      } else {
        updateTextUnderline[selectedTextCodeIndex] = false;
      }
      undoStack.add(previousText);
      _applyChanges();
    });
  }

  void _toggleItalic(List<bool> updateTextItalic, int selectedTextCodeIndex) {
    setState(() {
      final previousText = textEditingController.text;
      isItalic = !isItalic;
      if (isItalic) {
        updateTextItalic[selectedTextCodeIndex] = true;
      } else {
        updateTextItalic[selectedTextCodeIndex] = false;
      }
      undoStack.add(previousText);
      _applyChanges();
    });
  }

  void _changeAlignment(List<TextAlign> updateTextAlignment, int selectedTextCodeIndex, TextAlign alignment) {
    setState(() {
      final previousText = textEditingController.text;
      textAlignment = alignment;
      updateTextAlignment[selectedTextCodeIndex] = alignment;
      undoStack.add(previousText);
      _applyChanges();
    });
  }

  void _applyChanges() {
    textEditingController.value = TextEditingValue(
      text: currentText,
      selection: TextSelection.collapsed(offset: currentText.length),
    );
  }

  ///show barcode container
  Widget _showBarcodeContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showBarcodeWidget = true;
                    barcodeBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    deleteBarCode(selectedBarCodeIndex);
                    showBarcodeContainerFlag = false;
                  });
                }),
                /*_buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                _buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    if (barCodesContainerRotations[selectedBarCodeIndex] == 0.0) {
                      barCodesContainerRotations[selectedBarCodeIndex] = -90 * pi / 180;
                    } else if (barCodesContainerRotations[selectedBarCodeIndex] == -90 * pi / 180) {
                      barCodesContainerRotations[selectedBarCodeIndex] = pi; // 180 degrees
                    } else if (barCodesContainerRotations[selectedBarCodeIndex] == pi) {
                      barCodesContainerRotations[selectedBarCodeIndex] = 90 * pi / 180;
                    } else if (barCodesContainerRotations[selectedBarCodeIndex] == 90 * pi / 180) {
                      barCodesContainerRotations[selectedBarCodeIndex] = 0.0;
                    }
                  });
                }),
              ],
            ),
            Expanded(
              child: SizedBox(
                  height: 180.h,
                  width: double.infinity,
                  child: SingleChildScrollView(
                    child: Container(
                      color: Colors.white,
                      padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 30.h),
                              Text(
                                AppLocalizations.of(context)!.content,
                                style: bodySmall,
                              ),
                              SizedBox(width: 30.w),
                              InkWell(
                                onTap: () {
                                  _showBarcodeInputDialog(selectedBarCodeIndex, context);
                                },
                                child: Container(
                                  height: 35.h,
                                  width: 230.w,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.all(Radius.circular(8.r))),
                                  child: Center(
                                    child: Text(
                                      barCodes.isNotEmpty ? barCodes[selectedBarCodeIndex] : barcodeData,
                                      style: bodySmall,
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 30.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 30.h),
                              Text(
                                '${AppLocalizations.of(context)!.encoding}\n ${AppLocalizations.of(context)!.type}',
                                style: bodySmall,
                              ),
                              SizedBox(width: 30.w),
                              Container(
                                height: 35.h,
                                width: 230.w,
                                decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8.r))),

                                ///dolon
                                child: EncodingTypePicker(
                                  selectedType: encodingType,
                                  supportedTypes: supportedEncodingTypes,
                                  onTypeChanged: (value) {
                                    setState(() {
                                      encodingType = value;
                                      errorMessage = "";
                                    });
                                  },
                                  onConfirm: (value) {
                                    setState(() {
                                      encodingType = value;
                                      _checkDataLength(value);
                                      if (!isSupportedType) {
                                        errorMessage = '${AppLocalizations.of(context)!.invalidDataLengthFor} $value';
                                      } else {
                                        errorMessage = "";
                                      }
                                    });
                                  },
                                  confirmButtonText: AppLocalizations.of(context)!.confirm,
                                  cancelButtonText: AppLocalizations.of(context)!.cancel,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 30.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(AppLocalizations.of(context)!.showBarcodeData, style: bodySmall),
                              GestureDetector(
                                onTap: showBarcodeDataSwitch,
                                child: Container(
                                  width: 60,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: showBarData ? Colors.green : Colors.grey,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: showBarData ? MainAxisAlignment.end : MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.rectangle,
                                          borderRadius: BorderRadius.circular(12),
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(AppLocalizations.of(context)!.drawFontSize, style: bodySmall),
                              Slider(
                                min: 15,
                                max: 28,
                                value: brFontSizeData[selectedBarCodeIndex],
                                onChanged: (value) {
                                  setState(() {
                                    brFontSizeData[selectedBarCodeIndex] = value;
                                  });
                                },
                              ),
                              Container(
                                height: 20,
                                width: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: Center(
                                  child: Text(
                                    brFontSizeData[selectedBarCodeIndex].toStringAsFixed(0),
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  )),
            ),
          ],
        ),
      ),
    ]);
  }

  void _checkDataLength(String newType) {
    encodingType = newType;
    getBarcode(newType);
    setState(() {});
  }

  void showBarcodeDataSwitch() {
    setState(() {
      showBarData = !showBarData;
    });
  }

  ///show qrcode container
  Widget _showQrcodeContainer(double screenWidth) {
    return SingleChildScrollView(
      child: Stack(children: [
        Container(
          padding: REdgeInsets.only(bottom: 30.h),
          margin: REdgeInsets.only(top: 10.h),
          alignment: Alignment.topCenter,
          child: Image.asset('assets/icons/rectangle.png'),
        ),
        Container(
          margin: REdgeInsets.only(top: 15.h),
          width: screenWidth,
          decoration: BoxDecoration(
            color: const Color(0xff5DBCFF).withOpacity(0.13),
            borderRadius: BorderRadius.all(Radius.circular(13.w)),
          ),
          child: Column(
            children: [
              _buildOptionRow(
                [
                  _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                    setState(() {
                      showQrcodeWidget = true;
                      qrcodeBorderWidget = false;
                    });
                    await clearContainerFlag();
                  }),
                  Image.asset('assets/images/line_c.png'),
                  _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                    setState(() {
                      deleteQRCode(selectedQRCodeIndex);
                      showQrcodeContainerFlag = false;
                    });
                  }),
                  /*_buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                  _buildTextIonButton(
                      'assets/icons/multiple.png', 'Multiple', () {}),
                  _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                  _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                  _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                    setState(() {
                      if (qrCodesContainerRotations[selectedQRCodeIndex] == 0.0) {
                        qrCodesContainerRotations[selectedQRCodeIndex] = -90 * pi / 180;
                      } else if (qrCodesContainerRotations[selectedQRCodeIndex] == -90 * pi / 180) {
                        qrCodesContainerRotations[selectedQRCodeIndex] = pi; // 180 degrees
                      } else if (qrCodesContainerRotations[selectedQRCodeIndex] == pi) {
                        qrCodesContainerRotations[selectedQRCodeIndex] = 90 * pi / 180;
                      } else if (qrCodesContainerRotations[selectedQRCodeIndex] == 90 * pi / 180) {
                        qrCodesContainerRotations[selectedQRCodeIndex] = 0.0;
                      }
                    });
                  }),
                ],
              ),
              SizedBox(height: 20.h),
              SingleChildScrollView(
                child: Container(
                  height: 170.h,
                  width: screenWidth,
                  color: Colors.white,
                  padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          Text(
                            AppLocalizations.of(context)!.content,
                            style: bodySmall,
                          ),
                          SizedBox(width: 30.w),
                          InkWell(
                            onTap: () {
                              _showQrcodeInputDialog(selectedQRCodeIndex, context);
                            },
                            child: Container(
                              height: 35.h,
                              width: 230.w,
                              decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8.r))),
                              child: Center(
                                child: Text(
                                  qrCodes.isNotEmpty ? qrCodes[selectedQRCodeIndex] : qrcodeData,
                                  style: bodySmall,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 30.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          Text(
                            '${AppLocalizations.of(context)!.encoding}\n ${AppLocalizations.of(context)!.type}',
                            style: bodySmall,
                          ),
                          SizedBox(width: 30.w),
                          Container(
                            height: 35.h,
                            width: 230.w,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8.r))),
                            child: Center(
                              child: Text(AppLocalizations.of(context)!.qrCode, style: bodySmall),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ]),
    );
  }

  /// show table container
  Widget _showTableContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow([
              _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                setState(() {
                  showTableWidget = true;
                  tableBorderWidget = false;
                  tableCellColor = false;
                });
                await clearContainerFlag();
              }),
              Image.asset('assets/images/line_c.png'),
              _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                setState(() {
                  showTableContainerFlag = false;
                  deleteTableCode(selectedTableCodeIndex);
                });
              }),
            ]),
            SizedBox(height: 15.h),
            showStyleContainer
                ? Expanded(child: SingleChildScrollView(child: _tableTextEditingOptions()))
                : Expanded(
                    child: SingleChildScrollView(
                    child: Container(
                      color: Colors.white,
                      padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  addColumn();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/icons/inset_colum_icon.png'),
                                    SizedBox(
                                      height: 14.h,
                                      child: Text(AppLocalizations.of(context)!.insertColum),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  addRow();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/icons/insert_row_icon.png'),
                                    SizedBox(
                                      height: 14.h,
                                      child: Text(AppLocalizations.of(context)!.insertRow),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  removeColumn();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/icons/delete_colum_icon.png'),
                                    SizedBox(
                                      height: 14.h,
                                      child: Text(AppLocalizations.of(context)!.deleteColumn),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  removeRow();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/icons/delete_row_icon.png'),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 14.h,
                                      child: Text(AppLocalizations.of(context)!.deleteRow),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 20.h),
                          CustomSlider(
                            context: context,
                            text: AppLocalizations.of(context)!.lineWidth,
                            initialValue: updateTableCellWidth[selectedTableCodeIndex],
                            minValue: 2.0,
                            maxValue: 10.0,
                            onChanged: (value) {
                              setState(() {
                                updateTableCellWidth[selectedTableCodeIndex] = value;
                              });
                            },
                          ),
                          SizedBox(height: 15.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                height: 25.h,
                                width: 100.w,
                                child: Text(AppLocalizations.of(context)!.rowHeight, style: bodySmall),
                              ),
                              SizedBox(
                                width: 198.w,
                                child: Slider(
                                  min: 10,
                                  max: 300,
                                  value: selectedRowIndex[selectedTableCodeIndex] >= 0 &&
                                          selectedRowIndex[selectedTableCodeIndex] < rowHeights[selectedTableCodeIndex].length
                                      ? rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                          .clamp(10, 300)
                                      : 20,
                                  activeColor: primaryBlue,
                                  onChanged: (value) {
                                    setState(() {
                                      if (selectedRowIndex[selectedTableCodeIndex] >= 0 &&
                                          selectedRowIndex[selectedTableCodeIndex] < rowHeights[selectedTableCodeIndex].length) {
                                        rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]] = value;
                                      }
                                    });
                                  },
                                ),
                              ),
                              Container(
                                height: 20.0,
                                width: 32.0,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: Center(
                                  child: Text(
                                    selectedRowIndex[selectedTableCodeIndex] >= 0 &&
                                            selectedRowIndex[selectedTableCodeIndex] < rowHeights[selectedTableCodeIndex].length
                                        ? rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                            .toStringAsFixed(0)
                                        : '0',
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 15.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                height: 25.h,
                                width: 100.w,
                                child: Text(AppLocalizations.of(context)!.columnWidth, style: bodySmall),
                              ),
                              SizedBox(
                                width: 198.w,
                                child: Slider(
                                  min: 10,
                                  max: 300,
                                  value: selectedColIndex[selectedTableCodeIndex] >= 0 &&
                                          selectedColIndex[selectedTableCodeIndex] < columnWidths[selectedTableCodeIndex].length
                                      ? columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]]
                                          .clamp(10, 300)
                                      : 20,
                                  activeColor: primaryBlue,
                                  onChanged: (value) {
                                    setState(() {
                                      if (selectedColIndex[selectedTableCodeIndex] >= 0 &&
                                          selectedColIndex[selectedTableCodeIndex] <
                                              columnWidths[selectedTableCodeIndex].length) {
                                        columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]] = value;
                                      }
                                    });
                                  },
                                ),
                              ),
                              Container(
                                height: 20.0,
                                width: 32.0,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: Center(
                                  child: Text(
                                    selectedColIndex[selectedTableCodeIndex] >= 0 &&
                                            selectedColIndex[selectedTableCodeIndex] < columnWidths[selectedTableCodeIndex].length
                                        ? columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]]
                                            .toStringAsFixed(0)
                                        : '0',
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            Container(
              padding: REdgeInsets.symmetric(horizontal: 15),
              height: 50,
              width: screenWidth,
              color: Colors.grey.shade300,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = false;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.table,
                        style: showStyleContainer ? bodySmall : bodySmall.copyWith(color: Colors.blue),
                      )),
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = !showStyleContainer;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.text,
                        style: showStyleContainer ? bodySmall.copyWith(color: Colors.blue) : bodySmall,
                      ))
                ],
              ),
            )
          ],
        ),
      ),
    ]);
  }

  Widget _tableTextEditingOptions() {
    return Container(
      color: Colors.white,
      height: 130.h,
      child: Padding(
        padding: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Style Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // Text Bold icon
                    IconButton(
                      onPressed: () {
                        _tableToggleBold();
                      },
                      icon: Icon(
                        tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                [selectedColIndex[selectedTableCodeIndex]]
                            ? Icons.format_bold
                            : Icons.format_bold,
                        color: tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                [selectedColIndex[selectedTableCodeIndex]]
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),

                    // Text underline icon
                    IconButton(
                      onPressed: () {
                        _tableToggleUnderline();
                      },
                      icon: Icon(
                        tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                [selectedColIndex[selectedTableCodeIndex]]
                            ? Icons.format_underline
                            : Icons.format_underline,
                        color: tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                [selectedColIndex[selectedTableCodeIndex]]
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),

                    // Text Italic icon
                    IconButton(
                        onPressed: () {
                          _tableToggleItalic();
                        },
                        icon: Icon(
                          tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                  [selectedColIndex[selectedTableCodeIndex]]
                              ? Icons.format_italic
                              : Icons.format_italic,
                          color: tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                  [selectedColIndex[selectedTableCodeIndex]]
                              ? Colors.black
                              : Colors.grey,
                        )),
                  ],
                ),

                // Table Text Alignment icon
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        _tableTextChangeAlignment(Alignment.centerLeft);
                      },
                      icon: Icon(
                        Icons.format_align_left,
                        color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                    [selectedColIndex[selectedTableCodeIndex]] ==
                                Alignment.centerLeft
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _tableTextChangeAlignment(Alignment.center);
                      },
                      icon: Icon(
                        Icons.format_align_center,
                        color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                    [selectedColIndex[selectedTableCodeIndex]] ==
                                Alignment.center
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _tableTextChangeAlignment(Alignment.centerRight);
                      },
                      icon: Icon(
                        Icons.format_align_right,
                        color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                    [selectedColIndex[selectedTableCodeIndex]] ==
                                Alignment.centerRight
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),
                  ],
                )
              ],
            ),
            SizedBox(height: 10.w),

            // Text font Size section
            Padding(
              padding: REdgeInsets.only(left: 7, right: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.textFontSize, style: bodySmall.copyWith(fontFamily: pMedium)),
                  Slider(
                    min: 15,
                    max: 100,
                    value: tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                        [selectedColIndex[selectedTableCodeIndex]],
                    onChanged: (value) {
                      setState(() {
                        tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                            [selectedColIndex[selectedTableCodeIndex]] = value;
                      });
                    },
                  ),
                  Container(
                    height: 20,
                    width: 32,
                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
                    child: Center(
                      child: Text(
                        tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
                                [selectedColIndex[selectedTableCodeIndex]]
                            .toStringAsFixed(0),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _tableToggleBold() {
    if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextBold.length) {
      isBold = !isBold;
      tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]][selectedColIndex[selectedTableCodeIndex]] =
          isBold;
      setState(() {});
    } else {
      if (kDebugMode) {
        print('Invalid index: $selectedTableCodeIndex');
      }
    }
  }

  void _tableToggleUnderline() {
    if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextBold.length) {
      isUnderline = !isUnderline;
      tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
          [selectedColIndex[selectedTableCodeIndex]] = isUnderline;
      setState(() {});
    } else {
      if (kDebugMode) {
        print('Invalid index: $selectedTableCodeIndex');
      }
    }
  }

  void _tableToggleItalic() {
    if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextItalic.length) {
      isItalic = !isItalic;
      tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
          [selectedColIndex[selectedTableCodeIndex]] = isItalic;
      setState(() {});
    } else {
      if (kDebugMode) {
        print('Invalid index: $selectedTableCodeIndex');
      }
    }
  }

  void _tableTextChangeAlignment(Alignment newAlignment) {
    if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextAlignment.length) {
      tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
          [selectedColIndex[selectedTableCodeIndex]] = newAlignment;
      setState(() {});
    } else {
      if (kDebugMode) {
        print('Invalid index: $selectedTableCodeIndex');
      }
    }
  }

  // show Image container
  Widget _showImageContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showImageWidget = true;
                    imageBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showImageContainerFlag = false; // Hide additional container
                    //showImageWidget = false;
                    deleteImageCode(selectedImageCodeIndex);
                  });
                }),
                /*_buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    if (imageCodesContainerRotations[selectedImageCodeIndex] == 0.0) {
                      imageCodesContainerRotations[selectedImageCodeIndex] = -90 * pi / 180;
                    } else if (imageCodesContainerRotations[selectedImageCodeIndex] == -90 * pi / 180) {
                      imageCodesContainerRotations[selectedImageCodeIndex] = pi; // 180 degrees
                    } else if (imageCodesContainerRotations[selectedImageCodeIndex] == pi) {
                      imageCodesContainerRotations[selectedImageCodeIndex] = 90 * pi / 180;
                    } else if (imageCodesContainerRotations[selectedImageCodeIndex] == 90 * pi / 180) {
                      imageCodesContainerRotations[selectedImageCodeIndex] = 0.0;
                    }
                  });
                }),
              ],
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  height: 173.h,
                  width: screenWidth,
                  color: Colors.white,
                  padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.selectImageFromGallery}: ',
                            style: bodySmall,
                          ),
                          SizedBox(width: 10.w),
                          CustomButton(
                            text: AppLocalizations.of(context)!.gallery,
                            width: 120.h,
                            height: 43.w,
                            backgroundColor: Colors.white,
                            textColor: Colors.black54,
                            onTap: () {
                              showImageWidget = true;
                              generateImageCode(1);
                            },
                          )
                        ],
                      ),
                      SizedBox(height: 40.h),
                      Row(
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.selectImageFromPhone}: ',
                            style: bodySmall,
                          ),
                          SizedBox(width: 10.w),
                          CustomButton(
                            text: AppLocalizations.of(context)!.camera,
                            width: 120.h,
                            height: 43.w,
                            backgroundColor: Colors.white,
                            textColor: Colors.black54,
                            onTap: () {
                              showImageWidget = true;
                              generateImageCode(0);
                            },
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    ]);
  }

  // show scan popup dialog
  Future<void> scanTextBarcodeQrcode(BuildContext context) async {
    String scanResult;

    try {
      scanResult = await FlutterBarcodeScanner.scanBarcode(
        '#FF0000',
        'Cancel',
        true,
        ScanMode.DEFAULT,
      );
    } catch (e) {
      scanResult = 'Failed to get the barcode or QR code: $e';
    }
    await showScanDialog();
    setState(() {
      barcodeScanRes = scanResult;
      showTextResult = false;
      showBarcode = false;
      showQRCode = false;
    });
  }

  Future<void> showScanDialog() async {
    if (barcodeScanRes != '-1') {
      bool isButtonClick = true;
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
        ),
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Container(
                margin: REdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.scanningResult,
                      style: bodyMedium,
                    ),
                    SizedBox(height: 10.h),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        margin: REdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          AppLocalizations.of(context)!.chooseInsertionType,
                          style: bodySmall,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      height: 150.h,
                      width: 260.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(11.r)),
                      ),
                      child: Center(child: ScannerContainerState().buildResultWidget()),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              showTextResult = true;
                              showBarcode = false;
                              showQRCode = false;
                            });
                          },
                          child: Text(
                            AppLocalizations.of(context)!.text,
                            style: (showTextResult == true || isButtonClick == true)
                                ? const TextStyle(color: primaryBlue)
                                : bodySmall,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isButtonClick = false;
                              showBarcode = true;
                              showQRCode = false;
                              showTextResult = false;
                            });
                          },
                          child: Text(
                            AppLocalizations.of(context)!.barcode,
                            style: showBarcode ? const TextStyle(color: primaryBlue) : bodySmall,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isButtonClick = false;
                              showQRCode = true;
                              showBarcode = false;
                              showTextResult = false;
                            });
                          },
                          child: Text(
                            AppLocalizations.of(context)!.qrCode,
                            style: showQRCode ? const TextStyle(color: primaryBlue) : bodySmall,
                          ),
                        ),
                      ],
                    ),
                    ReusableButton(
                      text: AppLocalizations.of(context)!.confirm,
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          if (showBarcode || showQRCode || showTextResult) {
                            if (showQRCode) {
                              showQrcodeWidget = true;
                              showQrcodeContainerFlag = true;
                              generateQRCode(barcodeScanRes, 2);
                            } else if (showBarcode) {
                              showBarcodeWidget = true;
                              showBarcodeContainerFlag = true;
                              generateBarCode(barcodeScanRes, 2);
                            } else if (showTextResult) {
                              showTextEditingWidget = true;
                              showTextEditingContainerFlag = true;
                              generateTextCode(barcodeScanRes, 2);
                            }
                          } else {
                            showTextResult = true;
                            showTextEditingWidget = true;
                            showTextEditingContainerFlag = true;
                            generateTextCode(barcodeScanRes, 2);
                          }
                        });
                      },
                      width: 170.w,
                      height: 45.h,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ).then((_) {
        setState(() {
          // Update the main Container widget after closing the modal
          resultWidget = ScannerContainerState().buildResultWidget();
        });
      });
    }
  }

  // show DatePicker and serial number text style container flag
  bool showStyleContainer = false;

  // Show Date Container
  Widget _showDateContainer(double screenWidth, BuildContext context) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showTextEditingWidget = true;
                    textBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showDateContainerFlag = false;
                    deleteTextCode(selectedTimeCodeIndex);
                  });
                }),
                /*_buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                _buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    if (textContainerRotations[selectedTextCodeIndex] == 0.0) {
                      // Rotate to vertical
                      textContainerRotations[selectedTextCodeIndex] = -90 * pi / 180;
                    } else if (textContainerRotations[selectedTextCodeIndex] == -90 * pi / 180) {
                      // Rotate to horizontal
                      textContainerRotations[selectedTextCodeIndex] = pi; // 180 degrees
                    } else if (textContainerRotations[selectedTextCodeIndex] == pi) {
                      // Rotate back to vertical
                      textContainerRotations[selectedTextCodeIndex] = 90 * pi / 180;
                    } else if (textContainerRotations[selectedTextCodeIndex] == 90 * pi / 180) {
                      // Rotate to horizontal
                      textContainerRotations[selectedTextCodeIndex] = 0.0;
                    }
                  });
                }),
              ],
            ),
            SizedBox(height: 10.h),
            if (showStyleContainer)
              Expanded(
                  child: SingleChildScrollView(
                      child: Container(
                          color: Colors.white,
                          padding: REdgeInsets.symmetric(horizontal: 5, vertical: 10),
                          child: _textEditingOptions(context, screenWidth))))
            else
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    height: 145.h,
                    width: screenWidth,
                    color: Colors.white,
                    padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '${AppLocalizations.of(context)!.dateAndFormat}:',
                              style: bodySmall,
                            ),
                            SizedBox(width: 10.w),
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade300),
                                onPressed: () {
                                  showDatePickerDialog(context);
                                },
                                child: Text(AppLocalizations.of(context)!.selectDateAndFormat, style: bodySmall)),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        Row(
                          children: [
                            Text(
                              '${AppLocalizations.of(context)!.timeAndFormat} :',
                              style: bodySmall,
                            ),
                            SizedBox(width: 10.w),
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade300),
                                onPressed: () {
                                  showTimeDatePickerDialog(context);
                                },
                                child: Text(AppLocalizations.of(context)!.selectTimeAndFormat, style: bodySmall)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Container(
              padding: REdgeInsets.symmetric(horizontal: 15),
              height: 50,
              width: screenWidth,
              color: Colors.grey.shade300,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = false;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.format,
                        style: showStyleContainer ? bodySmall : bodySmall.copyWith(color: Colors.blue),
                      )),
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = !showStyleContainer;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.style,
                        style: showStyleContainer ? bodySmall.copyWith(color: Colors.blue) : bodySmall,
                      ))
                ],
              ),
            )
          ],
        ),
      ),
    ]);
  }

  // show Emoji container
  Widget _showEmojiContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 70.h,
              child: _buildOptionRow([
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showEmojiWidget = true;
                    emojiIconBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showEmojiContainerFlag = false;
                    deleteEmojiCode(selectedEmojiCodeIndex);
                  });
                }),
                /*_buildTextIonButton(
                      'assets/icons/multiple.png', 'Multiple', () {}),
                  _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                  _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    if (emojiCodesContainerRotations[selectedEmojiCodeIndex] == 0.0) {
                      // Rotate to vertical
                      emojiCodesContainerRotations[selectedEmojiCodeIndex] = -90 * pi / 180;
                    } else if (emojiCodesContainerRotations[selectedEmojiCodeIndex] == -90 * pi / 180) {
                      // Rotate to horizontal
                      emojiCodesContainerRotations[selectedEmojiCodeIndex] = pi; // 180 degrees
                    } else if (emojiCodesContainerRotations[selectedEmojiCodeIndex] == pi) {
                      // Rotate back to vertical
                      emojiCodesContainerRotations[selectedEmojiCodeIndex] = 90 * pi / 180;
                    } else if (emojiCodesContainerRotations[selectedEmojiCodeIndex] == 90 * pi / 180) {
                      // Rotate to horizontal
                      emojiCodesContainerRotations[selectedEmojiCodeIndex] = 0.0;
                    }
                  });
                }),
              ]),
            ),
            Expanded(
              child: Container(
                color: Colors.white,
                child: emojiIconContainer(),
              ),
            )
          ],
        ),
      ),
    ]);
  }

  // Show serial number Container
  Widget _showSerialContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow([
              _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                await clearContainerFlag();
                setState(() {
                  serialBorderWidget = false;
                });
              }),
              Image.asset('assets/images/line_c.png'),
              _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                setState(() {
                  showSerialContainerFlag = false;
                  deleteSerialTextCode(selectedSerialCodeIndex);
                });
              }),
              /*  _buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                _buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
              _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                setState(() {
                  if (textContainerRotations[selectedTextCodeIndex] == 0.0) {
                    // Rotate to vertical
                    textContainerRotations[selectedTextCodeIndex] = -90 * pi / 180;
                  } else if (textContainerRotations[selectedTextCodeIndex] == -90 * pi / 180) {
                    // Rotate to horizontal
                    textContainerRotations[selectedTextCodeIndex] = pi; // 180 degrees
                  } else if (textContainerRotations[selectedTextCodeIndex] == pi) {
                    // Rotate back to vertical
                    textContainerRotations[selectedTextCodeIndex] = 90 * pi / 180;
                  } else if (textContainerRotations[selectedTextCodeIndex] == 90 * pi / 180) {
                    // Rotate to horizontal
                    textContainerRotations[selectedTextCodeIndex] = 0.0;
                  }
                });
              }),
            ]),
            SizedBox(height: 10.h),
            if (showStyleContainer)
              Expanded(
                child: SingleChildScrollView(
                  child: Container(color: Colors.white, child: _serialTextEditingOptions(context, screenWidth)),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: screenWidth,
                    color: Colors.white,
                    padding: REdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                String getTextValue = prefixNumber[selectedSerialCodeIndex];
                                _showSerialInputDialog(selectedSerialCodeIndex, context, 1, getTextValue);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: REdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.prefix} \t',
                                        style: const TextStyle(color: Colors.grey),
                                      ),
                                      Text(prefixNumber.isNotEmpty ? prefixNumber[selectedSerialCodeIndex] : ''),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                String getTextValue = suffixNumber[selectedSerialCodeIndex];
                                _showSerialInputDialog(selectedSerialCodeIndex, context, 2, getTextValue);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.suffix} \t',
                                        style: const TextStyle(color: Colors.grey),
                                      ),
                                      Text(suffixNumber.isNotEmpty ? suffixNumber[selectedSerialCodeIndex] : ''),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                String getTextValue = startingValue[selectedSerialCodeIndex].toString();

                                _showSerialInputDialog(selectedSerialCodeIndex, context, 3, getTextValue);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.startingValue} \t',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(startingValue.isNotEmpty ? startingValue[selectedSerialCodeIndex].toString() : ''),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                String getTextValue = incrementNumber[selectedSerialCodeIndex].toString();
                                _showSerialInputDialog(selectedSerialCodeIndex, context, 4, getTextValue);
                                // _showSerialInputDialog(selectedSerialCodeIndex, context, 4);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.increment}\t',
                                        style: const TextStyle(color: Colors.grey),
                                      ),
                                      Text(incrementNumber.isNotEmpty ? incrementNumber[selectedSerialCodeIndex].toString() : ''),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                _serialInputDialog(startPageController);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.startPage} \t',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(startPageController.text),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                _serialInputDialog(endPageController);
                              },
                              child: Container(
                                height: 30.h,
                                width: 140.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white30, width: 2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.endPage} \t',
                                        style: const TextStyle(color: Colors.grey),
                                      ),
                                      Text(endPageController.text),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Container(
              padding: REdgeInsets.symmetric(horizontal: 15),
              height: 50,
              width: screenWidth,
              color: Colors.grey.shade300,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = false;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.format,
                        style: showStyleContainer ? bodySmall : bodySmall.copyWith(color: Colors.blue),
                      )),
                  TextButton(
                      onPressed: () {
                        setState(() {
                          showStyleContainer = !showStyleContainer;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.style,
                        style: showStyleContainer ? bodySmall.copyWith(color: Colors.blue) : bodySmall,
                      ))
                ],
              ),
            )
          ],
        ),
      ),
    ]);
  }

  // Show Figure container
  Widget _showFigureContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showFigureWidget = true;
                    figureBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showFigureContainerFlag = false;
                    deleteFigureCode(selectedFigureCodeIndex);
                  });
                }),
                /*_buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                _buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    final currentRotation = figureCodesContainerRotations[selectedFigureCodeIndex];
                    if (currentRotation == 0.0) {
                      figureCodesContainerRotations[selectedFigureCodeIndex] = -90 * pi / 180;
                    } else if (currentRotation == -90 * pi / 180) {
                      figureCodesContainerRotations[selectedFigureCodeIndex] = 0.0;
                    }
                  });
                }),
              ],
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  height: 170.h,
                  width: screenWidth,
                  color: Colors.white,
                  padding: REdgeInsets.symmetric(vertical: 20),
                  child: Padding(
                    padding: REdgeInsets.symmetric(horizontal: 15),
                    child: SizedBox(
                      height: 250.h,
                      width: double.infinity,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.figureType,
                                style: bodySmall,
                              ),
                              //  SizedBox(
                              //   width: 60.w,
                              // ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        isRectangaleUpdate[selectedFigureCodeIndex] = true;
                                        isRoundRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isCircularFixedUpdate[selectedFigureCodeIndex] = false;
                                        isCircularNotFixedUpdate[selectedFigureCodeIndex] = false;
                                      });
                                    },
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 45.w,
                                      child: Image.asset('assets/icons/rectangle_button.png'),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        isRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isRoundRectangaleUpdate[selectedFigureCodeIndex] = true;
                                        isCircularFixedUpdate[selectedFigureCodeIndex] = false;
                                        isCircularNotFixedUpdate[selectedFigureCodeIndex] = false;
                                      });
                                    },
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 45.w,
                                      child: Image.asset('assets/icons/round_rectangle.png'),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        isRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isRoundRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isCircularFixedUpdate[selectedFigureCodeIndex] = true;
                                        isCircularNotFixedUpdate[selectedFigureCodeIndex] = false;
                                      });
                                    },
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 45.w,
                                      child: Image.asset('assets/icons/circle_button.png'),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        isRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isRoundRectangaleUpdate[selectedFigureCodeIndex] = false;
                                        isCircularFixedUpdate[selectedFigureCodeIndex] = false;
                                        isCircularNotFixedUpdate[selectedFigureCodeIndex] = true;
                                      });
                                    },
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 45.w,
                                      child: Image.asset('assets/icons/egg_circle_button.png'),
                                    ),
                                  )
                                ],
                              )
                            ],
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.figureWidth,
                                style: bodySmall,
                              ),
                              SizedBox(width: 15.w),
                              Slider(
                                value: updateFigureLineWidthSize[selectedFigureCodeIndex],
                                min: 2,
                                max: 10,
                                onChanged: (value) {
                                  setState(() {
                                    updateFigureLineWidthSize[selectedFigureCodeIndex] = value;
                                  });
                                },
                              ),
                              Container(
                                height: 20.h,
                                width: 40.w,
                                decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 1)),
                                child: Center(child: Text(updateFigureLineWidthSize[selectedFigureCodeIndex].toStringAsFixed(2))),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(AppLocalizations.of(context)!.fixedFigureSize, style: bodySmall),
                              GestureDetector(
                                onTap: fixedFigureSizeSwitch,
                                child: Container(
                                  width: 60,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: fixedFigureSize ? Colors.green : Colors.grey,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: fixedFigureSize ? MainAxisAlignment.end : MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.rectangle,
                                          borderRadius: BorderRadius.circular(12),
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    ]);
  }

  void fixedFigureSizeSwitch() {
    setState(() {
      fixedFigureSize = !fixedFigureSize;
    });
  }

  // Show Line container
  Widget _showLineContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            _buildOptionRow(
              [
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  setState(() {
                    showLineWidget = true;
                    lineBorderWidget = false;
                  });
                  await clearContainerFlag();
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showLineContainerFlag = false;
                    deleteLineCode(selectedLineCodeIndex);
                  });
                }),
                /*_buildTextIonButton('assets/icons/empty.png', 'Empty', () {}),
                _buildTextIonButton(
                    'assets/icons/multiple.png', 'Multiple', () {}),
                _buildTextIonButton('assets/icons/undo (2).png', 'Undo', () {}),
                _buildTextIonButton('assets/icons/redo.png', 'Redo', () {}),*/
                _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
                  setState(() {
                    final currentRotation = lineCodesContainerRotations[selectedLineCodeIndex];
                    if (currentRotation == 0.0) {
                      lineCodesContainerRotations[selectedLineCodeIndex] = -90 * pi / 180;
                    } else if (currentRotation == -90 * pi / 180) {
                      lineCodesContainerRotations[selectedLineCodeIndex] = 0.0;
                    }
                  });
                }),
              ],
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  height: 170.h,
                  width: screenWidth,
                  color: Colors.white,
                  padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
                  child: Padding(
                    padding: REdgeInsets.symmetric(horizontal: 5, vertical: 10),
                    child: SizedBox(
                      height: 200.h,
                      width: double.infinity,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.lineType,
                                style: bodySmall,
                              ),
                              SizedBox(
                                width: 135.w,
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    isDottedLineUpdate[selectedLineCodeIndex] = false;
                                  });
                                },
                                child: SizedBox(
                                  height: 20.h,
                                  width: 50.w,
                                  child: !isDottedLineUpdate[selectedLineCodeIndex]
                                      ? ColorFiltered(
                                          colorFilter: ColorFilter.mode(Colors.grey.withOpacity(0.5), BlendMode.srcATop),
                                          child: Image.asset('assets/icons/g_line.png'),
                                        )
                                      : ColorFiltered(
                                          colorFilter: ColorFilter.mode(Colors.grey.withOpacity(1), BlendMode.srcATop),
                                          child: Image.asset('assets/icons/g_line.png'),
                                        ),
                                ),
                              ),
                              SizedBox(width: 20.w),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    isDottedLineUpdate[selectedLineCodeIndex] = true;
                                  });
                                },
                                child: SizedBox(
                                  height: 20.h,
                                  width: 50.w,
                                  child: isDottedLineUpdate[selectedLineCodeIndex]
                                      ? ColorFiltered(
                                          colorFilter: ColorFilter.mode(Colors.grey.withOpacity(0.5), BlendMode.srcATop),
                                          child: Image.asset('assets/icons/dot_line.png'),
                                        )
                                      : ColorFiltered(
                                          colorFilter: ColorFilter.mode(Colors.grey.withOpacity(1), BlendMode.srcATop),
                                          child: Image.asset('assets/icons/dot_line.png'),
                                        ),
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.lineWidth,
                                style: bodySmall,
                              ),
                              SizedBox(width: 20.w),
                              Slider(
                                value: updateSliderLineWidth[selectedLineCodeIndex],
                                min: 2,
                                max: 10,
                                activeColor: primaryBlue,
                                onChanged: (value) {
                                  setState(() {
                                    updateSliderLineWidth[selectedLineCodeIndex] = value;
                                  });
                                },
                              ),
                              Container(
                                height: 20.h,
                                width: 40.w,
                                decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 1)),
                                child: Center(child: Text(updateSliderLineWidth[selectedLineCodeIndex].toStringAsFixed(2))),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    ]);
  }

  // Show backgroundImage container
  Widget _showBackgroundImageContainer(double screenWidth) {
    return Stack(children: [
      Container(
        padding: REdgeInsets.only(bottom: 30.h),
        margin: REdgeInsets.only(top: 10.h),
        alignment: Alignment.topCenter,
        child: Image.asset('assets/icons/rectangle.png'),
      ),
      Container(
        margin: REdgeInsets.only(top: 15.h),
        width: screenWidth,
        decoration: BoxDecoration(
          color: const Color(0xff5DBCFF).withOpacity(0.13),
          borderRadius: BorderRadius.all(Radius.circular(13.w)),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 70.h,
              child: _buildOptionRow([
                _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
                  await clearContainerFlag();
                  setState(() {});
                }),
                Image.asset('assets/images/line_c.png'),
                _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
                  setState(() {
                    showBackgroundImageContainerWidget = false;
                  });
                }),
              ]),
            ),
            Expanded(
              child: Container(color: Colors.white, child: backgroundImageContainer()),
            )
          ],
        ),
      ),
    ]);
  }

  /// Show input data Dialog Box
  bool isTextCleared = true;
  bool isBarcodeTextCleared = true;
  bool isQrCodesTextCleared = true;
  bool isSerialTextCleared = true;
  Map<int, TextEditingController> textControllers = {};
  Map<int, TextEditingController> serialTextControllers = {};
  Map<int, TextEditingController> barCodesControllers = {};
  Map<int, TextEditingController> qrCodesControllers = {};
  TextEditingController startPageController = TextEditingController(text: '1');
  TextEditingController endPageController = TextEditingController(text: '5');
  FocusNode inputFocusNode = FocusNode();

  void _showTextInputDialog(int selectIndex, BuildContext context) {
    var shouldShowText = widget.selectPlatform == 'Local' || widget.selectPlatform == 'Server';

    if (!textControllers.containsKey(selectIndex)) {
      textControllers[selectIndex] = TextEditingController(
        text: shouldShowText ? textCodes[selectIndex] : '',
      );
    }

    final TextEditingController? inputTextEditingController = textControllers[selectIndex];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        FocusScope.of(context).requestFocus(inputFocusNode);
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop();
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextFormField(
                      textAlign: TextAlign.center,
                      focusNode: inputFocusNode,
                      controller: inputTextEditingController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeContainerTextHere,
                      ),
                      onChanged: (value) {
                        setState(() {
                          textCodes[selectIndex] = value;
                          isTextCleared = value.isEmpty;
                        });
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final inputTextCode = inputTextEditingController?.text;
                      if (inputTextCode!.isNotEmpty) {
                        setState(() {
                          labelText = inputTextCode;
                        });
                      } else {
                        setState(() {
                          labelText = "Double click here";
                        });
                      }
                      Navigator.pop(context);
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      if (isTextCleared) {
        shouldShowText ? textCodes[selectIndex] : textCodes[selectIndex] = "Double click here";
        isTextCleared = false;
      }
    });
  }

  void _showBarcodeInputDialog(int selectIndex, BuildContext context) {
    var shouldShowBarcode = widget.selectPlatform == 'Local' || widget.selectPlatform == 'Server';

    if (!barCodesControllers.containsKey(selectIndex)) {
      barCodesControllers[selectIndex] = TextEditingController(
        text: shouldShowBarcode ? barCodes[selectIndex] : '',
      );
    }

    final TextEditingController? inputBarCodesEditingController = barCodesControllers[selectIndex];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        FocusScope.of(context).requestFocus(inputFocusNode);
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop();
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: REdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: REdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.65,
                    child: TextField(
                      textAlign: TextAlign.center,
                      maxLength: 28,
                      focusNode: inputFocusNode,
                      controller: inputBarCodesEditingController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeBarcodesTextHere,
                        counterText: '',
                        counterStyle: const TextStyle(
                          color: Colors.red,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          barCodes[selectIndex] = value;
                          isBarcodeTextCleared = value.isEmpty;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.08,
                    child: const Text(
                      '(28)',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final inputTextCode = inputBarCodesEditingController?.text;
                      if (inputTextCode!.isNotEmpty) {
                        setState(() {
                          labelText = inputTextCode;
                        });
                      } else {
                        setState(() {
                          labelText = "1234";
                        });
                      }
                      Navigator.pop(context);
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      // This code executes when the dialog is closed
      if (isBarcodeTextCleared) {
        shouldShowBarcode ? barCodes[selectIndex] : barCodes[selectIndex] = "1234";
        isBarcodeTextCleared = false;
      }
    });
  }

  void _showQrcodeInputDialog(int selectIndex, BuildContext context) {
    var shouldShowQrcode = widget.selectPlatform == 'Local' || widget.selectPlatform == 'Server';

    if (!qrCodesControllers.containsKey(selectIndex)) {
      qrCodesControllers[selectIndex] = TextEditingController(
        text: shouldShowQrcode ? qrCodes[selectIndex] : '',
      );
    }

    final TextEditingController? inputQrCodesTextEditingController = qrCodesControllers[selectIndex];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        FocusScope.of(context).requestFocus(inputFocusNode);
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop();
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: REdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: REdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextField(
                      textAlign: TextAlign.center,
                      focusNode: inputFocusNode,
                      controller: inputQrCodesTextEditingController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeQrCodesTextHere,
                      ),
                      onChanged: (value) {
                        setState(() {
                          qrCodes[selectIndex] = value;
                          isQrCodesTextCleared = value.isEmpty;
                        });
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ) /*.then((_) {
      shouldShowQrcode ? qrCodes[selectIndex] : qrCodes[selectIndex] = "56789";
      isQrCodesTextCleared = false;
    });*/
        .then((_) {
      // This code executes when the dialog is closed
      if (isQrCodesTextCleared) {
        shouldShowQrcode ? qrCodes[selectIndex] : qrCodes[selectIndex] = "56789";
        isQrCodesTextCleared = false;
      }
    });
  }

  void _showSerialInputDialog(int selectIndex, BuildContext context, int inputFlag, String getTextValue) {
    if (!serialTextControllers.containsKey(selectIndex)) {
      serialTextControllers[selectIndex] = TextEditingController(text: getTextValue); //TextEditingController(text:getTextValue);
    }
    final TextEditingController inputTextEditingController = TextEditingController(text: getTextValue);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        FocusScope.of(context).requestFocus(inputFocusNode);
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop();
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextFormField(
                      textAlign: TextAlign.center,
                      focusNode: inputFocusNode,
                      controller: inputTextEditingController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeContainerTextHere,
                      ),
                      onChanged: (getTextValue) {
                        setState(() {
                          if (inputFlag == 1) {
                            prefixNumber[selectIndex] = getTextValue;
                          }

                          if (inputFlag == 2) {
                            suffixNumber[selectIndex] = getTextValue;
                          }

                          if (inputFlag == 3) {
                            int? parsedValue = int.tryParse(getTextValue);
                            startingValue[selectIndex] = parsedValue!;
                          }

                          if (inputFlag == 4) {
                            int? parsedValue = int.tryParse(getTextValue);
                            if (parsedValue != null) {
                              incrementNumber[selectIndex] = parsedValue;
                            }
                          }
                          isSerialTextCleared = value.isEmpty;
                        });
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final inputTextCode = inputTextEditingController.text;
                      if (inputTextCode.isNotEmpty) {
                        setState(() {
                          labelText = inputTextCode;
                        });
                      } else {
                        setState(() {
                          labelText = "01";
                        });
                      }
                      Navigator.pop(context);
                      setState(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _serialInputDialog(TextEditingController selectController) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        FocusScope.of(context).requestFocus(inputFocusNode);
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop();
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: TextFormField(
                      textAlign: TextAlign.center,
                      focusNode: inputFocusNode,
                      controller: selectController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.writeContainerTextHere,
                      ),
                      onChanged: (getTextValue) {
                        getTextValue = selectController.text;
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Print function
  List<Uint8List> bitmapList = [];

  printContent() async {
    bitmapList.clear();

    int startPage = int.parse(startPageController.text);
    int endPage = int.parse(endPageController.text);
    int result = 0;

    double defaultWidth = 7.0936;
    double defaultHeight = 5.6693;
    int widthBitmap = (defaultWidth * showLabelWidth).toInt();
    int heightBitmap = (defaultHeight * showLabelHeight).toInt();

    // Ensure startingValue and incrementNumber lists are not empty before accessing them
    if (startingValue.isNotEmpty && incrementNumber.isNotEmpty) {
      int currentValue = startingValue[0];
      int incrementValue = incrementNumber[0];

      for (int page = startPage; page <= endPage; page++) {
        result = currentValue + incrementValue;

        // Update startingValue[i] for the current page,
        for (int i = 0; i < startingValue.length; i++) {
          startingValue[i] = result;
        }
        currentValue += incrementValue;
        setState(() {});
        // Generate the image after the UI update.
        final image = await convertWidgetToImage();
        if (image != null) {
          final imageData = await convertImageToData(image);
          if (imageData != null) {
            final convertImage = resizeImage(imageData, widthBitmap.toInt(), heightBitmap.toInt());
            bitmapList.add(convertImage);
          }
        }
      }
      await sendImageToSwift(bitmapList);
    } else {
      final image = await convertWidgetToImage();
      if (image != null) {
        final imageData = await convertImageToData(image);
        if (imageData != null) {
          final convertImage = resizeImage(imageData, widthBitmap.toInt(), heightBitmap.toInt());
          bitmapList.add(convertImage);
          await sendImageToSwift(bitmapList);
        }
      }
    }
  }

  Future<ui.Image?> convertWidgetToImage() async {
    try {
      double imageZoomIn = sdkPaperSizeWidth * 8 / getLabelWidth;
      RenderRepaintBoundary boundary = globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: imageZoomIn);
      return image;
    } catch (e) {
      debugPrint('Error capturing container convert to bitmap: $e');
      return null;
    }
  }

  Future<Uint8List?> convertImageToData(ui.Image image) async {
    try {
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error converting image to data: $e');
      return null;
    }
  }

  Uint8List resizeImage(Uint8List imageData, int width, int height) {
    // Decode the image to an Image object
    img.Image? originalImage = img.decodeImage(imageData);

    // Resize the image
    img.Image resizedImage = img.copyResize(originalImage!, width: width, height: height);

    // Encode the image back to Uint8List
    Uint8List resizedImageData = Uint8List.fromList(img.encodePng(resizedImage));

    return resizedImageData;
  }

  static const navigateToCameraSDK = MethodChannel('com.fluttertonative/navigateToCameraSDK');

  Future<void> sendImageToSwift(List<Uint8List> bitmapData) async {
    try {
      double defaultWidth = 7.0936;
      double defaultHeight = 5.6693;
      double widthBitmap = (defaultWidth * showLabelWidth);
      double heightBitmap = (defaultHeight * showLabelHeight);
      String languageCode = UserData.languageCode;

      await navigateToCameraSDK.invokeMethod('sendDataToDotPrinter', {
        'images': bitmapData,
        'width': widthBitmap.toInt(),
        'height': heightBitmap.toInt(),
        'paper_size': heightBitmap + 10,
        'rotationDegree': 0,
        'language_code': languageCode,
        'musiccode': "0",
      });
    } on PlatformException catch (e) {
      debugPrint('Error sending image data to Swift2: $e');
    }
  }

  /// Generate and Delete widget all function in here
  // Multiple Text Container function
  void generateTextCode(String textValue, int textCodeFlag) {
    setState(() {
      if (textCodeFlag == 1) {
        switch (UserData.languageCode) {
          case 'zh-CN':
            textCodes.add('双击编辑');
            break;
          case 'vi-VN':
            textCodes.add('Nhấp đúp vào đây');
            break;
          case 'id-ID':
            textCodes.add('Klik dua kali di sini');
            break;
          case 'fil-PH':
            textCodes.add('I-double click dito');
            break;
          case 'ms-MY':
            textCodes.add('Klik dua kali di sini');
            break;
          case 'th-TH':
            textCodes.add('ดับเบิลคลิกที่นี่');
            break;
          default:
            textCodes.add('Double Click here');
        }

        selectedTextCodeIndex = textCodes.length - 1;
        textBorderWidget = true;
        textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
        updateTextBold.add(false);
        updateTextItalic.add(false);
        updateTextUnderline.add(false);
        updateTextAlignment.add(TextAlign.left);
        updateTextFontSize.add(25.0);
        selectTimeTextScanInt.add(1);
        textContainerRotations.add(0.0);
        updateTextWidthSize.add(215.0);
        prefixNumber.add('');
        suffixNumber.add('');
        incrementNumber.add(0);
      } else if (textCodeFlag == 2) {
        textCodes.add(textValue);
        selectedTextCodeIndex = textCodes.length - 1;
        textBorderWidget = true;
        textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
        updateTextBold.add(false);
        updateTextItalic.add(false);
        updateTextUnderline.add(false);
        updateTextAlignment.add(TextAlign.left);
        updateTextFontSize.add(15.0);
        selectTimeTextScanInt.add(2);
        textContainerRotations.add(0.0);
        updateTextWidthSize.add(130);
        prefixNumber.add('');
        suffixNumber.add('');
        incrementNumber.add(0);
      } else if (textCodeFlag == 3) {
        DateTime currentTime = DateTime.now();
        String formattedDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(currentTime);
        String completeTextValue = formattedDateTime;
        textCodes.add(completeTextValue);
        selectedTextCodeIndex = textCodes.length - 1;
        textBorderWidget = true;
        textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
        updateTextBold.add(false);
        updateTextItalic.add(false);
        updateTextUnderline.add(false);
        updateTextAlignment.add(TextAlign.left);
        updateTextFontSize.add(15.0);
        selectTimeTextScanInt.add(3);
        textContainerRotations.add(0.0);
        updateTextWidthSize.add(200);
        prefixNumber.add('');
        suffixNumber.add('');
        incrementNumber.add(0);
      } else if (textCodeFlag == 4) {
        textCodes.add('1');
        selectedTextCodeIndex = textCodes.length - 1;
        textBorderWidget = true;
        showSerialContainerFlag = true;
        textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
        updateTextBold.add(false);
        updateTextItalic.add(false);
        updateTextUnderline.add(false);
        updateTextAlignment.add(TextAlign.center);
        updateTextFontSize.add(25);
        selectTimeTextScanInt.add(4);
        textContainerRotations.add(0.0);
        updateTextWidthSize.add(50);
        prefixNumber.add('');
        suffixNumber.add('');
        incrementNumber.add(1);
      }
    });
  }

  void deleteTextCode(int textIndex) {
    if (textIndex >= 0 && textIndex < textCodes.length) {
      textCodes.removeAt(textIndex);
      textControllers.remove(textIndex);
      serialTextControllers.remove(textIndex);
      textBorderWidget = false;
      if (textIndex < textCodeOffsets.length) {
        textCodeOffsets.removeAt(textIndex);
      }
      if (textIndex < updateTextBold.length) {
        updateTextBold.removeAt(textIndex);
      }
      if (textIndex < updateTextUnderline.length) {
        updateTextUnderline.removeAt(textIndex);
      }
      if (textIndex < updateTextItalic.length) {
        updateTextItalic.removeAt(textIndex);
      }
      if (textIndex < updateTextFontSize.length) {
        updateTextFontSize.removeAt(textIndex);
      }
      if (textIndex < updateTextAlignment.length) {
        updateTextAlignment.removeAt(textIndex);
      }
      if (textIndex < selectTimeTextScanInt.length) {
        selectTimeTextScanInt.removeAt(textIndex);
      }
      if (textIndex < textContainerRotations.length) {
        textContainerRotations.removeAt(textIndex);
      }
      if (textIndex < updateTextWidthSize.length) {
        updateTextWidthSize.removeAt(textIndex);
      }
    }
  }

  void generateSerialTextCode() {
    setState(() {
      startingValue.add(1);
      selectedSerialCodeIndex = startingValue.length - 1;
      serialBorderWidget = true;
      showSerialContainerFlag = true;
      serialOffsets.add(Offset(0, (startingValue.length * 5).toDouble()));
      updateSerialBold.add(false);
      updateSerialItalic.add(false);
      updateSerialUnderline.add(false);
      updateSerialAlignment.add(TextAlign.center);
      updateSerialFontSize.add(25);
      serialContainerRotations.add(0.0);
      updateSerialWidthSize.add(25);
      prefixNumber.add('');
      suffixNumber.add('');
      incrementNumber.add(1);
    });
  }

  void deleteSerialTextCode(int textIndex) {
    if (textIndex >= 0 && textIndex < startingValue.length) {
      startingValue.removeAt(textIndex);
      serialTextControllers.remove(textIndex);
      serialOffsets.removeAt(textIndex);

      if (textIndex < startingValue.length) {
        startingValue.removeAt(textIndex);
      }
      if (textIndex < updateSerialBold.length) {
        updateSerialBold.removeAt(textIndex);
      }
      if (textIndex < updateSerialUnderline.length) {
        updateSerialUnderline.removeAt(textIndex);
      }
      if (textIndex < updateSerialItalic.length) {
        updateSerialItalic.removeAt(textIndex);
      }
      if (textIndex < updateSerialFontSize.length) {
        updateSerialFontSize.removeAt(textIndex);
      }
      if (textIndex < updateSerialAlignment.length) {
        updateSerialAlignment.removeAt(textIndex);
      }
      if (textIndex < serialContainerRotations.length) {
        serialContainerRotations.removeAt(textIndex);
      }
      if (textIndex < updateSerialWidthSize.length) {
        updateSerialWidthSize.removeAt(textIndex);
      }
      if (textIndex < prefixNumber.length) {
        prefixNumber.removeAt(textIndex);
      }
      if (textIndex < suffixNumber.length) {
        suffixNumber.removeAt(textIndex);
      }
      if (textIndex < incrementNumber.length) {
        incrementNumber.removeAt(textIndex);
      }
    }
  }

  // Multiple BarCode Container function
  void generateBarCode(String barcodeValue, int barCodeFlag) {
    setState(() {
      if (barCodeFlag == 1) {
        barCodes.add('1234');
        barCodeOffsets.add(Offset(0, (barCodes.length * 5).toDouble()));
        barCodesContainerRotations.add(0);
        selectedBarCodeIndex = barCodes.length - 1;
        barcodeBorderWidget = true;
        updateBarcodeWidth.add(100);
        updateBarcodeHeight.add(50);
        brFontSizeData.add(15);
        calculatedWidth.add(80);
      } else if (barCodeFlag == 2) {
        barCodes.add('$barcodeValue ${barCodes.length + 1}');
        barCodeOffsets.add(Offset(0, (barCodes.length * 5).toDouble()));
        barCodesContainerRotations.add(0);
        selectedBarCodeIndex = barCodes.length - 1;
        barcodeBorderWidget = true;
        updateBarcodeWidth.add(100);
        updateBarcodeHeight.add(50);
        brFontSizeData.add(15);
        calculatedWidth.add(80);
      }
    });
  }

  void deleteBarCode(int barcodeIndex) {
    if (barcodeIndex >= 0 && barcodeIndex < barCodes.length) {
      barCodes.removeAt(barcodeIndex);
      barCodesControllers.remove(barcodeIndex);
      barCodeOffsets.removeAt(barcodeIndex);

      if (barcodeIndex < updateBarcodeWidth.length) {
        updateBarcodeWidth.removeAt(barcodeIndex);
      }
      if (barcodeIndex < updateBarcodeHeight.length) {
        updateBarcodeHeight.removeAt(barcodeIndex);
      }
      if (barcodeIndex < brFontSizeData.length) {
        brFontSizeData.removeAt(barcodeIndex);
      }
      if (barcodeIndex < calculatedWidth.length) {
        calculatedWidth.removeAt(barcodeIndex);
      }
      if (barcodeIndex < barCodesContainerRotations.length) {
        barCodesContainerRotations.removeAt(barcodeIndex);
      }
      barcodeBorderWidget = false;
    }
  }

  // Multiple Qr container Function
  void generateQRCode(String qrCodeValue, int qrFlag) {
    setState(() {
      if (qrFlag == 1) {
        qrCodes.add('5678 ${qrCodes.length + 1}');
        qrCodeOffsets.add(Offset(0, (qrCodes.length * 5).toDouble()));
        qrCodesContainerRotations.add(0);
        updateQrcodeSize.add(100);
        selectedQRCodeIndex = qrCodes.length - 1;
        qrcodeBorderWidget = true;
      } else if (qrFlag == 2) {
        qrCodes.add(qrCodeValue);
        qrCodeOffsets.add(Offset(0, (qrCodes.length * 5).toDouble()));
        qrCodesContainerRotations.add(0);
        updateQrcodeSize.add(100);
        selectedQRCodeIndex = qrCodes.length - 1;
        qrcodeBorderWidget = true;
      }
    });
  }

  void deleteQRCode(int qrCodeIndex) {
    if (qrCodeIndex >= 0 && qrCodeIndex < qrCodes.length) {
      qrCodes.removeAt(qrCodeIndex);
      qrCodesControllers.remove(qrCodeIndex);
      qrCodeOffsets.removeAt(qrCodeIndex);

      if (qrCodeIndex < updateQrcodeSize.length) {
        updateQrcodeSize.removeAt(qrCodeIndex);
      }
      if (qrCodeIndex < qrCodesContainerRotations.length) {
        qrCodesContainerRotations.removeAt(qrCodeIndex);
      }
      qrcodeBorderWidget = false;
    }
  }

  // Multiple Table container Function
  void generateTableCode() {
    setState(() {
      tableCodes.add('Table');
      tableOffsets.add(Offset(0, (tableCodes.length * 5).toDouble()));
      updateTableRow.add(2);
      updateTableColumn.add(2);
      selectedTableCodeIndex = tableCodes.length - 1;
      tableBorderWidget = true;

      // Add a single value for the new table, not a list
      updateTableCellWidth.add(2.0);
      columnWidths.add([50.0, 50.0]);
      rowHeights.add([50.0, 50.0]);
      selectedRowIndex.add(0);
      selectedColIndex.add(0);

      cellTexts.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => ''),
      ));
      tableTextAlignment.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => Alignment.centerLeft),
      ));

      tableTextBold.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
      ));
      tableTextUnderline.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
      ));
      tableTextItalic.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
      ));

      tableTextFontSize.add(List.generate(
        updateTableRow[selectedTableCodeIndex],
        (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => 20),
      ));
    });
  }

  // For table Function
  void addRow() {
    setState(() {
      rowHeights[selectedTableCodeIndex].add(50.0);
      updateTableRow[selectedTableCodeIndex]++;
      //Text data
      cellTexts[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => ''));

      //Text alignment
      tableTextAlignment[selectedTableCodeIndex]
          .add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => Alignment.centerLeft));

      //Text bold
      tableTextBold[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));

      //Text underline
      tableTextUnderline[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));

      //Text italic
      tableTextItalic[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));

      //Text font size
      tableTextFontSize[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => 20));
    });
  }

  void addColumn() {
    setState(() {
      columnWidths[selectedTableCodeIndex].add(50);
      updateTableColumn[selectedTableCodeIndex]++;

      for (var i = 0; i < cellTexts[selectedTableCodeIndex].length; i++) {
        //text data
        cellTexts[selectedTableCodeIndex][i].add('');

        //Text alignment
        tableTextAlignment[selectedTableCodeIndex][i].add(Alignment.centerLeft);

        //Text bold
        tableTextBold[selectedTableCodeIndex][i].add(false);

        //Text underline
        tableTextUnderline[selectedTableCodeIndex][i].add(false);

        // Text italic
        tableTextItalic[selectedTableCodeIndex][i].add(false);

        //Text font size
        tableTextFontSize[selectedTableCodeIndex][i].add(20);
      }
    });
  }

  void removeRow() {
    setState(() {
      if (rowHeights[selectedTableCodeIndex].length > 1 &&
          selectedRowIndex[selectedTableCodeIndex] < rowHeights[selectedTableCodeIndex].length) {
        tableCellColor = false;
        rowHeights[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
        //text data
        cellTexts[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        //text alignment
        tableTextAlignment[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        //text Bold
        tableTextBold[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        //Text underline
        tableTextUnderline[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        // Text italic
        tableTextItalic[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        //Text font size
        tableTextFontSize[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);

        updateTableRow[selectedTableCodeIndex]--;
      }
    });
  }

  void removeColumn() {
    setState(() {
      if (columnWidths[selectedTableCodeIndex].length > 1 &&
          selectedColIndex[selectedTableCodeIndex] < columnWidths[selectedTableCodeIndex].length) {
        tableCellColor = false;
        columnWidths[selectedTableCodeIndex].removeAt(selectedColIndex[selectedTableCodeIndex]);
        for (var i = 0; i < cellTexts[selectedTableCodeIndex].length; i++) {
          //text data
          cellTexts[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);

          //text alignment
          tableTextAlignment[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);

          //text bold
          tableTextBold[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);

          //text underline
          tableTextUnderline[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);

          // Text italic
          tableTextItalic[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);

          //Text font size
          tableTextFontSize[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
        }
        updateTableColumn[selectedTableCodeIndex]--;
      }
    });
  }

  void deleteTableCode(int tableIndex) {
    if (tableIndex >= 0 && tableIndex < tableCodes.length) {
      setState(() {
        tableBorderWidget = false;
        tableCellColor = false;

        tableCodes.removeAt(tableIndex);
        tableOffsets.removeAt(tableIndex);

        if (tableIndex < updateTableRow.length) {
          updateTableRow.removeAt(tableIndex);
        }

        if (tableIndex < updateTableColumn.length) {
          updateTableColumn.removeAt(tableIndex);
        }

        if (tableIndex < updateTableCellWidth.length) {
          updateTableCellWidth.removeAt(tableIndex);
        }

        if (tableIndex < rowHeights.length) {
          rowHeights.removeAt(tableIndex);
        }

        if (tableIndex < columnWidths.length) {
          columnWidths.removeAt(tableIndex);
        }

        if (tableIndex < cellTexts.length) {
          cellTexts.removeAt(tableIndex);
        }

        if (tableIndex < tableTextAlignment.length) {
          tableTextAlignment.removeAt(tableIndex);
        }

        if (tableIndex < tableTextBold.length) {
          tableTextBold.removeAt(tableIndex);
        }

        if (tableIndex < tableTextUnderline.length) {
          tableTextUnderline.removeAt(tableIndex);
        }

        if (tableIndex < tableTextItalic.length) {
          tableTextItalic.removeAt(tableIndex);
        }

        if (tableIndex < tableTextFontSize.length) {
          tableTextFontSize.removeAt(tableIndex);
        }

        if (tableIndex < selectedRowIndex.length) {
          selectedRowIndex.removeAt(tableIndex);
        }

        if (tableIndex < selectedColIndex.length) {
          selectedColIndex.removeAt(tableIndex);
        }
      });
    }
  }

  // Multiple image container Function
  void generateImageCode(int detector) {
    setState(() {
      imageCodes.add("demoImage");
      imageOffsets.add(Offset(0, (imageCodes.length * 5).toDouble()));
      imageCodesContainerRotations.add(0);
      updateImageSize.add(100);
      selectedImageCodeIndex = imageCodes.length - 1;
      imageBorderWidget = true;
      if (detector == 0) {
        takePicture(imageCodes.length);
      } else {
        selectImage(imageCodes.length);
      }
    });
  }

  void deleteImageCode(int imageIndex) {
    if (imageIndex >= 0 && imageIndex < imageCodes.length) {
      imageCodes.removeAt(imageIndex);

      if (imageIndex < imageOffsets.length) {
        imageOffsets.removeAt(imageIndex);
      }
      if (imageIndex < updateImageSize.length) {
        imageCodesContainerRotations.removeAt(imageIndex);
      }
      if (imageIndex < updateImageSize.length) {
        updateImageSize.removeAt(imageIndex);
      }
      imageBorderWidget = false;
    }
  }

  Future<void> selectImage(int myIndex) async {
    try {
      final pickedImage = await v_image.imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 20,
        source: ImageSource.gallery,
      );

      if (pickedImage != null) {
        cropImage(File(pickedImage.path), myIndex);
      }
    } catch (e) {
      debugPrint('Error selecting image: $e');
    }
  }

  //Crop Image
  Future<void> cropImage(File imageFile, int myIndex) async {
    final imageCropper = ImageCropper(); // Create an instance of ImageCropper
    final croppedFile = await imageCropper.cropImage(
      sourcePath: imageFile.path,
      aspectRatioPresets: Platform.isAndroid
          ? [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ]
          : [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio5x3,
              CropAspectRatioPreset.ratio5x4,
              CropAspectRatioPreset.ratio7x5,
              CropAspectRatioPreset.ratio16x9
            ],
      androidUiSettings: const AndroidUiSettings(
        toolbarTitle: 'Crop Image',
        toolbarColor: primaryBlue,
        toolbarWidgetColor: Colors.white,
        initAspectRatio: CropAspectRatioPreset.original,
        lockAspectRatio: false,
        // Allow user to set custom aspect ratio
        showCropGrid: true, // Show grid in the crop overlay
      ),
      iosUiSettings: const IOSUiSettings(
        title: 'Crop Image',
      ),
    );

    if (croppedFile != null) {
      setState(() {
        imageFile = File(croppedFile.path);
        imageCodes[myIndex - 1] = croppedFile.path;
      });
    }
  }

  void updateMyImageOffset(int index, Offset offset) {
    setState(() {
      imageOffsets[index] = offset;
    });
  }

  Future<void> takePicture(int myIndex) async {
    final pickedFile = await v_image.imagePicker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      cropImage(File(pickedFile.path), myIndex);
    }
  }

  // for Scan
  void updateScanCodeOffset(int index, Offset newPosition) {
    setState(() {
      scanCodeOffsets[index] = newPosition;
    });
  }

  // multiple Emoji Section
  void generateEmojiCode() {
    setState(() {
      emojiCodes.add('emoji');
      emojiCodeOffsets.add(Offset(0, (emojiCodes.length * 5).toDouble()));
      selectedEmojiIcons.add(selectedEmojiIcon);
      emojiCodesContainerRotations.add(0);
      updateEmojiWidth.add(50);
      selectedEmojiCodeIndex = emojiCodes.length - 1;
      emojiIconBorderWidget = true;
    });
  }

  void deleteEmojiCode(int emojiIndex) {
    if (emojiIndex >= 0 && emojiIndex < emojiCodes.length) {
      emojiCodes.removeAt(emojiIndex);
      emojiCodeOffsets.removeAt(emojiIndex);

      if (emojiIndex < selectedEmojiIcons.length) {
        selectedEmojiIcons.removeAt(emojiIndex);
      }

      if (emojiIndex < updateEmojiWidth.length) {
        updateEmojiWidth.removeAt(emojiIndex);
      }
      if (emojiIndex < emojiCodesContainerRotations.length) {
        emojiCodesContainerRotations.removeAt(emojiIndex);
      }
      emojiIconBorderWidget = false;
    }
  }

  // Multiple Figure Created
  void generateFigureCode() {
    setState(() {
      figureCodes.add('Figure');
      figureOffsets.add(Offset(0, (figureCodes.length * 5).toDouble()));
      isRectangaleUpdate.add(true);
      isRoundRectangaleUpdate.add(false);
      isCircularFixedUpdate.add(false);
      isCircularNotFixedUpdate.add(false);
      updateFigureLineWidthSize.add(2);
      updateFigureWidth.add(60);
      updateFigureHeight.add(60);
      figureCodesContainerRotations.add(0);
      selectedFigureCodeIndex = figureCodes.length - 1;
      figureBorderWidget = true;
    });
  }

  void deleteFigureCode(int figureIndex) {
    if (figureIndex >= 0 && figureIndex < figureCodes.length) {
      figureCodes.removeAt(figureIndex);
      figureOffsets.removeAt(figureIndex);

      if (figureIndex < isRectangaleUpdate.length) {
        isRectangaleUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isRoundRectangaleUpdate.length) {
        isRoundRectangaleUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isCircularFixedUpdate.length) {
        isCircularFixedUpdate.removeAt(figureIndex);
      }
      if (figureIndex < isCircularNotFixedUpdate.length) {
        isCircularNotFixedUpdate.removeAt(figureIndex);
      }
      if (figureIndex < updateFigureLineWidthSize.length) {
        updateFigureLineWidthSize.removeAt(figureIndex);
      }
      if (figureIndex < updateFigureWidth.length) {
        updateFigureWidth.removeAt(figureIndex);
      }
      if (figureIndex < updateFigureHeight.length) {
        updateFigureHeight.removeAt(figureIndex);
      }
      if (figureIndex < figureCodesContainerRotations.length) {
        figureCodesContainerRotations.removeAt(figureIndex);
      }
      figureBorderWidget = false;
    }
  }

  // Multiple Line Created
  void generateLineCode() {
    setState(() {
      lineCodes.add('Line');
      lineOffsets.add(Offset(0, (lineCodes.length * 5).toDouble()));
      isDottedLineUpdate.add(false);
      updateSliderLineWidth.add(2);
      lineCodesContainerRotations.add(0);
      updateLineWidth.add(100);
      selectedLineCodeIndex = lineCodes.length - 1;
      lineBorderWidget = true;
    });
  }

  void deleteLineCode(int lineIndex) {
    if (lineIndex >= 0 && lineIndex < lineCodes.length) {
      lineCodes.removeAt(lineIndex);
      lineOffsets.removeAt(lineIndex);

      if (lineIndex < lineCodesContainerRotations.length) {
        lineCodesContainerRotations.removeAt(lineIndex);
      }
      if (lineIndex < updateSliderLineWidth.length) {
        updateSliderLineWidth.removeAt(lineIndex);
      }
      if (lineIndex < isDottedLineUpdate.length) {
        isDottedLineUpdate.removeAt(lineIndex);
      }
      if (lineIndex < updateLineWidth.length) {
        updateLineWidth.removeAt(lineIndex);
      }
      lineBorderWidget = false;
    }
  }

  /// Time Section
  DateFormat? selectedFormatDate;

  void showTimeDatePickerDialog(BuildContext context) {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10.r), topRight: Radius.circular(10.r)),
      ),
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setState) => SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Container(
                        padding: REdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close, size: 20),
                            ),
                            TextButton(
                                onPressed: () {
                                  setState(() {
                                    timeFormat = false;
                                  });
                                },
                                child: Text(AppLocalizations.of(context)!.time,
                                    style: !timeFormat
                                        ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                        : bodySmall)),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  timeFormat = !timeFormat;
                                });
                              },
                              child: Text(AppLocalizations.of(context)!.format,
                                  style: timeFormat
                                      ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                      : bodySmall),
                            ),
                            IconButton(
                                onPressed: () {
                                  uiToggleDateFormat(context);
                                },
                                icon: const Icon(Icons.done, size: 20)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: timeFormat ? timeFormatSelectionDialog() : timePickerDialog(),
                      ),
                    ],
                  ),
                ));
      },
    );
  }

  Widget timePickerDialog() {
    return CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      initialDateTime: DateTime(
        DateTime.now().month,
        DateTime.now().day,
        DateTime.now().year,
        selectTime.hour,
        selectTime.minute,
      ),
      onDateTimeChanged: (DateTime newDateTime) {
        selectTime = TimeOfDay.fromDateTime(newDateTime);
      },
    );
  }

  Widget timeFormatSelectionDialog() {
    return SizedBox(
      height: 200.0,
      child: CupertinoPicker(
        itemExtent: 50,
        scrollController: FixedExtentScrollController(initialItem: _getSelectedIndex()),
        onSelectedItemChanged: (int index) {
          switch (index) {
            case 0:
              selectFormat = TimeOfDayFormatD.h_colon_mm_space_a;
              break;
            case 1:
              selectFormat = TimeOfDayFormatD.h_colon_mm_colon_ss_space_a;
              break;
            case 2:
              selectFormat = TimeOfDayFormatD.H_colon_mm;
              break;
            case 3:
              selectFormat = TimeOfDayFormatD.H_colon_mm_colon_ss;
              break;
            case 4:
              selectFormat = TimeOfDayFormatD.None;
              break;
          }
        },
        children: [
          const Text('h:mm a'),
          const Text('h:mm:ss a'),
          const Text('HH:mm'),
          const Text('HH:mm:ss'),
          Text(AppLocalizations.of(context)!.no),
        ],
      ),
    );
  }

  int _getSelectedIndex() {
    switch (selectFormat) {
      case TimeOfDayFormatD.h_colon_mm_space_a:
        return 0;
      case TimeOfDayFormatD.h_colon_mm_colon_ss_space_a:
        return 1;
      case TimeOfDayFormatD.H_colon_mm:
        return 2;
      case TimeOfDayFormatD.H_colon_mm_colon_ss:
        return 3;
      case TimeOfDayFormatD.None:
        return 4;
      default:
        return 0;
    }
  }

  Future<void> showDatePickerDialog(BuildContext context) {
    return showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10.r), topRight: Radius.circular(10.r)),
      ),
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              height: 300,
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    padding: REdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close, size: 20),
                        ),
                        TextButton(
                            onPressed: () {
                              setState(() {
                                dateFormat = !dateFormat;
                              });
                            },
                            child: Text(AppLocalizations.of(context)!.date,
                                style: !dateFormat
                                    ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                    : bodySmall)),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              dateFormat = !dateFormat;
                            });
                          },
                          child: Text(AppLocalizations.of(context)!.format,
                              style: dateFormat
                                  ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                  : bodySmall),
                        ),
                        IconButton(
                            onPressed: () {
                              uiToggleDateFormat(context);
                            },
                            icon: const Icon(Icons.done, size: 20)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: dateFormat ? dateFormatSelectionWidget() : showDatePickerWidget(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget showDatePickerWidget() {
    return CupertinoDatePicker(
      mode: CupertinoDatePickerMode.date,
      initialDateTime: selectDate,
      minimumYear: 1900,
      maximumYear: 2100,
      onDateTimeChanged: (DateTime newDateTime) {
        selectDate = newDateTime;
      },
    );
  }

  Widget dateFormatSelectionWidget() {
    return SizedBox(
      height: 200.0,
      child: CupertinoPicker(
        itemExtent: 50.0,
        scrollController: FixedExtentScrollController(
          initialItem: _getSelectedIndexDate(),
        ),
        onSelectedItemChanged: (int index) {
          switch (index) {
            case 0:
              selectedFormatDate = DateFormat('MMMM d, yyyy');
              break;
            case 1:
              selectedFormatDate = DateFormat('yyyy-MM-dd');
              break;
            case 2:
              selectedFormatDate = DateFormat('dd/MM/yyyy');
              break;
            case 3:
              selectedFormatDate = null;
              break;
          }
        },
        children: [
          const Text('MMMM d, yyyy'),
          const Text('yyyy-MM-dd'),
          const Text('dd/MM/yyyy'),
          Text(AppLocalizations.of(context)!.no),
        ],
      ),
    );
  }

  int _getSelectedIndexDate() {
    if (selectedFormatDate == null) {
      return 3;
    } else if (selectedFormatDate!.pattern == 'MMMM d, yyyy') {
      return 0;
    } else if (selectedFormatDate!.pattern == 'yyyy-MM-dd') {
      return 1;
    } else if (selectedFormatDate!.pattern == 'dd/MM/yyyy') {
      return 2;
    } else {
      return 0;
    }
  }

  String getFormattedDate() {
    if (selectedFormatDate == null) {
      return '';
    }
    return selectedFormatDate!.format(selectDate);
  }

  String getFormattedTime() {
    if (selectFormat == TimeOfDayFormatD.None) {
      return '';
    }

    final dateTime = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      selectTime.hour,
      selectTime.minute,
    );

    switch (selectFormat) {
      case TimeOfDayFormatD.h_colon_mm_space_a:
        return DateFormat('h:mm a').format(dateTime);
      case TimeOfDayFormatD.h_colon_mm_colon_ss_space_a:
        return DateFormat('h:mm:ss a').format(dateTime);
      case TimeOfDayFormatD.H_colon_mm:
        return DateFormat('HH:mm').format(dateTime);
      case TimeOfDayFormatD.H_colon_mm_colon_ss:
        return DateFormat('HH:mm:ss').format(dateTime);
      default:
        return 'Invalid TimeOfDayFormat'; // Return a default message for invalid format
    }
  }

  String getFormattedDateTime() {
    String formattedDate = getFormattedDate();
    String formattedTime = getFormattedTime();

    if (formattedTime.isNotEmpty) {
      formattedDate += ' $formattedTime';
    }
    return formattedDate;
  }

  uiToggleDateFormat(BuildContext context) {
    setState(() {
      textCodes[selectedTextCodeIndex] = getFormattedDateTime();
      Navigator.pop(context);
    });
  }

  /// Emoji Section
  Future<void> loadInitialEmojiIconData() async {
    List<Map<String, dynamic>> localCategories = await IconDatabaseHelper.retrieveCategories();
    if (localCategories.isNotEmpty) {
      setState(() {
        selectedEmojiIconCategory = localCategories[0]['name'] as String?;
        loadEmojiIconImages(selectedEmojiIconCategory!);
      });
    }

    try {
      final List<IconCategoryModelClass> fetchedCategories = await IconApiIntegration().fetchCategories();

      if (fetchedCategories.length != localCategories.length) {
        // Delete all categories from the local database (optional: if you want to refresh the data)
        await IconDatabaseHelper.deleteAllCategories();

        if (localCategories.isNotEmpty) {
          if (kDebugMode) {
            print('Save Categories list from local database');
          }
          setState(() {
            selectedEmojiIconCategory = localCategories[0]['name'] as String?;
            loadEmojiIconImages(selectedEmojiIconCategory!);
          });
        }

        // Insert the new categories from the API to the local database
        for (var category in fetchedCategories) {
          await IconDatabaseHelper.insertCategory(category.allIconsCategoris);
        }
      }

      if (fetchedCategories.isNotEmpty) {
        setState(() {
          selectedEmojiIconCategory = fetchedCategories[0].allIconsCategoris;
          loadEmojiIconImages(selectedEmojiIconCategory!);
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching categories: $e');
      }
    }
  }

  Future<void> loadEmojiIconImages(String categoryName) async {
    try {
      // Check if images are available in the local database for the selected category
      List<Map<String, dynamic>> localImages = await IconDatabaseHelper.retrieveImages(categoryName);

      // Load images from the local database
      if (localImages.isNotEmpty) {
        setState(() {
          storeEmojiIcon = localImages.map((imgMap) => imgMap['data'] as Uint8List).toList();
        });
      } else {
        try {
          // Fetch from API
          final List<String> fetchedImages = await IconApiIntegration().fetchImages(categoryName);

          // Delete all images for the selected category from the local database
          if ((fetchedImages.length != localImages.length)) {
            await IconDatabaseHelper.deleteImagesForCategory(categoryName);

            // Save images to the local database for the selected category
            for (var img in fetchedImages) {
              // Convert the image to Uint8List and save (You'll have to implement this)
              Uint8List imageData = await IconApiIntegration().downloadImageAsUint8List(img);
              await IconDatabaseHelper.insertImage(categoryName, imageData);
              //debugPrint('DownloadIng Image Data: $imageData');
            }
          }
          // Update the images list
          setState(() {
            storeEmojiIcon = fetchedImages;
          });
        } catch (e) {
          setState(() {
            storeEmojiIcon.clear();
            if (kDebugMode) {
              print('Error fetching images from API: $e');
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        storeEmojiIcon.clear();
        if (kDebugMode) {
          print('Error fetching images from local database: $e');
        }
      });
    }
  }

  Future<void> _checkIconConnectivity() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        isConnectedInternet = false;
      });
    } else {
      setState(() {
        isConnectedInternet = true;
      });
    }
  }

  Widget emojiIconContainer() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: IconDatabaseHelper.retrieveCategories(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final categories = snapshot.data!.map((e) => e['name'] as String).toList();
          return Padding(
            padding: REdgeInsets.symmetric(vertical: 3),
            child: isConnectedInternet
                ? Column(
                    children: [
                      // Categories list SizeBox
                      SizedBox(
                        height: 45.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return GestureDetector(
                              onTap: () async {
                                setState(() {
                                  selectedEmojiIconCategory = category;
                                  isLoadingIconData = true;
                                });
                                await loadEmojiIconImages(category);
                                setState(() {
                                  isLoadingIconData = false;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: (selectedEmojiIconCategory == category) ? Colors.blue : Colors.black,
                                    width: 2,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Text(category),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Image grid SizeBox
                      SizedBox(
                        height: 95.h,
                        width: double.infinity,
                        child: isLoadingIconData
                            ? Center(
                                child: Column(children: [
                                  const CircularProgressIndicator(),
                                  Text(AppLocalizations.of(context)!.iconDownloadingPleaseWait)
                                ]),
                              )
                            : (selectedEmojiIconCategory != null && storeEmojiIcon.isNotEmpty)
                                ? GridView.builder(
                                    shrinkWrap: true,
                                    padding: const EdgeInsets.all(10),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      mainAxisExtent: 100,
                                    ),
                                    itemCount: storeEmojiIcon.length,
                                    itemBuilder: (context, index) {
                                      final image = storeEmojiIcon[index];
                                      final imageUrl = storeEmojiIcon[index];
                                      return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              showEmojiWidget = true;
                                              selectedEmojiIcon = imageUrl;
                                              generateEmojiCode();
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: Colors.black,
                                                width: 2,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(5),
                                              child: (image is Uint8List)
                                                  ? Image.memory(
                                                      image,
                                                      fit: BoxFit.fill,
                                                      errorBuilder: (context, error, stackTrace) {
                                                        return const Icon(Icons.error, color: Colors.red);
                                                      },
                                                    )
                                                  : Image.network(
                                                      imageUrl,
                                                      fit: BoxFit.fill,
                                                      errorBuilder: (context, error, stackTrace) {
                                                        return const Icon(Icons.error, color: Colors.red);
                                                      },
                                                    ),
                                            ),
                                          ));
                                    },
                                  )
                                : Center(child: Text(AppLocalizations.of(context)!.noImagesAvailable)),
                      ),
                    ],
                  )
                : Center(child: Text(AppLocalizations.of(context)!.thereHaveServerIssue)),
          );
        } else {
          return Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2)),
            child: isLoadingIconData
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.noInternet),
                        ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              isLoadingIconData = true;
                            });
                            await _checkIconConnectivity();
                            if (isConnectedInternet) {
                              await loadInitialEmojiIconData();
                            }
                            await Future.delayed(const Duration(seconds: 3));
                            setState(() {
                              isLoadingIconData = false;
                            });
                          },
                          child: Text(AppLocalizations.of(context)!.reload),
                        ),
                      ],
                    ),
                  ),
          );
        }
      },
    );
  }

  /// Background Image
  Future<void> loadInitialData() async {
    try {
      fetchedCategories = await ApiIntegration().fetchCategories();

      // First initial categories index
      if (fetchedCategories.isNotEmpty) {
        setState(() {
          selectedBackgroundCategory = fetchedCategories[0].allBackgroundCategories;
          loadImages(selectedBackgroundCategory!);
        });
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
  }

  Future<void> loadImages(String categoryName) async {
    try {
      fetchedImages = await ApiIntegration().fetchImages(categoryName);
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching images: $e');
    }
  }

  Future<void> _checkConnectivity() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        isConnected = false;
      });
    } else {
      setState(() {
        isConnected = true;
      });
    }
  }

  Padding backgroundImageContainer() {
    return Padding(
      padding: REdgeInsets.symmetric(horizontal: 5),
      child: isConnected
          ? SizedBox(
              width: double.infinity,
              child: isLoadingDataCheck
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        // Categories list
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: fetchedCategories.length,
                            itemBuilder: (context, index) {
                              var categorisList = fetchedCategories[index].allBackgroundCategories;
                              return GestureDetector(
                                onTap: () async {
                                  setState(() {
                                    selectedBackgroundCategory = categorisList;
                                    isLoadingImages = true;
                                  });
                                  await loadImages(selectedBackgroundCategory!);
                                  setState(() {
                                    isLoadingImages = false;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: (selectedBackgroundCategory == categorisList) ? Colors.blue : Colors.black,
                                          width: 2)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Text(categorisList),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // Image SizeBox
                        SizedBox(
                          height: 85.h,
                          width: double.infinity,
                          child: GridView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.all(10),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 100,
                            ),
                            itemCount: fetchedImages.length,
                            itemBuilder: (context, index) {
                              if (isLoadingImages) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              var height = fetchedImages[index]['height'];
                              var width = fetchedImages[index]['width'];
                              var imageUrl = fetchedImages[index]['image'];
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    showBackgroundImageContainerWidget = true;
                                    selectedImage = imageUrl;
                                    if (height != null && width != null) {
                                      selectedImageHeight = height;
                                      selectedImageWidth = width;
                                      widthText = width;
                                      heightText = height;
                                      _getHeightWidth(widthText, heightText, 1);
                                    } else {
                                      _getHeightWidth(40, 30, 1);
                                    }
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Column(
                                      children: [
                                        Image.network(
                                          imageUrl,
                                          height: 70,
                                          width: double.infinity,
                                        ),
                                        Text('${AppLocalizations.of(context)!.size}: $width * $height'),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            )
          : Container(
              width: double.infinity,
              decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2)),
              child: isLoadingDataCheck
                  ? const Center(child: CircularProgressIndicator())
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(AppLocalizations.of(context)!.noInternet),
                          ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                isLoadingDataCheck = true;
                              });
                              await _checkConnectivity();
                              if (isConnected) {
                                await loadInitialData();
                              }
                              await Future.delayed(const Duration(seconds: 3));

                              setState(() {
                                isLoadingDataCheck = false;
                              });
                            },
                            child: Text(AppLocalizations.of(context)!.reload),
                          ),
                        ],
                      ),
                    ),
            ),
    );
  }
}
