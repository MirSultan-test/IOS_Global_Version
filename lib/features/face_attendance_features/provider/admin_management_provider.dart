import 'package:com.grozziie.printer/features/face_attendance_features/models/admin_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/device_model.dart';
import 'package:flutter/foundation.dart';

import '../../../utility/local_storage/local_data.dart';
import '../database/all_admin_database.dart';
import '../localData/face_localdata.dart';
import '../services/admin_login_service.dart';

class AdminManagementProvider with ChangeNotifier {
  final adminApiService = AdminLoginService();

  final adminDatabase = AdminDatabase();

  List<AdminModel> _admins = [];

  List<AdminModel> get admins => _admins;

  AdminModel? getAdminById(String id) {
    try {
      return _admins.firstWhere((admin) => admin.id == id);
    } catch (e) {
      return null;
    }
  }

  void addAdmin(AdminModel admin) {
    _admins.add(admin);
    notifyListeners();
  }

  void removeAdmin(int adminId) {
    _admins.removeWhere((admin) => admin.id == adminId);
    notifyListeners();
  }

  void addDeviceToAdmin(String adminId, DeviceModel device) {
    final admin = getAdminById(adminId);
    if (admin != null) {
      admin.devices?.add(device);
      notifyListeners();
    }
  }

  void removeDeviceFromAdmin(String adminId, int deviceId) {
    final admin = getAdminById(adminId);
    if (admin != null) {
      admin.devices?.removeWhere((device) => device.id == deviceId);
      notifyListeners();
    }
  }

  Future<void> RemoveThisAdminToThisDevice(
      List<AdminModel> adminModels, String macId) async {
    for (AdminModel aM in adminModels) {
      print('Removing admin: ${aM.email} from device with MAC ID: $macId');
      // Assuming adminApiService.adminRemoveAdminfromDevice is a method that removes an admin from a device
      if (aM.email == LocalData.userEmail) {
        FaceLocalData.isCurrentAdmin = true;
        continue;
      } else {
        await adminApiService.adminRemoveAdminfromDevice(
            adminEmail: aM.email!, macId: macId);
      }
    }
    if (FaceLocalData.isCurrentAdmin) {
      print('currentAdmin:1');
      await adminApiService.adminRemoveAdminfromDevice(
          adminEmail: LocalData.userEmail, macId: macId);
    }

    await LoadAdmins(macId);
  }

  Future<void> LoadAdmins(String macId) async {
    try {
      _admins = await adminApiService.getAllAdmins();
      await adminDatabase.clearAll();
      await adminDatabase.insertMultipleAdmins(_admins);
      for(var _admin in _admins) {
        if (_admin.email?.toLowerCase()== LocalData.userEmail.toLowerCase()) {
          await adminDatabase.insertCurrentAdmin(_admin);
        }
      }

    } catch (e) {
      _admins = await adminDatabase.getAllAdmins();
      for(var _admin in _admins) {
        if (_admin.email?.toLowerCase()== LocalData.userEmail.toLowerCase()) {
          await adminDatabase.insertCurrentAdmin(_admin);
        }
      }

      print('Error loading admins: $e');
    }
    notifyListeners();
  }

  Future<void> LoadAdminsOffline(String macId) async {
      _admins = await adminDatabase.getAllAdmins();
      for(var _admin in _admins) {
        if (_admin.email?.toLowerCase()== LocalData.userEmail.toLowerCase()) {
          await adminDatabase.insertCurrentAdmin(_admin);
        }
      }


    notifyListeners();
  }
}
