// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
// import '../models/payPeriodModel.dart';
// import '../models/payperiod.dart';
//
// class PayPeriodDatabase {
//   static final PayPeriodDatabase _instance = PayPeriodDatabase._internal();
//   factory PayPeriodDatabase() => _instance;
//   PayPeriodDatabase._internal();
//
//   static Database? _db;
//
//   Future<Database> get database async {
//     if (_db != null) return _db!;
//     _db = await _initDB();
//     return _db!;
//   }
//
//   Future<Database> _initDB() async {
//     final path = join(await getDatabasesPath(), 'pay_period_database.db');
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _onCreate,
//     );
//   }
//
//   /// Delete the whole database file
//   Future<void> deletePayPeriodDatabase() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'pay_period_database.db');
//     await deleteDatabase(path);
//     print("✅ pay_period_database.db deleted at $path");
//   }
//
//   /// Create table
//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE pay_periods (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         payPeriod TEXT,
//         deviceMAC TEXT
//       )
//     ''');
//   }
//
//   /// Insert or update (Upsert) based on deviceMAC + payPeriod
//   Future<void> insertOrUpdatePeriod(PayPeriodModel period) async {
//     final db = await database;
//
//     // Check if a record exists with same deviceMAC + payPeriod
//     final existing = await db.query(
//       'pay_periods',
//       where: 'deviceMAC = ? AND payPeriod = ?',
//       whereArgs: [period.deviceMAC, period.payPeriod],
//     );
//
//     if (existing.isNotEmpty) {
//       final id = existing.first['id'] as int;
//       await db.update(
//         'pay_periods',
//         period.toMap(),
//         where: 'id = ?',
//         whereArgs: [id],
//       );
//     } else {
//       await db.insert('pay_periods', period.toMap());
//     }
//   }
//
//   /// Insert multiple periods using single upsert logic
//   Future<void> insertMultiplePeriods(List<PayPeriodModel> periods) async {
//     for (var period in periods) {
//       await insertOrUpdatePeriod(period);
//     }
//     // print("✅ Inserted/Updated ${periods.length} pay periods.");
//   }
//
//   /// Get periods by deviceMAC
//   Future<List<PayPeriodModel>> getPeriodsByMac(String macId) async {
//     final db = await database;
//     final maps = await db.query(
//       'pay_periods',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     return maps.map((map) => PayPeriodModel.fromMap(map)).toList();
//   }
//
//   /// Delete by ID
//   Future<void> deletePeriod(int id) async {
//     final db = await database;
//     await db.delete(
//       'pay_periods',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   /// Delete by MAC ID
//   Future<void> deletePeriodsByMac(String macId) async {
//     final db = await database;
//     final count = await db.delete(
//       'pay_periods',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     // print("🗑️ Deleted $count pay periods for deviceMAC=$macId");
//   }
//
//   /// Clear all
//   Future<void> clearAll() async {
//     final db = await database;
//     await db.delete('pay_periods');
//     // print("✅ Pay periods table cleared.");
//   }
// }
