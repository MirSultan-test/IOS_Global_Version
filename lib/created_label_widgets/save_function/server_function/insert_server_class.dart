import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/model_class/local_widget_container_model.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/server_function/server_api_integration.dart';
import '../../variable.dart';
import '../model_class/local_main_widget_container_model.dart';

class ServerSaveFunction {

  static final ServerApiIntegration api = ServerApiIntegration();

  Future<int?> insertMainContainer(String containerName, int containerWidth, int containerHeight,
      Uint8List saveBitmapImageData, String subCategories, String printerType) async {
    try {
      MainContainerModelClass container = MainContainerModelClass(
        containerName: containerName,
        containerWidth: containerWidth,
        containerHeight: containerHeight,
        containerImageBitmapData: saveBitmapImageData,
        subCategories: subCategories,
        printerType: printerType,
      );
      final response = await api.postMainContainer(container);
      if (response.statusCode == 200) {
        final serverId = jsonDecode(response.body)['insertId'];
        return serverId;
      } else {
        debugPrint('Error saving to server: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint("Error inserting main container data: $e");
      return null;
    }
  }

  // Widget container post request save function
  static Future<bool> insertWidgetContainer(int mainContainerId) async {
    List<WidgetContainerModelClass> widgetModelList = [];
    try {
      widgetModelList.clear();
      if (showTextEditingWidget || showDateContainerWidget || showSerialWidget) {
        for (int i = 0; i < textCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: 'Text',
            contentData: textCodes[i],
            offsetDx: textCodeOffsets[i].dx,
            offsetDy: textCodeOffsets[i].dy,
            isBold: updateTextBold[i],
            isUnderline: updateTextUnderline[i],
            isItalic: updateTextItalic[i],
            fontSize: updateTextFontSize[i],
            alignment: updateTextAlignment[i].toString(),
            rotation: textContainerRotations[i],
            widthSize: updateTextWidthSize[i],
            prefix: prefixNumber[i],
            suffix: suffixNumber[i],
            selectTimeTextScanInt: selectTimeTextScanInt[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showBarcodeWidget) {
        for (var i = 0; i < barCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: 'Barcode',
            contentData: barCodes[i],
            offsetDx: barCodeOffsets[i].dx,
            offsetDy: barCodeOffsets[i].dy,
            rotation: barCodesContainerRotations[i],
            height: updateBarcodeHeight[i],
            widthSize: updateBarcodeWidth[i],
            fontSize: calculatedWidth[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showQrcodeWidget) {
        for (var i = 0; i < qrCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: 'Qrcode',
            contentData: qrCodes[i],
            offsetDx: qrCodeOffsets[i].dx,
            offsetDy: qrCodeOffsets[i].dy,
            rotation: qrCodesContainerRotations[i],
            widthSize: updateQrcodeSize[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showTableWidget) {
        for (var i = 0; i < tableCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: 'Table',
            contentData: tableCodes[i],
            offsetDx: tableOffsets[i].dx,
            offsetDy: tableOffsets[i].dy,
            rowCount: updateTableRow[i],
            columnCount: updateTableColumn[i],
            columnWidths: columnWidths[i],
            rowHeights: rowHeights[i],
            widthSize: updateTableCellWidth[i], //Model class widthSize variable use for updateTableCellWidth
            selectTimeTextScanInt:
                selectedRowIndex[i], //Model class selectTimeTextScanInt variable use for selectedRowIndex
            height: selectedColIndex[i].toDouble(), //Model class height variable use for selectedColIndex
            cellTexts: cellTexts[i],
            tableTextAlignment: tableTextAlignment[i],
            tableTextBold: tableTextBold[i],
            tableTextUnderline: tableTextUnderline[i],
            tableTextItalic: tableTextItalic[i],
            tableTextFontSize: tableTextFontSize[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showImageWidget) {
        for (var i = 0; i < imageCodes.length; i++) {
          if (imageCodes[i] != 'demoImage') {
            WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
              mainContainerId: mainContainerId,
              type: 'Image',
              contentData: imageCodes[i],
              offsetDx: imageOffsets[i].dx,
              offsetDy: imageOffsets[i].dy,
              rotation: imageCodesContainerRotations[i],
              widthSize: updateImageSize[i],
            );
            widgetModelList.add(widgetContainerModel);
          }
        }
      }

      if (showEmojiWidget) {
        for (var i = 0; i < emojiCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: 'Emoji',
            contentData: emojiCodes[i],
            offsetDx: emojiCodeOffsets[i].dx,
            offsetDy: emojiCodeOffsets[i].dy,
            rotation: emojiCodesContainerRotations[i],
            widthSize: updateEmojiWidth[i],
            selectedEmojiIcons: selectedEmojiIcons[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showFigureWidget) {
        for (var i = 0; i < figureCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
              mainContainerId: mainContainerId,
              type: 'Figure',
              contentData: figureCodes[i],
              offsetDx: figureOffsets[i].dx,
              offsetDy: figureOffsets[i].dy,
              isRectangale: isRectangaleUpdate[i],
              isRoundRectangale: isRoundRectangaleUpdate[i],
              isCircularFixed: isCircularFixedUpdate[i],
              isCircularNotFixed: isCircularNotFixedUpdate[i],
              sliderLineWidth: updateFigureLineWidthSize[i],
              widthSize: updateFigureWidth[i],
              height: updateFigureHeight[i],
              rotation: figureCodesContainerRotations[i]);
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showLineWidget) {
        for (var i = 0; i < lineCodes.length; i++) {
          WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
            mainContainerId: mainContainerId,
            type: "Line",
            contentData: lineCodes[i],
            offsetDx: lineOffsets[i].dx,
            offsetDy: lineOffsets[i].dy,
            widthSize: updateLineWidth[i],
            rotation: lineCodesContainerRotations[i],
            isDottedLine: isDottedLineUpdate[i],
            sliderLineWidth: updateSliderLineWidth[i],
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showBackgroundImageContainerWidget) {
        WidgetContainerModelClass widgetContainerModel = WidgetContainerModelClass(
          mainContainerId: mainContainerId,
          type: "Background Image",
          contentData: selectedImage,
          offsetDx: 0,
          offsetDy: 0,
          widthSize: 0,
        );
        widgetModelList.add(widgetContainerModel);
      }

      for (final widgetContainer in widgetModelList) {
        final widgetResponse = await api.postWidgetContainer(widgetContainer);
        if (widgetResponse.statusCode != 200) {

        }
      }
      return true;
    } catch (e) {
      debugPrint("Error inserting data: $e");
      return false;
    }
  }
}


/*
debugPrint('Error saving widget container to server: ${widgetResponse.body}');
print('Widget Type: ${widgetContainer.type}');
print('updateTableRow[i]: ${widgetContainer.rowCount}');
print('updateTableColumn[i]: ${widgetContainer.columnCount}');
print('columnWidths[i][j]: ${widgetContainer.columnWidths}');
print('rowHeights[i][j]: ${widgetContainer.rowHeights}');
print('updateTableCellWidth[i]: ${widgetContainer.widthSize}');
print('selectedRowIndex[i]: ${widgetContainer.selectTimeTextScanInt}');
print('selectedColIndex[i]: ${widgetContainer.height}');
print('cellTexts[i][j][k]: ${widgetContainer.cellTexts}');
print('tableTextBold[i][j][k]: ${widgetContainer.tableTextBold}');
print('tableTextUnderline[i][j][k]: ${widgetContainer.tableTextUnderline}');
print('tableTextItalic[i][j][k]: ${widgetContainer.tableTextItalic}');
print('tableTextFontSize[i][j][k]: ${widgetContainer.tableTextFontSize}');
print('tableTextAlignment[i][j][k]: ${widgetContainer.tableTextAlignment}');



print('Content data: ${tableCodes[i]}');
print('offsetDx: ${tableOffsets[i].dx}');
print('offsetDy:: ${tableOffsets[i].dy}');
print('rowCount: ${updateTableRow[i]}');
print('columnCount: ${updateTableColumn[i]}');
print('columnWidths: ${columnWidths[i]}');
print('rowHeights: ${rowHeights[i]}');
print('TableCellWidth: ${updateTableCellWidth[i]}');
print('selectedRowIndex: ${selectedRowIndex[i]}');
print('selectedColIndex: ${selectedColIndex[i].toDouble()}');
print('cellTexts: ${cellTexts[i]}');
print('tableTextAlignment: ${tableTextAlignment[i]}');
print('tableTextBold: ${tableTextBold[i]}');
print('tableTextUnderline: ${tableTextUnderline[i]}');
print('tableTextItalic: ${tableTextItalic[i]}');
print('tableTextFontSize: ${tableTextFontSize[i]}');*/
