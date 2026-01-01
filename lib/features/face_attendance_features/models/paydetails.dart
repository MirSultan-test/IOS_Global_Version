class PayDetails {
  final int id;
  int? empId;
  double? standardPay;
  double? overtimePay;
  double? grandTotalPay;
  String? normalOvertime;
  String? weekendOvertime;
  String? holidayOvertime;
  int? lateCount;
  int? earlyDepartureCount;
  int? totalLatenessHours;
  int? missedPunch;
  double? noReasonFull;
  String? date;

  PayDetails({
    required this.id,
    this.empId,
    this.standardPay,
    this.overtimePay,
    this.grandTotalPay,
    this.normalOvertime,
    this.weekendOvertime,
    this.holidayOvertime,
    this.lateCount,
    this.earlyDepartureCount,
    this.totalLatenessHours,
    this.missedPunch,
    this.noReasonFull,
    this.date,
  });

  factory PayDetails.fromMap(Map<String, dynamic> map) {
    return PayDetails(
      id: map['id'],
      empId: map['empId'],
      standardPay: map['standardPay'] != null ? (map['standardPay'] as num).toDouble() : null,
      overtimePay: map['overtimePay'] != null ? (map['overtimePay'] as num).toDouble() : null,
      grandTotalPay: map['grandTotalPay'] != null ? (map['grandTotalPay'] as num).toDouble() : null,
      normalOvertime: map['normalOvertime'],
      weekendOvertime: map['weekendOvertime'],
      holidayOvertime: map['holidayOvertime'],
      lateCount: map['lateCount'],
      earlyDepartureCount: map['earlyDepartureCount'],
      totalLatenessHours: map['totalLatenessHours'],
      missedPunch: map['missedPunch'],
      noReasonFull: map['noReasonFull'] != null ? (map['noReasonFull'] as num).toDouble() : null,
      date: map['date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'standardPay': standardPay,
      'overtimePay': overtimePay,
      'grandTotalPay': grandTotalPay,
      'normalOvertime': normalOvertime,
      'weekendOvertime': weekendOvertime,
      'holidayOvertime': holidayOvertime,
      'lateCount': lateCount,
      'earlyDepartureCount': earlyDepartureCount,
      'totalLatenessHours': totalLatenessHours,
      'missedPunch': missedPunch,
      'noReasonFull': noReasonFull,
      'date': date,
    };
  }
}
