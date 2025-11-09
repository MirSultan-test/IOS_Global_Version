import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Image Compress function
Future<Uint8List?> compressBitmapData(Uint8List? bitmapData) async {
  try {
    var result = await FlutterImageCompress.compressWithList(bitmapData!,
        minHeight: 100, minWidth: 100, quality: 2, format: CompressFormat.png);
    return result;
  } catch (e) {
    debugPrint('Error compressing bitmap data: $e');
    return null;
  }
}
