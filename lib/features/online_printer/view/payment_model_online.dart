class PaymentModelOnline {
  final int id;
  final String countryCode;
  final String platform;
  final String packageName;
  final num amount;
  final String duration;
  final List<String> facilities;
  final DateTime createdAt;
  final DateTime updatedAt;

  PaymentModelOnline({
    required this.id,
    required this.countryCode,
    required this.platform,
    required this.packageName,
    required this.amount,
    required this.duration,
    required this.facilities,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentModelOnline.fromJson(Map<String, dynamic> json) {
    return PaymentModelOnline(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse("${json['id']}") ?? 0,
      countryCode: json['countryCode']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '',
      packageName: json['packageName']?.toString() ?? '',
      amount: json['amount'] is num ? json['amount'] : num.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      duration: json['duration']?.toString() ?? '',
      facilities: (json['facilities'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime(1970),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime(1970),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "countryCode": countryCode,
      "platform": platform,
      "packageName": packageName,
      "amount": amount,
      "duration": duration,
      "facilities": facilities,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  PaymentModelOnline copyWith({
    int? id,
    String? countryCode,
    String? platform,
    String? packageName,
    num? amount,
    String? duration,
    List<String>? facilities,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModelOnline(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      platform: platform ?? this.platform,
      packageName: packageName ?? this.packageName,
      amount: amount ?? this.amount,
      duration: duration ?? this.duration,
      facilities: facilities ?? List<String>.from(this.facilities),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get duration in months as integer for calculation
  int get durationMonths {
    final parsed = int.tryParse(duration);
    if (parsed != null) return parsed;

    // Handle string formats like "1 month", "3 months", etc.
    final match = RegExp(r'(\d+)').firstMatch(duration);
    return match != null ? int.parse(match.group(1)!) : 1;
  }
}
