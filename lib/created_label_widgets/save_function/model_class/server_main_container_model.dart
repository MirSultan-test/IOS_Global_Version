import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

class ServerContainerModel {
   int? id;
   String? containerName;
   int? containerHeight;
   int? containerWidth;
   Uint8List? containerImageBitmapData;
   String? subCategories;
   String? printerType;

  ServerContainerModel({
    this.id,
    this.containerName,
    this.containerHeight,
    this.containerWidth,
    this.containerImageBitmapData,
    this.subCategories,
    this.printerType,
  });

  Uint8List? parseSelectedEmojiIcons(Map<String, dynamic> map) {
    try {
      var selectedEmojiData = map['containerImageBitmapData'];
      if (selectedEmojiData is String && selectedEmojiData.isNotEmpty) {
        if (selectedEmojiData.startsWith('[') &&
            selectedEmojiData.endsWith(']')) {
          String trimmedData =
              selectedEmojiData.substring(1, selectedEmojiData.length - 1);
          List<int> byteList =
              trimmedData.split(',').map((e) => int.parse(e.trim())).toList();
          return Uint8List.fromList(byteList);
        } else {
          return base64Decode(selectedEmojiData);
        }
      } else if (selectedEmojiData is Uint8List) {
        return selectedEmojiData;
      } else {
        debugPrint(
            'Unexpected type for selectedEmojiIcons: ${selectedEmojiData.runtimeType}');
      }
    } catch (e) {
      debugPrint('Error while parsing selectedEmojiIcons: $e');
    }
    return null;
  }

  ServerContainerModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    containerName = json['containerName'];
    containerHeight = json['containerHeight'];
    containerWidth = json['containerWidth'];
    containerImageBitmapData = parseSelectedEmojiIcons(json);
    subCategories = json['subCategories'];
    printerType = json['printerType'];
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['containerName'] = containerName;
    map['containerHeight'] = containerHeight;
    map['containerWidth'] = containerWidth;
    map['containerImageBitmapData'] = containerImageBitmapData;
    map['subCategories'] = subCategories;
    map['printerType'] = printerType;
    return map;
  }
}
