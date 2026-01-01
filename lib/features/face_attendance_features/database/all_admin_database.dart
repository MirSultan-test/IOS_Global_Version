import 'dart:convert'; // For jsonEncode / jsonDecode
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/admin_model.dart';
import '../models/device_model.dart';

class AdminDatabase {

  static final AdminDatabase _instance = AdminDatabase._internal();
  factory AdminDatabase() => _instance;
  AdminDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'admin_details.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        photoUrl TEXT,
        macId TEXT,
        devices TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE current_admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        photoUrl TEXT,
        macId TEXT,
        devices TEXT
      )
    ''');
  }


  /// Inserts a single admin record into the database.
  /// Converts the list of devices to a JSON string for storage.
  /// Returns the inserted row id.
  Future<int> insertAdmin(AdminModel admin) async {
    final db = await database;

    // Convert devices list to JSON string
    String devicesJson = jsonEncode(
      admin.devices?.map((device) => device.toMap()).toList() ?? [],
    );

    // Insert admin data into the 'admins' table
    return await db.insert('admins', {
      'name': admin.name,
      'email': admin.email,
      'photoUrl': admin.photoUrl,
      'macId': admin.macId,
      'devices': devicesJson,
    });
  }

  Future<int> insertCurrentAdmin(AdminModel admin) async {
    final db = await database;

    // Convert devices list to JSON string
    String devicesJson = jsonEncode(
      admin.devices?.map((device) => device.toMap()).toList() ?? [],
    );

    // Insert admin data into the 'admins' table
    return await db.insert('current_admins', {
      'name': admin.name,
      'email': admin.email,
      'photoUrl': admin.photoUrl,
      'macId': admin.macId,
      'devices': devicesJson,
    });
  }


  /// Inserts multiple admin records into the database.
  /// Clears all existing admin records before inserting the new list.
  /// Each admin's devices list is converted to a JSON string for storage.
  Future<void> insertMultipleAdmins(List<AdminModel> admins) async {
    final db = await database;
    await clearAll(); // Remove all existing admins before inserting new ones

    for (var admin in admins) {
      // Convert devices list to JSON string
      String devicesJson = jsonEncode(
        admin.devices?.map((device) => device.toMap()).toList() ?? [],
      );

      // Insert each admin into the 'admins' table
      await db.insert('admins', {
        'name': admin.name,
        'email': admin.email,
        'photoUrl': admin.photoUrl,
        'macId': admin.macId,
        'devices': devicesJson,
      });
    }
  }



  //  Get All Admins
  Future<List<AdminModel>> getAllAdmins() async {
    final db = await database;

    final adminMaps = await db.query('admins');

    return adminMaps.map((map) {
      List<DeviceModel> devices = [];

      if (map['devices'] != null && map['devices'].toString().isNotEmpty) {
        final decoded = jsonDecode(map['devices'].toString());
        devices = (decoded as List)
            .map((e) => DeviceModel.fromMap(e))
            .toList();
      }

      return AdminModel(
        id: map['id'] as int,
        name: map['name'].toString(),
        email: map['email'].toString(),
        photoUrl: map['photoUrl'].toString(),
        macId: map['macId'].toString(),
        devices: devices,
      );
    }).toList();
  }
  //  Get All Admins
  Future<List<AdminModel>> getCurrentAdmin() async {
    final db = await database;

    final adminMaps = await db.query('current_admins');

    return adminMaps.map((map) {
      List<DeviceModel> devices = [];

      if (map['devices'] != null && map['devices'].toString().isNotEmpty) {
        final decoded = jsonDecode(map['devices'].toString());
        devices = (decoded as List)
            .map((e) => DeviceModel.fromMap(e))
            .toList();
      }

      return AdminModel(
        id: map['id'] as int,
        name: map['name'].toString(),
        email: map['email'].toString(),
        photoUrl: map['photoUrl'].toString(),
        macId: map['macId'].toString(),
        devices: devices,
      );
    }).toList();
  }

  //  Update Admin
  Future<void> updateAdmin(AdminModel admin) async {
    final db = await database;

    String devicesJson = jsonEncode(
      admin.devices?.map((device) => device.toMap()).toList() ?? [],
    );

    await db.update(
      'admins',
      {
        'name': admin.name,
        'email': admin.email,
        'photoUrl': admin.photoUrl,
        'macId': admin.macId,
        'devices': devicesJson,
      },
      where: 'id = ?',
      whereArgs: [admin.id],
    );
  }

  //  Update Admin
  Future<void> updateCurrentAdmin(AdminModel admin) async {
    final db = await database;

    String devicesJson = jsonEncode(
      admin.devices?.map((device) => device.toMap()).toList() ?? [],
    );

    await db.update(
      'current_admins',
      {
        'name': admin.name,
        'email': admin.email,
        'photoUrl': admin.photoUrl,
        'macId': admin.macId,
        'devices': devicesJson,
      },
      where: 'id = ?',
      whereArgs: [admin.id],
    );
  }

  //  Delete Admin
  Future<void> deleteAdmin(int adminId) async {
    final db = await database;
    await db.delete(
      'admins',
      where: 'id = ?',
      whereArgs: [adminId],
    );
  }

  //  Delete Admin
  Future<void> deleteCurrentAdmin(int adminId) async {
    final db = await database;
    await db.delete(
      'current_admins',
      where: 'id = ?',
      whereArgs: [adminId],
    );
  }

  //  Clear All
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('admins');
    await db.delete('current_admins');
    print(" Admin table cleared.");
  }
}