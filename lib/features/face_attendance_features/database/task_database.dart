// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
// import '../models/task_model.dart';
//
// class TaskDatabase {
//   static final TaskDatabase _instance = TaskDatabase._internal();
//   factory TaskDatabase() => _instance;
//   TaskDatabase._internal();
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
//     final path = join(await getDatabasesPath(), 'task_database.db');
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _onCreate,
//     );
//   }
//
//   Future<void> deleteTaskDatabase() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'task_database.db');
//     await deleteDatabase(path);
//     print("✅ task_database.db deleted at $path");
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE tasks (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         title TEXT,
//         taskDescription TEXT,
//         lastDate TEXT,
//         documentUrl TEXT,
//         deviceMAC TEXT,
//         employeeId TEXT,
//         status TEXT,
//         createdAt TEXT
//       )
//     ''');
//   }
//
//   /// Insert or update (Upsert) based on employeeId + deviceMAC + createdAt
//   Future<void> insertOrUpdateTask(TaskModel task) async {
//     final db = await database;
//
//     final existing = await db.query(
//       'tasks',
//       where: 'employeeId = ? AND deviceMAC = ? AND createdAt = ?',
//       whereArgs: [task.employeeId, task.deviceMAC, task.createdAt],
//     );
//
//     if (existing.isNotEmpty) {
//       final id = existing.first['id'] as int;
//       await db.update(
//         'tasks',
//         task.toMap(),
//         where: 'id = ?',
//         whereArgs: [id],
//       );
//     } else {
//       await db.insert('tasks', task.toMap());
//     }
//   }
//
//   /// Insert multiple tasks using single upsert logic
//   Future<void> insertMultipleTasks(List<TaskModel> tasks) async {
//     for (var task in tasks) {
//       await insertOrUpdateTask(task);
//     }
//     // print("✅ Inserted/Updated ${tasks.length} tasks.");
//   }
//
//   /// Get tasks by deviceMAC
//   Future<List<TaskModel>> getTasksByMac(String macId) async {
//     final db = await database;
//     final maps = await db.query(
//       'tasks',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     return maps.map((map) => TaskModel.fromMap(map)).toList();
//   }
//
//   /// Delete by ID
//   Future<void> deleteTask(int id) async {
//     final db = await database;
//     await db.delete(
//       'tasks',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   /// Delete by MAC ID
//   Future<void> deleteTasksByMac(String macId) async {
//     final db = await database;
//     final count = await db.delete(
//       'tasks',
//       where: 'deviceMAC = ?',
//       whereArgs: [macId],
//     );
//     print("🗑️ Deleted $count tasks for deviceMAC=$macId");
//   }
//
//   /// Clear all tasks
//   Future<void> clearAll() async {
//     final db = await database;
//     await db.delete('tasks');
//     print("✅ Task table cleared.");
//   }
// }
