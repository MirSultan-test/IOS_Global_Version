class CompanyProductModel {
  String printerName;
  String flag;
  String time;

  CompanyProductModel({
    required this.printerName,
    required this.flag,
    required this.time,
  });

  factory CompanyProductModel.fromJson(Map<String, dynamic> json) {
    return CompanyProductModel(
      printerName: json['printerName'] ?? '',
      flag: json['flag'] ?? '',
      time: json['time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'printerName': printerName,
      'flag': flag,
      'time': time,
    };
  }
}
