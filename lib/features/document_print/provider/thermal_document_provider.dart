import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utility/global_context.dart';
import '../../../utility/popup_dialog/alert_dialog.dart';
import '../isolated/dart_isolated.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../../../utility/constants/global_variable.dart';
import 'package:pdf_image_renderer/pdf_image_renderer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../data_layer/server/model/crop_model/crop_model.dart';
import '../../../data_layer/server/model/label_print/printer_model.dart';
import '../../../utility/bluetooth_permission/bluetooth_permission.dart';
import '../../../common_function/style/crop_image_screen/image_crop.dart';
import '../../../data_layer/server/repository/product/product_repository.dart';
import '../../../data_layer/server/repository/updated_app_version/userbase_send_data.dart';

class ThermalDocumentProvider extends ChangeNotifier {
  late TextEditingController pageStartController;
  TextEditingController scaleController = TextEditingController();
  TextEditingController pageEndController = TextEditingController();
  Map<int, TextEditingController> paperWidthControllers = {};
  Map<int, TextEditingController> paperHeightControllers = {};

  // pdf variable
  bool isLoading = true;
  bool isPrintLoading = false;
  bool isPrinterStop = false;
  bool isSaveData = false;
  int startPage = 1;
  int totalPages = 0;
  List<Uint8List> allPdfPage = [];

  // calculated width height variable
  bool isAspectRatio = true;
  double percent = 0;
  double rotatedPercent = 0;
  double selectWidth = 103;
  double selectHeight = 150;
  Map<int, int> pageWidth = {};
  Map<int, int> pageHeight = {};

  // crop variable
  bool isCropTicker = false;
  bool isAllPagesCropped = false;

  // Single crop ratio
  List<bool> isSingleCrop = [];
  double singleCropPercent = 0;
  double singleCropPercentRotated = 0;

  // Tiger rotation position
  int rotationDegree = 0;

  // for tracing pdf variable
  int currentPdfIndex = 1;
  List<Map<String, int>> pdfPageRanges = [];
  late String rawDevice = "";

  ThermalDocumentProvider({required List<String> filePaths}) {
    initData(filePaths: filePaths);
    pageStartController = TextEditingController(text: '1');
  }

  Future<void> _getDataLocalStorage() async {
    rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';
    final hasDevice = rawDevice.contains('-') ? rawDevice.substring(0, rawDevice.lastIndexOf('-')) : rawDevice;
    if (printModels.isNotEmpty) {
      PrintModelClass selectedPrinterModel = printModels.firstWhere(
        (model) => model.modelNo == hasDevice,
        orElse: () => printModels[0],
      );
      printCategory = selectedPrinterModel.command ?? "esc";
    }

    SharedPreferences localStorage = await SharedPreferences.getInstance();
    isAspectRatio = localStorage.getBool('isAspectRatio') ?? true;
    isSaveData = localStorage.getBool('isSaveData') ?? false;
    double? savedWidth = localStorage.getDouble('thermalPaperWidth') ?? 103;
    double? savedHeight = localStorage.getDouble('thermalPaperHeight') ?? 150;

    for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
      if (isSaveData) {
        // Initialize controllers with saved data
        paperWidthControllers[pageIndex] = TextEditingController(text: savedWidth.toStringAsFixed(0));
        paperHeightControllers[pageIndex] = TextEditingController(text: savedHeight.toStringAsFixed(0));
      } else {
        _initCalculatedWidthHeight(percent: percent, pageIndex: pageIndex);
      }
    }

    notifyListeners();
  }

  void setIsAspectRatio() {
    isAspectRatio = !isAspectRatio;
    LocalData.saveLocalData<bool>('isAspectRatio', isAspectRatio);
    notifyListeners();
  }

  void setIsSaveData() {
    isSaveData = !isSaveData;
    LocalData.saveLocalData<bool>('isSaveData', isSaveData);
    notifyListeners();
  }

  void setAllPageCrop() {
    isAllPagesCropped = !isAllPagesCropped;
    notifyListeners();
  }

  Future<void> initData({required List<String> filePaths, double scale = 2}) async {
    try {
      await _clearAllData();
      scale = (await LocalData.getLocalData<int>('isScale') ?? 8).toDouble();
      scaleController = TextEditingController(text: scale.toStringAsFixed(0));
      int currentStartPage = 1;

      isLoading = true;
      for (String filePath in filePaths) {
        await _renderAllPdfPages(filePath: filePath, scale: scale);

        // For tracing every pdf page
        pdfPageRanges.add({'start': currentStartPage, 'end': totalPages});

        // Update the starting page for the next PDF
        currentStartPage = totalPages + 1;
      }

      isSingleCrop = List<bool>.generate(totalPages, (_) => false);
      _getDataLocalStorage();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Error Initializing PDF Files: $e');
    }
  }

  Future<void> _renderAllPdfPages({String? filePath, required double scale}) async {
    int? pdfId;
    int? pageId;
    try {
      // Open the PDF and get its identifier
      pdfId = await PdfImageRenderer.openPdf(path: filePath!);
      if (pdfId == null) throw Exception("Failed to open PDF.");

      // Get the total number of pages
      int pageCount = await PdfImageRenderer.getPDFPageCount(pdf: pdfId) ?? 0;
      if (pageCount <= 0) throw Exception("Failed to get PDF page count.");
      totalPages += pageCount;
      pageEndController.text = totalPages.toString();

      // Loop through all pages of the PDF
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        // Open the page
        pageId = await PdfImageRenderer.openPdfPage(pdf: pdfId, page: pageIndex);
        if (pageId == null) throw Exception("Failed to open PDF page.");

        // Get the size of the page for get paper ratio
        final size = await PdfImageRenderer.getPDFPageSize(pdf: pdfId, page: pageIndex);
        percent = size.height / size.width;
        rotatedPercent = size.width / size.height;

        // set scale value
        if (scale == 0) scale = 2;
        print('get local scale value: $scale');

        // Render the page to an image (Uint8List)
        Uint8List? img = await PdfImageRenderer.renderPDFPage(
          pdf: pdfId,
          page: pageIndex,
          x: 0,
          y: 0,
          width: size.width,
          height: size.height,
          scale: scale,
          background: Colors.white,
        );

        // Add pdf bitmap to the list
        if (img != null) allPdfPage.add(img);

        // Close the current page
        await PdfImageRenderer.closePdfPage(pdf: pdfId, page: pageIndex);
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Error rendering PDF pages: $e');
    } finally {
      isLoading = false;
      notifyListeners();
      if (pdfId != null) {
        await PdfImageRenderer.closePdf(pdf: pdfId);
      }
    }
  }

  Future<void> setCrop(BuildContext context) async {
    isLoading = true;
    notifyListeners();

    // sinel crop for particular page
    if (!isAllPagesCropped) {
      await cropPdfPage(context: context, pageIndex: startPage - 1);
    }

    // Auto Crop for all page
    else {
      if (allPdfPage.isNotEmpty) {
        await cropPdfPage(context: context, pageIndex: 0);

        for (int i = 1; i < allPdfPage.length; i++) {
          if (!context.mounted) return;
          await cropPdfPage(context: context, pageIndex: i);
        }
      }
    }

    isLoading = false;
    isAllPagesCropped = false;
    notifyListeners();
  }

  Future<void> cropPdfPage({required BuildContext context, required int pageIndex}) async {
    final Uint8List getImage = allPdfPage[pageIndex];
    if (getImage.isEmpty) throw Exception("No image found for cropping.");
    CropModel? cropModel;

    // manually crop first page and  return get position
    if (!isAllPagesCropped || pageIndex == 0) {
      cropModel = await openCropScreen(context: context, imageBytes: getImage);

      if (cropModel == null) {
        isLoading = false;
        notifyListeners();
        throw Exception("Image cropping canceled or failed.");
      }

      globalCropX = cropModel.x;
      globalCropY = cropModel.y;
      globalCropWidth = cropModel.width;
      globalCropHeight = cropModel.height;

      debugPrint("Crop Area => x: $globalCropX, y: $globalCropY, width: $globalCropWidth, height: $globalCropHeight");
    }

    // check null value
    if (globalCropX == null || globalCropY == null || globalCropWidth == null || globalCropHeight == null) {
      isLoading = false;
      notifyListeners();
      throw Exception("Crop dimensions are not set. Please crop the first page manually.");
    }

    final croppedImage = await autoImageCrop(
      pdfPage: getImage,
      x: globalCropX!.toInt(),
      y: globalCropY!.toInt(),
      width: globalCropWidth!.toInt(),
      height: globalCropHeight!.toInt(),
    );

    if (croppedImage == null) throw Exception("Auto-cropping failed. Cropped image is null.");

    // Add image to main list
    allPdfPage[pageIndex] = croppedImage;

    // calculation width height to Single page
    if (!isAllPagesCropped) {
      isSingleCrop[pageIndex] = true;

      Map<int, double> croppedImageWidths = {};
      Map<int, double> croppedImageHeights = {};
      croppedImageWidths[pageIndex] = globalCropWidth!;
      croppedImageHeights[pageIndex] = globalCropHeight!;
      singleCropPercent = croppedImageHeights[pageIndex]! / croppedImageWidths[pageIndex]!;
      singleCropPercentRotated = croppedImageWidths[pageIndex]! / croppedImageHeights[pageIndex]!;

      if (rotationDegree == 90 || rotationDegree == 270) {
        _initRotatedCalculatedWidthHeight(rotatedPercent: singleCropPercentRotated, pageIndex: pageIndex);
      } else {
        _initCalculatedWidthHeight(percent: singleCropPercent, pageIndex: pageIndex);
      }
    }

    // calculation width height to all page
    else {
      if (isAllPagesCropped) {
        percent = globalCropHeight! / globalCropWidth!;
        rotatedPercent = globalCropWidth! / globalCropHeight!;
        await _setRotatedUnRotatedIntData(percent: percent, rotatedPercent: rotatedPercent);
      }
    }

    debugPrint("Page $pageIndex cropped successfully!");
  }

  void updateStartPage(int page) {
    startPage = page + 1;
    pageStartController.text = startPage.toString();

    // Find the current PDF range
    for (var range in pdfPageRanges) {
      if (startPage >= range['start']! && startPage <= range['end']!) {
        currentPdfIndex = pdfPageRanges.indexOf(range) + 1; // Get the current PDF index
        break;
      }
    }
    notifyListeners();
  }

  void setPaperScale(BuildContext context, List<String> filePath, int scale) async {
    if (scale > 9) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.invalidInput);
      scale = 2;
      scaleController.text = scale.toString();
    }
    if (!isCropTicker) {
      if (scale == 0) return;
      await LocalData.saveLocalData<int>('isScale', scale);
      final BuildContext? globalContext = GlobalContext.context;
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.loading);
      await initData(filePaths: filePath, scale: scale.toDouble());
      if (globalContext != null) Navigator.pop(globalContext);
    } else {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.scaleWarning);
    }
    notifyListeners();
  }

  /// #---------------------------- Un Rotation Calculated Section ----------------------------------------#

  void _initCalculatedWidthHeight({double? percent, int? pageIndex}) {
    if (percent == null || pageIndex == null) {
      debugPrint("Error: Percent or pageIndex is null.");
      return;
    }
    if (!paperWidthControllers.containsKey(pageIndex)) {
      paperWidthControllers[pageIndex] = TextEditingController();
    }
    if (!paperHeightControllers.containsKey(pageIndex)) {
      paperHeightControllers[pageIndex] = TextEditingController();
    }

    // Automatic calculated width height
    if (isAspectRatio) {
      // calculated paper height
      selectHeight = (percent * selectWidth);
      if (selectHeight > 150) selectHeight = 150;
      pageHeight[pageIndex] = selectHeight.toInt();

      // calculated paper Width
      selectWidth = (selectHeight / percent);
      if (selectWidth > 104) selectWidth = 104;
      pageWidth[pageIndex] = selectWidth.toInt();

      paperWidthControllers[pageIndex]!.text = pageWidth[pageIndex]?.toString() ?? '103';
      paperHeightControllers[pageIndex]!.text = pageHeight[pageIndex]?.toString() ?? '150';
    }

    // Default Width Height
    else {
      paperWidthControllers[pageIndex]!.text = LocalData.thSharedPaperWidth.toStringAsFixed(0);
      paperHeightControllers[pageIndex]!.text = LocalData.thSharedPaperHeight.toStringAsFixed(0);
    }
  }

  void userInputWidthHeight({required String selectField, int width = 0, int height = 0}) {
    /// Apply aspect ratio automatic get width height
    if (isAspectRatio) {
      /// Single Crop input page
      if (isSingleCrop[startPage - 1]) {
        _calculatedInputWidthHeight(selectField, width, height, singleCropPercent, startPage - 1);
      }

      /// All page input data excluding pages with isSingleCrop true
      else {
        for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
          // Skip pages where isSingleCrop is true
          if (isSingleCrop[pageIndex]) continue;
          _calculatedInputWidthHeight(selectField, width, height, percent, pageIndex);
        }
      }
    }

    /// Without Aspect Ratio
    else {
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
        final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

        /// Without Aspect ratio
        if (selectField.toUpperCase() == "WIDTH") {
          if (width > 103) width = 103;
          widthController.text = width.toString();
        } else if (selectField.toUpperCase() == "HEIGHT") {
          if (height > 150) height = 150;
          heightController.text = height.toString();
        }

        paperWidthControllers[pageIndex] = widthController;
        paperHeightControllers[pageIndex] = heightController;
      }
    }

    notifyListeners();
  }

  void _calculatedInputWidthHeight(String selectField, int width, int height, double percent, int pageIndex) {
    final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
    final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

    // Determine max width and height
    if (width > 103) {
      width = 103;
      widthController.text = width.toString();
    } else if (height > 150) {
      height = 150;
      heightController.text = height.toString();
    }

    // Calculate input width & height based on aspect ratio
    if (selectField.toUpperCase() == "WIDTH") {
      double inputWidth = width.toDouble();

      double calculatedHeight = inputWidth * percent;
      if (calculatedHeight > 150) calculatedHeight = 150;

      widthController.text = inputWidth.toStringAsFixed(0);
      heightController.text = calculatedHeight.toStringAsFixed(0);
    } else if (selectField.toUpperCase() == "HEIGHT") {
      double inputHeight = height.toDouble();

      double calculatedWidth = inputHeight / percent;
      if (calculatedWidth > 103) calculatedWidth = 103;

      heightController.text = inputHeight.toStringAsFixed(0);
      widthController.text = calculatedWidth.toStringAsFixed(0);
    }

    paperWidthControllers[pageIndex] = widthController;
    paperHeightControllers[pageIndex] = heightController;
  }

  /// #---------------------------- Rotation Calculated Section ----------------------------------------#

  void uiChangeRotation(BuildContext context) async {
    if (!isCropTicker) {
      rotationDegree += 90;
      if (rotationDegree == 360) rotationDegree = 0;

      await _setRotatedUnRotatedIntData(percent: percent, rotatedPercent: rotatedPercent);
    } else {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.rotatedWarning);
    }

    notifyListeners();
  }

  Future<void> _setRotatedUnRotatedIntData({required double percent, required double rotatedPercent}) async {
    if (rotationDegree == 90 || rotationDegree == 270) {
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        _initRotatedCalculatedWidthHeight(rotatedPercent: rotatedPercent, pageIndex: pageIndex);
      }
    } else {
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        _initCalculatedWidthHeight(percent: percent, pageIndex: pageIndex);
      }
    }
  }

  void _initRotatedCalculatedWidthHeight({double? rotatedPercent, int? pageIndex}) {
    if (rotatedPercent == null || pageIndex == null) {
      debugPrint("Error: Percent or pageIndex is null.");
      return;
    }

    if (!paperWidthControllers.containsKey(pageIndex)) {
      paperWidthControllers[pageIndex] = TextEditingController();
    }
    if (!paperHeightControllers.containsKey(pageIndex)) {
      paperHeightControllers[pageIndex] = TextEditingController();
    }

    // Assign width height to controller
    if (isAspectRatio) {
      // Rotated height
      double height = selectWidth * rotatedPercent;
      if (height > 103) height = 103;
      pageHeight[pageIndex] = height.toInt();

      // Rotated width
      double width = height / rotatedPercent;
      pageWidth[pageIndex] = width.toInt();

      paperWidthControllers[pageIndex]!.text = pageWidth[pageIndex]?.toString() ?? '103';
      paperHeightControllers[pageIndex]!.text = pageHeight[pageIndex]?.toString() ?? '150';
    } else {
      paperWidthControllers[pageIndex]!.text = LocalData.thSharedPaperWidth.toStringAsFixed(0);
      paperHeightControllers[pageIndex]!.text = LocalData.thSharedPaperHeight.toStringAsFixed(0);
    }
  }

  void rotatedUserInputWidthHeight({required String selectField, int width = 0, int height = 0}) {
    /// Apply aspect ratio automatic get width height
    if (isAspectRatio) {
      /// Single Crop input page
      if (isSingleCrop[startPage - 1]) {
        _rotatedCalculatedInputWidthHeight(selectField, width, height, singleCropPercentRotated, startPage - 1);
      }

      /// All page input data excluding pages with isSingleCrop true
      else {
        for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
          // Skip pages where isSingleCrop is true
          if (isSingleCrop[pageIndex]) continue;
          _rotatedCalculatedInputWidthHeight(selectField, width, height, rotatedPercent, pageIndex);
        }
      }
    }

    /// Without Aspect Ratio
    else {
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
        final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

        /// Without Aspect ratio
        if (selectField.toUpperCase() == "WIDTH") {
          if (width > 103) {
            width = 103;
          }
          widthController.text = width.toString();
        } else if (selectField.toUpperCase() == "HEIGHT") {
          if (height > 150) {
            height = 150;
          }
          heightController.text = height.toString();
        }

        paperWidthControllers[pageIndex] = widthController;
        paperHeightControllers[pageIndex] = heightController;
      }
    }

    notifyListeners();
  }

  void _rotatedCalculatedInputWidthHeight(String selectField, int width, int height, double rotatedPercent, int pageIndex) {
    final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
    final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

    // Determine max width and height
    if (width > selectWidth) {
      width = 103;
      widthController.text = width.toString();
    } else if (height > 150) {
      height = 150;
      heightController.text = height.toString();
    }

    // Calculate input width & height based on aspect ratio
    if (selectField.toUpperCase() == "WIDTH") {
      double calculatedWidth = width.toDouble();
      double calculatedHeight = calculatedWidth * rotatedPercent;

      if (calculatedWidth > 103) {
        calculatedWidth = 103;
        calculatedHeight = calculatedWidth / rotatedPercent;
      }

      if (calculatedHeight > 150) {
        calculatedHeight = 150;
        calculatedWidth = calculatedHeight * rotatedPercent;
      }

      widthController.text = calculatedWidth.toStringAsFixed(0);
      heightController.text = calculatedHeight.toStringAsFixed(0);
    } else if (selectField.toUpperCase() == "HEIGHT") {
      double calculatedHeight = height.toDouble();
      double calculatedWidth = calculatedHeight / rotatedPercent;

      if (calculatedWidth > 103) {
        calculatedWidth = 103;
        calculatedHeight = calculatedWidth * rotatedPercent;
      }

      if (calculatedHeight > 150) {
        calculatedHeight = 150;
        calculatedWidth = calculatedHeight / rotatedPercent;
      }

      heightController.text = calculatedHeight.toStringAsFixed(0);
      widthController.text = calculatedWidth.toStringAsFixed(0);
    }

    paperWidthControllers[pageIndex] = widthController;
    paperHeightControllers[pageIndex] = heightController;
  }

  Future<void> _saveDataToLocalStorage() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();

    if (isSaveData) {
      if (paperWidthControllers.isNotEmpty && paperHeightControllers.isNotEmpty) {
        await localStorage.setDouble('thermalPaperWidth', double.tryParse(paperWidthControllers.values.first.text) ?? 103.0);
        await localStorage.setDouble('thermalPaperHeight', double.tryParse(paperHeightControllers.values.first.text) ?? 150.0);
      }
    }
  }

  void checkPaperEnd(int value) {
    if (value <= 0) {
      value = 0;
    } else if (value > totalPages) {
      value = totalPages;
    }

    pageEndController.text = value.toString();
    notifyListeners();
  }

  void startPrint() async {
    bitmaps.clear();

    BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
      // Save data to shared preferences
      await _saveDataToLocalStorage();

      Future.delayed(const Duration(seconds: 2));
      if (isPrinterStop == false) {
        isPrinterStop = true;
        notifyListeners();
        await _createBitmapImages();
      }
    });
  }

  Future<void> _clearAllData() async {
    isLoading = true;
    isPrintLoading = false;
    startPage = 1;
    totalPages = 0;
    allPdfPage.clear();

    percent = 0;
    rotatedPercent = 0;
    rotationDegree = 0;
    pageWidth.clear();
    pageHeight.clear();

    isCropTicker = false;
    isAllPagesCropped = false;
    isSingleCrop.clear();
    singleCropPercent = 0;
    singleCropPercentRotated = 0;

    pdfPageRanges.clear();
    currentPdfIndex = 1;
  }

  /// #---------------------------- Print Section ----------------------------------------#

  List<Uint8List> bitmaps = [];

  Future<void> _sendImagesToJava({required List<Uint8List> images, required int width, required int height}) async {
    isPrintLoading = false;
    isPrinterStop = false;
    notifyListeners();
    String rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';
    print("width: $width");
    print("height: $height");
    print("printCategory: $printCategory");
    print("rawDevice: $rawDevice");
    print("images: $images");

    try {
      final resultJava = await nativePlatform.invokeMethod('getSwiftNavigator5', {
        'images': images.map((img) => img.buffer.asUint8List()).toList(),
        'width': width,
        'height': height,
        'rotationDegree': 0,
        'printercategory': printCategory,
        'language_code': LocalData.languageCode,
        'rotation_value': 0,
        'getThermalBlueToothName': rawDevice,
      });

      debugPrint("Java result: $resultJava");
    } on PlatformException catch (e) {
      debugPrint("Failed to send images to platforms: '${e.message}'.");
    }
  }

  Future<void> _createBitmapImages() async {
    // Get start and end page from user input, with fallbacks
    int start = int.tryParse(pageStartController.text) ?? 1;
    int end = int.tryParse(pageEndController.text) ?? totalPages;

    // Ensure start and end are within valid page range
    start = start.clamp(1, totalPages);
    end = end.clamp(start, totalPages);

    isPrintLoading = true;
    notifyListeners();

    if (start > end) {
      debugPrint("Invalid page range: start ($start) is greater than end ($end)");
      return;
    }

    // Process each page within the valid range
    double? dotWidth;
    double? dotHeight;

    for (int i = start - 1; i < end; i++) {
      if (paperWidthControllers.containsKey(i) && paperHeightControllers.containsKey(i)) {
        // Get width and height for each page from controllers, or use defaults
        String widthValue = paperWidthControllers[i]?.text ?? '100';
        String heightValue = paperHeightControllers[i]?.text ?? '135';
        double paperWidth = double.tryParse(widthValue) ?? 100.0;
        double paperHeight = double.tryParse(heightValue) ?? 135.0;

        // Calculate dot values and limit within maximum dimensions
        dotWidth = (paperWidth * 8).clamp(0, 800);
        dotHeight = (paperHeight * 8).clamp(0, 1080);

        // Rotate or resize page as needed, then add to bitmaps if successful
        Uint8List? resizedPage;
        if ([90, 180, 270].contains(rotationDegree)) {
          resizedPage = await processRotateImage(
            imgBytes: allPdfPage[i],
            degrees: rotationDegree,
            width: dotWidth.toInt(),
            height: dotHeight.toInt(),
          );
        } else {
          resizedPage = await processResizeImage(
            pdfPage: allPdfPage[i],
            width: dotWidth.toInt(),
            height: dotHeight.toInt(),
          );
        }

        // Add the processed page or log an error if null
        if (resizedPage != null) {
          bitmaps.add(resizedPage);

          debugPrint('Processed Page ${i + 1}: Width: $dotWidth, Height: $dotHeight');
        } else {
          debugPrint('Error: Resized image for Page ${i + 1} is null');
        }
      } else {
        DSnackBar.errorSnackBar(title: 'Page ${i + 1}: Missing width/height controllers');
      }
    }

    // user data send server
    final userBaseSendData = UserBaseSendData();
    userBaseSendData.sendPrintDataToServer(userId: int.parse(LocalData.userId), imageData: bitmaps[0]);

    if (bitmaps.isNotEmpty) {
      _sendImagesToJava(images: bitmaps, width: dotWidth!.toInt(), height: dotHeight!.toInt());
    } else {
      isPrintLoading = false;
      isPrinterStop = false;
      notifyListeners();
      debugPrint('No images were added to bitmaps; skipping send.');
    }
  }

  @override
  void dispose() {
    paperWidthControllers.forEach((key, controller) {
      controller.dispose();
    });
    paperHeightControllers.forEach((key, controller) {
      controller.dispose();
    });
    pageStartController.dispose();
    pageEndController.dispose();
    scaleController.dispose();
    super.dispose();
  }
}
