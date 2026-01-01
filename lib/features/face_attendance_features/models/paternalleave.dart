class PaternalLeave {
  final int id;
  int? empId;
  String? date;

  PaternalLeave({
    required this.id,
    this.empId,
    this.date,
  });

  factory PaternalLeave.fromMap(Map<String, dynamic> map) {
    return PaternalLeave(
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
