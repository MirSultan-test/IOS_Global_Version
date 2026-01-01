import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/notification_model.dart';

class AdminNotificationDbHelper {
  static final AdminNotificationDbHelper _instance =
      AdminNotificationDbHelper._internal();

  factory AdminNotificationDbHelper() => _instance;

  AdminNotificationDbHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'admin_notifications.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notifications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            content TEXT,
            seen INTEGER,
            receiver TEXT,
            type TEXT,
            date TEXT,
            mac TEXT
          )
        ''');
      },
    );
  }


  Future<void> deleteNotificationsDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'admin_notifications.db');

    await deleteDatabase(path);
    print('✅ notifications.db deleted at $path');
  }

  Future<void> insertNotification(NotificationModel model) async {
    final database = await db;
    await database.insert('notifications', model.toMap());
  }

  Future<void> markAsRead(int id) async {
    final database = await db;
    await database.update(
      'notifications',
      {'seen': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<NotificationModel>> getAllNotifications() async {
    final database = await db;
    final result = await database.query('notifications');
    // print('resulut: $result');
    return result.map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<int> getUnreadCount() async {
    final database = await db;
    final result = Sqflite.firstIntValue(
      await database
          .rawQuery('SELECT COUNT(*) FROM notifications WHERE seen = 0'),
    );
    return result ?? 0;
  }

  Future<void> markAllAsRead() async {
    final database = await db;
    await database.update('notifications', {'seen': 1});
  }

  Future<void> clearAllNotifications() async {
    final database = await db;
    await database.delete('notifications');
  }
}
