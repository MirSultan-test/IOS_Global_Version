import 'package:flutter/cupertino.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/local_database/template_database_helper.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/model_class/local_main_widget_container_model.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/model_class/local_widget_container_model.dart';
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';

class LocalDataBaseSave {
  // Insert MainContainerModelClass and return its ID
  static Future<int> insertMainContainer(String containerName, int containerWidth, int containerHeight,
      dynamic bitMapData, String printerType) async {
    MainContainerModelClass container = MainContainerModelClass(
      containerName: containerName,
      containerHeight: containerHeight,
      containerWidth: containerWidth,
      containerImageBitmapData: bitMapData,
      printerType: printerType,
    );
    return await TemplateDatabaseHelper.insertMainContainer(container);
  }

  // Retrieve all MainContainers
  static Future<List<MainContainerModelClass>> retrieveAllMainContainers() async {
    return await TemplateDatabaseHelper.getAllMainContainers();
  }

  // Update a MainContainer
  static Future<int> updateMainContainer(MainContainerModelClass container) async {
    return await TemplateDatabaseHelper.updateMainContainer(container);
  }

  // Retrieve a MainContainer by its ID
  static Future<MainContainerModelClass?> getMainContainerById(int id) async {
    return await TemplateDatabaseHelper.getMainContainerById(id);
  }

  // Delete a MainContainer
  static Future<int> deleteMainContainer(int id) async {
    return await TemplateDatabaseHelper.deleteMainContainer(id);
  }

  // Insert widgetContainer data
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
              selectTimeTextScanInt: selectTimeTextScanInt[i]);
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
              fontSize: calculatedWidth[i]);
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
          height: 0,
        );
        await TemplateDatabaseHelper.insertWidgetContainer(widgetContainerModel);
      }

      for (var widget in widgetModelList) {
        await TemplateDatabaseHelper.insertWidgetContainer(widget);
      }

      return true;
    } catch (e) {
      debugPrint("Error inserting data: $e");
      return false;
    }
  }

  // Retrieve all WidgetContainers for a specific MainContainer
  static Future<List<WidgetContainerModelClass>> retrieveAllWidgetContainers(int mainContainerId) async {
    return await TemplateDatabaseHelper.getWidgetContainersForMainContainer(mainContainerId);
  }

  // Delete a WidgetContainer
  static Future<int> deleteWidgetContainer(int id) async {
    return await TemplateDatabaseHelper.deleteWidgetContainer(id);
  }
}
