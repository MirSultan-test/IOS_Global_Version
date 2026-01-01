import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/employee.dart';
import '../models/sync_model.dart';
import '../services/employee_api_service.dart';

class UserDatabase {
  bool _isSyncing = false;
  static final _databaseName = "employeesInfo.db";
  static final _databaseVersion = 3;

  static final table = "employees";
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
  static Completer<Database>? _initCompleter;

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      _database = await _initDatabase();
      _initCompleter!.complete(_database!);
      return _database!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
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

    await close();
    await deleteDatabase(path);
    print("✅ $_databaseName deleted at $path");
  }

  Future<void> _onCreate(Database db, int version) async {
    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      await txn.execute('''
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
          $columnEmbedding BLOB NOT NULL,
          $columnImageFile BLOB NOT NULL,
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

      // ✅ Batch for multiple index creation
      final batch = txn.batch();
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_employeeType ON $table($columnEmployeeType)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_employeeId ON $table($columnEmployeeId)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_macAddress ON $table($columnMacAddress)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_contactEmail ON $table($columnContactEmail)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_emp_mac ON $table($columnEmployeeId, $columnMacAddress)'
      );
      await batch.commit(noResult: true);

      await txn.execute('''
        CREATE TABLE sync_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          operation TEXT NOT NULL,
          table_name TEXT NOT NULL,
          record_id TEXT NOT NULL,
          macId TEXT,
          payload LONGTEXT NOT NULL
        )
      ''');

      final syncBatch = txn.batch();
      syncBatch.execute(
          'CREATE INDEX IF NOT EXISTS idx_sync_table_name ON sync_table(table_name)'
      );
      syncBatch.execute(
          'CREATE INDEX IF NOT EXISTS idx_sync_macId ON sync_table(macId)'
      );
      await syncBatch.commit(noResult: true);
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // ✅ Wrapped in transaction
    if (oldVersion < 3) {
      await db.transaction((txn) async {
        await txn.execute('DROP TABLE IF EXISTS $table');
        await _onCreate(db, newVersion);
      });
    }
  }

  Future<int> insertOrUpdateUser(Map<String, dynamic> user) async {
    final db = await database;

    if (user[columnImageFile] == null) {
      throw Exception("Image file is required");
    }

    // ✅ Wrapped entire operation in transaction for atomicity
    return await db.transaction((txn) async {
      final existing = await txn.query(
        table,
        where: '$columnEmployeeId = ? AND $columnMacAddress = ?',
        whereArgs: [user[columnEmployeeId], user[columnMacAddress]],
        limit: 1,
      );

      int id;
      if (existing.isNotEmpty) {
        id = existing.first[columnId] as int;

        await txn.update(
          table,
          {
            columnName: user[columnName],
            columnEmployeeId: user[columnEmployeeId],
            columnDesignation: user[columnDesignation],
            columnAddress: user[columnAddress],
            columnContactEmail: user[columnContactEmail],
            columnContactNumber: user[columnContactNumber],
            columnDeviceName: user[columnDeviceName],
            columnSalary: user[columnSalary],
            columnOvertimeRate: user[columnOvertimeRate],
            columnStartDate: user[columnStartDate],
            columnStartTime: user[columnStartTime],
            columnEmbedding: _floatListToBytes(user[columnEmbedding] as List<double>),
            columnImageFile: user[columnImageFile],
            columnMacAddress: user[columnMacAddress],
            columnEmployeeType: user[columnEmployeeType],
            columnAllowAttendanceModes: user[columnAllowAttendanceModes],
            columnAllowAttendanceActions: user[columnAllowAttendanceActions],
            columnVisibleDataTypes: user[columnVisibleDataTypes],
            columnAddedBy: user[columnAddedBy],
            columnpayPeriod: user[columnpayPeriod],
            columnsalaryRules: user[columnsalaryRules],
            columndepartment: user[columndepartment],
            columnisLeader: user[columnisLeader],
            columnlistOfDevices: user[columnlistOfDevices],
            columnAsAdmin: user[columnAsAdmin],
          },
          where: '$columnId = ?',
          whereArgs: [id],
        );

        await txn.insert('sync_table', SyncModel(
            operation: 'update',
            tableName: table,
            recordId: id.toString(),
            payload: jsonEncode(user),
            macId: user[columnMacAddress]
        ).toMap());
      } else {
        id = await txn.insert(
          table,
          {
            columnName: user[columnName],
            columnEmployeeId: user[columnEmployeeId],
            columnDesignation: user[columnDesignation],
            columnAddress: user[columnAddress],
            columnContactEmail: user[columnContactEmail],
            columnContactNumber: user[columnContactNumber],
            columnDeviceName: user[columnDeviceName],
            columnSalary: user[columnSalary],
            columnOvertimeRate: user[columnOvertimeRate],
            columnStartDate: user[columnStartDate],
            columnStartTime: user[columnStartTime],
            columnEmbedding: _floatListToBytes(user[columnEmbedding] as List<double>),
            columnImageFile: user[columnImageFile],
            columnMacAddress: user[columnMacAddress],
            columnEmployeeType: user[columnEmployeeType],
            columnAllowAttendanceModes: user[columnAllowAttendanceModes],
            columnAllowAttendanceActions: user[columnAllowAttendanceActions],
            columnVisibleDataTypes: user[columnVisibleDataTypes],
            columnAddedBy: user[columnAddedBy],
            columnpayPeriod: user[columnpayPeriod],
            columnsalaryRules: user[columnsalaryRules],
            columndepartment: user[columndepartment],
            columnisLeader: user[columnisLeader],
            columnlistOfDevices: user[columnlistOfDevices],
            columnAsAdmin: user[columnAsAdmin],
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );

        await txn.insert('sync_table', SyncModel(
            operation: 'insert',
            tableName: table,
            recordId: id.toString(),
            payload: jsonEncode(user),
            macId: user[columnMacAddress]
        ).toMap());
      }

      return id;
    });
  }

  Future<int> insertOrUpdateUserWithoutSync(Map<String, dynamic> user) async {
    final db = await database;

    if (user[columnImageFile] == null) {
      throw Exception("Image file is required");
    }

    // ✅ Wrapped in transaction for atomicity
    return await db.transaction((txn) async {
      final existing = await txn.query(
        table,
        where: '$columnEmployeeId = ? AND $columnMacAddress = ?',
        whereArgs: [user[columnEmployeeId], user[columnMacAddress]],
        limit: 1,
      );

      int id;
      if (existing.isNotEmpty) {
        id = existing.first[columnId] as int;

        await txn.update(
          table,
          {
            columnName: user[columnName],
            columnEmployeeId: user[columnEmployeeId],
            columnDesignation: user[columnDesignation],
            columnAddress: user[columnAddress],
            columnContactEmail: user[columnContactEmail],
            columnContactNumber: user[columnContactNumber],
            columnDeviceName: user[columnDeviceName],
            columnSalary: user[columnSalary],
            columnOvertimeRate: user[columnOvertimeRate],
            columnStartDate: user[columnStartDate],
            columnStartTime: user[columnStartTime],
            columnEmbedding: _floatListToBytes(user[columnEmbedding] as List<double>),
            columnImageFile: user[columnImageFile],
            columnMacAddress: user[columnMacAddress],
            columnEmployeeType: user[columnEmployeeType],
            columnAllowAttendanceModes: user[columnAllowAttendanceModes],
            columnAllowAttendanceActions: user[columnAllowAttendanceActions],
            columnVisibleDataTypes: user[columnVisibleDataTypes],
            columnAddedBy: user[columnAddedBy],
            columnpayPeriod: user[columnpayPeriod],
            columnsalaryRules: user[columnsalaryRules],
            columndepartment: user[columndepartment],
            columnisLeader: user[columnisLeader],
            columnlistOfDevices: user[columnlistOfDevices],
            columnAsAdmin: user[columnAsAdmin],
          },
          where: '$columnId = ?',
          whereArgs: [id],
        );
      } else {
        id = await txn.insert(
          table,
          {
            columnName: user[columnName],
            columnEmployeeId: user[columnEmployeeId],
            columnDesignation: user[columnDesignation],
            columnAddress: user[columnAddress],
            columnContactEmail: user[columnContactEmail],
            columnContactNumber: user[columnContactNumber],
            columnDeviceName: user[columnDeviceName],
            columnSalary: user[columnSalary],
            columnOvertimeRate: user[columnOvertimeRate],
            columnStartDate: user[columnStartDate],
            columnStartTime: user[columnStartTime],
            columnEmbedding: _floatListToBytes(user[columnEmbedding] as List<double>),
            columnImageFile: user[columnImageFile],
            columnMacAddress: user[columnMacAddress],
            columnEmployeeType: user[columnEmployeeType],
            columnAllowAttendanceModes: user[columnAllowAttendanceModes],
            columnAllowAttendanceActions: user[columnAllowAttendanceActions],
            columnVisibleDataTypes: user[columnVisibleDataTypes],
            columnAddedBy: user[columnAddedBy],
            columnpayPeriod: user[columnpayPeriod],
            columnsalaryRules: user[columnsalaryRules],
            columndepartment: user[columndepartment],
            columnisLeader: user[columnisLeader],
            columnlistOfDevices: user[columnlistOfDevices],
            columnAsAdmin: user[columnAsAdmin],
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      return id;
    });
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;

    if (user[columnImageFile] == null) {
      throw Exception("Image file is required");
    }

    // ✅ Wrapped in transaction for atomicity
    return await db.transaction((txn) async {
      final id = await txn.insert(
        table,
        {
          columnName: user[columnName],
          columnEmployeeId: user[columnEmployeeId],
          columnDesignation: user[columnDesignation],
          columnAddress: user[columnAddress],
          columnContactEmail: user[columnContactEmail],
          columnContactNumber: user[columnContactNumber],
          columnDeviceName: user[columnDeviceName],
          columnSalary: user[columnSalary],
          columnOvertimeRate: user[columnOvertimeRate],
          columnStartDate: user[columnStartDate],
          columnStartTime: user[columnStartTime],
          columnEmbedding: _floatListToBytes(user[columnEmbedding] as List<double>),
          columnImageFile: user[columnImageFile],
          columnMacAddress: user[columnMacAddress],
          columnEmployeeType: user[columnEmployeeType],
          columnAllowAttendanceModes: user[columnAllowAttendanceModes],
          columnAllowAttendanceActions: user[columnAllowAttendanceActions],
          columnVisibleDataTypes: user[columnVisibleDataTypes],
          columnAddedBy: user[columnAddedBy],
          columnpayPeriod: user[columnpayPeriod],
          columnsalaryRules: user[columnsalaryRules],
          columndepartment: user[columndepartment],
          columnisLeader: user[columnisLeader],
          columnlistOfDevices: user[columnlistOfDevices],
          columnAsAdmin: user[columnAsAdmin]
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      List<dynamic> beforeList = jsonDecode(user[columnlistOfDevices]);
      List<List<String>> currentEmployeeDeviceList = List<List<String>>.from(
          beforeList.map((d) => List<String>.from(d))
      );

      await txn.insert('sync_table', SyncModel(
          operation: 'insert',
          tableName: table,
          recordId: id.toString(),
          payload: jsonEncode(user),
          macId: user[columnMacAddress]
      ).toMap());

      return id;
    });
  }

  Future<void> insertSync(SyncModel sync) async {
    final db = await database;
    await db.insert('sync_table', sync.toMap());
  }

  Future<bool> hasPendingOperations() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM sync_table'),
    ) ?? 0;
    final has = count > 0;
    return has;
  }

  Future<void> syncAllPendingOperations() async {
    if (_isSyncing) {
      return;
    }

    _isSyncing = true;
    try {
      final db = await database;
      final apiService = EmployeeApiService();

      final List<Map<String, dynamic>> idRows = await db.query(
        'sync_table',
        columns: ['id'],
      );

      if (idRows.isEmpty) {
        return;
      }

      for (final idRow in idRows) {
        final int syncId = idRow['id'] as int;

        try {
          final List<Map<String, dynamic>> rows = await db.query(
            'sync_table',
            where: 'id = ?',
            whereArgs: [syncId],
          );

          if (rows.isEmpty) {
            continue;
          }

          final row = rows.first;
          final syncModel = SyncModel.fromMap(row);

          bool success = false;

          if (syncModel.operation == 'delete') {
            success = await apiService.deleteEmployee(
              DeviceMAC: syncModel.macId!,
              employeeId: syncModel.recordId,
            );

            if (success) {
              await db.transaction((txn) async {
                await txn.delete(
                  'sync_table',
                  where: 'id = ?',
                  whereArgs: [syncId],
                );
              });
            }
            continue;
          }

          if (syncModel.payload == null || syncModel.payload.isEmpty) {
            continue;
          }

          final Map<String, dynamic> jsonData;
          try {
            jsonData = jsonDecode(syncModel.payload);
          } catch (e) {
            print('[problem] Invalid JSON in sync ID: $syncId, error: $e');
            continue;
          }

          if (jsonData['imageFile'] != null) {
            final List<dynamic> list = jsonData['imageFile'];
            Uint8List uint8list = Uint8List.fromList(List<int>.from(list));
            jsonData['imageFile'] = uint8list;
          }

          final employee = Employee.fromMap(jsonData);

          switch (syncModel.operation) {
            case 'insert':
              success = await apiService.createEmployee(employee);
              print('➕ Insert ${success ? 'success' : 'failed'} for employee ID: ${employee.employeeId}');
              break;
            case 'update':
              success = await apiService.updateEmployee(employee);
              print('📝 Update ${success ? 'success' : 'failed'} for macid: ${employee.macAddress} for employee ID: ${employee.employeeId}');
              break;
            default:
              print('❓ Unknown operation: ${syncModel.operation} for sync ID: $syncId');
              continue;
          }

          if (success) {
            await db.transaction((txn) async {
              await txn.delete(
                'sync_table',
                where: 'id = ?',
                whereArgs: [syncId],
              );
            });
          }
        } catch (e) {
          print('[problem] Error processing sync ID: $syncId, error: $e');
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> clearSyncTableOnlyThisMacId({required String macId}) async {
    final db = await database;
    await db.delete(
      'sync_table',
      where: 'macId = ?',
      whereArgs: [macId],
    );
  }

  Future<void> clearSyncTableAll() async {
    final db = await database;
    await db.delete('sync_table');
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final result = await db.query(
      table,
      where: '$columnContactEmail = ?',
      whereArgs: [email],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> doesEmployeeExist(
      String employeeId, EmployeeAttendanceProvider eAP) async {
    final db = await database;
    final result = await db.query(
      table,
      where: '$columnEmployeeId = ?',
      whereArgs: [employeeId],
      limit: 1,
    );
    if (result.isNotEmpty) {
      final row = result.first;

      final employeeMap = {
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
        columnAsAdmin: row[columnAsAdmin]
      };

      eAP.setEmployee(Employee.fromMap(employeeMap));
      return true;
    }

    return result.isNotEmpty;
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
        columnAsAdmin: row[columnAsAdmin]
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    final results = await db.query(table);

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
        columnAsAdmin: row[columnAsAdmin]
      };
    }).toList();
  }

  Future<Map<String, dynamic>?> getEmployeeByEmpIdAndMacId(
      {required String empId, required String macId}) async {
    final db = await database;
    final results = await db.query(
      table,
      where: '$columnEmployeeId = ? AND $columnMacAddress = ?',
      whereArgs: [empId, macId],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    final row = results.first;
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
      columnAsAdmin: row[columnAsAdmin]
    };
  }

  Future<void> updateUser(String id, Employee employee) async {
    final db = await database;

    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      final data = Map<String, dynamic>.from(employee.toMap());
      data.remove(columnId);

      if (data[columnEmbedding] is List<double>) {
        data[columnEmbedding] = _floatListToBytes(data[columnEmbedding]);
      }

      await txn.update(
        table,
        data,
        where: '$columnId = ?',
        whereArgs: [id],
      );

      await txn.insert('sync_table', SyncModel(
        operation: 'update',
        tableName: table,
        recordId: id,
        macId: employee.macAddress,
        payload: jsonEncode(employee.toMap()),
      ).toMap());
    });
  }

  Future<void> deleteUser(String employee_id, String macId) async {
    final db = await database;

    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      await txn.delete(table,
          where: '$columnEmployeeId = ?', whereArgs: [employee_id]);

      await txn.insert('sync_table', SyncModel(
          operation: 'delete',
          tableName: table,
          recordId: employee_id,
          macId: macId,
          payload: '{}').toMap());
    });
  }

  Future<void> deleteUserWithOutSync(String employee_id, String macId) async {
    final db = await database;

    await db.delete(table,
        where: '$columnEmployeeId = ?', whereArgs: [employee_id]);
  }

  Uint8List _floatListToBytes(List<double> embedding) {
    final byteData = ByteData(embedding.length * 4);
    for (int i = 0; i < embedding.length; i++) {
      byteData.setFloat32(i * 4, embedding[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  List<double> _bytesToFloatList(Uint8List bytes) {
    final byteData = ByteData.sublistView(bytes);
    return List.generate(
      bytes.length ~/ 4,
          (i) => byteData.getFloat32(i * 4, Endian.little),
    );
  }

  Future<void> deleteByMacId(String macId) async {
    final db = await database;

    await db.delete(
      table,
      where: "$columnMacAddress = ?",
      whereArgs: [macId],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }
  }

  Future<void> clearUsers() async {
    final db = await database;
    await db.delete(table);
  }
}