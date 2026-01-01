import 'package:com.grozziie.printer/data_layer/local/model/local_main_widget_container_model.dart';
import 'package:com.grozziie.printer/data_layer/local/model/local_widget_container_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class TemplateDatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      join(await getDatabasesPath(), 'MainContainerDB.db'),
      onCreate: (db, version) {
        db.execute('''
            CREATE TABLE MainContainerTable (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              containerName TEXT NOT NULL,
              containerHeight INTEGER NOT NULL,
              containerWidth INTEGER NOT NULL,
              responsiveWidth REAL NOT NULL,
              responsiveHeight REAL NOT NULL,
              containerImageBitmapData BLOB,
              subCategories TEXT,
              printerType TEXT
            )
        ''');

        db.execute('''
          CREATE TABLE WidgetContainerTable (
            id INTEGER PRIMARY KEY, 
            mainContainerId INTEGER NOT NULL, 
            widgetType TEXT NOT NULL, -- Type of the widget (e.g., Text, Barcode, Shape, etc.)

            -- Primary 
            contentData TEXT NOT NULL,
            offsetDx REAL NOT NULL,
            offsetDy REAL NOT NULL, 
            width REAL NOT NULL, 
            height REAL, 
            rotation REAL, 

            -- Text style 
            isBold INTEGER DEFAULT 0, 
            isUnderline INTEGER DEFAULT 0, 
            isItalic INTEGER DEFAULT 0, 
            fontSize REAL, 
            textAlignment TEXT,
            fontFamily TEXT, 

            -- text 
            checkTextIdentifyWidget TEXT,
  
            -- Barcode variables
            barEncodingType TEXT, 
            
             -- Table 
            rowCount INTEGER, 
            columnCount INTEGER, 
            tablesCells TEXT,
            tablesRowHeights TEXT, 
            tablesColumnWidths TEXT, 

            -- Emoji variables
            selectedEmojiIcons BLOB, 
            
            -- serial number 
            prefix TEXT,
            suffix TEXT,

            -- Shape variables
            shapeTypes TEXT, 
            isRectangale INTEGER DEFAULT 0, 
            isRoundRectangale INTEGER DEFAULT 0, 
            isCircularFixed INTEGER DEFAULT 0, 
            isCircularNotFixed INTEGER DEFAULT 0, 
            widgetLineWidth REAL,
            isFixedFigureSize INTEGER DEFAULT 0, 
            trueShapeWidth REAL, 
            trueShapeHeight REAL, 

            -- Foreign key constraint
            FOREIGN KEY(mainContainerId) REFERENCES MainContainerTable(id) ON DELETE CASCADE
          );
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
  static Future<int> insertMainContainer(MainContainerModelClass model) async {
    final db = await database;
    debugPrint("🗂 Inserting into DB: ${model.toMap()}");
    return await db.insert('MainContainerTable', model.toMap());
  }

  // Retrieve all MainContainerModelClass
  static Future<List<MainContainerModelClass>> getAllMainContainers() async {
    final db = await database;
    final result = await db.query('MainContainerTable');
    return result.map((e) => MainContainerModelClass.fromMap(e)).toList();
  }

  // Retrieve a MainContainerModelClass by its ID
  static Future<MainContainerModelClass?> getMainContainerById(int id) async {
    final db = await database;
    final result = await db.query(
      'MainContainerTable',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return MainContainerModelClass.fromMap(result.first);
    }
    return null;
  }

  // Update MainContainerModelClass
  static Future<int> updateMainContainer(MainContainerModelClass model) async {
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
  static Future<int> insertWidgetContainer(
      WidgetContainerModelClass model) async {
    final db = await database;
    debugPrint("🗂 Inserting widget into DB: ${model.toMap()}");
    return await db.insert('WidgetContainerTable', model.toMap());
  }

  // Retrieve all WidgetContainerModelClass for a specific MainContainerModelClass
  static Future<List<WidgetContainerModelClass>>
      getWidgetContainersForMainContainer(int mainContainerId) async {
    final db = await database;
    final result = await db.query('WidgetContainerTable',
        where: 'mainContainerId = ?', whereArgs: [mainContainerId]);
    debugPrint(
        "🗂 retrive into DB: ${result.map((e) => WidgetContainerModelClass.fromMap(e)).toList()}");
    return result.map((e) => WidgetContainerModelClass.fromMap(e)).toList();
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

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
