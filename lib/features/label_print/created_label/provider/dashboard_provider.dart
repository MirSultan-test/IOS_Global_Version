import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:com.grozziie.printer/features/label_print/paper_size/provider/dot_label_paper_size_provider.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../../../data_layer/server/repository/updated_app_version/userbase_send_data.dart';
import '../../../../utility/bluetooth_permission/bluetooth_permission.dart';
import '../../../../utility/enum/app_enum.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import '../../../../utility/global_context.dart';
import '../../../authentication/signing/provider/signing_provider.dart';
import '../../../document_print/isolated/dart_isolated.dart';
import '../../label_dashboard/view/dot_label_dashboard.dart';
import '../../label_dashboard/view/thermal_label_dashboard.dart';
import '../view/menu_widgets/widgets/menu_background.dart';

double selectWidthD = 0;
double selectHeightD = 0;

class DashboardProvider extends ChangeNotifier {
  GlobalKey globalKey = GlobalKey();
  double selectWidth = 0;
  double selectHeight = 0;
  double scaleWidth = 0;
  double scaleHeight = 0;
  List<Uint8List> printBitmapImage = [];
  List<Uint8List> resizeBitmapImage = [];

  ConnectionType _connectionType = ConnectionType.bluetooth;
  ConnectionType get connectionType => _connectionType;
  bool isPrinterLoading = false;
  bool isPrinterStop = false;

  void updateConnectionType(ConnectionType newType) {
    _connectionType = newType;
    notifyListeners();
  }

  /// calculated screen Responsive
  void calculateLabelDimensions({required BuildContext context, required int paperWidth, required int paperHeight}) {
    final screenHeight = 0.46.sh;
    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = screenWidth;

    // screen ratio
    final ratio = paperWidth / paperHeight;

    // Calculate dimensions based on available space and aspect ratio
    double calculatedHeight = screenHeight;
    double calculatedWidth = calculatedHeight * ratio;

    // Adjust if width exceeds available width
    if (calculatedWidth > availableWidth) {
      calculatedWidth = availableWidth;
      calculatedHeight = calculatedWidth / ratio;
    }

    if (ratio >= 1.0) {
      scaleWidth = calculatedWidth - 44;
    } else {
      scaleWidth = calculatedWidth;
    }

    selectWidth = calculatedWidth;
    selectHeight = calculatedHeight;

    selectWidthD = selectWidth;
    selectHeightD = selectHeight;

    debugPrint("Calculated Container: ${selectWidth}x$selectHeight");
    notifyListeners();
  }

  /// convert widget to created image
  Future<ui.Image?> convertWidgetToImage() async {
    try {
      final double cDefault = selectPrinter == "SDot" ? 20 : 8;
      double imageZoomIn = mainPaperWidth * cDefault / selectWidth;
      RenderRepaintBoundary boundary = globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: imageZoomIn);
      debugPrint('Captured Image Size: ${image.width}x${image.height}');
      return image;
    } catch (e) {
      debugPrint('Error capturing container convert to bitmap: $e');
      return null;
    }
  }

  /// convert image to uni8list
  Future<Uint8List?> convertImageToData(ui.Image image) async {
    try {
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error converting image to data: $e');
      return null;
    }
  }

  /// /* ------------------------ Local save function ---------------------------------- \*
  Future<void> saveInLocal(BuildContext context) async {
    ui.Image? saveBitmapImage = await convertWidgetToImage();
    if (!context.mounted) return;
    await context.dataSaveProvider.inputFieldDialog(
        context: context, saveBitmapImage: saveBitmapImage!, paperWidth: mainPaperWidth, paperHeight: mainPaperHeight);
  }

  Future<void> updatedInLocal(BuildContext context) async {
    ui.Image? saveBitmapImage = await convertWidgetToImage();
    if (!context.mounted) return;
    await context.dataSaveProvider
        .localUpdateContainerData(context, mainContainerId, mainPaperWidth, mainPaperHeight, saveBitmapImage!);
    if (!context.mounted) return;
    Navigator.pop(context);
    await context.dashBoardProvider.cleanAllList();

    if (!context.mounted) return;
    if (selectPrinter == "Thermal") {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ThermalLabelDashboardScreen()),
        (Route<dynamic> route) => false,
      );
    } else if (selectPrinter == "Dot") {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DotLabelDashboardScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  /// /* ------------------------ Server save function ---------------------------------- \*
  Future<void> saveInServer(BuildContext context) async {
    if (selectBackgroundTab == "AdminTab") {
      showBackgroundImageWidget = false;
      notifyListeners();
    }
    await Future.delayed(const Duration(seconds: 1));

    ui.Image? saveBitmapImage = await convertWidgetToImage();
    if (!context.mounted) return;

    String selectItem = await context.dataSaveProvider.showPickerServerCategories(context);
    if (!context.mounted) return;

    if (selectItem.isNotEmpty) {
      if (!context.mounted) return;
      await context.dataSaveProvider.inputFieldDialog(
        context: context,
        saveBitmapImage: saveBitmapImage!,
        paperWidth: mainPaperWidth,
        paperHeight: mainPaperHeight,
        selectItem: selectItem,
      );

      selectBackgroundTab = "";
    }
  }

  Future<void> updatedInServer(BuildContext context) async {
    if (selectBackgroundTab == "AdminTab") {
      showBackgroundImageWidget = false;
      notifyListeners();
    }
    await Future.delayed(const Duration(seconds: 1));

    ui.Image? saveBitmapImage = await convertWidgetToImage();
    if (!context.mounted) return;
    await context.dataSaveProvider.serverUpdateContainerData(
        context: context,
        existingContainerId: mainContainerId,
        paperWidth: mainPaperWidth,
        paperHeight: mainPaperHeight,
        saveBitmapImage: saveBitmapImage!);

    selectBackgroundTab = "";
  }

  /// created multiple print images
  Future<void> _generateImages(
      {required List<String> codes, required int selectedIndex, required int incrementNumber, required int endPageNumber}) async {
    if (codes.isNotEmpty && selectedIndex >= 0 && selectedIndex < codes.length) {
      int inputValue = int.parse(codes[selectedIndex]);
      for (int page = 1; page <= endPageNumber; page++) {
        codes[selectedIndex] = inputValue.toString();
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 50));

        final image = await convertWidgetToImage();
        if (image != null) {
          final imageData = await convertImageToData(image);
          if (imageData != null) {
            printBitmapImage.add(imageData);
          }
        }
        inputValue += incrementNumber;
      }
    } else {
      debugPrint("Error: codes list is empty or selectedIndex is out of range");
    }
  }

  /// send bitmap to sdk function
  Future<void> createdPrintImage(BuildContext context) async {
    try {
      printBitmapImage.clear();
      resizeBitmapImage.clear();

      await context.commonProvider.printAllContainerBorder();
      await Future.delayed(const Duration(seconds: 1));

      BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
        bool isImageGenerated = false;

        if (!context.mounted) return;
        if (context.barcodeProvider.isCheckedBarSerialNumber) {
          await _generateImages(
            codes: barCodes,
            selectedIndex: selectedBarCodeIndex,
            incrementNumber: incrementNumber[selectedBarCodeIndex],
            endPageNumber: endPageNumber[selectedBarCodeIndex],
          );
          isImageGenerated = true;
        }

        if (checkTextIdentifyWidget.isNotEmpty && checkTextIdentifyWidget[selectedTextIndex] == "serial") {
          await _generateImages(
            codes: textCodes,
            selectedIndex: selectedTextIndex,
            incrementNumber: incrementNumber[selectedTextIndex],
            endPageNumber: endPageNumber[selectedTextIndex],
          );
          isImageGenerated = true;
        }

        if (!isImageGenerated) {
          final image = await convertWidgetToImage();
          if (image != null) {
            final imageData = await convertImageToData(image);
            if (imageData != null) {
              printBitmapImage.add(imageData);
            }
          }
        }

        // user data send server
        if (!isAdmin) {
          final userBaseSendData = UserBaseSendData();
          userBaseSendData.sendPrintDataToServer(userId: int.parse(LocalData.userId), imageData: printBitmapImage[0]);
        }

        if (isServerBackgroundImageTiger == true || selectPlatform == "Local" || selectPlatform == "Server") {
          showBackgroundImageWidget = true;
        }

        if (isLocalBackgroundImageTiger == true || selectPlatform == "Local") {
          showLocalBackgroundImageWidget = true;
        }
        notifyListeners();

        if (selectPrinter == "Thermal") {
          await sendBitmapToThermal(printBitmapImage);
        } else if (selectPrinter == "Dot") {
          await sendBitmapToDot(printBitmapImage);
        }
      });
    } catch (e, s) {
      debugPrint("❌ Error in createdPrintImage: $e");
      debugPrint("$s");
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
    }
  }

  Future<void> sendBitmapToThermal(List<Uint8List> bitmapData) async {
    final blueToothName = await LocalData.getLocalData('thermalDevice');
    debugPrint("Sdk send blueToothName: $blueToothName");
    debugPrint("Sdk send printCategory: $printCategory");
    try {
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
      int width = mainPaperWidth * 8;
      int height = mainPaperHeight * 8;
      final blueToothName = await LocalData.getLocalData('thermalDevice');

      final resultJava = await nativePlatform.invokeMethod('getSwiftNavigator5', {
        'images': bitmapData.map((img) => img.buffer.asUint8List()).toList(),
        'width': width,
        'height': height,
        'rotationDegree': 0,
        'printercategory': printCategory,
        'language_code': LocalData.languageCode,
        'rotation_value': 0,
        'getThermalBlueToothName': blueToothName,
      });
      debugPrint("Java result: $resultJava");
    } catch (e) {
      debugPrint('Error sending bitmap data to Java: $e');
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
    }
  }

  Future<void> sendBitmapToDot(List<Uint8List> bitmapData) async {
    String ip = await LocalData.getLocalData<String>('ipForDot') ?? '0.0.0.0';
    String bluetoothName = await LocalData.getLocalData<String>('dotDeviceName') ?? '';
    final checkConnectivity = await LocalData.getLocalData<String>('isCheckWifiBluetoothSection');
    try {
      double defaultWidth = 7.0936;
      double defaultHeight = 5.6693;
      double widthBitmap = (defaultWidth * mainPaperWidth);
      double heightBitmap = (defaultHeight * mainPaperHeight);
      double paperSize = defaultHeight * dotSelectPaperSize;
      int connectionType = await getConnectionType(checkConnectivity ?? "");

      debugPrint("paperSize: $paperSize");
      debugPrint("connectionType: $connectionType");
      debugPrint("bluetoothName: $bluetoothName");
      debugPrint(" musicValue: $musicValue");

      for (int i = 0; i < bitmapData.length; i++) {
        Uint8List? resizedPage = await processResizeImage(
          pdfPage: bitmapData[i],
          width: widthBitmap.toInt(),
          height: heightBitmap.toInt(),
        );
        if (resizedPage!.isNotEmpty) {
          resizeBitmapImage.add(resizedPage);
        }
      }

      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();

      final resultJava = await nativePlatform.invokeMethod('sendDataToDotPrinter', {
        'images': resizeBitmapImage,
        'width': widthBitmap.toInt(),
        'height': heightBitmap.toInt(),
        'paper_size': paperSize,
        'rotationDegree': 0,
        'language_code': LocalData.languageCode,
        'getDotIpAddress': connectionType == 1 ? ip.trim() : bluetoothName,
        'musiccode': musicValue,
      });

      debugPrint("Java result: $resultJava");
    } catch (e) {
      debugPrint('Error sending bitmap data to Java: $e');
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
    }
  }

  Future<void> sendBitmapToSDot(List<Uint8List> bitmapData) async {
    try {
      var device = await LocalData.getLocalData('sDotDevice');
      debugPrint("device :$device");
      final resultJava = await nativePlatform.invokeMethod('receiveSmartDotBitmap', {
        'bitmapData': bitmapData,
        'getSmartBlueToothName': device,
        'language_code': LocalData.languageCode,
      });
      debugPrint("Java result: $resultJava");
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error sending bitmap data to Java: $e');
      isPrinterLoading = false;
      isPrinterStop = false;
      notifyListeners();
    }
  }

  void print(BuildContext context) async {
    isPrinterLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    if (isPrinterStop == false) {
      isPrinterStop = true;
      notifyListeners();
      if (!context.mounted) return;
      await createdPrintImage(context);
    }
  }

  /// clear all widget list data
  Future<void> cleanAllList() async {
    // printer loading off
    isPrinterLoading = false;
    isPrinterStop = false;

    /// Text  function variable
    textCodes.clear();
    textCodeOffsets.clear();
    textControllers.clear();
    textContainerRotations.clear();
    updateTextBold.clear();
    updateTextItalic.clear();
    updateTextUnderline.clear();
    updateTextAlignment.clear();
    textSelectedFontFamily.clear();
    updateTextFontSize.clear();
    updateTextWidthSize.clear();
    updateTextHeightSize.clear();
    isTextLock.clear();
    textBorder = false;
    showTextEditingWidget = false;
    showTextEditingContainerFlag = false;

    /// Barcode function variable
    barCodes.clear();
    barCodeOffsets.clear();
    barcodeControllers.clear();
    barCodesContainerRotations.clear();
    updateBarcodeWidth.clear();
    updateBarcodeHeight.clear();
    barEncodingType.clear();
    selectBarcodeTypeIndex.clear();
    barTextBold.clear();
    barTextItalic.clear();
    barTextUnderline.clear();
    barTextFontSize.clear();
    isBarcodeLock.clear();
    barcodeBorder = false;
    showBarcodeWidget = false;
    showBarcodeContainerFlag = false;

    /// Qrcode function variable
    qrCodes.clear();
    qrCodeOffsets.clear();
    qrcodeControllers.clear();
    updateQrcodeSize.clear();
    isQrcodeLock.clear();
    showQrcodeWidget = false;
    showQrcodeContainerFlag = false;
    qrcodeBorder = false;

    /// Table function variable
    tableCodes.clear();
    tableOffsets.clear();
    rowCount.clear();
    columnCount.clear();
    tableLineWidth.clear();
    tablesCells.clear();
    tablesRowHeights.clear();
    tablesColumnWidths.clear();
    tablesSelectedCells.clear();
    textController.clear();
    tableBorderStyle.clear();
    tableContainerRotations.clear();
    isTableLock.clear();
    drawText.clear();
    tableBorder = false;
    showTableWidget = false;
    showTableContainerFlag = false;

    /// Image  function variable
    imageCodes.clear();
    imageOffsets.clear();
    updateImageSize.clear();
    imageCodesContainerRotations.clear();
    isImageLock.clear();
    showImageWidget = false;
    showImageContainerFlag = false;
    imageBorder = false;

    /// Time and Date Variable
    checkTextIdentifyWidget.clear();
    showDateContainerFlag = false;

    /// Emoji function Variable
    emojiCodes.clear();
    selectedEmojis.clear();
    emojiCodeOffsets.clear();
    updatedEmojiWidth.clear();
    emojiCodesContainerRotations.clear();
    isEmojiLock.clear();
    emojiBorder = false;
    showEmojiWidget = false;
    showEmojiContainerFlag = false;
    selectedEmojiCategory = null;

    /// serial number
    prefixNumber.clear();
    suffixNumber.clear();
    incrementNumber.clear();
    endPageNumber.clear();
    prefixController.clear();
    suffixController.clear();
    incrementController.clear();
    endPageController.clear();
    showSerialContainerFlag = false;

    /// Shape function variable
    shapeCodes.clear();
    shapeOffsets.clear();
    updateShapeWidth.clear();
    updateShapeHeight.clear();
    isSquareUpdate.clear();
    isRoundSquareUpdate.clear();
    isCircularUpdate.clear();
    isOvalCircularUpdate.clear();
    shapeTypes.clear();
    updateShapeLineWidthSize.clear();
    shapeCodesContainerRotations.clear();
    isFixedFigureSize.clear();
    trueShapeWidth.clear();
    trueShapeHeight.clear();
    isShapeLock.clear();
    shapeBorder = false;
    fixedShapeSize = false;
    showShapeWidget = false;
    showShapeContainerFlag = false;

    /// Line Widget Variable
    lineCodes.clear();
    lineOffsets.clear();
    lineCodesContainerRotations.clear();
    updateSliderLineWidth.clear();
    isDottedLineUpdate.clear();
    updateLineWidth.clear();
    isLineLock.clear();
    showLineWidget = false;
    showLineContainerFlag = false;
    lineBorder = false;

    /// Background image
    selectedImage = null;
    showBackgroundImageWidget = false;
    isServerBackgroundImageTiger = false;
    showBackgroundImageContainerFlag = false;

    /// local Background image
    localBackgroundImage = null;
    showLocalBackgroundImageWidget = false;
    isLocalBackgroundImageTiger = false;
    showLocalBackgroundImageContainerFlag = false;

    /// copy paste & undo redo variable clear
    final context = GlobalContext.context;
    if (context == null) return;
    context.undoRedoProvider.clearHistory();
    context.copyPasteProvider.clear();

    /// clear multiple select widget
    isMultiSelectEnabled = false;
    selectedWidgetIndices.clear();
    showMultiSelectContainerFlag = false;
  }
}
