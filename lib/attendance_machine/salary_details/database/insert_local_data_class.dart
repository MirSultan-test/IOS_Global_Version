import 'package:flutter/material.dart';
import '../../../created_label_widgets/variable.dart';
import '../model/local_widget_container_model.dart';
import 'package:com.grozziie.printer/attendance_machine/salary_details/database/template_database_helper.dart';
import 'package:com.grozziie.printer/attendance_machine/salary_details/model/local_main_widget_container_model.dart';

class LocalDataBaseSave2 {
  // Insert MainContainerModelClass and return its ID
  static Future<int> insertMainContainer2(
      String containerName, int containerWidth, int containerHeight, dynamic bitMapData) async {
    MainContainerModelClass2 container = MainContainerModelClass2(
      containerName: containerName,
      containerHeight: containerHeight,
      containerWidth: containerWidth,
      containerImageBitmapData: bitMapData,
    );
    return await TemplateDatabaseHelper2.insertMainContainer(container);
  }

  // Retrieve all MainContainers
  static Future<List<MainContainerModelClass2>> retrieveAllMainContainers() async {
    return await TemplateDatabaseHelper2.getAllMainContainers();
  }

  // Update a MainContainer
  static Future<int> updateMainContainer2(MainContainerModelClass2 container) async {
    return await TemplateDatabaseHelper2.updateMainContainer(container);
  }

  // Retrieve a MainContainer by its ID
  static Future<MainContainerModelClass2?> getMainContainerById2(int id) async {
    return await TemplateDatabaseHelper2.getMainContainerById(id);
  }

  // Delete a MainContainer
  static Future<int> deleteMainContainer2(int id) async {
    return await TemplateDatabaseHelper2.deleteMainContainer(id);
  }

  // Insert widgetContainer data
  static Future<bool> insertWidgetContainer2(int mainContainerId) async {
    List<WidgetContainerModelClass2> widgetModelList = [];
    try {
      widgetModelList.clear();
      if (showTextEditingWidget) {
        for (int i = 0; i < textCodes.length; i++) {
          WidgetContainerModelClass2 widgetContainerModel = WidgetContainerModelClass2(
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
          );
          widgetModelList.add(widgetContainerModel);
        }
      }

      if (showTableWidget) {
        for (var i = 0; i < tableCodes.length; i++) {
          WidgetContainerModelClass2 widgetContainerModel = WidgetContainerModelClass2(
            mainContainerId: mainContainerId,
            type: 'Table',
            contentData: tableCodes[i],
            offsetDx: tableOffsets[i].dx,
            offsetDy: tableOffsets[i].dy,
            rowCount: updateTableRow[i],
            columnCount: updateTableColumn[i],
            columnWidths: columnWidths[i],
            rowHeights: rowHeights[i],
            widthSize: updateTableCellWidth[i],
            selectTimeTextScanInt: selectedRowIndex[i],
            height: selectedColIndex[i].toDouble(),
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

      for (var widget in widgetModelList) {
        await TemplateDatabaseHelper2.insertWidgetContainer(widget);
      }

      return true;
    } catch (e) {
      debugPrint("Error inserting data: $e");
      return false;
    }
  }

  // Retrieve all WidgetContainers for a specific MainContainer
  static Future<List<WidgetContainerModelClass2>> retrieveAllWidgetContainers2(int mainContainerId) async {
    return await TemplateDatabaseHelper2.getWidgetContainersForMainContainer2(mainContainerId);
  }

  // Delete a WidgetContainer
  static Future<int> deleteWidgetContainer2(int id) async {
    return await TemplateDatabaseHelper2.deleteWidgetContainer(id);
  }
}
