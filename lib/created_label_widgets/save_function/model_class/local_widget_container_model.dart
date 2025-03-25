import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class WidgetContainerModelClass {
  int? id;
  int mainContainerId;
  String type;
  String contentData;
  double offsetDx;
  double offsetDy;
  double widthSize;
  double? height;
  int? selectTimeTextScanInt;
  bool? isBold;
  bool? isUnderline;
  bool? isItalic;
  double? fontSize;
  String? alignment;
  double? rotation;
  String? prefix;
  String? suffix;
  Uint8List? selectedEmojiIcons;
  bool? isRectangale;
  bool? isRoundRectangale;
  bool? isCircularFixed;
  bool? isCircularNotFixed;
  double? sliderLineWidth;
  bool? isDottedLine;
  int? rowCount;
  int? columnCount;

  // table text list
  List<double>? columnWidths;
  List<double>? rowHeights;
  List<List<String>>? cellTexts;
  List<List<Alignment>>? tableTextAlignment;
  List<List<bool>>? tableTextBold;
  List<List<bool>>? tableTextUnderline;
  List<List<bool>>? tableTextItalic;
  List<List<double>>? tableTextFontSize;

  WidgetContainerModelClass({
    this.id,
    required this.mainContainerId,
    required this.type,
    required this.contentData,
    required this.offsetDx,
    required this.offsetDy,
    required this.widthSize,
    this.height,
    this.selectTimeTextScanInt,
    this.isBold,
    this.isUnderline,
    this.isItalic,
    this.fontSize,
    this.alignment,
    this.rotation,
    this.prefix,
    this.suffix,
    this.selectedEmojiIcons,
    this.isRectangale,
    this.isRoundRectangale,
    this.isCircularFixed,
    this.isCircularNotFixed,
    this.sliderLineWidth,
    this.isDottedLine,
    this.rowCount,
    this.columnCount,

    // table text List
    this.columnWidths,
    this.rowHeights,
    this.cellTexts,
    this.tableTextAlignment,
    this.tableTextBold,
    this.tableTextUnderline,
    this.tableTextItalic,
    this.tableTextFontSize,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mainContainerId': mainContainerId,
      'type': type,
      'contentData': contentData,
      'offsetDx': offsetDx,
      'offsetDy': offsetDy,
      'widthSize': widthSize,
      'height': height,
      'selectTimeTextScanInt': selectTimeTextScanInt,
      'isBold': isBold == true ? 1 : 0,
      'isUnderline': isUnderline == true ? 1 : 0,
      'isItalic': isItalic == true ? 1 : 0,
      'fontSize': fontSize,
      'alignment': alignment,
      'rotation': rotation,
      'prefix': prefix,
      'suffix': suffix,
      'selectedEmojiIcons': selectedEmojiIcons,
      'isRectangale': isRectangale == true ? 1 : 0,
      'isRoundRectangale': isRoundRectangale == true ? 1 : 0,
      'isCircularFixed': isCircularFixed == true ? 1 : 0,
      'isCircularNotFixed': isCircularNotFixed == true ? 1 : 0,
      'sliderLineWidth': sliderLineWidth,
      'isDottedLine': isDottedLine == true ? 1 : 0,
      'rowCount': rowCount,
      'columnCount': columnCount,

      // table text List
      'columnWidths': columnWidths != null ? jsonEncode(columnWidths) : null,
      'rowHeights': rowHeights != null ? jsonEncode(rowHeights) : null,
      'cellTexts': cellTexts != null ? jsonEncode(cellTexts) : null,
      'tableTextAlignment': tableTextAlignment != null
          ? jsonEncode(tableTextAlignment!
              .map((alignmentList) =>
                  alignmentList.map((alignment) => {'x': alignment.x, 'y': alignment.y}).toList())
              .toList())
          : null,
      'tableTextBold': tableTextBold != null ? jsonEncode(tableTextBold) : null,
      'tableTextUnderline': tableTextUnderline != null ? jsonEncode(tableTextUnderline) : null,
      'tableTextItalic': tableTextItalic != null ? jsonEncode(tableTextItalic) : null,
      'tableTextFontSize': tableTextFontSize != null ? jsonEncode(tableTextFontSize) : null,
    };
  }

  static WidgetContainerModelClass fromMap(Map<String, dynamic> map) {
    return WidgetContainerModelClass(
      id: map['id'],
      mainContainerId: map['mainContainerId'],
      type: map['type'],
      contentData: map['contentData'],
      offsetDx: map['offsetDx'],
      offsetDy: map['offsetDy'],
      widthSize: map['widthSize'],
      height: map['height'],
      selectTimeTextScanInt: map['selectTimeTextScanInt'],
      isBold: map['isBold'] == 1,
      isUnderline: map['isUnderline'] == 1,
      isItalic: map['isItalic'] == 1,
      fontSize: map['fontSize'],
      alignment: map['alignment'],
      rotation: map['rotation'],
      prefix: map['prefix'],
      suffix: map['suffix'],
      selectedEmojiIcons: map['selectedEmojiIcons'],
      isRectangale: map['isRectangale'] == 1,
      isRoundRectangale: map['isRoundRectangale'] == 1,
      isCircularFixed: map['isCircularFixed'] == 1,
      isCircularNotFixed: map['isCircularNotFixed'] == 1,
      sliderLineWidth: map['sliderLineWidth'],
      isDottedLine: map['isDottedLine'] == 1,
      rowCount: map['rowCount'],
      columnCount: map['columnCount'],

      // Add in here new variable
      columnWidths: map['columnWidths'] != null
          ? (jsonDecode(map['columnWidths']) as List).map((item) => item as double).toList()
          : null,
      rowHeights: map['rowHeights'] != null
          ? (jsonDecode(map['rowHeights']) as List).map((item) => item as double).toList()
          : null,
      cellTexts: map['cellTexts'] != null
          ? (jsonDecode(map['cellTexts']) as List)
              .map((itemList) => (itemList as List).map((item) => item as String).toList())
              .toList()
          : null,
      tableTextAlignment: map['tableTextAlignment'] != null
          ? (jsonDecode(map['tableTextAlignment']) as List)
              .map((alignmentList) => (alignmentList as List)
                  .map((alignment) => Alignment(alignment['x'], alignment['y']))
                  .toList())
              .toList()
          : null,
      tableTextBold: map['tableTextBold'] != null
          ? (jsonDecode(map['tableTextBold']) as List)
              .map((itemList) => (itemList as List).map((item) => item as bool).toList())
              .toList()
          : null,
      tableTextUnderline: map['tableTextUnderline'] != null
          ? (jsonDecode(map['tableTextUnderline']) as List)
              .map((itemList) => (itemList as List).map((item) => item as bool).toList())
              .toList()
          : null,
      tableTextItalic: map['tableTextItalic'] != null
          ? (jsonDecode(map['tableTextItalic']) as List)
              .map((itemList) => (itemList as List).map((item) => item as bool).toList())
              .toList()
          : null,
      tableTextFontSize: map['tableTextFontSize'] != null
          ? (jsonDecode(map['tableTextFontSize']) as List)
              .map((itemList) => (itemList as List).map((item) => item as double).toList())
              .toList()
          : null,
    );
  }
}
