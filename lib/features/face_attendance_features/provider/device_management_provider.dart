import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/device_database.dart';
import '../models/device_model.dart';
import '../services/admin_login_service.dart';

class DeviceManagementProvider extends ChangeNotifier {
  final adminApiService = AdminLoginService();
  List<DeviceModel> _deviceList = [];
  String? _activeDeviceMac;

  List<DeviceModel> get deviceList => _deviceList;

  String? get activeDeviceMac => _activeDeviceMac;

  Future<void> loadDevices(String macId) async {
    _deviceList = await DeviceDatabase().getDevices();
    await _loadActiveDeviceMac();
    notifyListeners();
  }

  Future<void> getAllDevicesFromApi(String macId,{String? adminEmail}) async {
    try{
      final List<DeviceModel> now =
      await adminApiService.getOnlyDevicesConnectWithTheDevice(macId, adminEmail: adminEmail);

      print('Devices from API: ${now.length}:${now.map((d) => d.deviceName).join(', ')}');

      // await DeviceDatabase().clearAll();
      for (var device in now) {
        await DeviceDatabase().insertOrUpdateDevice(device);
      }
    }catch(e)
    {
      print('hi');
    }
    // print('AllDeviceInserted: ${now.length}');
    await loadDevices(macId);
    notifyListeners();
  }

  Future<void> addDevice(DeviceModel device) async {
    await adminApiService.adminAssignDevice(device);

    await loadDevices(FaceLocalData.adminMacId);
    if (_deviceList.length == 1) {
      await setActiveDeviceByMac(device.macAddress!);
    }
    notifyListeners();
  }

  Future<void> removeDeviceByMac(String macAddress) async {
    // await DeviceDatabase().deleteDevice(macAddress);
    // _deviceList.removeWhere((d) => d.macAddress == macAddress);

    await DeviceDatabase().deleteDevice(macAddress);
    await adminApiService.adminRemoveDevice(macAddress);

    if (_activeDeviceMac == macAddress) {
      _activeDeviceMac =
          _deviceList.isNotEmpty ? _deviceList.first.macAddress : null;
      await _saveActiveDeviceMac();
    }
    await loadDevices(macAddress);
    notifyListeners();
  }

  Future<void> setPercentage(String macId, int value) async {
    await DeviceDatabase().updateBatteryStatus(macId, value);
    await loadDevices(macId);
  }

  int getPercentage(String macId) {
    try {
      final device = _deviceList.firstWhere((d) => d.macAddress == macId);
      int percentage = device.battery_percentage ?? 100;
      print('Battery Percentage: $percentage%');
    } catch (e) {
      print('Device with macId $macId not found');
    }
    return 100;
  }

  Future<void> setTime(String macId, String time) async {
    await DeviceDatabase().updateTime(macId, time);
    await loadDevices(macId);
  }

  bool isDeviceActive(String macId) {
    return _activeDeviceMac == macId;
  }

  DeviceModel? getActiveDevice() {
    return _deviceList.firstWhere(
      (device) => device.macAddress == _activeDeviceMac,
    );
  }

  bool hasActiveDevice() {
    return _activeDeviceMac != null &&
        _deviceList.any((d) => d.macAddress == _activeDeviceMac);
  }

  Future<void> setActiveDeviceByMac(String macId) async {
    if (_deviceList.any((d) => d.macAddress == macId)) {
      _activeDeviceMac = macId;
      await _saveActiveDeviceMac();
      notifyListeners();
    }
  }

  Future<String?> switchToAnotherDevice(String currentMac) async {
    final others =
        _deviceList.where((d) => d.macAddress != currentMac).toList();
    if (others.isNotEmpty) {
      await setActiveDeviceByMac(others.first.macAddress!);
      return others.first.macAddress;
    }
    return null;
  }

  String? getActiveDeviceMacAddress() => _activeDeviceMac;

  String? getActiveDeviceName() {
    final device = getActiveDevice();
    return device?.deviceName;
  }

  Future<void> deactivateAllDevices() async {
    _activeDeviceMac = null;
    await _saveActiveDeviceMac();
    notifyListeners();
  }

  Future<void> _loadActiveDeviceMac() async {
    // print('loadMac');
    final prefs = await SharedPreferences.getInstance();
    _activeDeviceMac = prefs.getString('active_device_mac');

    if (_activeDeviceMac == null ||
        !_deviceList.any((d) => d.macAddress == _activeDeviceMac)) {
      _activeDeviceMac =
          _deviceList.isNotEmpty ? _deviceList.first.macAddress : null;
      await _saveActiveDeviceMac();
    }
    else
      {

        _activeDeviceMac = FaceLocalData.adminMacId;
        await _saveActiveDeviceMac();
        // print('else:loadMac');
      }
    // print('end:loadMac');

  }

  Future<void> _saveActiveDeviceMac() async {
    final prefs = await SharedPreferences.getInstance();
    if (_activeDeviceMac != null) {
      await prefs.setString('active_device_mac', _activeDeviceMac!);
    } else {
      await prefs.remove('active_device_mac');
    }
  }

  Future<void> switchToOther() async {
    if (_deviceList.isNotEmpty) {
      final firstMac = _deviceList.first.macAddress;
      if (firstMac != null) {
        await setActiveDeviceByMac(firstMac);
        print('Switched to first available device: $firstMac');
      }
    } else {
      print('No devices available to switch.');
    }
  }

  Future<void> initializeActiveDevice() async {
    await loadDevices(FaceLocalData.adminMacId);
    if (!hasActiveDevice() && _deviceList.isNotEmpty) {
      await setActiveDeviceByMac(FaceLocalData.adminMacId);
    }
  }

  int get deviceCount => _deviceList.length;

  bool get isEmpty => _deviceList.isEmpty;

  bool get isNotEmpty => _deviceList.isNotEmpty;
}
