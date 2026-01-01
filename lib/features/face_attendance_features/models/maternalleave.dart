class MaternalLeave {
  final int id;
  int? empId;
  String? date;

  MaternalLeave({
    required this.id,
    this.empId,
    this.date,
  });

  factory MaternalLeave.fromMap(Map<String, dynamic> map) {
    return MaternalLeave(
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
