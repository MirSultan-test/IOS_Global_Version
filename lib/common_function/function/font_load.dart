import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data_layer/local/model/font_family_model.dart';

List<FontData> allFonts = [];
final Set<String> loadedFonts = {};

Future<void> loadFontList() async {
  final String jsonString = await rootBundle.loadString('assets/fonts/china_font/fonts.json');
  final List<dynamic> fontsJson = json.decode(jsonString)['fonts'];

  allFonts = fontsJson.map((json) => FontData.fromJson(json)).toList();

  for (final font in allFonts) {
    if (!loadedFonts.contains(font.name)) {
      await loadFontFromJson(font);
      loadedFonts.add(font.name);
    }
  }
}

Future<void> loadFontFromJson(FontData fontData) async {
  try {
    final fontLoader = FontLoader(fontData.name);
    fontLoader.addFont(rootBundle.load('assets/fonts/china_font/${fontData.name}.${fontData.ext}'));
    await fontLoader.load();
    debugPrint('Loaded font form json: ${fontData.name}');
  } catch (e) {
    debugPrint('❌ Failed to load ${fontData.name}: $e');
  }
}
