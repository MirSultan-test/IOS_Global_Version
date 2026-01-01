class CompanyHoliday {
  final int id;
  int? empId;
  String? date;

  CompanyHoliday({
    required this.id,
    this.empId,
    this.date,
  });

  factory CompanyHoliday.fromMap(Map<String, dynamic> map) {
    return CompanyHoliday(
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
