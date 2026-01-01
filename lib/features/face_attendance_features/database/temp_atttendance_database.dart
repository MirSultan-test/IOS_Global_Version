import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../../utility/snackbar_toast/snack_bar.dart';
import '../models/attendance_model.dart';

class TempAttendanceDatabase {
  static final TempAttendanceDatabase _instance =
  TempAttendanceDatabase._internal();

  factory TempAttendanceDatabase() => _instance;

  TempAttendanceDatabase._internal();

  static Database? _database;
  static Completer<Database>? _initCompleter;

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      _database = await _initDatabase();
      _initCompleter!.complete(_database!);
      return _database!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'temp_employee.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> deleteEachEmployeeDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'temp_employee.db');

    // ✅ Close database before deleting
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }

    await deleteDatabase(path);
    print("✅ Deleted: temp_employee.db at $path");
  }

  Future<void> _onCreate(Database db, int version) async {
    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      await txn.execute('''
        CREATE TABLE attendance (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          empId TEXT NOT NULL,
          date TEXT NOT NULL,
          checkIn TEXT,
          checkOut TEXT,
          lunchTimeCheckIn TEXT,
          lunchTimeCheckOut TEXT,
          status TEXT,
          macId TEXT
        )
      ''');

      await txn.execute('CREATE INDEX idx_emp_date ON attendance(empId, date)');
    });
  }

  Future<int> insertAttendance(AttendanceModel model) async {
    final db = await database;
    return await db.insert('attendance', model.toMap());
  }

  Future<void> insertMultipleAttendances(
      List<AttendanceModel> attendances) async {
    final db = await database;

    // ✅ Wrapped entire operation in transaction for atomicity
    await db.transaction((txn) async {
      // Check if any records have status = 'sync_need'
      final unsynced = await txn.query(
        'attendance',
        where: 'status = ?',
        whereArgs: ['sync_need'],
      );

      if (unsynced.isNotEmpty) {
        throw Exception('Cannot delete attendance records. There are unsynced records with status "sync_need".');
      }

      // First, delete all existing attendance records
      await txn.delete('attendance');

      // Then use a batch insert for the new data
      final batch = txn.batch();

      for (var model in attendances) {
        batch.insert('attendance', model.toMap());
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<AttendanceModel>> getAttendanceByEmpId(String empId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'macId = ?',
      whereArgs: [empId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }

  Future<List<AttendanceModel>> getAllAttendance({required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'macId = ?',
      whereArgs: [macId],
    );

    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }

  Future<AttendanceModel?> getAttendanceByDate(
      String empId, DateTime date) async {
    final db = await database;
    final String formattedDate = date.toIso8601String().split('T').first;

    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, formattedDate],
    );

    if (maps.isNotEmpty) {
      return AttendanceModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<AttendanceModel>> getAttendanceByDateRange(
      DateTime startDate, DateTime endDate) async {
    final db = await database;

    final String formattedStartDate =
        startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'date >= ? AND date <= ?',
      whereArgs: [formattedStartDate, formattedEndDate],
      orderBy: 'date DESC',
    );

    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }

  Future<List<AttendanceModel>> getAttendanceByEmployeeIdAndDateRange(
      String empId, DateTime startDate, DateTime endDate) async {
    final db = await database;

    final String formattedStartDate =
        startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    final List<Map<String, dynamic>> maps = await db.query(
      'attendance',
      where: 'empId = ? AND date >= ? AND date <= ?',
      whereArgs: [empId, formattedStartDate, formattedEndDate],
      orderBy: 'date DESC',
    );

    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }

  Future<List<AttendanceModel>> getAttendanceByEmployeeId(String empId) async {
    return await getAttendanceByEmpId(empId);
  }

  Future<void> updateCheckInByEmpDateMacId({
    required String empId,
    required String date,
    required String macId,
    required String updatedCheckInJson,
  }) async {
    final db = await database;

    await db.update(
      'attendance',
      {
        'checkIn': updatedCheckInJson,
        'status': "sync_need",
      },
      where: 'empId = ? AND date = ? AND macId = ?',
      whereArgs: [empId, date, macId],
    );
  }

  Future<void> changethestatustoSynced({
    required String empId,
    required String date,
    required String macId,
  }) async {
    final db = await database;

    await db.update(
      'attendance',
      {
        'status': "synced",
      },
      where: 'empId = ? AND date = ? AND macId = ?',
      whereArgs: [empId, date, macId],
    );
  }

  Future<void> clearAttendanceTable() async {
    final db = await database;

    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      final unsynced = await txn.query(
        'attendance',
        where: 'status = ?',
        whereArgs: ['sync_need'],
      );

      if (unsynced.isNotEmpty) {
        throw Exception('Cannot delete attendance records. There are unsynced records with status "sync_need".');
      }

      await txn.delete('attendance');
      print('✅ All records from "attendance" table deleted.');
    });
  }

  // ✅ Added close method to properly cleanup
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }
  }
}