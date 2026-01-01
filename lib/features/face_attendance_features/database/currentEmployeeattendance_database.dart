// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
//
// import '../../../utility/snackbar_toast/snack_bar.dart';
// import '../models/attendance_model.dart';
//
// class CurrentEmployeeAttendanceDatabase {
//   static final CurrentEmployeeAttendanceDatabase _instance =
//       CurrentEmployeeAttendanceDatabase._internal();
//
//   factory CurrentEmployeeAttendanceDatabase() => _instance;
//
//   CurrentEmployeeAttendanceDatabase._internal();
//
//   static Database? _database;
//
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }
//
//   Future<Database> _initDatabase() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'each_employee.db');
//
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _onCreate,
//     );
//   }
//
//   Future<void> deleteEachEmployeeDB() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'each_employee.db');
//
//     await deleteDatabase(path);
//     print("✅ Deleted: each_employee.db at $path");
//     // DSnackBar.informationSnackBar(title: '$path db  deleted');
//
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE attendance (
//   id INTEGER PRIMARY KEY AUTOINCREMENT,
//   empId TEXT NOT NULL,
//   date TEXT NOT NULL,
//   checkIn TEXT,
//   checkOut TEXT,
//   lunchTimeCheckIn TEXT,
//   lunchTimeCheckOut TEXT,
//   status TEXT,
//   macId TEXT
// )
//
//     ''');
//
//     await db.execute('CREATE INDEX idx_emp_date ON attendance(empId, date)');
//   }
//
//   Future<int> insertAttendance(AttendanceModel model) async {
//     final db = await database;
//     return await db.insert('attendance', model.toMap());
//   }
//
//   Future<void> insertMultipleAttendances(
//       List<AttendanceModel> attendances) async {
//     final db = await database;
//
//     // Check if any records have status = 'sync_need'
//     final unsynced = await db.query(
//       'attendance',
//       where: 'status = ?',
//       whereArgs: ['sync_need'],
//     );
//
//     if (unsynced.isNotEmpty) {
//       throw Exception('Cannot delete attendance records. There are unsynced records with status "sync_need".');
//     }
//
//     // First, delete all existing attendance records
//     await db.delete('attendance');
//
//
//     // Then use a batch insert for the new data
//     final batch = db.batch();
//
//     for (var model in attendances) {
//       batch.insert('attendance', model.toMap());
//     }
//
//     await batch.commit(noResult: true);
//   }
//
//   Future<List<AttendanceModel>> getAttendanceByEmpId(String empId) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'attendance',
//       where: 'macId = ?',
//       whereArgs: [empId],
//       orderBy: 'date DESC',
//     );
//     return maps.map((map) => AttendanceModel.fromMap(map)).toList();
//   }
//
//   Future<List<AttendanceModel>> getAllAttendance({required String macId}) async {
//     final db = await database;
//
//     final List<Map<String, dynamic>> maps = await db.query(
//       'attendance',
//       where: 'macId = ?',
//       whereArgs: [macId],
//     );
//
//     // print('Filtered attendance for macID: $macID');
//     // print(maps.toString());
//
//     return maps.map((map) => AttendanceModel.fromMap(map)).toList();
//   }
//
//
//   Future<AttendanceModel?> getAttendanceByDate(
//       String empId, DateTime date) async {
//     final db = await database;
//     final String formattedDate = date.toIso8601String().split('T').first;
//
//     final List<Map<String, dynamic>> maps = await db.query(
//       'attendance',
//       where: 'empId = ? AND date = ?',
//       whereArgs: [empId, formattedDate],
//     );
//
//     if (maps.isNotEmpty) {
//       return AttendanceModel.fromMap(maps.first);
//     }
//     return null;
//   }
//
//   Future<List<AttendanceModel>> getAttendanceByDateRange(
//       DateTime startDate, DateTime endDate) async {
//     final db = await database;
//
//     // Format dates to ISO string format (YYYY-MM-DD)
//     final String formattedStartDate =
//         startDate.toIso8601String().split('T').first;
//     final String formattedEndDate = endDate.toIso8601String().split('T').first;
//
//     final List<Map<String, dynamic>> maps = await db.query(
//       'attendance',
//       where: 'date >= ? AND date <= ?',
//       whereArgs: [formattedStartDate, formattedEndDate],
//       orderBy: 'date DESC',
//     );
//
//     return maps.map((map) => AttendanceModel.fromMap(map)).toList();
//   }
//
//   // Method to get attendance by employee ID within a date range
//   Future<List<AttendanceModel>> getAttendanceByEmployeeIdAndDateRange(
//       String empId, DateTime startDate, DateTime endDate) async {
//     final db = await database;
//
//     // Format dates to ISO string format (YYYY-MM-DD)
//     final String formattedStartDate =
//         startDate.toIso8601String().split('T').first;
//     final String formattedEndDate = endDate.toIso8601String().split('T').first;
//
//     final List<Map<String, dynamic>> maps = await db.query(
//       'attendance',
//       where: 'empId = ? AND date >= ? AND date <= ?',
//       whereArgs: [empId, formattedStartDate, formattedEndDate],
//       orderBy: 'date DESC',
//     );
//
//     return maps.map((map) => AttendanceModel.fromMap(map)).toList();
//   }
//
//   // Implement the method referenced in EmployeeAttendanceProvider
//   Future<List<AttendanceModel>> getAttendanceByEmployeeId(String empId) async {
//     return await getAttendanceByEmpId(empId); // Reuse existing method
//   }
//
//   Future<void> updateCheckInByEmpDateMacId({
//     required String empId,
//     required String date, // Format: yyyy-MM-dd
//     required String macId,
//     required String updatedCheckInJson,
//     required String updatedCheckOutJson,
//   }) async {
//     final db = await database;
//
//     await db.update(
//       'attendance',
//       {
//         'checkIn': updatedCheckInJson,
//         'checkOut':updatedCheckOutJson,
//         'status': "sync_need",
//       },
//       where: 'empId = ? AND date = ? AND macId = ?',
//       whereArgs: [empId, date, macId],
//     );
//   }
//
//   Future<void> changethestatustoSynced({
//     required String empId,
//     required String date,
//     required String macId,
//   }) async {
//     final db = await database;
//
//     await db.update(
//       'attendance',
//       {
//         'checkOut': null,
//       },
//       where: 'empId = ? AND date = ? AND macId = ?',
//       whereArgs: [empId, date, macId],
//     );
//
//     await db.update(
//       'attendance',
//       {
//         'status': "synced",
//       },
//       where: 'empId = ? AND date = ? AND macId = ?',
//       whereArgs: [empId, date, macId],
//     );
//   }
//
//   Future<void> clearAttendanceTable() async {
//     final db = await database;
//     final unsynced = await db.query(
//       'attendance',
//       where: 'status = ?',
//       whereArgs: ['sync_need'],
//     );
//
//     if (unsynced.isNotEmpty) {
//       throw Exception('Cannot delete attendance records. There are unsynced records with status "sync_need".');
//     }
//     await db.delete('attendance');
//     print('✅ All records from "attendance" table deleted.');
//   }
// }
