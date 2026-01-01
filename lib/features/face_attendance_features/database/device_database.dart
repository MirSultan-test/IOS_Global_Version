import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/device_model.dart';

class DeviceDatabase {
  static final DeviceDatabase _instance = DeviceDatabase._internal();
  static Database? _database;
  static Completer<Database>? _initCompleter;

  factory DeviceDatabase() {
    return _instance;
  }

  DeviceDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      _database = await _initDB();
      _initCompleter!.complete(_database!);
      return _database!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'devices.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> deleteDevicesDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'devices.db');

    await close();
    await deleteDatabase(path);
    print("✅ devices.db deleted at $path");
  }

  Future<void> _createDB(Database db, int version) async {
    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      await txn.execute('''
        CREATE TABLE devices(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          deviceName TEXT,
          macAddress TEXT,
          ipAddress TEXT,
          firmwareVersion TEXT,
          connectionStatus TEXT,
          lastSynced TEXT,
          storageAvailable TEXT,
          registeredEmployees TEXT,
          battery_percentage TINYINT UNSIGNED,
          createdAt TEXT
        )
      ''');

      // ✅ Batch for multiple index creation
      final batch = txn.batch();
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_macAddress ON devices(macAddress)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_deviceName ON devices(deviceName)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_connectionStatus ON devices(connectionStatus)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_lastSynced ON devices(lastSynced)'
      );
      await batch.commit(noResult: true);
    });
  }

  Future<void> insertOrUpdateDevice(DeviceModel device) async {
    final db = await database;

    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      final List<Map<String, dynamic>> existingDevice = await txn.query(
        'devices',
        where: 'macAddress = ?',
        whereArgs: [device.macAddress],
        limit: 1,
      );

      if (existingDevice.isNotEmpty) {
        // Device exists, perform an update but don't replace firmwareVersion
        await txn.update(
          'devices',
          {
            'deviceName': device.deviceName,
            'ipAddress': device.ipAddress,
            'connectionStatus': device.connectionStatus,
            'lastSynced': device.lastSynced,
            'storageAvailable': device.storageAvailable,
            'registeredEmployees': device.registeredEmployees,
            'battery_percentage': device.battery_percentage,
            'createdAt': device.createdAt,
          },
          where: 'macAddress = ?',
          whereArgs: [device.macAddress],
        );
      } else {
        // Device doesn't exist, perform an insert
        await txn.insert(
          'devices',
          device.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Insert or update multiple devices - ✅ Optimized with batch
  Future<void> insertOrUpdateMultipleDevices(List<DeviceModel> devices) async {
    if (devices.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      for (var device in devices) {
        final List<Map<String, dynamic>> existingDevice = await txn.query(
          'devices',
          where: 'macAddress = ?',
          whereArgs: [device.macAddress],
          limit: 1,
        );

        if (existingDevice.isNotEmpty) {
          await txn.update(
            'devices',
            {
              'deviceName': device.deviceName,
              'ipAddress': device.ipAddress,
              'connectionStatus': device.connectionStatus,
              'lastSynced': device.lastSynced,
              'storageAvailable': device.storageAvailable,
              'registeredEmployees': device.registeredEmployees,
              'battery_percentage': device.battery_percentage,
              'createdAt': device.createdAt,
            },
            where: 'macAddress = ?',
            whereArgs: [device.macAddress],
          );
        } else {
          await txn.insert(
            'devices',
            device.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  /// Bulk insert devices (when you know they don't exist) - ✅ Much faster
  Future<void> bulkInsertDevices(List<DeviceModel> devices) async {
    if (devices.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var device in devices) {
        batch.insert(
          'devices',
          device.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<DeviceModel>> getDevices() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      orderBy: 'deviceName ASC', // ✅ Add ordering for better UX
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  /// Get devices by connection status
  Future<List<DeviceModel>> getDevicesByStatus(String status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: 'connectionStatus = ?',
      whereArgs: [status],
      orderBy: 'deviceName ASC',
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  /// Get devices with low battery
  Future<List<DeviceModel>> getDevicesWithLowBattery(int threshold) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: 'battery_percentage <= ?',
      whereArgs: [threshold],
      orderBy: 'battery_percentage ASC',
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  Future<DeviceModel?> getDeviceByMac(String macAddress) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'devices',
      where: 'macAddress = ?',
      whereArgs: [macAddress],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return DeviceModel.fromMap(result.first);
    }
    return null;
  }

  Future<String?> getAdditionalNameByMacId(String macAddress) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'devices',
      where: 'macAddress = ?',
      whereArgs: [macAddress],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first['firmwareVersion'] as String?;
    }

    return null;
  }

  Future<String?> getNameByMacId(String macAddress) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'devices',
      where: 'macAddress = ?',
      whereArgs: [macAddress],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first['deviceName'] as String?;
    }

    return null;
  }

  Future<void> deleteDevice(String macId) async {
    final db = await database;
    await db.delete('devices', where: 'macAddress = ?', whereArgs: [macId]);
  }

  Future<void> deleteDeviceByMacAddress(String macAddress) async {
    final db = await database;
    await db.delete(
      'devices',
      where: 'macAddress = ?',
      whereArgs: [macAddress],
    );
  }

  /// Delete multiple devices by MAC addresses - ✅ Optimized with batch
  Future<void> deleteMultipleDevices(List<String> macAddresses) async {
    if (macAddresses.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var macAddress in macAddresses) {
        batch.delete(
          'devices',
          where: 'macAddress = ?',
          whereArgs: [macAddress],
        );
      }

      await batch.commit(noResult: true);
    });
  }

  Future<void> updateBatteryStatus(
      String macAddress, int batteryPercentage) async {
    final db = await database;
    try {
      await db.update(
        'devices',
        {'battery_percentage': batteryPercentage},
        where: 'macAddress = ?',
        whereArgs: [macAddress],
      );
    } catch (e) {
      print('Failed to update battery status: $e');
    }
  }

  /// Update battery status for multiple devices - ✅ Optimized with batch
  Future<void> updateMultipleBatteryStatuses(
      Map<String, int> batteryUpdates) async {
    if (batteryUpdates.isEmpty) return;

    final db = await database;

    try {
      await db.transaction((txn) async {
        final batch = txn.batch();

        batteryUpdates.forEach((macAddress, percentage) {
          batch.update(
            'devices',
            {'battery_percentage': percentage},
            where: 'macAddress = ?',
            whereArgs: [macAddress],
          );
        });

        await batch.commit(noResult: true);
      });
    } catch (e) {
      print('Failed to update battery statuses: $e');
    }
  }

  Future<void> updateTime(String macAddress, String time) async {
    final db = await database;
    try {
      await db.update(
        'devices',
        {'lastSynced': time},
        where: 'macAddress = ?',
        whereArgs: [macAddress],
      );
    } catch (e) {
      print('Failed to update time: $e');
    }
  }

  /// Update last synced time for multiple devices - ✅ Optimized with batch
  Future<void> updateMultipleSyncTimes(Map<String, String> timeUpdates) async {
    if (timeUpdates.isEmpty) return;

    final db = await database;

    try {
      await db.transaction((txn) async {
        final batch = txn.batch();

        timeUpdates.forEach((macAddress, time) {
          batch.update(
            'devices',
            {'lastSynced': time},
            where: 'macAddress = ?',
            whereArgs: [macAddress],
          );
        });

        await batch.commit(noResult: true);
      });
    } catch (e) {
      print('Failed to update sync times: $e');
    }
  }

  Future<void> updateFirmwareVersion(
      String macAddress, String newFirmwareVersion) async {
    final db = await database;
    await db.update(
      'devices',
      {'firmwareVersion': newFirmwareVersion},
      where: 'macAddress = ?',
      whereArgs: [macAddress],
    );
  }

  /// Update connection status
  Future<void> updateConnectionStatus(
      String macAddress, String status) async {
    final db = await database;
    try {
      await db.update(
        'devices',
        {'connectionStatus': status},
        where: 'macAddress = ?',
        whereArgs: [macAddress],
      );
    } catch (e) {
      print('Failed to update connection status: $e');
    }
  }

  /// Update connection status for multiple devices - ✅ Optimized with batch
  Future<void> updateMultipleConnectionStatuses(
      Map<String, String> statusUpdates) async {
    if (statusUpdates.isEmpty) return;

    final db = await database;

    try {
      await db.transaction((txn) async {
        final batch = txn.batch();

        statusUpdates.forEach((macAddress, status) {
          batch.update(
            'devices',
            {'connectionStatus': status},
            where: 'macAddress = ?',
            whereArgs: [macAddress],
          );
        });

        await batch.commit(noResult: true);
      });
    } catch (e) {
      print('Failed to update connection statuses: $e');
    }
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('devices');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }
  }
}