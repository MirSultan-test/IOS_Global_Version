import 'dart:io';
import 'dart:convert';
import '../dot_model_class.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../../default/toaster.dart';
import 'package:image/image.dart' as img;
import '../../../userDataModel/UserData.dart';
import '../../common/common_dot_function.dart';
import 'package:path_provider/path_provider.dart';
import '../../../created_label_widgets/variable.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pdf_image_renderer/pdf_image_renderer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../updated_app_version/userbase_send_data.dart';
import 'package:com.grozziie.printer/utility/snack_bar_helper.dart';

class DotPdfProvider extends ChangeNotifier {
  ConnectionType _connectionType = ConnectionType.bluetooth;
  ConnectionType get connectionType => _connectionType;

  late TextEditingController scaleController;
  late TextEditingController pageStartController;
  TextEditingController pageEndController = TextEditingController();
  Map<int, TextEditingController> paperWidthControllers = {};
  Map<int, TextEditingController> paperHeightControllers = {};

  // server api variable
  List<DotPrintModelClass>? dotModels;
  int selectedPaperHeightIndex = 0;
  String selectedPaperHeight = '279.4mm(holes 22)';
  String musicValue = '0';

  // pdf variable
  bool isLoading = true;
  bool isPrintLoading = false;
  int startPage = 1;
  int totalPages = 0;
  List<Uint8List> allPdfPage = [];

  // calculated width height variable
  bool isAspectRatio = true;
  double percent = 0;
  double rotatedPercent = 0;
  int selectWidth = 0;
  int selectHeight = 0;
  Map<int, int> pageWidth = {};
  Map<int, int> pageHeight = {};

  // crop variable
  bool isCropTicker = false;
  bool isAllPagesCropped = false;
  bool saveCropSettings = false;
  double? firstPageCropWidth;
  double? firstPageCropHeight;
  // Single crop ratio
  List<bool> isSingleCrop = [];
  double singleCropPercent = 0;
  double singleCropPercentRotated = 0;

  // Tiger rotation position
  int rotationDegree = 0;

  // for tracing pdf variable
  int currentPdfIndex = 1;
  List<Map<String, int>> pdfPageRanges = [];

  DotPdfProvider() {
    _getDataLocalStorage();
  }

  // local data form local storage
  Future<void> _getDataLocalStorage() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();

    isAspectRatio = localStorage.getBool('isAspectRatio') ?? true;
    _connectionType = ConnectionType.values[localStorage.getInt('connectionType') ?? 0];
    selectedPaperHeightIndex = localStorage.getInt('selectedPaperIndex') ?? 0;
    selectedPaperHeight = localStorage.getString('selectedPaperHeight') ?? '279.4mm(holes 22)';
    double? savedWidth = localStorage.getDouble('dotSharedPaperWidth');
    double? savedHeight = localStorage.getDouble('dotSharedPaperHeight');
    if (savedWidth != null && savedHeight != null) {
      paperWidthControllers.clear();
      paperHeightControllers.clear();

      // Initialize controllers with saved data
      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        paperWidthControllers[pageIndex] = TextEditingController(text: savedWidth.toStringAsFixed(0));
        paperHeightControllers[pageIndex] = TextEditingController(text: savedHeight.toStringAsFixed(0));
      }
    }

    notifyListeners();
  }

  void setIsAspectRatio() {
    isAspectRatio = !isAspectRatio;
    notifyListeners();
  }

  void setAllPageCrop() {
    isAllPagesCropped = !isAllPagesCropped;
    notifyListeners();
  }

  void updateConnectionType(ConnectionType newType) {
    _connectionType = newType;
    notifyListeners();
  }

  Future<List<DotPrintModelClass>> _getDotHeightModel() async {
    try {
      isLoading = true;

      // Call the API to fetch data
      final response =
          await http.get(Uri.parse('https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo'));

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);

        // Convert JSON response to a list of DotPrintModelClass
        List<DotPrintModelClass> models =
            jsonResponse.map((model) => DotPrintModelClass.fromJson(model)).toList();

        // Filter models with type "Dot"
        List<DotPrintModelClass> dotModels = models.where((model) => model.type == "Dot").toList();

        // Save data locally
        await DotPrintModelClass.saveToLocal(dotModels);

        return dotModels;
      } else {
        Toaster.error('API call failed with status code: ${response.statusCode}');
        debugPrint('API call failed with status code: ${response.statusCode}');

        // Load data from local storage on failure
        return await DotPrintModelClass.loadFromLocal();
      }
    } catch (e) {
      debugPrint('Failed to load model info from API: $e');
      // Load data from local storage on error
      return await DotPrintModelClass.loadFromLocal();
    }
  }

  void showPickerDialog(BuildContext context) async {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      context: context,
      builder: (BuildContext builder) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.black,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text(
                      AppLocalizations.of(context)!.selectedPaper,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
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
              margin: const EdgeInsets.symmetric(horizontal: 10),
              height: 200.h,
              child: CupertinoPicker(
                itemExtent: 50,
                scrollController: FixedExtentScrollController(initialItem: selectedPaperHeightIndex),
                onSelectedItemChanged: (int index) async {
                  selectedPaperHeightIndex = index;
                  selectedPaperHeight = dotModels![selectedPaperHeightIndex].defaultHeight ?? "";
                  musicValue = dotModels![selectedPaperHeightIndex].musicValue ?? "";
                  await _setRotatedUnRotatedIntData(percent: percent, rotatedPercent: rotatedPercent);
                  notifyListeners();
                },
                children: dotModels!.map((model) {
                  return Center(
                    child: Text(
                      model.defaultHeight ?? "",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          ],
        );
      },
    );
  }

  Future<void> initData({required List<String> filePaths, double scale = 4}) async {
    try {
      await _clearAll();

      // Fetch data with fallback to local storage
      dotModels = await _getDotHeightModel();

      int currentStartPage = 1;

      isLoading = true;
      if (dotModels!.isNotEmpty) {
        for (String filePath in filePaths) {
          await _renderAllPdfPages(filePath: filePath, scale: scale);

          // For tracing every PDF page
          pdfPageRanges.add({
            'start': currentStartPage,
            'end': totalPages,
          });

          // Update the starting page for the next PDF
          currentStartPage = totalPages + 1;
        }
      }

      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        isSingleCrop = List<bool>.generate(totalPages, (_) => false);
        _initCalculatedWidthHeight(percent: percent, pageIndex: pageIndex);
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Error Initialize To Pdf File: $e');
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
        if (scale == 0) scale = 2; //print('Scale: $scale');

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

    // manually crop first page and  return get position
    if (!isAllPagesCropped || pageIndex == 0) {
      final cropRect = await showManualCropUI(context: context, imageBytes: getImage);
      if (cropRect == null) {
        isLoading = false;
        notifyListeners();
        throw Exception("Image cropping canceled or failed.");
      }

      globalCropX = cropRect["x"]!;
      globalCropY = cropRect["y"]!;
      globalCropWidth = cropRect["width"]!;
      globalCropHeight = cropRect["height"]!;

      debugPrint(
          "Crop Area => x: $globalCropX, y: $globalCropY, width: $globalCropWidth, height: $globalCropHeight");
    }

    // check null value
    if (globalCropX == null || globalCropY == null || globalCropWidth == null || globalCropHeight == null) {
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
      scale = 4;
      scaleController.text = scale.toString();
      SnackBarHelper.showErrorSnackBar(context, AppLocalizations.of(context)!.invalidInput);
    }
    if (!isCropTicker) {
      await initData(filePaths: filePath, scale: scale.toDouble());
    } else {
      SnackBarHelper.showErrorSnackBar(context, AppLocalizations.of(context)!.scaleWarning);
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

    String apiHeight = selectedPaperHeight.split('mm')[0];
    double getHeight = double.tryParse(apiHeight) ?? 0.0;

    if (getHeight > 0) {
      if (isAspectRatio) {
        // paper Height
        double height = getHeight.toDouble();
        if (getHeight > 279) getHeight = 279;
        selectHeight = height.toInt();
        pageHeight[pageIndex] = height.toInt();

        // paper Width
        double calculatedWidth = (getHeight / percent);
        if (calculatedWidth > 203) calculatedWidth = 203;
        double width = calculatedWidth;
        selectWidth = width.toInt();
        pageWidth[pageIndex] = width.toInt();

        // Assign width height to controller
        paperWidthControllers[pageIndex]!.text = pageWidth[pageIndex]?.toString() ?? '203';
        paperHeightControllers[pageIndex]!.text = pageHeight[pageIndex]?.toString() ?? '279';
      } else {
        paperWidthControllers[pageIndex]!.text = UserData.dotSharedPaperWidth.toStringAsFixed(0);
        paperHeightControllers[pageIndex]!.text = UserData.dotSharedPaperHeight.toStringAsFixed(0);
      }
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
          if (width > 203) width = 203;
          widthController.text = width.toString();
        } else if (selectField.toUpperCase() == "HEIGHT") {
          if (height > 279) height = 279;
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
    if (width > 203) {
      width = 203;
      widthController.text = width.toString();
    } else if (height > 279) {
      height = 279;
      heightController.text = height.toString();
    }

    // Calculate input width & height based on aspect ratio
    if (selectField.toUpperCase() == "WIDTH") {
      double inputWidth = width.toDouble();

      double calculatedHeight = inputWidth * percent;
      if (calculatedHeight > selectHeight) calculatedHeight = selectHeight.toDouble();

      widthController.text = inputWidth.toStringAsFixed(0);
      heightController.text = calculatedHeight.toStringAsFixed(0);
    } else if (selectField.toUpperCase() == "HEIGHT") {
      double inputHeight = height.toDouble();

      double calculatedWidth = inputHeight / percent;
      if (calculatedWidth > selectWidth) calculatedWidth = selectWidth.toDouble();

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
      if (rotationDegree == 360) {
        rotationDegree = 0;
      }
      await _setRotatedUnRotatedIntData(percent: percent, rotatedPercent: rotatedPercent);
    } else {
      SnackBarHelper.showErrorSnackBar(context, AppLocalizations.of(context)!.rotatedWarning);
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

    final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
    final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

    String apiHeight = selectedPaperHeight.split('mm')[0];
    double getHeight = double.tryParse(apiHeight) ?? 0.0;

    if (getHeight > 0) {
      // Automatic calculated width height
      if (isAspectRatio) {
        // Rotated height
        double height = selectWidth * rotatedPercent;
        if (height > 203) height = 203;
        pageHeight[pageIndex] = height.toInt();

        // Rotated width
        double width = height / rotatedPercent;
        pageWidth[pageIndex] = width.toInt();

        paperWidthControllers[pageIndex]!.text = pageWidth[pageIndex]?.toString() ?? '203';
        paperHeightControllers[pageIndex]!.text = pageHeight[pageIndex]?.toString() ?? '279';
      }

      // Default Width Height
      else {
        heightController.text = selectHeight.toStringAsFixed(0);
        widthController.text = selectWidth.toStringAsFixed(0);
      }
      paperWidthControllers[pageIndex] = widthController;
      paperHeightControllers[pageIndex] = heightController;
    }
  }

  void rotatedUserInputWidthHeight({required String selectField, int width = 0, int height = 0}) {
    /// Apply aspect ratio automatic get width height
    if (isAspectRatio) {
      /// Single Crop input page
      if (isSingleCrop[startPage - 1]) {
        _rotatedCalculatedInputWidthHeight(selectField, width, height, rotatedPercent, startPage - 1);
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
          if (width > 203) {
            width = 203;
          }
          widthController.text = width.toString();
        } else if (selectField.toUpperCase() == "HEIGHT") {
          if (height > 279) {
            height = 279;
          }
          heightController.text = height.toString();
        }

        paperWidthControllers[pageIndex] = widthController;
        paperHeightControllers[pageIndex] = heightController;
      }
    }

    notifyListeners();
  }

  void _rotatedCalculatedInputWidthHeight(
      String selectField, int width, int height, double rotatedPercent, int pageIndex) {
    final widthController = paperWidthControllers[pageIndex] ?? TextEditingController();
    final heightController = paperHeightControllers[pageIndex] ?? TextEditingController();

    // Determine max width and height
    if (width > selectWidth) {
      width = selectWidth;
      widthController.text = selectWidth.toString();
    } else if (height > selectHeight) {
      height = selectHeight;
      heightController.text = selectHeight.toString();
    }

    // Calculate input width & height based on aspect ratio
    if (selectField.toUpperCase() == "WIDTH") {
      double inputWidth = width.toDouble();
      double inputHeight = inputWidth / rotatedPercent;

      if (inputHeight > selectHeight) {
        inputHeight = selectHeight.toDouble();
        inputWidth = inputHeight / rotatedPercent;
      }
      widthController.text = inputWidth.toStringAsFixed(0);
      heightController.text = inputHeight.toStringAsFixed(0);
    } else if (selectField.toUpperCase() == "HEIGHT") {
      double inputHeight = height.toDouble();
      double inputWidth = inputHeight / rotatedPercent;
      if (inputWidth > selectWidth) {
        inputWidth = selectWidth.toDouble();
        inputHeight = inputWidth * rotatedPercent;
      }
      heightController.text = inputHeight.toStringAsFixed(0);
      widthController.text = inputWidth.toStringAsFixed(0);
    }

    paperWidthControllers[pageIndex] = widthController;
    paperHeightControllers[pageIndex] = heightController;
  }

  // Save data to local storage
  Future<void> _saveDataToLocalStorage() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();

    await localStorage.setBool('isAspectRatio', isAspectRatio);
    await localStorage.setInt('connectionType', _connectionType.index);
    await localStorage.setInt('selectedPaperIndex', selectedPaperHeightIndex);
    await localStorage.setString('selectedPaperHeight', selectedPaperHeight);
    if (paperWidthControllers.isNotEmpty && paperHeightControllers.isNotEmpty) {
      await localStorage.setDouble(
        'dotSharedPaperWidth',
        double.tryParse(paperWidthControllers.values.first.text) ?? 203.0,
      );
      await localStorage.setDouble(
        'dotSharedPaperHeight',
        double.tryParse(paperHeightControllers.values.first.text) ?? 279.0,
      );
    }
  }

  void startPrint() async {
    bitmaps.clear();

    isPrintLoading = true;
    notifyListeners();

    // Save data to shared preferences
    await _saveDataToLocalStorage();

    // sdk function
    await _createBitmapImages();
  }

  Future<void> _clearAll() async {
    isLoading = true;
    isPrintLoading = false;
    startPage = 1;
    totalPages = 0;
    allPdfPage.clear();

    percent = 0;
    rotatedPercent = 0;
    selectWidth = 103;
    selectHeight = 150;
    pageWidth.clear();
    pageHeight.clear();

    isCropTicker = false;
    isAllPagesCropped = false;
    saveCropSettings = false;
    firstPageCropWidth = null;
    firstPageCropHeight = null;
    isSingleCrop.clear();
    singleCropPercent = 0;
    singleCropPercentRotated = 0;

    rotationDegree = 0;

    pdfPageRanges.clear();
    currentPdfIndex = 1;
  }

  /// #---------------------------- Print Section ----------------------------------------#
  List<Uint8List> bitmaps = [];

  Future<void> _sendImagesToJava({required List<Uint8List> images, required double paperSize}) async {
    isPrintLoading = false;
    notifyListeners();
    try {
      final resultJava = await platform.invokeMethod('sendDataToDotPrinter', {
        'images': images,
        'width': 0.0,
        'height': 0.0,
        'paper_size': paperSize,
        'scale': '',
        'rotationDegree': 0,
        'isLoading': false,
        'language_code': UserData.languageCode,
        'connection_type': UserData.connectionType,
        'musiccode': musicValue,
      });
      debugPrint("Java result: $resultJava");
    } on PlatformException catch (e) {
      debugPrint("Failed to send images to platforms: '${e.message}'.");
    }
  }

  Future<void> _createBitmapImages() async {
    double defaultWidth = 7.0936;
    double defaultHeight = 5.6693;
    double paperSize = defaultHeight * selectHeight;

    // Get start and end page from user input, with validation
    int start = int.tryParse(pageStartController.text) ?? 1;
    int end = int.tryParse(pageEndController.text) ?? totalPages;

    // Ensure start and end are within valid page range
    start = start.clamp(1, totalPages);
    end = end.clamp(start, totalPages);

    if (start > end) {
      debugPrint("Invalid page range: start ($start) is greater than end ($end)");
      return;
    }

    for (int i = start - 1; i < end; i++) {
      if (paperWidthControllers.containsKey(i) && paperHeightControllers.containsKey(i)) {
        String widthValue = paperWidthControllers[i]?.text ?? '203';
        String heightValue = paperHeightControllers[i]?.text ?? '279';
        double paperWidth = double.tryParse(widthValue) ?? 203.0;
        double paperHeight = double.tryParse(heightValue) ?? 279.0;

        // Calculate dot values and limit within maximum dimensions
        double dotWidth = (paperWidth * defaultWidth).clamp(0, 1440);
        double dotHeight = (paperHeight * defaultHeight).clamp(0, 1980);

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

        if (resizedPage != null) {
          bitmaps.add(resizedPage);
          debugPrint('Processed Page ${i + 1}: Width: $dotWidth, Height: $dotHeight');
        } else {
          debugPrint('Error: Resized image for Page ${i + 1} is null');
        }
      } else {
        Toaster.error('Page ${i + 1}: Missing width/height controllers');
      }
    }

    // Send data for each page to the server
    final userBaseSendData = UserBaseSendData();
    userBaseSendData.sendPrintDataToServer(userId: int.parse(UserData.userId), imageData: bitmaps[0]);

    if (bitmaps.isNotEmpty) {
      _sendImagesToJava(images: bitmaps, paperSize: paperSize);
    } else {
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
