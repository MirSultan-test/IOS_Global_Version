import 'device_model.dart';

class AdminModel {
  final int? id;
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? macId;
  final List<DeviceModel>? devices;

  AdminModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.macId,
    this.devices,
  });

  int? get deviceCount => devices?.length;

  factory AdminModel.fromMap(Map<String, dynamic> map) {
    return AdminModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      photoUrl: map['photoUrl'] ?? '',
      macId: map['macId'],
      devices: List<DeviceModel>.from(map['devices'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'macId': macId,
      'devices': devices,
    };
  }
}
