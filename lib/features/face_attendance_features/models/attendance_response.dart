import 'attendance_model.dart';

class AttendanceResponse {
  final AttendanceModel? data;
  final int statusCode;

  AttendanceResponse({this.data, required this.statusCode});
}