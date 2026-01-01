class SalaryRules {
  final int? id;           // nullable since it's auto-increment
  final String salaryRules;
  final String deviceMAC;

  SalaryRules({
    this.id,
    required this.salaryRules,
    required this.deviceMAC,
  });

  /// Convert object → Map (for database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'salaryRules': salaryRules,
      'deviceMAC': deviceMAC,
    };
  }

  /// Convert Map → Object (for reading from database)
  factory SalaryRules.fromMap(Map<String, dynamic> map) {
    return SalaryRules(
      id: map['id'] as int?,
      salaryRules: map['salaryRules'] as String,
      deviceMAC: map['deviceMAC'] as String,
    );
  }

  /// For debugging / logging
  @override
  String toString() {
    return 'SalaryRules(id: $id, salaryRules: $salaryRules, deviceMAC: $deviceMAC)';
  }
}
