import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../smart_dot_printer/model.dart';
import '../../../../smart_dot_printer/s_dot_main.dart';
import '../../view/dashboard/widgets/table_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/global_variable.dart';
import '../../../server_label_model/view/dot_label_model.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../label_dashboard/view/dot_label_dashboard.dart';
import '../../../../../common_function/function/image_compress.dart';
import '../../../../authentication/signing/provider/signing_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import '../../../../../data_layer/local/database/template_database_helper.dart';
import '../../../../../data_layer/local/repository/insert_local_data_class.dart';
import '../../../../../data_layer/local/model/local_widget_container_model.dart';
import '../../../../../data_layer/local/model/local_main_widget_container_model.dart';
import '../../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../../data_layer/server/repository/label_print/created_label_repository.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/view/thermal_label_model.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/view/thermal_label_dashboard.dart';
import 'package:com.grozziie.printer/data_layer/server/model/label_print/widget_model/server_main_container_table.dart';

class DataSaveProvider extends ChangeNotifier {
  DashboardProvider dashBoardProvider = DashboardProvider();
  bool isLoading = false;

  String? inputText;

  /// Show input Dialog
  Future<void> inputFieldDialog({
    required BuildContext context,
    required ui.Image saveBitmapImage,
    required int paperWidth,
    required int paperHeight,
    String? selectItem,
  }) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          alignment: Alignment.bottomCenter,
          insetPadding: const EdgeInsets.all(4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              border: Border.all(color: Colors.black12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: TextField(
                    autofocus: true,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.newline,
                    maxLines: null,
                    decoration: InputDecoration(
                        border: InputBorder.none, hintText: AppLocalizations.of(context)!.writeContainerTextHere),
                    onChanged: (value) {
                      inputText = value;
                    },
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    if (isAdmin) {
                      await serverSaveContainerData(
                        context: context,
                        saveBitmapImage: saveBitmapImage,
                        paperWidth: mainPaperWidth,
                        paperHeight: mainPaperHeight,
                        selectItem: selectItem!,
                        containerName: inputText!,
                      );
                    } else {
                      await localSaveContainerData(
                          context: context,
                          saveBitmapImage: saveBitmapImage,
                          paperWidth: mainPaperWidth,
                          paperHeight: mainPaperHeight,
                          containerName: inputText!);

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
                      } else if (selectPrinter == "SDot") {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const SDotMain()),
                          (Route<dynamic> route) => false,
                        );
                      }
                    }
                  },
                  child: Text(
                    AppLocalizations.of(context)!.confirm,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(color: DColors.primary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// */ ------------------------ Local save function ---------------------------------- \*
  Future<void> localSaveContainerData(
      {required BuildContext context,
      required ui.Image saveBitmapImage,
      required int paperWidth,
      required int paperHeight,
      required String containerName}) async {
    try {
      if (containerName.trim().isEmpty) return;

      bool exists = await TemplateDatabaseHelper.doesContainerNameExist(containerName);

      if (exists) {
        if (!context.mounted) return;
        DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.sameNameAlreadyExists);
        return;
      }

      Uint8List? saveBitmapImageData = await dashBoardProvider.convertImageToData(saveBitmapImage);

      int? mainContainerId = await LocalDataBaseSave.insertMainContainer(
          containerName, paperWidth, paperHeight, saveBitmapImageData, selectPrinter);

      if (mainContainerId <= 0) {
        debugPrint("Error inserting into MainContainerTable");
        return;
      }

      bool success = await LocalDataBaseSave.insertWidgetContainer(mainContainerId);

      if (!success) {
        DSnackBar.errorSnackBar(title: "widget data does not save");
        debugPrint("Error inserting into WidgetContainerTable");
        return;
      }

      if (!context.mounted) return;
      DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.labelSaving}...');

      if (!context.mounted) return;
      context.labelDashboardModelProvider.fetchLoadData();
    } catch (e) {
      debugPrint("Error saving container data: $e");
    }
  }

  /// Update Data
  Future<void> localUpdateContainerData(
      BuildContext context, int existingContainerId, int paperWidth, int paperHeight, ui.Image saveBitmapImage) async {
    Uint8List? saveBitmapImageData = await dashBoardProvider.convertImageToData(saveBitmapImage);
    try {
      if (saveBitmapImageData != null) {
        MainContainerModelClass? existingContainer = await LocalDataBaseSave.getMainContainerById(existingContainerId);

        if (existingContainer != null) {
          MainContainerModelClass containerToUpdate = MainContainerModelClass(
            id: existingContainer.id,
            containerName: existingContainer.containerName,
            containerWidth: paperWidth,
            containerHeight: paperHeight,
            responsiveWidth: selectWidthD,
            responsiveHeight: selectHeightD,
            containerImageBitmapData: saveBitmapImageData,
            printerType: existingContainer.printerType,
          );
          await LocalDataBaseSave.updateMainContainer(containerToUpdate);
        } else {
          debugPrint("Error: Main container with ID $existingContainerId not found");
        }
      }
      List<WidgetContainerModelClass> widgetsToUpdate =
          await LocalDataBaseSave.retrieveAllWidgetContainers(existingContainerId);

      for (var widget in widgetsToUpdate) {
        await LocalDataBaseSave.deleteWidgetContainer(widget.id ?? 0);
        debugPrint(' Previous Data Delete successfully: ${widget.id ?? 0}');
      }

      bool success = await LocalDataBaseSave.insertWidgetContainer(existingContainerId);

      if (!context.mounted) return;
      success
          ? DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.labelUpdating}...')
          : DSnackBar.errorSnackBar(title: 'Error updating data!');
      context.labelDashboardModelProvider.fetchLoadData();
      notifyListeners();
    } catch (e) {
      debugPrint("Error updating container data: $e");
      DSnackBar.errorSnackBar(title: "Error updating container data: $e");
    }
  }

  /// */ ------------------------ Server save function ---------------------------------- \*
  List<String> serverSaveCategoriesList = [
    'General',
    'Retail',
    'Home',
    "Office",
    "Communication",
  ];

  Future<String> showPickerServerCategories(BuildContext context) async {
    Completer<String> completer = Completer<String>();
    String selectedItem = serverSaveCategoriesList.first;

    PrimaryBottomSheet.showBottomSheet(
      context: context,
      height: 244.h,
      isDismissible: false,
      widget: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    completer.complete(selectedItem);
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close, size: 24, color: Colors.black),
                ),
                Text(
                  AppLocalizations.of(context)!.selectCategories,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                InkWell(
                  onTap: () {
                    completer.complete(selectedItem);
                    Navigator.pop(context);
                  },
                  child: Icon(Icons.done, size: 24, color: Colors.black),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200.h,
            child: CupertinoPicker(
              itemExtent: 50,
              onSelectedItemChanged: (int index) {
                selectedItem = serverSaveCategoriesList[index];
              },
              children: serverSaveCategoriesList.map((String item) {
                return Center(
                  child: Text(item, style: Theme.of(context).textTheme.bodyLarge),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );

    return completer.future;
  }

  Future<void> serverSaveContainerData({
    required BuildContext context,
    required ui.Image saveBitmapImage,
    required int paperWidth,
    required int paperHeight,
    required String selectItem,
    required String containerName,
  }) async {
    try {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.serverLabelSaving);

      if (selectItem.isEmpty) {
        DSnackBar.informationSnackBar(title: "Please select item");
        return;
      }

      if (containerName.isEmpty) {
        DSnackBar.informationSnackBar(title: "Please select containerName");
        return;
      }

      Uint8List? saveBitmapImageData = await dashBoardProvider.convertImageToData(saveBitmapImage);

      Uint8List? compressedBitmapData = await compressBitmapData(saveBitmapImageData);
      if (compressedBitmapData != null) {
        debugPrint('Bitmap Data Length: ${compressedBitmapData.lengthInBytes}');
      } else {
        debugPrint('Bitmap data is null');
      }

      int? mainContainerId = await CreatedLabelRepository().serverInsertMainContainer(
        containerName: containerName,
        containerWidth: paperWidth,
        containerHeight: paperHeight,
        saveBitmapImageData: compressedBitmapData!,
        subCategories: selectItem,
        printerType: selectPrinter,
      );

      if (!context.mounted) return;
      if (mainContainerId == null || mainContainerId <= 0) {
        debugPrint("Error Server creating main container!");
        Navigator.pop(context);
        Navigator.pop(context);
        return;
      }

      bool success = await CreatedLabelRepository().serverInsertWidgetContainer(mainContainerId);

      if (!context.mounted) return;
      if (!success) {
        debugPrint("Error inserting into WidgetContainerTable");
        Navigator.pop(context);
        Navigator.pop(context);
        return;
      }

      if (!context.mounted) return;
      Navigator.pop(context);
      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.serverLabelSaving}!");
      await context.dashBoardProvider.cleanAllList();

      if (!context.mounted) return;
      if (selectPrinter == "Thermal") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ThermalLabelModelScreen()),
          (Route<dynamic> route) => route.isFirst,
        );
      } else if (selectPrinter == "Dot") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DotLabelModelScreen()),
          (Route<dynamic> route) => route.isFirst,
        );
      } else if (selectPrinter == "SDot") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AllModel()),
          (Route<dynamic> route) => route.isFirst,
        );
      }
    } catch (e) {
      Navigator.pop(context);
      debugPrint("Error saving container data: $e");
    }
  }

  Future<void> serverUpdateContainerData(
      {required BuildContext context,
      required int existingContainerId,
      required int paperWidth,
      required int paperHeight,
      required ui.Image saveBitmapImage}) async {
    try {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.serverLabelUpdating);

      Uint8List? saveBitmapImageData = await dashBoardProvider.convertImageToData(saveBitmapImage);

      Uint8List? compressedBitmapData = await compressBitmapData(saveBitmapImageData);
      if (compressedBitmapData != null) {
        debugPrint('Bitmap Data Length: ${compressedBitmapData.lengthInBytes}');
      } else {
        debugPrint('Bitmap data is null');
      }

      List<ServerMainContainerTableModel>? existingContainers =
          await CreatedLabelRepository().getMainContainerById(existingContainerId);

      if (!context.mounted) return;
      if (existingContainers!.isEmpty) {
        Navigator.pop(context);
        Navigator.pop(context);
        throw Exception("Main container with ID $existingContainerId not found");
      }

      ServerMainContainerTableModel? existingContainer = existingContainers.first;

      ServerMainContainerTableModel containerToUpdate = ServerMainContainerTableModel(
          id: existingContainer.id?.toInt(),
          containerName: existingContainer.containerName,
          containerWidth: paperWidth,
          containerHeight: paperHeight,
          responsiveWidth: selectWidthD,
          responsiveHeight: selectHeightD,
          containerImageBitmapData: compressedBitmapData,
          subCategories: existingContainer.subCategories,
          printerType: existingContainer.printerType);

      await CreatedLabelRepository().serverUpdateMainContainer(containerToUpdate);

      await CreatedLabelRepository().serverDeleteWidgetContainerItem(existingContainerId);

      bool success = await CreatedLabelRepository().serverInsertWidgetContainer(existingContainerId);

      if (!context.mounted) return;
      if (!success) {
        Navigator.pop(context);
        Navigator.pop(context);
        throw Exception("Error updating data");
      }

      Navigator.pop(context);
      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)!.serverLabelUpdating}!");
      await context.dashBoardProvider.cleanAllList();

      if (!context.mounted) return;
      if (selectPrinter == "Thermal") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ThermalLabelModelScreen()),
          (Route<dynamic> route) => route.isFirst,
        );
      } else if (selectPrinter == "Dot") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DotLabelModelScreen()),
          (Route<dynamic> route) => route.isFirst,
        );
      } else if (selectPrinter == "SDot") {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AllModel()),
          (Route<dynamic> route) => route.isFirst,
        );
      }
    } catch (e) {
      Navigator.pop(context);
      debugPrint("Error updating Server container data: $e");
    }
  }

  /// */ ------------------------ get data Server and local function ---------------------------------- \*

  TextAlign _stringToTextAlign(String alignment) {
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

  Future<List<List<GridCell>>> convertCellsWithRatio(
      {required List<List<dynamic>> rawCells, required double ratioWidth}) async {
    List<List<GridCell>> adjustedCells = [];

    for (var row in rawCells) {
      List<GridCell> adjustedRow = [];

      for (var jsonCell in row) {
        try {
          GridCell cell = GridCell.fromJson(jsonCell);

          adjustedRow.add(
            cell.copyWith(fontSize: cell.fontSize * ratioWidth),
          );
        } catch (e) {
          debugPrint("❌ Error decoding GridCell: $e");
          adjustedRow.add(GridCell.defaultCell());
        }
      }

      adjustedCells.add(adjustedRow);
    }

    return adjustedCells;
  }

  Future<void> retrieveAllWidgetContainers(
      BuildContext context, int mainContainerId, double serverGetWidth, double serverGetHeight) async {
    try {
      isLoading = true;

      List<dynamic> widgetContainers = [];

      if (selectPlatform == "Local") {
        widgetContainers = await LocalDataBaseSave.retrieveAllWidgetContainers(mainContainerId);
      } else {
        widgetContainers = await CreatedLabelRepository().getWidgetContainers(mainContainerId) ?? [];
      }

      if (widgetContainers.isEmpty) {
        debugPrint("No widget found");
        isLoading = false;
        notifyListeners();
        return;
      }

      final double ratioWidth = selectWidthD / serverGetWidth;
      final double ratioHeight = selectHeightD / serverGetHeight;

      final parsedWidgets = await parseWidgetDataInIsolate({
        'widgetContainers': widgetContainers.map((e) => e.toMap()).toList(),
        'serverGetWidth': serverGetWidth,
        'serverGetHeight': serverGetHeight,
        'selectWidthD': selectWidthD,
        'selectHeightD': selectHeightD,
      });

      for (var widget in parsedWidgets) {
        final rawTablesRowHeights = widget.extra['tablesRowHeights'];
        final rawTablesColumnWidths = widget.extra['tablesColumnWidths'];

        final getTablesRowHeights = (rawTablesRowHeights != null)
            ? (jsonDecode(rawTablesRowHeights) as List)
                .map<List<double>>((innerList) =>
                    (innerList as List).map<double>((value) => (value as num).toDouble() * ratioHeight).toList())
                .toList()
            : [];

        final getTablesColumnWidths = (rawTablesColumnWidths != null)
            ? (jsonDecode(rawTablesColumnWidths) as List)
                .map<List<double>>((innerList) =>
                    (innerList as List).map<double>((value) => (value as num).toDouble() * ratioWidth).toList())
                .toList()
            : [];

        switch (widget.widgetType) {
          case 'Text':
            showTextEditingWidget = true;
            textCodes.add(widget.content);
            textCodeOffsets.add(widget.offset);
            selectedTextIndex = textCodes.length - 1;
            textControllers.add(TextEditingController());
            updateTextBold.add(widget.extra['isBold'] == 1);
            updateTextItalic.add(widget.extra['isItalic'] == 1);
            updateTextUnderline.add(widget.extra['isUnderline'] == 1);
            updateTextAlignment.add(_stringToTextAlign(widget.extra['textAlignment']));
            textSelectedFontFamily.add(widget.extra['fontFamily'] ?? "chinese_msyh");
            updateTextFontSize.add(widget.fontSize);
            textContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            updateTextWidthSize.add(widget.width);
            updateTextHeightSize.add(widget.height);
            checkTextIdentifyWidget.add(widget.extra['checkTextIdentifyWidget']);
            prefixNumber.add(widget.extra['prefix'] ?? "");
            suffixNumber.add(widget.extra['suffix'] ?? "");
            incrementNumber.add(1);
            endPageNumber.add(5);
            prefixController.add(TextEditingController());
            suffixController.add(TextEditingController());
            incrementController.add(TextEditingController());
            endPageController.add(TextEditingController());
            isTextLock.add(false);
            break;

          case 'Barcode':
            showBarcodeWidget = true;
            barCodes.add(widget.content);
            barCodeOffsets.add(widget.offset);
            selectedBarCodeIndex = barCodes.length - 1;
            updateBarcodeWidth.add(widget.width);
            updateBarcodeHeight.add(widget.height);
            barCodesContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            drawText.add(widget.extra['isRectangle'] == 1);
            barTextFontSize.add(widget.fontSize);
            barEncodingType.add(widget.extra['barEncodingType'] ?? 'code128');
            selectBarcodeTypeIndex.add(0);
            barTextBold.add(widget.extra['isBold'] == 1);
            barTextItalic.add(widget.extra['isItalic'] == 1);
            barTextUnderline.add(widget.extra['isUnderline'] == 1);
            barcodeControllers.add(TextEditingController());
            isBarcodeLock.add(false);
            break;

          case 'Qrcode':
            showQrcodeWidget = true;
            qrCodes.add(widget.content);
            qrCodeOffsets.add(widget.offset);
            selectedQRCodeIndex = qrCodes.length - 1;
            updateQrcodeSize.add(widget.width);
            qrcodeControllers.add(TextEditingController());
            isQrcodeLock.add(false);
            break;

          case 'Table':
            showTableWidget = true;
            tableCodes.add(widget.content);
            tableOffsets.add(widget.offset);
            tableContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            final int safeRowCount = (widget.extra['rowCount'] is int) ? widget.extra['rowCount'] : 0;
            final int safeColumnCount = (widget.extra['columnCount'] is int) ? widget.extra['columnCount'] : 0;
            rowCount.add(safeRowCount);
            columnCount.add(safeColumnCount);
            try {
              final rawJson = widget.extra['tablesCells'];
              if (rawJson != null && rawJson is String && rawJson.isNotEmpty) {
                final rawCellsDecoded = jsonDecode(rawJson);
                if (rawCellsDecoded is List && rawCellsDecoded.isNotEmpty) {
                  final rawCells = rawCellsDecoded.map((row) => (row as List).map((cell) => cell).toList()).toList();

                  final adjustedCells = await convertCellsWithRatio(rawCells: rawCells, ratioWidth: ratioWidth);

                  // Fallback check if decoding gives invalid data
                  if (adjustedCells.isNotEmpty && adjustedCells.first.isNotEmpty) {
                    tablesCells.addAll(adjustedCells);
                  } else {
                    tablesCells.add([]);
                    debugPrint("⚠️ adjustedCells is empty or invalid structure");
                  }
                } else {
                  tablesCells.add([]);
                  debugPrint("⚠️ rawCellsDecoded is empty or not a list");
                }
              } else {
                tablesCells.add([]);
                debugPrint("⚠️ tablesCells string is null/empty or not a string");
              }
            } catch (e, s) {
              debugPrint("❌ Error parsing tablesCells: $e\n$s");
              tablesCells.add([]);
            }
            tablesRowHeights.add((getTablesRowHeights.isNotEmpty ? getTablesRowHeights.first : [50.0, 50.0, 50.0]));
            tablesColumnWidths
                .add((getTablesColumnWidths.isNotEmpty ? getTablesColumnWidths.first : [100.0, 100.0, 100.0]));
            tableLineWidth.add(widget.extra['widgetLineWidth'] ?? 2.0);
            tablesSelectedCells.add([]);
            textController.add(TextEditingController());
            tableBorderStyle.add(widget.extra['isRoundRectangle'] == 1);
            isTableLock.add(false);
            break;

          case 'Image':
            showImageWidget = true;
            imageCodes.add(widget.extra['selectedEmojiIcons']);
            imageOffsets.add(widget.offset);
            updateImageSize.add(widget.width);
            imageCodesContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            isImageLock.add(false);
            break;

          case 'Emoji':
            showEmojiWidget = true;
            emojiCodes.add(widget.content);
            emojiCodeOffsets.add(widget.offset);
            selectedEmojis.add(widget.extra['selectedEmojiIcons']);
            emojiCodesContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            updatedEmojiWidth.add(widget.width);
            isEmojiLock.add(false);
            break;

          case 'Shape':
            showShapeWidget = true;
            shapeCodes.add(widget.content);
            shapeOffsets.add(widget.offset);
            shapeTypes.add(widget.extra['shapeType'] ?? "Square");
            isSquareUpdate.add(widget.extra['isRectangle'] == 1);
            isRoundSquareUpdate.add(widget.extra['isRoundRectangle'] == 1);
            isCircularUpdate.add(widget.extra['isCircularFixed'] == 1);
            isOvalCircularUpdate.add(widget.extra['isCircularNotFixed'] == 1);
            isFixedFigureSize.add(widget.extra['isFixedFigureSize'] == 1);
            updateShapeLineWidthSize.add(widget.extra['widgetLineWidth'] ?? 1.0);
            updateShapeWidth.add(widget.width);
            updateShapeHeight.add(widget.height);
            trueShapeWidth.add(widget.extra['trueShapeWidth'] ?? widget.width);
            trueShapeHeight.add(widget.extra['trueShapeHeight'] ?? widget.height);
            shapeCodesContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            isShapeLock.add(false);
            break;

          case 'Line':
            showLineWidget = true;
            lineCodes.add(widget.content);
            lineOffsets.add(widget.offset);
            isDottedLineUpdate.add(widget.extra['isRoundRectangle'] == 1);
            updateSliderLineWidth.add(widget.fontSize);
            lineCodesContainerRotations.add(widget.extra['rotation'] ?? 0.0);
            updateLineWidth.add(widget.width);
            isLineLock.add(false);
            break;

          case 'Background Image':
            if (widget.extra['selectedEmojiIcons'] != null) {
              showBackgroundImageWidget = true;
              selectedImage = widget.extra['selectedEmojiIcons'];
            }
            break;

          case 'Local Background Image':
            if (widget.extra['selectedEmojiIcons'] != null) {
              showLocalBackgroundImageWidget = true;
              localBackgroundImage = widget.extra['selectedEmojiIcons'];
            }
            break;
        }
      }

      isLoading = false;
      notifyListeners();
    } catch (e, st) {
      isLoading = false;
      notifyListeners();
      debugPrint("Error getting data: $e\n$st");
    }
  }
}

/// get server data using Isolate
class ParsedWidgetData {
  final String widgetType;
  final dynamic content;
  final Offset offset;
  final double width;
  final double height;
  final double fontSize;
  final Map<String, dynamic> extra;

  ParsedWidgetData({
    required this.widgetType,
    required this.content,
    required this.offset,
    required this.width,
    required this.height,
    required this.fontSize,
    required this.extra,
  });

  factory ParsedWidgetData.fromMap(Map<String, dynamic> map) {
    return ParsedWidgetData(
      widgetType: map['widgetType'],
      content: map['content'],
      offset: Offset(map['offsetX'], map['offsetY']),
      width: map['width'],
      height: map['height'],
      fontSize: map['fontSize'],
      extra: Map<String, dynamic>.from(map['extra']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'widgetType': widgetType,
      'content': content,
      'offsetX': offset.dx,
      'offsetY': offset.dy,
      'width': width,
      'height': height,
      'fontSize': fontSize,
      'extra': extra,
    };
  }
}

void _parseWidgetDataIsolate(Map<String, dynamic> message) {
  final SendPort sendPort = message['sendPort'];
  final Map<String, dynamic> params = message['params'];

  final List<dynamic> widgetContainers = params['widgetContainers'] ?? [];
  final double serverGetWidth = (params['serverGetWidth'] as num?)?.toDouble() ?? 1.0;
  final double serverGetHeight = (params['serverGetHeight'] as num?)?.toDouble() ?? 1.0;
  final double selectWidthD = (params['selectWidthD'] as num?)?.toDouble() ?? 1.0;
  final double selectHeightD = (params['selectHeightD'] as num?)?.toDouble() ?? 1.0;

  final double ratioWidth = selectWidthD / serverGetWidth;
  final double ratioHeight = selectHeightD / serverGetHeight;

  List<Map<String, dynamic>> parsedList = [];

  for (var raw in widgetContainers) {
    final data = raw as Map<String, dynamic>;

    final double dx = ratioWidth * ((data['offsetDx'] as num?)?.toDouble() ?? 0);
    final double dy = ratioHeight * ((data['offsetDy'] as num?)?.toDouble() ?? 0);
    final double width = ratioWidth * ((data['width'] as num?)?.toDouble() ?? 0);
    final double height = ratioHeight * ((data['height'] as num?)?.toDouble() ?? 30);
    final double fontSize = ratioWidth * ((data['fontSize'] as num?)?.toDouble() ?? 14);

    final double trueShapeWidth = ratioWidth * ((data['trueShapeWidth'] as num?)?.toDouble() ?? width);
    final double trueShapeHeight = ratioHeight * ((data['trueShapeHeight'] as num?)?.toDouble() ?? height);
    //final double widgetLineWidth = ratioWidth * ((data['widgetLineWidth'] as num?)?.toDouble() ?? 1.0);

    parsedList.add({
      'widgetType': data['widgetType'] ?? '',
      'content': data['contentData'],
      'offsetX': dx,
      'offsetY': dy,
      'width': width,
      'height': height,
      'fontSize': fontSize,
      'extra': {
        'rotation': (data['rotation'] as num?)?.toDouble() ?? 0,
        'fontFamily': data['fontFamily'] ?? '',
        'textAlignment': data['textAlignment'] ?? 'TextAlign.left',
        'isBold': data['isBold'] ?? false,
        'isItalic': data['isItalic'] ?? false,
        'isUnderline': data['isUnderline'] ?? false,
        'shapeType': data['shapeType'],
        'isRectangle': data['isRectangale'] ?? false,
        'isRoundRectangle': data['isRoundRectangale'] ?? false,
        'isCircularFixed': data['isCircularFixed'] ?? false,
        'isCircularNotFixed': data['isCircularNotFixed'] ?? false,
        'isFixedFigureSize': data['isFixedFigureSize'] ?? false,
        'widgetLineWidth': (data['widgetLineWidth'] as num?)?.toDouble(),
        'trueShapeWidth': trueShapeWidth,
        'trueShapeHeight': trueShapeHeight,
        'selectedEmojiIcons': data['selectedEmojiIcons'],
        'checkTextIdentifyWidget': data['checkTextIdentifyWidget'],
        'prefix': data['prefix'],
        'suffix': data['suffix'],
        'rowCount': data['rowCount'],
        'columnCount': data['columnCount'],
        'tablesCells': data['tablesCells'],
        'tablesRowHeights': data['tablesRowHeights'],
        'tablesColumnWidths': data['tablesColumnWidths'],
      },
    });
  }

  sendPort.send(parsedList);
}

Future<List<ParsedWidgetData>> parseWidgetDataInIsolate(Map<String, dynamic> params) async {
  final ReceivePort receivePort = ReceivePort();

  await Isolate.spawn(
    _parseWidgetDataIsolate,
    {
      'sendPort': receivePort.sendPort,
      'params': params,
    },
  );

  final List<Map<String, dynamic>> parsedList = await receivePort.first;

  return parsedList.map((e) => ParsedWidgetData.fromMap(e)).toList();
}
