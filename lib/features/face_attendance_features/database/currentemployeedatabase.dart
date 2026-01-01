import 'dart:typed_data';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/employee.dart';

class CurrentEmployeeDatabase {
  static const _tableName = 'CurrentEmployee';
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), 'CurrentEmployee.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            employeeId TEXT,
            designation TEXT,
            address TEXT,
            contactEmail TEXT,
            contactNumber TEXT,
            deviceName TEXT,
            salary REAL,
            overtimeRate REAL,
            startDate DATE,
            startTime TIME,
            embedding BLOB NOT NULL,
            imageFile BLOB NOT NULL,
            macAddress TEXT,
            employeeType TEXT,
            allowedAttendanceModes TEXT,
            allowedAttendanceActions TEXT,
            visibleDataTypes TEXT,
            addedBy TEXT,
            payPeriod TEXT,
            salaryRules TEXT,
            department TEXT,
            isLeader INTEGER ,
            listOfDevices TEXT,
            asAdmin TEXT
          )
        ''');
      },
    );
    return _database!;
  }

  Future<void> deleteCurrentEmployeeDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'CurrentEmployee.db');

    await deleteDatabase(path);
    print("✅ CurrentEmployee.db deleted at $path");
  }

  Future<void> save(Employee employee) async {
    final db = await database;
    await db.delete(_tableName); // keep only one
    await db.insert(
      _tableName,
      {
        'name': employee.name,
        'employeeId': employee.employeeId,
        'designation': employee.designation,
        'address': employee.address,
        'contactEmail': employee.contactEmail,
        'contactNumber': employee.contactNumber,
        'deviceName': employee.deviceName,
        'salary': employee.salary,
        'overtimeRate': employee.overtimeRate,
        'startDate': employee.startDate,
        'startTime': employee.startTime,
        'embedding': _doubleListToBytes(employee.embedding),
        'imageFile': employee.imageFile,
        'macAddress': employee.macAddress,
        'employeeType': employee.employeeType,
        'allowedAttendanceModes': employee.allowedAttendanceModes,
        'allowedAttendanceActions': employee.allowedAttendanceActions,
        'visibleDataTypes': employee.visibleDataTypes,
        'addedBy': employee.addedBy,
        'payPeriod': employee.payPeriod,
        'salaryRules': employee.salaryRules,
        'department': employee.department,
        'isLeader': employee.isLeader,
        'listOfDevices' :employee.listOfDevices,
        'asAdmin':employee.asAdmin
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Employee?> get() async {
    final db = await database;
    final List<Map<String, dynamic>> result =
    await db.query(_tableName, limit: 1);

    if (result.isNotEmpty) {
      final map = result.first;
      // print('map : ${map['isLeader']}  type: ${map['isLeader']}');
      return Employee(
        id: map['id'],
        name: map['name'],
        employeeId: map['employeeId'],
        designation: map['designation'],
        address: map['address'],
        contactEmail: map['contactEmail'],
        contactNumber: map['contactNumber'],
        deviceName: map['deviceName'],
        salary: map['salary'],
        overtimeRate: map['overtimeRate'],
        startDate: map['startDate'],
        startTime: map['startTime'],
        embedding: _bytesToDoubleList(map['embedding']),
        imageFile: map['imageFile'],
        macAddress: map['macAddress'],
        employeeType: map['employeeType'],
        allowedAttendanceModes: map['allowedAttendanceModes'],
        allowedAttendanceActions: map['allowedAttendanceActions'],
        visibleDataTypes: map['visibleDataTypes'],
        addedBy: map['addedBy'],
        payPeriod: map['payPeriod'],
        salaryRules: map['salaryRules'],
        department: map['department'],
        isLeader: map['isLeader'],
        listOfDevices: map['listOfDevices'],
        asAdmin: map['asAdmin'],
      );
    }
    return null;
  }

  Future<void> clear() async {
    final db = await database;
    await db.delete(_tableName);
  }

  // Convert List<double> to binary (BLOB)
  Uint8List _doubleListToBytes(List<double> list) {
    final byteData = ByteData(list.length * 8);
    for (int i = 0; i < list.length; i++) {
      byteData.setFloat64(i * 8, list[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  // Convert BLOB back to List<double>
  List<double> _bytesToDoubleList(Uint8List bytes) {
    final byteData = ByteData.sublistView(bytes);
    final list = <double>[];
    for (int i = 0; i < byteData.lengthInBytes; i += 8) {
      list.add(byteData.getFloat64(i, Endian.little));
    }
    return list;
  }
}
