class GeneralDay {
  final int id;
  int? empId;
  String? date;

  GeneralDay({
    required this.id,
    this.empId,
    this.date,
  });

  factory GeneralDay.fromMap(Map<String, dynamic> map) {
    return GeneralDay(
      id: map['id'],
      empId: map['empId'],
      date: map['date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'date': date,
    };
  }
}
