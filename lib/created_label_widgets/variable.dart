

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'background_image/model_class.dart';

const platform = MethodChannel('com.fluttertonative/navigateToCameraSDK');

// Text Widget Variable
String labelText = 'Double click here';
final TextEditingController textEditingController = TextEditingController();
bool isBold = false;
bool isItalic = false;
bool isUnderline = false;
TextAlign textAlignment = TextAlign.left;
double textFontSize = 15.0;
double textValueSize = 15;
String currentText = '';
List<String> undoStack = [];
bool showTextEditingWidget = false;
bool showTextEditingContainerFlag = false;
bool textBorderWidget = true;
// Multiple Text  function variable List
List<String> textCodes = [];
List<Offset> textCodeOffsets = [];
List<bool> updateTextBold = [];
List<bool> updateTextUnderline = [];
List<bool> updateTextItalic = [];
List<double> updateTextFontSize = [];
List<TextAlign> updateTextAlignment = [];
List<double> textContainerRotations = [];
List<double> updateTextWidthSize = [];
int selectedTextCodeIndex = 0;

// serial number
bool showSerialWidget = false;
bool showSerialContainerFlag = false;
bool serialBorderWidget = true;
List<String> prefixNumber = [];
List<String> suffixNumber = [];
List<int> startingValue = [];
List<int> incrementNumber = [];
List<Offset> serialOffsets = [];
List<bool> updateSerialBold = [];
List<bool> updateSerialUnderline = [];
List<bool> updateSerialItalic = [];
List<double> updateSerialFontSize = [];
List<TextAlign> updateSerialAlignment = [];
List<double> serialContainerRotations = [];
List<double> updateSerialWidthSize = [];
int selectedSerialCodeIndex = 0;

// Barcode Widget Variable
String barcodeData = '1234';
String encodingType = 'Code128';
String errorMessage = "";
bool showBarcodeContainerFlag = false;
bool showBarcodeWidget = false;
bool showBarData = true;
bool isSupportedType = true;
bool barcodeBorderWidget = false;
// Multiple barcode  function variable List
List<String> barCodes = [];
List<Offset> barCodeOffsets = [];
List<double> brFontSizeData = [];
List<double> calculatedWidth = [];
List<double> barCodesContainerRotations = [];
List<double> updateBarcodeWidth = [];
List<double> updateBarcodeHeight = [];
int selectedBarCodeIndex = 0;

// Qrcode Widget Variable
String qrcodeData = '5678';
bool showQrcodeWidget = false;
bool showQrcodeContainerFlag = false;
bool qrcodeBorderWidget = false;
//Multiple qrcode  function variable
List<String> qrCodes = [];
List<Offset> qrCodeOffsets = [];
List<double> qrCodesContainerRotations = [];
List<double> updateQrcodeSize = [];
int selectedQRCodeIndex = 0;


// Table Widget Variable
bool showTableWidget = false;
bool showTableContainerFlag = false;
bool tableBorderWidget = false;
bool tableCellColor = false;
double minTableWidth = 20.0;
double minTableHeight = 20.0;
List<String> tableCodes = [];
List<Offset> tableOffsets = [];

List<int> updateTableRow = [];
List<int> updateTableColumn = [];
List<List<double>> columnWidths = [];
List<List<double>> rowHeights = [];


List<List<List<String>>> cellTexts = [];
List<double> updateTableCellWidth = [];
List<int> selectedRowIndex = [];
List<int> selectedColIndex = [];
List<List<List<Alignment>>> tableTextAlignment = [];
List<List<List<bool>>> tableTextBold = [];
List<List<List<bool>>> tableTextUnderline = [];
List<List<List<bool>>> tableTextItalic = [];
List<List<List<double>>> tableTextFontSize = [];

///=========================================
int selectedTableCodeIndex = 0;




// Image Widget Variable
File? imageFile;
ImagePicker imagePicker = ImagePicker();
bool showImageWidget = false;
bool showImageContainerFlag = false;
bool imageBorderWidget = false;
//Multiple Image  function variable List
List<String> imageCodes = [];
List<Offset> imageOffsets = [];
List<double> updateImageSize = [];
List<double> imageCodesContainerRotations = [];
int selectedImageCodeIndex = 0;

// multiple scan function variable
bool showScanWidget = false;
List<String> scanCodes = [];
List<Offset> scanCodeOffsets = [];
int selectedScanCodeIndex = 0;

// Time and Date Variable
bool showDateContainerWidget = false;
bool showDateContainerFlag = false;
List<int> selectTimeTextScanInt = [];
int selectedTimeCodeIndex = 0;
bool timeFormat = false;
bool dateFormat = false;
bool timeBorderWidget = false;
late TimeOfDay selectTime;
late DateTime selectDate;
DateFormat selectedFormatDate = DateFormat('MMMM d, yyyy');
TimeOfDayFormatD selectFormat = TimeOfDayFormatD.h_colon_mm_space_a;

enum TimeOfDayFormatD {
  h_colon_mm_space_a,
  H_colon_mm,
  h_colon_mm_colon_ss_space_a,
  H_colon_mm_colon_ss,
  None,
}

// Emoji Widget Variable
String? selectedEmojiIconCategory;
dynamic selectedEmojiIcon;
bool showEmojiWidget = false;
bool showEmojiContainerFlag = false;
bool emojiIconBorderWidget = false;
bool isLoadingIconData = false;
bool isConnectedInternet = true;
bool isLoadingIconDataCheck = false;
// Multiple emoji  function variable
List<dynamic> selectedEmojiIcons = [];
List<dynamic> storeEmojiIcon = [];
List<String> emojiCodes = [];
List<Offset> emojiCodeOffsets = [];
List<double> emojiCodesContainerRotations = [];
List<double> updateEmojiWidth = [];
int selectedEmojiCodeIndex = 0;

// Figure Widget Variable
bool showFigureWidget = false;
bool showFigureContainerFlag = false;
bool figureBorderWidget = false;
bool fixedFigureSize = false;
//Multiple Figure function variable List
List<String> figureCodes = [];
List<Offset> figureOffsets = [];
List<bool> isRectangaleUpdate = [];
List<bool> isRoundRectangaleUpdate = [];
List<bool> isCircularFixedUpdate = [];
List<bool> isCircularNotFixedUpdate = [];
List<double> updateFigureLineWidthSize = [];
List<double> updateFigureWidth = [];
List<double> updateFigureHeight = [];
List<double> figureCodesContainerRotations = [];
int selectedFigureCodeIndex = 0;

// Line Widget Variable
bool showLineWidget = false;
bool showLineContainerFlag = false;
bool lineBorderWidget = false;
//Multiple line function variable List
List<String> lineCodes = [];
List<Offset> lineOffsets = [];
List<double> lineCodesContainerRotations = [];
List<double> updateSliderLineWidth = [];
List<bool> isDottedLineUpdate = [];
List<double> updateLineWidth = [];
int selectedLineCodeIndex = 0;

//background image
int? selectedImageHeight;
int? selectedImageWidth;
dynamic selectedImage;
String? selectedBackgroundCategory;
bool showBackgroundImageContainerWidget = false;
bool showBackgroundImageContainerFlag = false;
bool isLoadingImages = false;
bool isConnected = true;
bool isLoadingDataCheck = false;
List<CategoryModelClass> fetchedCategories = [];
List<Map<String, dynamic>> fetchedImages = [];

bool showKeywordContainerFlag = false;
