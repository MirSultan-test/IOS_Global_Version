class MarriageLeave {
  final int id;
  int? empId;
  String? date;

  MarriageLeave({
    required this.id,
    this.empId,
    this.date,
  });

  factory MarriageLeave.fromMap(Map<String, dynamic> map) {
    return MarriageLeave(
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
