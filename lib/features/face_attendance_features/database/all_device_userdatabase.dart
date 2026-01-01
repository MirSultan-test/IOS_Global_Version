// import 'dart:convert';
// import 'dart:typed_data';
//
// import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
//
// import '../models/employee.dart';
// import '../models/sync_model.dart';
// import '../services/employee_api_service.dart';
//
// class AllDeviceUserdatabase {
//   bool _isSyncing = false;
//   static final _databaseName = "allEmployeesInfo.db";
//   static final _databaseVersion = 3;
//
//   static final table = "employees";
//   static final columnId = "id";
//   static final columnName = "name";
//   static final columnEmployeeId = "employeeId";
//   static final columnDesignation = "designation";
//   static final columnAddress = "address";
//   static final columnContactEmail = "contactEmail";
//   static final columnContactNumber = "contactNumber";
//   static final columnDeviceName = 'deviceName';
//   static final columnSalary = "salary";
//   static final columnOvertimeRate = "overtimeRate";
//   static final columnStartDate = 'startDate';
//   static final columnStartTime = 'startTime';
//   static final columnEmbedding = "embedding";
//   static final columnImageFile = "imageFile";
//
//   static final columnMacAddress = "macAddress";
//   static final columnEmployeeType = "employeeType";
//   static final columnAllowAttendanceModes = 'allowedAttendanceModes';
//   static final columnAllowAttendanceActions = "allowedAttendanceActions";
//   static final columnVisibleDataTypes = 'visibleDataTypes';
//   static final columnAddedBy = 'addedBy';
//   static final columnpayPeriod = 'payPeriod';
//   static final columnsalaryRules = 'salaryRules';
//   static final columndepartment = 'department';
//   static final columnisLeader = 'isLeader';
//   static final columnlistOfDevices = 'listOfDevices';
//   static final columnAsAdmin = 'asAdmin';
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
//     final path = join(await getDatabasesPath(), _databaseName);
//     return await openDatabase(
//       path,
//       version: _databaseVersion,
//       onCreate: _onCreate,
//       onUpgrade: _onUpgrade,
//     );
//   }
//
//   Future<void> deleteDB() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, _databaseName);
//
//     await deleteDatabase(path);
//     print("✅ $_databaseName deleted at $path");
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE $table (
//         $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
//         $columnName TEXT ,
//         $columnEmployeeId TEXT ,
//         $columnDesignation TEXT,
//         $columnAddress TEXT ,
//         $columnContactEmail TEXT ,
//         $columnContactNumber TEXT,
//         $columnDeviceName TEXT ,
//         $columnSalary REAL,
//         $columnOvertimeRate REAL,
//         $columnStartDate DATE,
//         $columnStartTime TIME,
//         $columnEmbedding BLOB NOT NULL,
//         $columnImageFile BLOB NOT NULL,
//         $columnMacAddress TEXT,
//         $columnEmployeeType TEXT,
//         $columnAllowAttendanceModes TEXT,
//         $columnAllowAttendanceActions TEXT,
//         $columnVisibleDataTypes TEXT,
//         $columnAddedBy TEXT,
//         $columnpayPeriod TEXT,
//         $columnsalaryRules TEXT,
//         $columndepartment TEXT,
//         $columnisLeader INTEGER,
//         $columnlistOfDevices TEXT,
//         $columnAsAdmin asAdmin
//       )
//     ''');
//
//     await db.execute('''
//       CREATE INDEX idx_employeeType ON $table($columnEmployeeType)
//     ''');
//     await db.execute('''
//       CREATE INDEX idx_employeeId ON $table($columnEmployeeId)
//     ''');
//
//     await db.execute('''
//       CREATE TABLE sync_table (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         operation TEXT NOT NULL,
//         table_name TEXT NOT NULL,
//         record_id TEXT NOT NULL,
//         macId TEXT,
//         payload LONGTEXT NOT NULL
//       )
//     ''');
//
//     await db.execute(
//       'CREATE INDEX idx_sync_table_name ON sync_table(table_name)',
//     );
//   }
//
//   Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
//     if (oldVersion < 3) {
//       await db.execute('DROP TABLE IF EXISTS $table');
//       await _onCreate(db, newVersion);
//     }
//   }
//
//   // Insert a user into the database
//   Future<int> insertUser(Map<String, dynamic> user) async {
//     final db = await database;
//
//     // Ensure that imageFile is provided and not null
//     if (user[columnImageFile] == null) {
//       throw Exception("Image file is required");
//     }
//
//     final id = await db.insert(
//       table,
//       {
//         columnName: user[columnName],
//         columnEmployeeId: user[columnEmployeeId],
//         columnDesignation: user[columnDesignation],
//         columnAddress: user[columnAddress],
//         columnContactEmail: user[columnContactEmail],
//         columnContactNumber: user[columnContactNumber],
//         columnDeviceName: user[columnDeviceName],
//         columnSalary: user[columnSalary],
//         columnOvertimeRate: user[columnOvertimeRate],
//         columnStartDate: user[columnStartDate],
//         columnStartTime: user[columnStartTime],
//         columnEmbedding:
//         _floatListToBytes(user[columnEmbedding] as List<double>),
//         columnImageFile: user[columnImageFile],
//         // Store image as BLOB (NOT NULL)
//         columnMacAddress: user[columnMacAddress],
//         columnEmployeeType: user[columnEmployeeType],
//         columnAllowAttendanceModes: user[columnAllowAttendanceModes],
//         columnAllowAttendanceActions: user[columnAllowAttendanceActions],
//         columnVisibleDataTypes: user[columnVisibleDataTypes],
//         columnAddedBy: user[columnAddedBy],
//         columnpayPeriod: user[columnpayPeriod],
//         columnsalaryRules: user[columnsalaryRules],
//         columndepartment: user[columndepartment],
//         columnisLeader: user[columnisLeader],
//         columnlistOfDevices: user[columnlistOfDevices],
//         columnAsAdmin :user[columnAsAdmin]
//
//       },
//       conflictAlgorithm: ConflictAlgorithm.ignore,
//     );
//
//     // Decode the JSON string
//     List<dynamic> beforeList = jsonDecode(user[columnlistOfDevices]);
//
//     // Convert it to List<List<String>>
//     List<List<String>> currentEmployeeDeviceList = List<List<String>>.from(
//         beforeList.map((d) => List<String>.from(d))
//     );
//
//
//
//     // await insertSync(
//     //   SyncModel(
//     //     operation: 'insert',
//     //     tableName: table,
//     //     recordId: id.toString(),
//     //     payload: jsonEncode(user),
//     //   ),
//     // );
//
//     // if(currentEmployeeDeviceList.length>1)
//     // {
//     //   for(int i =1;i<currentEmployeeDeviceList.length;i++)
//     //   {
//     //     user[columnDeviceName] = currentEmployeeDeviceList[i][1];
//     //     user[columnMacAddress] = currentEmployeeDeviceList[i][0];
//     //
//     //     await insertSync(
//     //       SyncModel(
//     //         operation: 'insert',
//     //         tableName: table,
//     //         recordId: id.toString(),
//     //         payload: jsonEncode(user),
//     //       ),
//     //     );
//     //   }
//     // }
//
//     return id;
//   }
//
//   Future<void> insertSync(SyncModel sync) async {
//     final db = await database;
//     await db.insert('sync_table', sync.toMap());
//   }
//
//   /*Future<bool> hasPendingOperations() async {
//     final db = await database;
//     final List<Map<String, dynamic>> rows =
//     await db.query('sync_table', limit: 1);
//     final hasOps = rows.isNotEmpty;
//
//     if (!hasOps) print('ℹ️ No pending operations to sync');
//
//     return hasOps;
//   }*/
//
//   // Future<bool> hasPendingOperations() async {
//   //   final db = await database;
//   //   print('Sony 0');
//   //   final rows = await db.rawQuery(
//   //     'SELECT EXISTS(SELECT 1 FROM sync_table LIMIT 1) AS has',
//   //   );
//   //   print('Sony 1');
//   //   final has = (rows.first['has'] as int) == 1;
//   //   if (!has) print('ℹ️ No pending operations to sync');
//   //   print("has: $has");
//   //   return has;
//   // }
//
//   // Future<bool> hasPendingOperations() async {
//   //   final db = await database;
//   //   final count = Sqflite.firstIntValue(
//   //     await db.rawQuery('SELECT COUNT(*) FROM sync_table'),
//   //   ) ?? 0;
//   //   final has = count > 0;
//   //   if (!has) print('ℹ️ No pending operations to sync');
//   //   print('has: $has');
//   //   return has;
//   // }
//
//
//   // Future<void> syncAllPendingOperations() async {
//   //   // Check if already syncing
//   //   if (_isSyncing) {
//   //     print('⏳ Sync already in progress, skipping this call');
//   //     return;
//   //   }
//   //
//   //   _isSyncing = true; // Mark as syncing
//   //   try {
//   //     final db = await database;
//   //     final apiService = EmployeeApiService();
//   //
//   //     // First, fetch all pending operations outside of a transaction
//   //     final List<Map<String, dynamic>> rows = await db.query('sync_table');
//   //
//   //     if (rows.isEmpty) {
//   //       print('ℹ️ No pending operations to sync');
//   //       return;
//   //     }
//   //
//   //     print('🔄 Starting sync of ${rows.length} pending operations');
//   //
//   //     for (final row in rows) {
//   //       final syncModel = SyncModel.fromMap(row);
//   //       final int? syncId = syncModel.id;
//   //
//   //       try {
//   //         bool success = false;
//   //
//   //         if (syncModel.operation == 'delete') {
//   //           success = await apiService.deleteEmployee(
//   //             DeviceMAC: syncModel.macId!,
//   //             employeeId: syncModel.recordId,
//   //           );
//   //           print('🗑️ Delete ${success ? 'success' : 'failed'} for macid: ${syncModel.macId} employee ID: ${syncModel.recordId}');
//   //
//   //           if (success) {
//   //             await db.transaction((txn) async {
//   //               await txn.delete(
//   //                 'sync_table',
//   //                 where: 'id = ?',
//   //                 whereArgs: [syncId],
//   //               );
//   //             });
//   //             print('✅ Sync entry deleted for ID: $syncId');
//   //           }
//   //           continue;
//   //         }
//   //
//   //         if (syncModel.payload == null || syncModel.payload.isEmpty) {
//   //           print('⚠️ Empty payload for sync ID: $syncId, skipping');
//   //           continue;
//   //         }
//   //
//   //         final Map<String, dynamic> jsonData;
//   //         try {
//   //           jsonData = jsonDecode(syncModel.payload);
//   //         } catch (e) {
//   //           print('❌ Invalid JSON in sync ID: $syncId, error: $e');
//   //           continue;
//   //         }
//   //
//   //         if (jsonData['imageFile'] != null) {
//   //           final List<dynamic> list = jsonData['imageFile'];
//   //           Uint8List uint8list = Uint8List.fromList(List<int>.from(list));
//   //           jsonData['imageFile'] = uint8list;
//   //         }
//   //
//   //         final employee = Employee.fromMap(jsonData);
//   //
//   //         switch (syncModel.operation) {
//   //           case 'insert':
//   //             success = await apiService.createEmployee(employee);
//   //             print('➕ Insert ${success ? 'success' : 'failed'} for employee ID: ${employee.employeeId}');
//   //             break;
//   //           case 'update':
//   //             success = await apiService.updateEmployee(employee);
//   //             print('📝 Update ${success ? 'success' : 'failed'} for macid: ${employee.macAddress} for employee ID: ${employee.employeeId}');
//   //             break;
//   //           default:
//   //             print('❓ Unknown operation: ${syncModel.operation} for sync ID: $syncId');
//   //             continue;
//   //         }
//   //
//   //         if (success) {
//   //           await db.transaction((txn) async {
//   //             await txn.delete(
//   //               'sync_table',
//   //               where: 'id = ?',
//   //               whereArgs: [syncId],
//   //             );
//   //           });
//   //           print('✅ Sync entry deleted for ID: $syncId');
//   //         } else {
//   //           print('⚠️ API operation failed for sync ID: $syncId - will retry on next timer cycle');
//   //         }
//   //       } catch (e) {
//   //         print('❌ Error processing sync ID: $syncId, error: $e');
//   //       }
//   //     }
//   //
//   //     print('✅ Sync process completed');
//   //   } finally {
//   //     _isSyncing = false; // Release the lock
//   //   }
//   // }
//
//   // Future<void> clearSyncTable() async {
//   //   final db = await database;
//   //   await db.delete('sync_table');
//   // }
//
//   // Check if an email exists in the database
//   Future<bool> emailExists(String email) async {
//     final db = await database;
//     final result = await db.query(
//       table,
//       where: '$columnContactEmail = ?',
//       whereArgs: [email],
//       limit: 1,
//     );
//     return result.isNotEmpty;
//   }
//
//   Future<bool> doesEmployeeExist(
//       String employeeId, EmployeeAttendanceProvider eAP) async {
//     final db = await database;
//     final result = await db.query(
//       table,
//       where: '$columnEmployeeId = ?',
//       whereArgs: [employeeId],
//       limit: 1,
//     );
//     if (result.isNotEmpty) {
//       final row = result.first;
//
//       final employeeMap = {
//         columnId: row[columnId],
//         columnName: row[columnName],
//         columnEmployeeId: row[columnEmployeeId],
//         columnDesignation: row[columnDesignation],
//         columnAddress: row[columnAddress],
//         columnContactEmail: row[columnContactEmail],
//         columnContactNumber: row[columnContactNumber],
//         columnDeviceName: row[columnDeviceName],
//         columnSalary: row[columnSalary],
//         columnOvertimeRate: row[columnOvertimeRate],
//         columnStartDate: row[columnStartDate],
//         columnStartTime: row[columnStartTime],
//         columnEmbedding: _bytesToFloatList(row[columnEmbedding] as Uint8List),
//         columnImageFile: row[columnImageFile],
//         columnMacAddress: row[columnMacAddress],
//         columnEmployeeType: row[columnEmployeeType],
//         columnAllowAttendanceModes: row[columnAllowAttendanceModes],
//         columnAllowAttendanceActions: row[columnAllowAttendanceActions],
//         columnVisibleDataTypes: row[columnVisibleDataTypes],
//         columnAddedBy: row[columnAddedBy],
//         columnpayPeriod: row[columnpayPeriod],
//         columnsalaryRules: row[columnsalaryRules],
//         columndepartment: row[columndepartment],
//         columnisLeader: row[columnisLeader],
//         columnlistOfDevices: row[columnlistOfDevices],
//         columnAsAdmin:row[columnAsAdmin]
//       };
//
//       eAP.setEmployee(Employee.fromMap(employeeMap));
//       return true;
//     }
//
//     return result.isNotEmpty;
//   }
//
//   // Get all users from the database
//   Future<List<Map<String, dynamic>>> getUsers() async {
//     final db = await database;
//     final results = await db.query(table);
//     return results.map((row) {
//       return {
//         columnId: row[columnId],
//         columnName: row[columnName],
//         columnEmployeeId: row[columnEmployeeId],
//         columnDesignation: row[columnDesignation],
//         columnAddress: row[columnAddress],
//         columnContactEmail: row[columnContactEmail],
//         columnContactNumber: row[columnContactNumber],
//         columnDeviceName: row[columnDeviceName],
//         columnSalary: row[columnSalary],
//         columnOvertimeRate: row[columnOvertimeRate],
//         columnStartDate: row[columnStartDate],
//         columnStartTime: row[columnStartTime],
//         columnEmbedding: _bytesToFloatList(row[columnEmbedding] as Uint8List),
//         columnImageFile: row[columnImageFile],
//         // Convert BLOB back to file
//
//         columnMacAddress: row[columnMacAddress],
//         columnEmployeeType: row[columnEmployeeType],
//         columnAllowAttendanceModes: row[columnAllowAttendanceModes],
//         columnAllowAttendanceActions: row[columnAllowAttendanceActions],
//         columnVisibleDataTypes: row[columnVisibleDataTypes],
//         columnAddedBy: row[columnAddedBy],
//         columnpayPeriod: row[columnpayPeriod],
//         columnsalaryRules: row[columnsalaryRules],
//         columndepartment: row[columndepartment],
//         columnisLeader: row[columnisLeader],
//         columnlistOfDevices: row[columnlistOfDevices],
//         columnAsAdmin:row[columnAsAdmin]
//       };
//     }).toList();
//   }
//
//   // Update an existing user
//   Future<void> updateUser(String id, Employee employee) async {
//     final db = await database;
//
//     // Create a modifiable map
//     final data = Map<String, dynamic>.from(employee.toMap());
//
//     // Remove the primary key (we don't update the id)
//     data.remove(columnId);
//
//     // Convert embedding if it's a List<double>
//     if (data[columnEmbedding] is List<double>) {
//       data[columnEmbedding] = _floatListToBytes(data[columnEmbedding]);
//     }
//
//     await db.update(
//       table,
//       data,
//       where: '$columnId = ?',
//       whereArgs: [id],
//     );
//
//     await insertSync(
//       SyncModel(
//         operation: 'update',
//         tableName: table,
//         recordId: id,
//         macId: employee.macAddress,
//         payload: jsonEncode(employee.toMap()),
//       ),
//     );
//   }
//
//   Future<void> deleteUser(String employee_id, String macId) async {
//     final db = await database;
//
//     await db.delete(table,
//         where: '$columnEmployeeId = ?', whereArgs: [employee_id]);
//
//     await insertSync(
//       SyncModel(
//           operation: 'delete',
//           tableName: table,
//           recordId: employee_id,
//           macId: macId,
//           payload: '{}'),
//     );
//   }
//
//   // Convert a list of float numbers to bytes (for embedding)
//   Uint8List _floatListToBytes(List<double> embedding) {
//     final byteData = ByteData(embedding.length * 4);
//     for (int i = 0; i < embedding.length; i++) {
//       byteData.setFloat32(i * 4, embedding[i], Endian.little);
//     }
//     return byteData.buffer.asUint8List();
//   }
//
//   // Convert bytes back to a list of float numbers (for embedding)
//   List<double> _bytesToFloatList(Uint8List bytes) {
//     final byteData = ByteData.sublistView(bytes);
//     return List.generate(
//       bytes.length ~/ 4,
//           (i) => byteData.getFloat32(i * 4, Endian.little),
//     );
//   }
//
//   // Close the database
//   Future<void> close() async {
//     if (_database != null) {
//       await _database!.close();
//       _database = null;
//     }
//   }
//
//   Future<void> clearUsers() async {
//     final db = await database;
//     await db.delete(table); // replace 'users' with your actual table name
//   }
// }
