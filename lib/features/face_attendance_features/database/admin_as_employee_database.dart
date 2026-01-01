import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AdminAsEmployeeDatabase {
  static final _databaseName = "AdminAsEmployeeInfo.db";
  static final _databaseVersion = 1;

  static final table = "admin_employee";
  static final columnId = "id";
  static final columnName = "name";
  static final columnEmployeeId = "employeeId";
  static final columnDesignation = "designation";
  static final columnAddress = "address";
  static final columnContactEmail = "contactEmail";
  static final columnContactNumber = "contactNumber";
  static final columnDeviceName = 'deviceName';
  static final columnSalary = "salary";
  static final columnOvertimeRate = "overtimeRate";
  static final columnStartDate = 'startDate';
  static final columnStartTime = 'startTime';
  static final columnEmbedding = "embedding";
  static final columnImageFile = "imageFile";

  static final columnMacAddress = "macAddress";
  static final columnEmployeeType = "employeeType";
  static final columnAllowAttendanceModes = 'allowedAttendanceModes';
  static final columnAllowAttendanceActions = "allowedAttendanceActions";
  static final columnVisibleDataTypes = 'visibleDataTypes';
  static final columnAddedBy = 'addedBy';
  static final columnpayPeriod = 'payPeriod';
  static final columnsalaryRules = 'salaryRules';
  static final columndepartment = 'department';
  static final columnisLeader = 'isLeader';
  static final columnlistOfDevices = 'listOfDevices';
  static final columnAsAdmin = 'asAdmin';

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> deleteDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    await deleteDatabase(path);

  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnName TEXT,
        $columnEmployeeId TEXT,
        $columnDesignation TEXT,
        $columnAddress TEXT,
        $columnContactEmail TEXT,
        $columnContactNumber TEXT,
        $columnDeviceName TEXT,
        $columnSalary REAL,
        $columnOvertimeRate REAL,
        $columnStartDate DATE,
        $columnStartTime TIME,
        $columnEmbedding BLOB,
        $columnImageFile BLOB,
        $columnMacAddress TEXT,
        $columnEmployeeType TEXT,
        $columnAllowAttendanceModes TEXT,
        $columnAllowAttendanceActions TEXT,
        $columnVisibleDataTypes TEXT,
        $columnAddedBy TEXT,
        $columnpayPeriod TEXT,
        $columnsalaryRules TEXT,
        $columndepartment TEXT,
        $columnisLeader INTEGER,
        $columnlistOfDevices TEXT,
        $columnAsAdmin INTEGER
      )
    ''');

    await db.execute('CREATE INDEX idx_admin_employeeId ON $table($columnEmployeeId)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 1) {
      await db.execute('DROP TABLE IF EXISTS $table');
      await _onCreate(db, newVersion);
    }
  }

  // Insert or update a single admin-as-employee record. No sync, designed for one record per employeeId+mac.
  Future<int> insertOrUpdateEmployeeAsAdmin(Map<String, dynamic> admin) async {
    final db = await database;

    // require image file
    if (admin[columnImageFile] == null) {
      throw Exception("Image file is required");
    }

    final existing = await db.query(
      table,
      where: '$columnEmployeeId = ? AND $columnMacAddress = ?',
      whereArgs: [admin[columnEmployeeId], admin[columnMacAddress]],
      limit: 1,
    );

    int id;
    if (existing.isNotEmpty) {
      id = existing.first[columnId] as int;

      await db.update(
        table,
        {
          columnName: admin[columnName],
          columnEmployeeId: admin[columnEmployeeId],
          columnDesignation: admin[columnDesignation],
          columnAddress: admin[columnAddress],
          columnContactEmail: admin[columnContactEmail],
          columnContactNumber: admin[columnContactNumber],
          columnDeviceName: admin[columnDeviceName],
          columnSalary: admin[columnSalary],
          columnOvertimeRate: admin[columnOvertimeRate],
          columnStartDate: admin[columnStartDate],
          columnStartTime: admin[columnStartTime],
          columnEmbedding: _floatListToBytes(admin[columnEmbedding] as List<double>),
          columnImageFile: admin[columnImageFile],
          columnMacAddress: admin[columnMacAddress],
          columnEmployeeType: admin[columnEmployeeType],
          columnAllowAttendanceModes: admin[columnAllowAttendanceModes],
          columnAllowAttendanceActions: admin[columnAllowAttendanceActions],
          columnVisibleDataTypes: admin[columnVisibleDataTypes],
          columnAddedBy: admin[columnAddedBy],
          columnpayPeriod: admin[columnpayPeriod],
          columnsalaryRules: admin[columnsalaryRules],
          columndepartment: admin[columndepartment],
          columnisLeader: admin[columnisLeader],
          columnlistOfDevices: admin[columnlistOfDevices],
          columnAsAdmin: admin[columnAsAdmin],
        },
        where: '$columnId = ?',
        whereArgs: [id],
      );
    } else {
      id = await db.insert(
        table,
        {
          columnName: admin[columnName],
          columnEmployeeId: admin[columnEmployeeId],
          columnDesignation: admin[columnDesignation],
          columnAddress: admin[columnAddress],
          columnContactEmail: admin[columnContactEmail],
          columnContactNumber: admin[columnContactNumber],
          columnDeviceName: admin[columnDeviceName],
          columnSalary: admin[columnSalary],
          columnOvertimeRate: admin[columnOvertimeRate],
          columnStartDate: admin[columnStartDate],
          columnStartTime: admin[columnStartTime],
          columnEmbedding: _floatListToBytes(admin[columnEmbedding] as List<double>),
          columnImageFile: admin[columnImageFile],
          columnMacAddress: admin[columnMacAddress],
          columnEmployeeType: admin[columnEmployeeType],
          columnAllowAttendanceModes: admin[columnAllowAttendanceModes],
          columnAllowAttendanceActions: admin[columnAllowAttendanceActions],
          columnVisibleDataTypes: admin[columnVisibleDataTypes],
          columnAddedBy: admin[columnAddedBy],
          columnpayPeriod: admin[columnpayPeriod],
          columnsalaryRules: admin[columnsalaryRules],
          columndepartment: admin[columndepartment],
          columnisLeader: admin[columnisLeader],
          columnlistOfDevices: admin[columnlistOfDevices],
          columnAsAdmin: admin[columnAsAdmin],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    return id;
  }


  // Get admin by employeeId
  Future<Map<String, dynamic>?> getEmployeeAsAdminByEmployeeId(String employeeId) async {
    final db = await database;
    final rows = await db.query(
      table,
      where: '$columnEmployeeId = ?',
      whereArgs: [employeeId],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    final row = rows.first;

    return {
      columnId: row[columnId],
      columnName: row[columnName],
      columnEmployeeId: row[columnEmployeeId],
      columnDesignation: row[columnDesignation],
      columnAddress: row[columnAddress],
      columnContactEmail: row[columnContactEmail],
      columnContactNumber: row[columnContactNumber],
      columnDeviceName: row[columnDeviceName],
      columnSalary: row[columnSalary],
      columnOvertimeRate: row[columnOvertimeRate],
      columnStartDate: row[columnStartDate],
      columnStartTime: row[columnStartTime],
      columnEmbedding: row[columnEmbedding] == null ? null : _bytesToFloatList(row[columnEmbedding] as Uint8List),
      columnImageFile: row[columnImageFile],
      columnMacAddress: row[columnMacAddress],
      columnEmployeeType: row[columnEmployeeType],
      columnAllowAttendanceModes: row[columnAllowAttendanceModes],
      columnAllowAttendanceActions: row[columnAllowAttendanceActions],
      columnVisibleDataTypes: row[columnVisibleDataTypes],
      columnAddedBy: row[columnAddedBy],
      columnpayPeriod: row[columnpayPeriod],
      columnsalaryRules: row[columnsalaryRules],
      columndepartment: row[columndepartment],
      columnisLeader: row[columnisLeader],
      columnlistOfDevices: row[columnlistOfDevices],
      columnAsAdmin: row[columnAsAdmin],
    };
  }
  Future<List<Map<String, dynamic>>> getMacIdUsers(String macId) async {
    final db = await database;
    final results = await db.query(
      table,
      where: '$columnMacAddress = ?',
      whereArgs: [macId],
    );
    return results.map((row) {
      return {
        columnId: row[columnId],
        columnName: row[columnName],
        columnEmployeeId: row[columnEmployeeId],
        columnDesignation: row[columnDesignation],
        columnAddress: row[columnAddress],
        columnContactEmail: row[columnContactEmail],
        columnContactNumber: row[columnContactNumber],
        columnDeviceName: row[columnDeviceName],
        columnSalary: row[columnSalary],
        columnOvertimeRate: row[columnOvertimeRate],
        columnStartDate: row[columnStartDate],
        columnStartTime: row[columnStartTime],
        columnEmbedding: _bytesToFloatList(row[columnEmbedding] as Uint8List),
        columnImageFile: row[columnImageFile],
        // Convert BLOB back to file

        columnMacAddress: row[columnMacAddress],
        columnEmployeeType: row[columnEmployeeType],
        columnAllowAttendanceModes: row[columnAllowAttendanceModes],
        columnAllowAttendanceActions: row[columnAllowAttendanceActions],
        columnVisibleDataTypes: row[columnVisibleDataTypes],
        columnAddedBy: row[columnAddedBy],
        columnpayPeriod: row[columnpayPeriod],
        columnsalaryRules: row[columnsalaryRules],
        columndepartment: row[columndepartment],
        columnisLeader: row[columnisLeader],
        columnlistOfDevices: row[columnlistOfDevices],
        columnAsAdmin:row[columnAsAdmin]
      };
    }).toList();
  }

  // Delete admin by employeeId
  Future<void> deleteEmployeeAsAdmin(String employeeId) async {
    final db = await database;
    await db.delete(
      table,
      where: '$columnEmployeeId = ?',
      whereArgs: [employeeId],
    );
  }

  // Clear table
  Future<void> clearEmployeeAsAdmin() async {
    final db = await database;
    await db.delete(table);
  }

  // Convert a list of float numbers to bytes (for embedding)
  Uint8List _floatListToBytes(List<double> embedding) {
    final byteData = ByteData(embedding.length * 4);
    for (int i = 0; i < embedding.length; i++) {
      byteData.setFloat32(i * 4, embedding[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  // Convert bytes back to a list of float numbers (for embedding)
  List<double> _bytesToFloatList(Uint8List bytes) {
    final byteData = ByteData.sublistView(bytes);
    return List.generate(
      bytes.length ~/ 4,
          (i) => byteData.getFloat32(i * 4, Endian.little),
    );
  }

  // Close the database
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
