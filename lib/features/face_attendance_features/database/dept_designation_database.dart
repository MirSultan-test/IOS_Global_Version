import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/dept_designation_row.dart';

class DeptDesignationDatabase {
  static final DeptDesignationDatabase instance = DeptDesignationDatabase._init();
  static Database? _database;

  DeptDesignationDatabase._init();

  factory DeptDesignationDatabase() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dept_designation.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> deleteDeptDesignationDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dept_designation.db');
    await deleteDatabase(path);
    print("✅ dept_designation.db deleted at $path");
  }

  Future _createDB(Database db, int version) async {
    // onCreate is already wrapped in a transaction internally
    await db.execute('''
      CREATE TABLE dept_designation (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        departmentId INTEGER NOT NULL UNIQUE,
        department TEXT NOT NULL,
        designation TEXT NOT NULL
      )
    ''');
  }

  /// Insert or update based on departmentId
  Future<void> insertOrUpdateDesignation(DeptDesignationRow row) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // Check if a designation for this department already exists
      final existing = await txn.query(
        'dept_designation',
        where: 'departmentId = ?',
        whereArgs: [row.departmentId],
      );

      if (existing.isNotEmpty) {
        // Update the existing row
        final id = existing.first['id'] as int;
        await txn.update(
          'dept_designation',
          row.toMap(),
          where: 'id = ?',
          whereArgs: [id],
        );
      } else {
        // Insert new row if not exists
        await txn.insert(
          'dept_designation',
          row.toMap(),
        );
      }
    });
  }


  /// Get single row by departmentId
  Future<DeptDesignationRow?> getByDepartmentId(int departmentId) async {
    final db = await instance.database;
    final maps = await db.query(
      'dept_designation',
      where: 'departmentId = ?',
      whereArgs: [departmentId],
    );
    if (maps.isNotEmpty) {
      return DeptDesignationRow.fromMap(maps.first);
    }
    return null;
  }

  /// Update row based on departmentId
  Future<int> updateDeptDesignation(DeptDesignationRow row) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      return await txn.update(
        'dept_designation',
        row.toMap(),
        where: 'departmentId = ?',
        whereArgs: [row.departmentId],
      );
    });
  }


  /// Clear all data
  Future<int> clearAllData() async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      return await txn.delete('dept_designation');
    });
  }

  /// Close DB
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}