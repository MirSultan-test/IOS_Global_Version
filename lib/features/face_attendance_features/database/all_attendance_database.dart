import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/attendance_model.dart';

class AllAttendanceDatabase {
  static final AllAttendanceDatabase _instance =
  AllAttendanceDatabase._internal();

  factory AllAttendanceDatabase() => _instance;

  AllAttendanceDatabase._internal();

  static Database? _database;
  static const String _macIdsTable = 'mac_ids';
  static const String _attendanceTable = 'attendance';
  static const String _dateAttendanceTable = 'date_attendance';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'all_employee_attendances.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createMacTable,
    );
  }

  Future<void> _createMacTable(Database db, int version) async {
    await db.execute('''
          CREATE TABLE IF NOT EXISTS $_macIdsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            macId TEXT UNIQUE
          )
        ''');
  }

  Future<void> ensureMacIdInitialized(String macId) async {
    final db = await database;

    // ✅ Use transaction and LIMIT 1
    await db.transaction((txn) async {
      final result = await txn.query(
        _macIdsTable,
        where: 'macId = ?',
        whereArgs: [macId],
        limit: 1, // ← ADDED
      );

      if (result.isNotEmpty) {
        return;
      }

      await txn.insert(_macIdsTable, {"macId": macId});
      await _onCreate(txn, macId: macId); // ← Pass transaction
    });
  }

  /// Build full dynamic table name
  String _table(String macId, String baseName) => 'm${macId}_$baseName';

  Future<void> deleteEmployeeAttendanceDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'all_employee_attendances.db');

    await deleteDatabase(path);
    print("✅ all_employee_attendances.db deleted at $path");
  }

  // ✅ Accept DatabaseExecutor (can be Database or Transaction)
  Future<void> _onCreate(DatabaseExecutor db, {required String macId}) async {
    final attendanceTable = _table(macId, _attendanceTable);
    final dateAttendanceTable = _table(macId, _dateAttendanceTable);

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $attendanceTable (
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

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $dateAttendanceTable (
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

    // ✅ Fixed: Proper string interpolation and IF NOT EXISTS
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_${attendanceTable}_emp_date 
      ON $attendanceTable(empId, date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_${dateAttendanceTable}_emp_date 
      ON $dateAttendanceTable(empId, date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_${attendanceTable}_emp_date_mac 
      ON $attendanceTable(empId, date, macId)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_${dateAttendanceTable}_emp_date_mac 
      ON $dateAttendanceTable(empId, date, macId)
    ''');
  }

  // ✅ OPTIMIZED: Use UPSERT with conflict algorithm
  Future<int> insertOrUpdateAttendance(AttendanceModel model,
      {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      // Use INSERT OR REPLACE strategy - much faster!
      return await txn.insert(
        _table(macId, _attendanceTable),
        model.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // ✅ OPTIMIZED: Use UPSERT with conflict algorithm
  Future<int> insertOrUpdateDateWiseAttendance(AttendanceModel model,
      {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.insert(
        _table(macId, _dateAttendanceTable),
        model.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // ✅ OPTIMIZED: Use BATCH operations instead of loop
  Future<void> insertMultipleAttendances(List<AttendanceModel> attendances,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if any records have status = 'sync_need'
      final unsynced = await txn.query(
        _table(macId, _attendanceTable),
        where: 'status = ?',
        whereArgs: ['sync_need'],
        limit: 1, // ← Just need to know if ANY exist
      );

      if (unsynced.isNotEmpty) {
        throw Exception(
            'Cannot delete attendance records. There are unsynced records with status "sync_need".');
      }

      // ✅ Use batch for multiple inserts
      final batch = txn.batch();
      for (var model in attendances) {
        batch.insert(
          _table(macId, _attendanceTable),
          model.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  // ✅ OPTIMIZED: Use BATCH operations
  Future<void> insertMultipleAttendancesDateWise(
      List<AttendanceModel> attendances,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var model in attendances) {
        batch.insert(
          _table(macId, _dateAttendanceTable),
          model.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<AttendanceModel>> getAttendanceByEmpId({
    required String empId,
    required String macId,
  }) async {
    final db = await database;

    // ✅ Use transaction for consistency
    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'empId = ? AND macId = ?',
        whereArgs: [empId, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAttendanceDateWiseByEmpId(
      {required String empId, required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _dateAttendanceTable),
        where: 'empId = ? AND macId = ?',
        whereArgs: [empId, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAllAttendance({required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'macId = ?',
        whereArgs: [macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAllAttendanceFromAllDateWise(
      {required String macId, required String date}) async {
    final db = await database;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'macId = ? AND date = ?',
        whereArgs: [macId, date],
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAllAttendanceDateWise(
      {required String macId, required String date}) async {
    final db = await database;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _dateAttendanceTable),
        where: 'macId = ? AND date = ?',
        whereArgs: [macId, date],
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  // ✅ CRITICAL FIX: This is likely causing your 5397ms delay!
  Future<AttendanceModel?> getAttendanceByDateAndDateWise(String empId,
      DateTime date,
      {required String macId}) async {
    final db = await database;
    final String formattedDate = date.toIso8601String().split('T').first;

    // ✅ Use transaction and LIMIT 1
    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'empId = ? AND date = ? AND macId = ?',
        whereArgs: [empId, formattedDate, macId],
        limit: 1, // ← CRITICAL: Added LIMIT 1
      );

      if (maps.isNotEmpty) {
        return AttendanceModel.fromMap(maps.first);
      }
      return null;
    });
  }

  Future<List<AttendanceModel>> getAttendanceByDateRange(
      DateTime startDate, DateTime endDate,
      {required String macId}) async {
    final db = await database;

    final String formattedStartDate = startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'date >= ? AND date <= ? AND macId = ?',
        whereArgs: [formattedStartDate, formattedEndDate, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAttendanceByDateRangeFromDateWise(
      DateTime startDate, DateTime endDate,
      {required String macId}) async {
    final db = await database;

    final String formattedStartDate = startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _dateAttendanceTable),
        where: 'date >= ? AND date <= ? AND macId = ?',
        whereArgs: [formattedStartDate, formattedEndDate, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAttendanceByEmployeeIdAndDateRange(
      String empId, DateTime startDate, DateTime endDate,
      {required String macId}) async {
    final db = await database;

    final String formattedStartDate = startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _attendanceTable),
        where: 'empId = ? AND date >= ? AND date <= ? AND macId = ?',
        whereArgs: [empId, formattedStartDate, formattedEndDate, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>>
  getAttendanceByEmployeeIdAndDateRangeFromDateWise(
      String empId, DateTime startDate, DateTime endDate,
      {required String macId}) async {
    final db = await database;

    final String formattedStartDate = startDate.toIso8601String().split('T').first;
    final String formattedEndDate = endDate.toIso8601String().split('T').first;

    return await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        _table(macId, _dateAttendanceTable),
        where: 'empId = ? AND date >= ? AND date <= ? AND macId = ?',
        whereArgs: [empId, formattedStartDate, formattedEndDate, macId],
        orderBy: 'date DESC',
      );
      return maps.map((map) => AttendanceModel.fromMap(map)).toList();
    });
  }

  Future<List<AttendanceModel>> getAttendanceByEmployeeId(String empId,
      {required String macId}) async {
    return await getAttendanceByEmpId(empId: empId, macId: macId);
  }

  Future<List<AttendanceModel>> getAttendanceByEmployeeIdFromDateWise(
      String empId,
      {required String macId}) async {
    return await getAttendanceDateWiseByEmpId(empId: empId, macId: macId);
  }

  // ✅ OPTIMIZED: Use transaction
  Future<void> updateCheckInByEmpDateMacId({
    required String empId,
    required String date,
    required String macId,
    required String updatedCheckInJson,
    required String updatedCheckOutJson,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.update(
        _table(macId, _attendanceTable),
        {
          'checkIn': updatedCheckInJson,
          'checkOut': updatedCheckOutJson,
          'status': "sync_need",
        },
        where: 'empId = ? AND date = ? AND macId = ?',
        whereArgs: [empId, date, macId],
      );
    });
  }

  // ✅ OPTIMIZED: Combine two updates into one transaction
  Future<void> changethestatustoSynced({
    required String empId,
    required String date,
    required String macId,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      // Combine both updates in single transaction
      await txn.update(
        _table(macId, _attendanceTable),
        {
          'checkOut': null,
          'status': "synced",
        },
        where: 'empId = ? AND date = ? AND macId = ?',
        whereArgs: [empId, date, macId],
      );
    });
  }

  Future<void> clearAllAttendanceTables() async {
    final db = await database;

    await db.transaction((txn) async {
      // Get all macIds
      final macRows = await txn.query(_macIdsTable);
      final macIds = macRows.map((row) => row['macId'] as String).toList();

      // Use batch for multiple deletes
      final batch = txn.batch();
      for (final macId in macIds) {
        print("Deleting tables for macIdAtten: $macId");
        batch.delete(_table(macId, _attendanceTable));
        batch.delete(_table(macId, _dateAttendanceTable));
      }
      await batch.commit(noResult: true);
    });

    print('✅ All attendance tables cleared');
  }
}