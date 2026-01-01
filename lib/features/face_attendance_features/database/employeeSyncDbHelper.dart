import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/notification_model.dart';

class EmployeeSyncDbHelper {
  static final EmployeeSyncDbHelper _instance =
  EmployeeSyncDbHelper._internal();

  factory EmployeeSyncDbHelper() => _instance;

  EmployeeSyncDbHelper._internal();

  Database? _db;
  Completer<Database>? _initCompleter;

  // ✅ FIXED: Now handles race conditions properly
  Future<Database> get db async {
    if (_db != null) return _db!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      _db = await _initDb();
      _initCompleter!.complete(_db!);
      return _db!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'employee_sync.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // ✅ Wrapped in transaction for atomicity
        await db.transaction((txn) async {
          await txn.execute('''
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

          // ✅ Batch for multiple index creation
          final batch = txn.batch();
          batch.execute(
              'CREATE INDEX IF NOT EXISTS idx_seen ON notifications(seen)'
          );
          batch.execute(
              'CREATE INDEX IF NOT EXISTS idx_mac ON notifications(mac)'
          );
          batch.execute(
              'CREATE INDEX IF NOT EXISTS idx_date ON notifications(date DESC)'
          );
          batch.execute(
              'CREATE INDEX IF NOT EXISTS idx_receiver ON notifications(receiver)'
          );
          batch.execute(
              'CREATE INDEX IF NOT EXISTS idx_type ON notifications(type)'
          );
          await batch.commit(noResult: true);
        });
      },
    );
  }

  Future<void> deleteNotificationsDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'employee_sync.db');

    // ✅ Close database before deleting
    await close();
    await deleteDatabase(path);
    print('✅ employee_sync.db deleted at $path');
  }

  Future<void> insertNotification(NotificationModel model) async {
    final database = await db;
    await database.insert(
      'notifications',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // ✅ Handle conflicts
    );
  }

  /// Insert multiple notifications - ✅ Optimized with batch
  Future<void> insertMultipleNotifications(List<NotificationModel> notifications) async {
    if (notifications.isEmpty) return;

    final database = await db;

    await database.transaction((txn) async {
      final batch = txn.batch();

      for (var notification in notifications) {
        batch.insert(
          'notifications',
          notification.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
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

  /// Mark multiple notifications as read - ✅ Optimized with batch
  Future<void> markMultipleAsRead(List<int> ids) async {
    if (ids.isEmpty) return;

    final database = await db;

    await database.transaction((txn) async {
      final batch = txn.batch();

      for (var id in ids) {
        batch.update(
          'notifications',
          {'seen': 1},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<NotificationModel>> getAllNotifications() async {
    final database = await db;
    final result = await database.query(
      'notifications',
      orderBy: 'date DESC', // ✅ Add ordering for better UX
    );
    return result.map((e) => NotificationModel.fromJson(e)).toList();
  }

  /// Get notifications by MAC address
  Future<List<NotificationModel>> getNotificationsByMac(String mac) async {
    final database = await db;
    final result = await database.query(
      'notifications',
      where: 'mac = ?',
      whereArgs: [mac],
      orderBy: 'date DESC',
    );
    return result.map((e) => NotificationModel.fromJson(e)).toList();
  }

  /// Get unread notifications
  Future<List<NotificationModel>> getUnreadNotifications() async {
    final database = await db;
    final result = await database.query(
      'notifications',
      where: 'seen = ?',
      whereArgs: [0],
      orderBy: 'date DESC',
    );
    return result.map((e) => NotificationModel.fromJson(e)).toList();
  }

  /// Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(String type) async {
    final database = await db;
    final result = await database.query(
      'notifications',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'date DESC',
    );
    return result.map((e) => NotificationModel.fromJson(e)).toList();
  }

  /// Get notifications by receiver
  Future<List<NotificationModel>> getNotificationsByReceiver(String receiver) async {
    final database = await db;
    final result = await database.query(
      'notifications',
      where: 'receiver = ?',
      whereArgs: [receiver],
      orderBy: 'date DESC',
    );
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

  /// Get unread count by MAC address
  Future<int> getUnreadCountByMac(String mac) async {
    final database = await db;
    final result = Sqflite.firstIntValue(
      await database.rawQuery(
        'SELECT COUNT(*) FROM notifications WHERE seen = 0 AND mac = ?',
        [mac],
      ),
    );
    return result ?? 0;
  }

  /// Get unread count by receiver
  Future<int> getUnreadCountByReceiver(String receiver) async {
    final database = await db;
    final result = Sqflite.firstIntValue(
      await database.rawQuery(
        'SELECT COUNT(*) FROM notifications WHERE seen = 0 AND receiver = ?',
        [receiver],
      ),
    );
    return result ?? 0;
  }

  Future<void> deleteNotificationById(int id) async {
    final database = await db;
    await database.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete multiple notifications by IDs - ✅ Optimized with batch
  Future<void> deleteByIds(List<int> ids) async {
    if (ids.isEmpty) return;

    final database = await db;

    await database.transaction((txn) async {
      final batch = txn.batch();

      for (var id in ids) {
        batch.delete(
          'notifications',
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      await batch.commit(noResult: true);
    });
  }

  /// Delete notifications by MAC address
  Future<int> deleteNotificationsByMac(String mac) async {
    final database = await db;
    final count = await database.delete(
      'notifications',
      where: 'mac = ?',
      whereArgs: [mac],
    );
    print('🗑️ Deleted $count notifications for mac=$mac');
    return count;
  }

  /// Delete notifications by receiver
  Future<int> deleteNotificationsByReceiver(String receiver) async {
    final database = await db;
    final count = await database.delete(
      'notifications',
      where: 'receiver = ?',
      whereArgs: [receiver],
    );
    print('🗑️ Deleted $count notifications for receiver=$receiver');
    return count;
  }

  /// Delete old notifications (older than specified date)
  Future<int> deleteOldNotifications(String beforeDate) async {
    final database = await db;
    return await database.delete(
      'notifications',
      where: 'date < ?',
      whereArgs: [beforeDate],
    );
  }

  /// Delete read notifications
  Future<int> deleteReadNotifications() async {
    final database = await db;
    return await database.delete(
      'notifications',
      where: 'seen = ?',
      whereArgs: [1],
    );
  }

  Future<void> markAllAsRead() async {
    final database = await db;
    await database.update('notifications', {'seen': 1});
  }

  /// Mark all notifications as read for a specific MAC
  Future<void> markAllAsReadByMac(String mac) async {
    final database = await db;
    await database.update(
      'notifications',
      {'seen': 1},
      where: 'mac = ?',
      whereArgs: [mac],
    );
  }

  /// Mark all notifications as read for a specific receiver
  Future<void> markAllAsReadByReceiver(String receiver) async {
    final database = await db;
    await database.update(
      'notifications',
      {'seen': 1},
      where: 'receiver = ?',
      whereArgs: [receiver],
    );
  }

  Future<void> clearAllNotifications() async {
    final database = await db;
    await database.delete('notifications');
  }

  // ✅ Added close method
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
      _initCompleter = null;
    }
  }
}