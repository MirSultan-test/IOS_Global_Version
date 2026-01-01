class OvertimeEmployee {
  final int? id;
  final String employee_id;
  final String start_time;
  final String end_time;
  final String? date;
  final int? duration;
  final String? reason;
  final String? approved_by;
  final String? status;
  final bool? paid;  // Store as bool? (nullable)

  // Extra (local-only) fields
  final String? name;
  final String? department;
  final String? deviceMAC;

  OvertimeEmployee({
    this.id,
    required this.employee_id,
    required this.start_time,
    required this.end_time,
    this.date,
    this.duration,
    this.reason,
    this.approved_by,
    this.status,
    this.paid,
    this.name,
    this.department,
    this.deviceMAC,
  });

  // Factory to create object from map
  factory OvertimeEmployee.fromMap(Map<String, dynamic> map) {
    return OvertimeEmployee(
      id: map['id'],
      employee_id: map['employee_id'],
      start_time: map['start_time'],
      end_time: map['end_time'],
      date: map['date'],
      duration: map['duration'],
      reason: map['reason'],
      approved_by: map['approved_by'],
      status: map['status'],
      paid: map['paid'] == 1 ? true : (map['paid'] == 0 ? false : null), // Convert 1/0 to bool or null
      name: map['name'],
      department: map['department'],
      deviceMAC: map['deviceMAC'],
    );
  }

  // Convert object to map for insertion in DB
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employee_id,
      'start_time': start_time,
      'end_time': end_time,
      'date': date,
      'duration': duration,
      'reason': reason,
      'approved_by': approved_by,
      'status': status,
      'paid': paid == true ? 1 : (paid == false ? 0 : null), // Convert bool to 1/0 or null
      'name': name,
      'department': department,
      'deviceMAC': deviceMAC,
    };
  }

  @override
  String toString() {
    return 'OvertimeEmployee(id: $id, employee_id: $employee_id, start_time: $start_time, end_time: $end_time, date: $date, duration: $duration, reason: $reason, approved_by: $approved_by, status: $status, paid: $paid)';
  }
}
