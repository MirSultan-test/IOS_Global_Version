import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import 'icon_model_class.dart';

class IconApiIntegration {
  Future<List<IconCategoryModelClass>> fetchCategories() async {
    final response = await http.get(
      Uri.parse('https://grozziieget.zjweiting.com:8033/tht/iconCategories'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse = json.decode(response.body);
      return jsonResponse
          .map((json) => IconCategoryModelClass.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<String>> fetchImages(String categoryName) async {
    final response = await http.get(
      Uri.parse('https://grozziieget.zjweiting.com:8033/tht/icons/$categoryName'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse = json.decode(response.body);
      return jsonResponse
          .map((json) => json['icon'] != null
          ? 'https://grozziieget.zjweiting.com:8033/tht/images/${json['icon']}'
          : 'assets/images/default_icon.png')
          .toList();
    } else {
      throw Exception('Failed to load images');
    }
  }

  Future<Uint8List> downloadImageAsUint8List(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return Uint8List.fromList(response.bodyBytes);
    } else {
      throw Exception("Failed to download image");
    }
  }

}