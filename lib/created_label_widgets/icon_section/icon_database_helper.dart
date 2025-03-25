import 'dart:async';
import 'dart:typed_data';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class IconDatabaseHelper {
  static Future<Database>? _database;

  // Create tables for both images and categories
  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = openDatabase(
      join(await getDatabasesPath(), 'image_database.db'),
      onCreate: (db, version) {
        db.execute(
          "CREATE TABLE images(id INTEGER PRIMARY KEY, category TEXT, data BLOB)",
        );
        db.execute(
          "CREATE TABLE categories(id INTEGER PRIMARY KEY, name TEXT)",
        );
      },
      version: 1,
    );
    return _database!;
  }

// Insert a category into the categories table
  static Future<void> insertCategory(String categoryName) async {
    final db = await database;
    await db.insert(
      'categories',
      {'name': categoryName},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

// Retrieve all categories from the categories table
  static Future<List<Map<String, dynamic>>> retrieveCategories() async {
    final db = await database;
    return db.query('categories');
  }

  // Insert image into the database along with category name
  static Future<void> insertImage(
      String categoryName, Uint8List imageData) async {
    final db = await database;
    await db.insert(
      'images',
      {'category': categoryName, 'data': imageData},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

// Retrieve images from the database for a specific category
  static Future<List<Map<String, dynamic>>> retrieveImages(
      String categoryName) async {
    final db = await database;
    return db.query('images', where: 'category = ?', whereArgs: [categoryName]);
  }

  static Future<void> deleteAllCategories() async {
    final db = await database;
    await db.delete('categories');
  }

  // Add this method to your IconDatabaseHelper class
  static Future<void> deleteImagesForCategory(String categoryName) async {
    final db = await database;
    await db.delete('images', where: 'category = ?', whereArgs: [categoryName]);
  }

  static Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}