import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/local_main_widget_container_model.dart';
import '../model/local_widget_container_model.dart';

class TemplateDatabaseHelper2 {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      join(await getDatabasesPath(), 'MainContainerDB2.db'),
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE MainContainerTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            containerName TEXT NOT NULL,
            containerHeight INTEGER NOT NULL,
            containerWidth INTEGER NOT NULL,
            containerImageBitmapData BLOB
          )
      ''');

        db.execute('''
          CREATE TABLE WidgetContainerTable (
            id INTEGER PRIMARY KEY,
            mainContainerId INTEGER NOT NULL,
            type TEXT NOT NULL,
            contentData TEXT NOT NULL,
            offsetDx REAL NOT NULL,
            offsetDy REAL NOT NULL,
            widthSize REAL NOT NULL,
            height REAL,
            selectTimeTextScanInt INTEGER,
            
            isBold INTEGER DEFAULT 0,
            isUnderline INTEGER DEFAULT 0,
            isItalic INTEGER DEFAULT 0,
            fontSize REAL,
            alignment TEXT,
            rotation REAL,
           
            rowCount INTEGER,
            columnCount INTEGER,
            columnWidths TEXT, 
            rowHeights TEXT, 
            cellTexts TEXT, 
            tableTextAlignment TEXT, 
            tableTextBold TEXT, 
            tableTextUnderline TEXT, 
            tableTextItalic TEXT, 
            tableTextFontSize TEXT, 
            FOREIGN KEY(mainContainerId) REFERENCES MainContainerTable(id) ON DELETE CASCADE
          )
      ''');
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      version: 1,
    );

    return _database!;
  }

  // Insert MainContainerModelClass
  static Future<int> insertMainContainer(MainContainerModelClass2 model) async {
    final db = await database;
    return await db.insert('MainContainerTable', model.toMap());
  }

  // Retrieve all MainContainerModelClass
  static Future<List<MainContainerModelClass2>> getAllMainContainers() async {
    final db = await database;
    final result = await db.query('MainContainerTable');
    return result.map((e) => MainContainerModelClass2.fromMap(e)).toList();
  }

  // Retrieve a MainContainerModelClass by its ID
  static Future<MainContainerModelClass2?> getMainContainerById(int id) async {
    final db = await database;
    final result = await db.query(
      'MainContainerTable',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return MainContainerModelClass2.fromMap(result.first);
    }
    return null;
  }

  // Update MainContainerModelClass
  static Future<int> updateMainContainer(MainContainerModelClass2 model) async {
    final db = await database;
    return await db.update(
      'MainContainerTable',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  // Delete MainContainerModelClass
  static Future<int> deleteMainContainer(int id) async {
    final db = await database;
    return await db.delete(
      'MainContainerTable',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Insert WidgetContainerModelClass
  static Future<int> insertWidgetContainer(WidgetContainerModelClass2 model) async {
    final db = await database;
    return await db.insert('WidgetContainerTable', model.toMap());
  }

  // Retrieve all WidgetContainerModelClass for a specific MainContainerModelClass
  static Future<List<WidgetContainerModelClass2>> getWidgetContainersForMainContainer2(int mainContainerId) async {
    final db = await database;
    final result = await db.query('WidgetContainerTable', where: 'mainContainerId = ?', whereArgs: [mainContainerId]);
    return result.map((e) => WidgetContainerModelClass2.fromMap(e)).toList();
  }

  // Delete WidgetContainerModelClass
  static Future<int> deleteWidgetContainer(int id) async {
    final db = await database;
    return await db.delete(
      'WidgetContainerTable',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // check containerName  exits function
  static Future<bool> doesContainerNameExist(String containerName) async {
    final db = await database;
    final result = await db.query(
      'MainContainerTable',
      where: 'containerName = ?',
      whereArgs: [containerName],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // Get the maximum ID from a table
  static Future<int> getMaxId() async {
    final db = await database;
    final result = await db.rawQuery('SELECT MAX(id) as maxId FROM MainContainerTable');

    if (result.isNotEmpty && result.first['maxId'] != null) {
      return result.first['maxId'] as int;
    }
    return 0; // Default if table is empty
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
