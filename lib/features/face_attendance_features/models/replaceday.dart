class ReplaceDay {
  final int? id;
  int? empId;
  String? date;
  String? rdate;

  ReplaceDay({
     this.id,
    this.empId,
    this.date,
    this.rdate,
  });

  factory ReplaceDay.fromMap(Map<String, dynamic> map) {
    return ReplaceDay(
      id: map['id'],
      empId: map['empId'],
      date: map['date'],
      rdate: map['rdate'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'date': date,
      'rdate' :rdate,
    };
  }
}
