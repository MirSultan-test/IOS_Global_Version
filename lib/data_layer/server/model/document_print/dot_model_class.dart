import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DotPrintModelClass {
  String? modelNo;
  String? defaultHeight;
  String? type;
  String? musicValue;
  String? sliderImageMark;

  DotPrintModelClass({
    this.modelNo,
    this.defaultHeight,
    this.type,
    this.musicValue,
    this.sliderImageMark,
  });

  DotPrintModelClass.fromJson(Map<String, dynamic> json) {
    modelNo = json['modelNo'];
    defaultHeight = json['defaultHeight'];
    type = json['type'];
    musicValue = json['musicValue'];
    sliderImageMark = json['sliderImageMark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['modelNo'] = modelNo;
    data['defaultHeight'] = defaultHeight;
    data['type'] = type;
    data['musicValue'] = musicValue;
    data['sliderImageMark'] = sliderImageMark;
    return data;
  }

  static Future<void> saveToLocal(List<DotPrintModelClass> models) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> encodedModels = models.map((model) => jsonEncode(model.toJson())).toList();
    await prefs.setStringList('dotModels', encodedModels);
  }

  static Future<List<DotPrintModelClass>> loadFromLocal() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? encodedModels = prefs.getStringList('dotModels');
    if (encodedModels != null) {
      return encodedModels
          .map((encodedModel) => DotPrintModelClass.fromJson(jsonDecode(encodedModel)))
          .toList();
    }
    return [];
  }
}
