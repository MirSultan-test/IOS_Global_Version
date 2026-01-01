class PhoneLog {
  final String empId;
  final String deviceMAC;
  final String email;
  final bool valid;

  PhoneLog({
    required this.empId,
    required this.deviceMAC,
    required this.email,
    required this.valid,
  });

  factory PhoneLog.fromJson(Map<String, dynamic> json) {
    return PhoneLog(
      empId: json['empId'],
      deviceMAC: json['deviceMAC'],
      email: json['email'],
      valid: json['valid'],
    );
  }

  // Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'empId': empId,
      'deviceMAC': deviceMAC,
      'email': email,
      'valid': valid,
    };
  }
}