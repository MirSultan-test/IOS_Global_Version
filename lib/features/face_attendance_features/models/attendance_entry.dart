class AttendanceEntry {
  final int? id;
  final String empId;
  final String? date;
  final String? in1;
  final String? out1;
  final String? in2;
  final String? out2;
  final String? in3;
  final String? out3;
  final String? week;
  final String? weekID;

  AttendanceEntry({
    this.id,
    required this.empId,
    this.date,
    this.in1,
    this.out1,
    this.in2,
    this.out2,
    this.in3,
    this.out3,
    this.week,
    this.weekID,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'date': date,
      'in1': in1,
      'out1': out1,
      'in2': in2,
      'out2': out2,
      'in3': in3,
      'out3': out3,
      'week': week,
      'weekID': weekID,
    };
  }
}
