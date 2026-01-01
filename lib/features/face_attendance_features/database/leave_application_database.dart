// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
// import '../models/leave_application.dart';
//
// class LeaveApplicationDatabase {
//   static final LeaveApplicationDatabase _instance = LeaveApplicationDatabase._internal();
//   factory LeaveApplicationDatabase() => _instance;
//   LeaveApplicationDatabase._internal();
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
//     final path = join(await getDatabasesPath(), 'leave_applications.db');
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _onCreate,
//     );
//   }
//
//   Future<void> deleteLeaveApplicationsDB() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'leave_applications.db');
//     await deleteDatabase(path);
//     // print("✅ leave_applications.db deleted at $path");
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE leave_applications (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         employeeId TEXT,
//         employeeName TEXT,
//         approverName TEXT,
//         deviceMAC TEXT,
//         startDate TEXT,
//         endDate TEXT,
//         description TEXT,
//         leaveCategory TEXT,
//         leaveType TEXT,
//         documentUrl TEXT,
//         createdAt TEXT,
//         status TEXT
//       )
//     ''');
//   }
//
//   /// Insert or update (Upsert) based on employeeId + deviceMAC + createdAt
//   Future<void> insertOrUpdateApplication(LeaveApplication app) async {
//     final db = await database;
//
//     final existing = await db.query(
//       'leave_applications',
//       where: 'employeeId = ? AND deviceMAC = ? AND createdAt = ?',
//       whereArgs: [app.employeeId, app.deviceMAC, app.createdAt],
//     );
//
//     if (existing.isNotEmpty) {
//       final id = existing.first['id'] as int;
//       await db.update(
//         'leave_applications',
//         app.toJson(),
//         where: 'id = ?',
//         whereArgs: [id],
//       );
//     } else {
//       await db.insert('leave_applications', app.toJson());
//     }
//   }
//
//   /// Insert multiple leave applications using single upsert
//   Future<void> insertMultipleApplications(List<LeaveApplication> apps) async {
//     for (var app in apps) {
//       await insertOrUpdateApplication(app);
//     }
//     // print("✅ Inserted/Updated ${apps.length} leave applications.");
//   }
//
//   /// Get all leave applications by deviceMAC
//   Future<List<LeaveApplication>> getApplicationsByMac(String macId) async {
//     final db = await database;
//     final maps = await db.query(
//       'leave_applications',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     return maps.map((map) => LeaveApplication.fromJson(map)).toList();
//   }
//
//   Future<LeaveApplication?> getSingleLeaveApplication({
//     required int id,
//     required String employeeId,
//     required String deviceMAC,
//     required String leaveType,
//   }) async {
//     final db = await database;
//
//     final results = await db.query(
//       'leave_applications',
//       where: 'id = ? AND employeeId = ? AND deviceMAC = ? AND leaveType = ?',
//       whereArgs: [id, employeeId, deviceMAC, leaveType],
//       limit: 1,
//     );
//
//     if (results.isNotEmpty) {
//       return LeaveApplication.fromJson(results.first); // return the single matching row
//     }
//     return null; // no match found
//   }
//
//   Future<LeaveApplication?> getSingleLeaveApplicationOnlyId({
//     required int id,
//     required String employeeId,
//     required String deviceMAC,
//   }) async {
//     final db = await database;
//
//     final results = await db.query(
//       'leave_applications',
//       where: 'id = ? AND employeeId = ? AND deviceMAC = ?',
//       whereArgs: [id, employeeId, deviceMAC],
//       limit: 1,
//     );
//
//     if (results.isNotEmpty) {
//       return LeaveApplication.fromJson(results.first); // return the single matching row
//     }
//     return null; // no match found
//   }
//
//   Future<List<LeaveApplication>> getLeaveApplicationsFromEmployeeId({
//     required String employeeId,
//     required String deviceMAC,
//   }) async {
//     final db = await database;
//
//     final results = await db.query(
//       'leave_applications',
//       where: 'employeeId = ? AND deviceMAC = ?',
//       whereArgs: [employeeId, deviceMAC],
//     );
//
//     // Convert each map (row) into a LeaveApplication object
//     List<LeaveApplication> applications = results.map((r) {
//       return LeaveApplication.fromJson(r);
//     }).toList();
//
//     return applications; // return all matching rows (can be empty)
//   }
//
//
//
//
//   /// Delete by ID
//   Future<void> deleteApplication(int id) async {
//     final db = await database;
//     await db.delete(
//       'leave_applications',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   /// Delete all leave applications for a deviceMAC
//   Future<void> deleteApplicationsByMac(String macId) async {
//     final db = await database;
//     final count = await db.delete(
//       'leave_applications',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     // print("🗑️ Deleted $count leave applications for deviceMAC=$macId");
//   }
//
//   /// Clear all data
//   Future<void> clearAll() async {
//     final db = await database;
//     await db.delete('leave_applications');
//
//   }
// }
