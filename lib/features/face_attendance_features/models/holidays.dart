class Holidays {
  final int id;
  int? empId;
  String? date;

  Holidays({
    required this.id,
    this.empId,
    this.date,
  });

  factory Holidays.fromMap(Map<String, dynamic> map) {
    return Holidays(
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
