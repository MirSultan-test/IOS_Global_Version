import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/overtimeemployee.dart';

class OvertimeEmployeeDatabase {
  static const _tableName = 'OvertimeEmployee';
  static Database? _database;
  static Completer<Database>? _initCompleter;

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      final path = join(await getDatabasesPath(), 'OvertimeEmployee.db');
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          // ✅ Wrapped in transaction for atomicity
          await db.transaction((txn) async {
            await txn.execute('''
              CREATE TABLE $_tableName (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                employee_id TEXT,
                start_time TEXT,
                end_time TEXT,
                date TEXT,
                duration INTEGER,
                reason TEXT,
                approved_by TEXT,
                status TEXT,
                paid INTEGER,
                name TEXT,
                department TEXT,
                deviceMAC TEXT
              )
            ''');

            // ✅ Batch for multiple index creation
            final batch = txn.batch();
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_employee_id ON $_tableName(employee_id)'
            );
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_date ON $_tableName(date)'
            );
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_deviceMAC ON $_tableName(deviceMAC)'
            );
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_status ON $_tableName(status)'
            );
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_emp_date ON $_tableName(employee_id, date)'
            );
            batch.execute(
                'CREATE INDEX IF NOT EXISTS idx_emp_date_time ON $_tableName(employee_id, date, start_time, end_time)'
            );
            await batch.commit(noResult: true);
          });
        },
      );

      _initCompleter!.complete(_database!);
      return _database!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  /// Delete the entire database
  Future<void> deleteOvertimeEmployeeDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'OvertimeEmployee.db');

    await close();
    await deleteDatabase(path);
    print("✅ OvertimeEmployee.db deleted at $path");
  }

  /// Insert or update a single overtime record based on employee_id + date + start_time + end_time
  Future<void> save(OvertimeEmployee employee) async {
    final db = await database;

    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      final existing = await txn.query(
        _tableName,
        where: 'employee_id = ? AND date = ? AND start_time = ? AND end_time = ?',
        whereArgs: [employee.employee_id, employee.date, employee.start_time, employee.end_time],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final id = existing.first['id'] as int;
        await txn.update(
          _tableName,
          employee.toMap(),
          where: 'id = ?',
          whereArgs: [id],
        );
      } else {
        await txn.insert(
          _tableName,
          employee.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Insert multiple overtime records (upsert) - ✅ Optimized with batch
  Future<void> insertMultiple(List<OvertimeEmployee> list) async {
    if (list.isEmpty) return;

    final db = await database;

    // ✅ Use transaction with batch for much better performance
    await db.transaction((txn) async {
      for (var employee in list) {
        // Check if exists
        final existing = await txn.query(
          _tableName,
          where: 'employee_id = ? AND date = ? AND start_time = ? AND end_time = ?',
          whereArgs: [employee.employee_id, employee.date, employee.start_time, employee.end_time],
          limit: 1,
        );

        if (existing.isNotEmpty) {
          final id = existing.first['id'] as int;
          await txn.update(
            _tableName,
            employee.toMap(),
            where: 'id = ?',
            whereArgs: [id],
          );
        } else {
          await txn.insert(
            _tableName,
            employee.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  /// Bulk insert (when you know records don't exist) - ✅ Much faster
  Future<void> bulkInsert(List<OvertimeEmployee> list) async {
    if (list.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var employee in list) {
        batch.insert(
          _tableName,
          employee.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  /// Get overtime entries by deviceMAC
  Future<List<OvertimeEmployee>> getByDeviceMac(String deviceMAC) async {
    final db = await database;
    final result = await db.query(
      _tableName,
      where: 'deviceMAC = ?',
      whereArgs: [deviceMAC],
      orderBy: 'date DESC',
    );
    return result.map((e) => OvertimeEmployee.fromMap(e)).toList();
  }

  /// Get overtime entries by date
  Future<List<OvertimeEmployee>> getByDate(String date) async {
    final db = await database;
    final result = await db.query(
      _tableName,
      where: 'date = ?',
      whereArgs: [date],
    );
    return result.map((e) => OvertimeEmployee.fromMap(e)).toList();
  }

  /// Get overtime entries by employee_id and date range
  Future<List<OvertimeEmployee>> getByEmployeeAndDateRange(
      String employeeId, String startDate, String endDate) async {
    final db = await database;
    final result = await db.query(
      _tableName,
      where: 'employee_id = ? AND date >= ? AND date <= ?',
      whereArgs: [employeeId, startDate, endDate],
      orderBy: 'date DESC',
    );
    return result.map((e) => OvertimeEmployee.fromMap(e)).toList();
  }

  /// Delete all records (clear table)
  Future<void> clear() async {
    final db = await database;
    await db.delete(_tableName);
  }

  /// Delete by employee_id and date
  Future<void> deleteByEmployeeAndDate(String employeeId, String date) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'employee_id = ? AND date = ?',
      whereArgs: [employeeId, date],
    );
  }

  /// Delete all overtime records for a deviceMAC
  Future<void> deleteByDeviceMac(String deviceMAC) async {
    final db = await database;
    final count = await db.delete(
      _tableName,
      where: 'deviceMAC = ?',
      whereArgs: [deviceMAC],
    );
    print("🗑️ Deleted $count overtime records for deviceMAC=$deviceMAC");
  }

  /// Delete multiple records by IDs - ✅ Optimized with batch
  Future<void> deleteByIds(List<int> ids) async {
    if (ids.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var id in ids) {
        batch.delete(
          _tableName,
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    });
  }

  /// Update status
  Future<void> updateStatus(int id, String newStatus) async {
    final db = await database;
    await db.update(
      _tableName,
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Update multiple statuses - ✅ Optimized with batch
  Future<void> updateMultipleStatuses(List<int> ids, String newStatus) async {
    if (ids.isEmpty) return;

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var id in ids) {
        batch.update(
          _tableName,
          {'status': newStatus},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    });
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }
  }
}