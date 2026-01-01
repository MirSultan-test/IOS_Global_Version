class PunchDocument {
  final int id;
  int? empId;
  String? date;
  String? cutSalary;
  String? imagePath;

  PunchDocument({
    required this.id,
    this.empId,
    this.date,
    this.cutSalary,
    this.imagePath,
  });

  factory PunchDocument.fromMap(Map<String, dynamic> map) {
    return PunchDocument(
      id: map['id'],
      empId: map['empId'],
      date: map['date'],
      cutSalary: map['CutSalary'],
      imagePath: map['image_path'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'date': date,
      'CutSalary': cutSalary,
      'image_path': imagePath,
    };
  }
}
