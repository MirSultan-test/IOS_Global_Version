class PaymentModel {
  final int id;
  final String? package_name;
  final int? duration_months;
  final Map<String, num> currencies;
  final int allowMark;
  final List<String> features;

  PaymentModel({
    required this.id,
    required this.package_name,
    required this.duration_months,
    required this.currencies,
    required this.allowMark,
    required this.features,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    const known = {'package_name', 'duration_months', 'allowMark','id','created_at','updated_at','features'};

    final packageName = json['package_name'] as String? ?? '';
    final durationMonths = (json['duration_months'] is num)
        ? (json['duration_months'] as num).toInt()
        : int.tryParse('${json['duration_months']}') ?? 0;

    final rawAllow = json['allowMark'];
    final allowMark = (rawAllow is num)
        ? rawAllow.toInt()
        : int.tryParse(rawAllow.toString()) ?? 0;

    final Map<String, num> currencies = {};
    json.forEach((key, value) {
      if (!known.contains(key)) {
        currencies[key] = value;
      }
    });

    final List<String> features = (json['features'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];

    return PaymentModel(
      id: json['id'] as int,
      package_name: packageName,
      duration_months: durationMonths,
      currencies: currencies,
      allowMark: allowMark,
      features: features,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'package_name': package_name,
      'duration_months': duration_months,
      'allowMark': allowMark,
      ...currencies,
      'features': features,
    };
    return map;
  }

  PaymentModel copyWith({
    int? id,
    String? packageName,
    int? durationMonths,
    Map<String, num>? currencies,
    int? allowMark,
    List<String>? features,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      package_name: packageName ?? this.package_name,
      duration_months: durationMonths ?? this.duration_months,
      currencies: currencies ?? Map<String, num>.from(this.currencies),
      allowMark: allowMark ?? this.allowMark,
      features: features ?? List<String>.from(this.features),
    );
  }
}
