import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PrintModelClass {
  String? modelNo;
  int? defaultHight;
  int? defaultWidth;
  int? maxHight;
  int? maxWidth;
  String? command;
  String? sliderImageMark;

  PrintModelClass({
    this.modelNo,
    this.defaultHight,
    this.defaultWidth,
    this.maxHight,
    this.maxWidth,
    this.command,
    this.sliderImageMark
  });

  PrintModelClass.fromJson(Map<String, dynamic> json) {
    modelNo = json['modelNo'];
    defaultHight = json['defaultHight'];
    defaultWidth = json['defaultWidth'];
    maxHight = json['maxHight'];
    maxWidth = json['maxWidth'];
    command = json['command'];
    sliderImageMark = json['sliderImageMark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['modelNo'] = modelNo;
    data['defaultHight'] = defaultHight;
    data['defaultWidth'] = defaultWidth;
    data['maxHight'] = maxHight;
    data['maxWidth'] = maxWidth;
    data['command'] = command;
    data['sliderImageMark'] = sliderImageMark;
    return data;
  }

  static Future<void> saveToLocal(List<PrintModelClass> models) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> encodedModels = models.map((model) => jsonEncode(model.toJson())).toList();
    await prefs.setStringList('PrintModels', encodedModels);
  }

  static Future<List<PrintModelClass>> loadFromLocal() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? encodedModels = prefs.getStringList('PrintModels');
    if (encodedModels != null) {
      return encodedModels.map((encodedModel) => PrintModelClass.fromJson(jsonDecode(encodedModel))).toList();
    }
    return [];
  }
}
