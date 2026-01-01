import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as api;

class FileUploadService {
  static final Dio _dio = Dio();

  static const String _baseUrl =
      'https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev/messages/media/upload';

  static Future<Response> uploadFileManualStream({
    required String filePath,
    required Map<String, dynamic> messageJson,
  }) async {
    try {
      final file = File(filePath);
      final fileName = api.basename(file.path);
      final fileLength = await file.length();

      final messageEncoded =
          Uri.encodeQueryComponent(_encodeMessageAsJson(messageJson));
      final uri = '$_baseUrl?message=$messageEncoded';

      final stream = file.openRead();

      final multipartFile = MultipartFile(
        stream,
        fileLength,
        filename: fileName,
      );

      final formData = FormData.fromMap({
        'file': multipartFile,
      });

      final response = await _dio.post(
        uri,
        data: formData,
        options: Options(
          headers: {
            'accept': '*/*',
            // 'Content-Type': 'multipart/form-data' <-- Not needed, Dio handles it.
          },
        ),
      );

      return response;
    } catch (e) {
      throw Exception("Upload failed: $e");
    }
  }

  static String _encodeMessageAsJson(Map<String, dynamic> map) {
    return '{${map.entries.map((e) => '"${e.key}":${_encodeValue(e.value)}').join(',')}}';
  }

  static String _encodeValue(dynamic value) {
    if (value is String) {
      return '"${value.replaceAll('"', '\\"')}"';
    }
    return value.toString();
  }
}
