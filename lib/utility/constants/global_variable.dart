import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../features/label_print/created_label/view/dashboard/widgets/table_widget.dart';

//  Global Method channel
const nativePlatform = MethodChannel("com.fluttertonative/navigateToCameraSDK");

/// lock section
bool isMultiSelectEnabled = false;
List<int> selectedWidgetIndices = [];

/// Main container variable
int mainContainerId = 0;
int mainPaperWidth = 0;
int mainPaperHeight = 0;
String selectPlatform = "";
String selectPrinter = "";
String printCategory = "";
/*double getResponsiveHeight = 0;
double getResponsiveWidth = 0;*/
//String selectedFontFamily = "";

/// Text  function variable
List<String> textCodes = [];
List<Offset> textCodeOffsets = [];
List<FocusNode> textFocusNodes = [];
List<TextEditingController> textControllers = [];
List<double> textContainerRotations = [];
List<bool> updateTextBold = [];
List<bool> updateTextItalic = [];
List<bool> updateTextUnderline = [];
List<TextAlign> updateTextAlignment = [];
List<double> updateTextFontSize = [];
List<double> updateTextWidthSize = [];

List<double> updateTextHeightSize = [];

List<String> textSelectedFontFamily = [];

bool textBorder = false;
bool showTextEditingWidget = false;
bool showTextEditingContainerFlag = false;
int selectedTextIndex = 0;

/// Barcode function variable
List<String> barCodes = [];
List<Offset> barCodeOffsets = [];
List<FocusNode> brFocusNodes = [];
List<double> barCodesContainerRotations = [];
List<double> updateBarcodeWidth = [];
List<double> updateBarcodeHeight = [];
List<String> barEncodingType = [];
List<int> selectBarcodeTypeIndex = [];
List<bool> barTextBold = [];
List<bool> barTextItalic = [];
List<bool> barTextUnderline = [];
List<double> barTextFontSize = [];
List<TextEditingController> barcodeControllers = [];
bool showBarcodeWidget = false;
bool showBarcodeContainerFlag = false;
bool barcodeBorder = false;
int selectedBarCodeIndex = 0;

/// Qrcode function variable
List<String> qrCodes = [];
List<Offset> qrCodeOffsets = [];
List<FocusNode> qrFocusNodes = [];
List<TextEditingController> qrcodeControllers = [];
List<double> updateQrcodeSize = [];
bool showQrcodeWidget = false;
bool showQrcodeContainerFlag = false;
bool qrcodeBorder = false;
int selectedQRCodeIndex = 0;

/// Table function variable
String inputText = '';
List<String> tableCodes = [];
List<Offset> tableOffsets = [];
List<int> rowCount = [];
List<int> columnCount = [];
List<double> tableLineWidth = [];
List<List<GridCell>> tablesCells = [];
List<FocusNode> tableTextFocusNodes = [];
List<List<double>> tablesRowHeights = [];
List<List<double>> tablesColumnWidths = [];
List<List<GridCell>> tablesSelectedCells = [];
List<TextEditingController> textController = [];
List<bool> tableBorderStyle = [];
bool tableBorder = false;
bool showTableWidget = false;
bool showTableContainerFlag = false;
int selectedColIndex = 0;
int selectedRowIndex = 0;
int selectedTableIndex = 0;

/// Image  function variable
List<Uint8List> imageCodes = [];
List<Offset> imageOffsets = [];
List<double> updateImageSize = [];
List<double> imageCodesContainerRotations = [];
bool showImageWidget = false;
bool showImageContainerFlag = false;
bool imageBorder = false;
int selectedImageIndex = 0;

/// Time and Date Variable
List<String> checkTextIdentifyWidget = [];
bool showDateContainerFlag = false;

/// Emoji function Variable
List<String> emojiCodes = [];
List<Offset> emojiCodeOffsets = [];
List<double> updatedEmojiWidth = [];
List<Uint8List> selectedEmojis = [];
List<double> emojiCodesContainerRotations = [];
bool emojiBorder = false;
bool showEmojiWidget = false;
bool showEmojiContainerFlag = false;
String? selectedEmojiCategory;
int selectedEmojiIndex = 0;

/// bar and text serial number
List<String> prefixNumber = [];
List<String> suffixNumber = [];
List<int> incrementNumber = [];
List<int> endPageNumber = [];
final List<TextEditingController> prefixController = [];
final List<TextEditingController> suffixController = [];
final List<TextEditingController> incrementController = [];
final List<TextEditingController> endPageController = [];
bool showSerialContainerFlag = false;

/// Shape function variable
List<String> shapeCodes = [];
List<Offset> shapeOffsets = [];
List<String> shapeTypes = [];
List<bool> isSquareUpdate = [];
List<bool> isRoundSquareUpdate = [];
List<bool> isCircularUpdate = [];
List<bool> isOvalCircularUpdate = [];
List<double> updateShapeLineWidthSize = [];
List<double> updateShapeWidth = [];
List<double> updateShapeHeight = [];
List<double> trueShapeWidth = [];
List<double> trueShapeHeight = [];
List<double> shapeCodesContainerRotations = [];
List<bool> isFixedFigureSize = [];
bool shapeBorder = false;
bool fixedShapeSize = false;
bool showShapeWidget = false;
bool showShapeContainerFlag = false;
int selectedShapeIndex = 0;

/// Line Widget Variable
List<String> lineCodes = [];
List<Offset> lineOffsets = [];
List<double> lineCodesContainerRotations = [];
List<double> updateSliderLineWidth = [];
List<bool> isDottedLineUpdate = [];
List<double> updateLineWidth = [];
bool showLineWidget = false;
bool showLineContainerFlag = false;
bool lineBorder = false;
int selectedLineCodeIndex = 0;

/// Background image
Uint8List? selectedImage;
bool showBackgroundImageWidget = false;
bool showBackgroundImageContainerFlag = false;

/// data base use for attendance print section
List<List<List<String>>> cellTexts = [];
List<double> updateTableCellWidth = [];
List<int> selectedRowIndexList = [];
List<int> selectedColIndexList = [];
List<List<double>> columnWidths = [];
List<List<double>> rowHeights = [];
List<List<List<Alignment>>> tableTextAlignment = [];
List<List<List<bool>>> tableTextBold = [];
List<List<List<bool>>> tableTextUnderline = [];
List<List<List<bool>>> tableTextItalic = [];
List<List<List<double>>> tableTextFontSize = [];

/// local model variable
Uint8List? localBackgroundImage;
bool isLocalBackgroundImageTiger = false;
bool isServerBackgroundImageTiger = false;
bool showLocalBackgroundImageWidget = false;
bool showLocalBackgroundImageContainerFlag = false;

/// Dot level print
double dotSelectPaperSize = 279;
Future<double> getDotSelectPaperSize(int containerHeight) async {
  if (containerHeight >= 140 && containerHeight <= 279) {
    return 279.4;
  } else if (containerHeight >= 102 && containerHeight < 140) {
    return 139.7;
  } else if (containerHeight >= 94 && containerHeight < 102) {
    return 101.6;
  } else if (containerHeight >= 1 && containerHeight <= 93) {
    return 93.1;
  } else {
    throw Exception("Invalid container height: $containerHeight");
  }
}

Future<int> getConnectionType(String type) async {
  if (type == "Bluetooth") {
    return 0;
  } else if (type == "Wifi") {
    return 1;
  }
  return 0;
}
