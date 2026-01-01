

import 'package:com.grozziie.printer/features/face_attendance_features/models/device_permission.dart';

class SubAdmin {
  final int id;
  final String email;
  final String createdDate;
  List<DevicePermission> devices;

  SubAdmin({
    required this.id,
    required this.email,
    required this.createdDate,
    required this.devices,
  });
}