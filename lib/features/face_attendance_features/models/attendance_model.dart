import 'package:flutter/material.dart';

class AttendanceModel {
  final int? id;
  final String empId;
  DateTime date;
  String? checkIn;
  String? checkOut;
  TimeOfDay? lunchTimeCheckIn;
  TimeOfDay? lunchTimeCheckOut;
  String? status;
  String? macId;

  AttendanceModel({
    this.id,
    required this.empId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.lunchTimeCheckIn,
    this.lunchTimeCheckOut,
    this.status,
    this.macId,
  });

  Map<String, dynamic> toMap() {
    return {
      'empId': empId,
      'date': date.toIso8601String().split('T').first,
      'checkIn': checkIn,
      'checkOut': checkOut,
      'lunchTimeCheckIn':
      lunchTimeCheckIn != null ? formatTimeOfDay(lunchTimeCheckIn!) : null,
      'lunchTimeCheckOut': lunchTimeCheckOut != null
          ? formatTimeOfDay(lunchTimeCheckOut!)
          : null,
      'status': status,
      'macId': macId,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'],
      empId: map['empId'],
      date: DateTime.parse(map['date']),
      checkIn: map['checkIn'],
      checkOut: map['checkOut'],
      lunchTimeCheckIn:null,
      lunchTimeCheckOut:null,
      status: map['status'],
      macId: map['macId'],
    );
  }

  static TimeOfDay parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  static String formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'AttendanceModel('
        'id: $id, '
        'empId: $empId, '
        'date: ${date.toIso8601String().split('T').first}, '
        'checkIn: $checkIn, '
        'checkOut: $checkOut, '
        'lunchTimeCheckIn: ${lunchTimeCheckIn != null ? formatTimeOfDay(lunchTimeCheckIn!) : null}, '
        'lunchTimeCheckOut: ${lunchTimeCheckOut != null ? formatTimeOfDay(lunchTimeCheckOut!) : null}, '
        'status: $status, '
        'macId: $macId'
        ')';
  }

}
