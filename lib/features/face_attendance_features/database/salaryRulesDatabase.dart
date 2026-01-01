import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/salaryRules.dart';

class SalaryRulesDatabase {
  static final SalaryRulesDatabase _instance = SalaryRulesDatabase._internal();
  factory SalaryRulesDatabase() => _instance;
  SalaryRulesDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'salary_rules_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Delete the whole database file
  Future<void> deleteSalaryRulesDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'salary_rules_database.db');
    await deleteDatabase(path);
    print("✅ salary_rules_database.db deleted at $path");
  }

  /// Table creation
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE salary_rules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        salaryRules TEXT,
        deviceMAC TEXT
      )
    ''');
  }

  /// Insert or update (Upsert) using model based on deviceMAC + salaryRules
  Future<void> insertOrUpdateRule(SalaryRules rule) async {
    final db = await database;

    // Check if a record already exists with the same deviceMAC and salaryRules
    final existing = await db.query(
      'salary_rules',
      where: 'deviceMAC = ? AND salaryRules = ?',
      whereArgs: [rule.deviceMAC, rule.salaryRules],
    );

    if (existing.isNotEmpty) {
      // If exists, update using its id
      final id = existing.first['id'] as int;
      await db.update(
        'salary_rules',
        rule.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      // Insert as new
      await db.insert('salary_rules', rule.toMap());
    }
  }


  /// Insert multiple rules (upsert) using model
  Future<void> insertMultipleRules(List<SalaryRules> rules) async {
    for (var rule in rules) {
      await insertOrUpdateRule(rule); // call the single upsert method
    }
    // print("✅ Inserted/Updated ${rules.length} salary rules.");
  }


  /// Get rules by deviceMAC (returns model list)
  Future<List<SalaryRules>> getRulesByMac(String macId) async {
    final db = await database;
    final maps = await db.query(
      'salary_rules',
      where: 'deviceMAC = ?',
      whereArgs: [macId],
    );
    return maps.map((map) => SalaryRules.fromMap(map)).toList();
  }

  /// Delete by ID
  Future<void> deleteRule(int id) async {
    final db = await database;
    await db.delete(
      'salary_rules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete by MAC ID
  Future<void> deleteRulesByMac(String macId) async {
    final db = await database;
    final count = await db.delete(
      'salary_rules',
      where: 'deviceMAC = ?',
      whereArgs: [macId],
    );
    print("🗑️ Deleted $count salary rules for deviceMAC=$macId");
  }

  /// Clear all rules
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('salary_rules');
    print("✅ Salary rules table cleared.");
  }
}
