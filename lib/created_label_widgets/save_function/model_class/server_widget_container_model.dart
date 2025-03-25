import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class ServerWidgetContainer {
  int? id;
  int? mainContainerId;
  String? type;
  String? contentData;
  double? offsetDx;
  double? offsetDy;
  bool? isBold;
  bool? isUnderline;
  bool? isItalic;
  double? fontSize;
  String? alignment;
  double? rotation;
  double? widthSize;
  double? height;
  int? selectTimeTextScanInt;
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
  List<List<Map<String, double>>>? tableTextAlignment;
  List<List<bool>>? tableTextBold;
  List<List<bool>>? tableTextUnderline;
  List<List<bool>>? tableTextItalic;
  List<List<double>>? tableTextFontSize;

  ServerWidgetContainer({
    this.id,
    this.mainContainerId,
    this.type,
    this.contentData,
    this.offsetDx,
    this.offsetDy,
    this.isBold,
    this.isUnderline,
    this.isItalic,
    this.fontSize,
    this.alignment,
    this.rotation,
    this.widthSize,
    this.height,
    this.selectTimeTextScanInt,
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

  ServerWidgetContainer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainContainerId = json['mainContainerId'];
    type = json['type'];
    contentData = json['contentData'];
    offsetDx = json['offsetDx']?.toDouble();
    offsetDy = json['offsetDy']?.toDouble();
    isBold = json['isBold'] == 1 ? true : false;
    isUnderline = json['isUnderline'] == 1 ? true : false;
    isItalic = json['isItalic'] == 1 ? true : false;
    fontSize = json['fontSize']?.toDouble();
    alignment = json['alignment'];
    rotation = json['rotation']?.toDouble();
    widthSize = json['widthSize']?.toDouble();
    height = json['height']?.toDouble();
    selectTimeTextScanInt = json['selectTimeTextScanInt'];
    prefix = json['prefix'];
    suffix = json['suffix'];
    selectedEmojiIcons = parseSelectedEmojiIcons(json);
    isRectangale = json['isRectangale'] == 1 ? true : false;
    isRoundRectangale = json['isRoundRectangale'] == 1 ? true : false;
    isCircularFixed = json['isCircularFixed'] == 1 ? true : false;
    isCircularNotFixed = json['isCircularNotFixed'] == 1 ? true : false;
    sliderLineWidth = json['sliderLineWidth']?.toDouble();
    isDottedLine = json['isDottedLine'] == 1 ? true : false;

    rowCount = json['rowCount'];
    columnCount = json['columnCount'];

    // table text List
    if (rowCount != null && columnCount != null) {
      columnWidths = parseListDouble(json['columnWidths']);
      rowHeights = parseListDouble(json['rowHeights']);
      cellTexts = parseListListString(json['cellTexts']);

      if (json['tableTextAlignment'] is String) {
        final alignmentString = json['tableTextAlignment'];
        final alignmentList = jsonDecode(alignmentString) as List;
        tableTextAlignment = alignmentList.map((row) {
          final rowList = row as List;
          return rowList.map((item) {
            final itemMap = item as Map;
            return itemMap.map((key, value) => MapEntry(key as String, value as double));
          }).toList();
        }).toList();
      }
      tableTextBold = parseListListBool(json['tableTextBold']);
      tableTextUnderline = parseListListBool(json['tableTextUnderline']);
      tableTextItalic = parseListListBool(json['tableTextItalic']);
      tableTextFontSize = parseListListDouble(json['tableTextFontSize']);
    }
  }

  Uint8List? parseSelectedEmojiIcons(Map<String, dynamic> map) {
    Uint8List? uint8List;
    try {
      var selectedEmojiData = map['selectedEmojiIcons'];
      if (selectedEmojiData is String) {
        if (selectedEmojiData.isNotEmpty) {
          selectedEmojiData = selectedEmojiData.replaceAll('{', '').replaceAll('}', '');
          if (selectedEmojiData.isNotEmpty) {
            List<String> parts = selectedEmojiData.replaceAll('[', '').replaceAll(']', '').split(',');

            List<int> integers = parts.map((s) => int.parse(s.trim())).toList();
            uint8List = Uint8List.fromList(integers);
          }
        }
      } else if (selectedEmojiData is Uint8List) {
        uint8List = selectedEmojiData;
      } else {
        debugPrint('Unexpected type for selectedEmojiIcons: ${selectedEmojiData.runtimeType}');
      }
    } catch (e) {
      debugPrint('Error while parsing selectedEmojiIcons: $e');
    }
    return uint8List;
  }

  List<double>? parseListDouble(String? str) {
    if (str == null) return null;
    var result = str.substring(1, str.length - 1).split(',').map((e) => double.parse(e.trim())).toList();
    //print("parseListDouble: $result");
    return result;
  }

  List<List<String>>? parseListListString(String? str) {
    if (str == null) return null;
    var result = str
        .substring(2, str.length - 2)
        .split('],[')
        .map((e) => e.split(',').map((s) => s.replaceAll('"', '').trim()).toList())
        .toList();
    //print('parseListListString: $result');
    return result;
  }

  List<List<bool>>? parseListListBool(String? str) {
    if (str == null) return null;
    var result = str
        .substring(2, str.length - 2)
        .split('],[')
        .map((e) => e.split(',').map((s) => s.trim() == 'true').toList())
        .toList();
    //print('parseListListBool: $result');
    return result;
  }

  List<List<double>>? parseListListDouble(String? str) {
    if (str == null) return null;
    var result = str
        .substring(2, str.length - 2)
        .split('],[')
        .map((e) => e.split(',').map((s) => double.parse(s.trim())).toList())
        .toList();
    //print('parseListListDouble: $result');
    return result;
  }
}