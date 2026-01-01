class OtherLeave {
  final int id;
  int? empId;
  String? date;
  String? deductDay;
  String? deductMoney;

  OtherLeave({
    required this.id,
    this.empId,
    this.date,
    this.deductDay,
    this.deductMoney,
  });

  factory OtherLeave.fromMap(Map<String, dynamic> map) {
    return OtherLeave(
      id: map['id'],
      empId: map['empId'],
      date: map['date'],
      deductDay: map['deductDay'],
      deductMoney: map['deductMoney'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'date': date,
      'deductDay': deductDay,
      'deductMoney': deductMoney,
    };
  }
}
