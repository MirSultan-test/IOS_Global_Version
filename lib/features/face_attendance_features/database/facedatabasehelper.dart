import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/attendance_entry.dart';
import '../models/leave_application.dart';
import '../models/task_model.dart';

class faceDatabaseHelper {
  static const _databaseName = 'employeeRules.db';
  static const _databaseVersion = 1;
  static const _macIdsTable = 'macIds';
  static const _empTable = 'employees';
  static const _attendanceTable = 'attendance';
  static const _leaveApplications = 'leave_applications';
  static const _tasks = 'tasks';
  static const _rulesTable = 'rules';
  static const _specialTimeTable = 'timeTable';
  static const _holidaysTable = 'holidays';
  static const _generalDayTable = 'generalDays';
  static const _replaceDayTable = 'replaceDays';
  static const _maternalLeaveTable = 'maternalLeave';
  static const _marriageLeaveTable = 'marriageLeave';
  static const _paternalLeaveTable = 'paternalLeave';
  static const _companyHolidayTable = 'companyHolidayLeave';
  static const _casualLeaveTable = 'casualLeave';
  static const _earnedLeaveTable = 'earnedLeave';
  static const _sickLeaveTable = 'sickLeave';
  static const _otherLeaveTable = 'otherLeave';
  static const _withoutPayLeaveTable = 'withoutPayLeave';
  static const _restLeaveTable = 'restLeave';
  static const _punchDocumentTable = 'punchDocument';
  static const _latePunchDocumentTable = 'latePunchDocument';
  static const _payDetailsTable = 'payDetails';
  static const _headerTable = 'headerTable';
  static const _valueTable = 'valueTable';
  static const _selectOption = 'selected_options';

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate:_createMacTable ,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createMacTable(Database db, int version) async{
    await db.execute('''
          CREATE TABLE IF NOT EXISTS $_macIdsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            macId TEXT UNIQUE
          )
        ''');
  }

  Future<bool> macIdExists( String macId) async {
    final db = await database;
    final result = await db.query(
      _macIdsTable,
      where: 'macId = ?',
      whereArgs: [macId],
      limit: 1,
    );

    return result.isNotEmpty;
  }


  Future<void> ensureMacIdInitialized(String macId) async {
    final db = await database;

    final result = await db.query(
      _macIdsTable,
      where: 'macId = ?',
      whereArgs: [macId],
    );

    if (result.isNotEmpty) {
      return;
    }

    await db.insert(_macIdsTable, {"macId": macId});
    await _createTable(db, macId);
  }

  Future<bool> isPayPeriodisEmpty({required String macId}) async {
    final db = await database;
    final result = await db
        .rawQuery('SELECT COUNT(*) as count FROM ${_table(macId, _empTable)}');
    int? count = Sqflite.firstIntValue(result);
    return (count ?? 0) == 0;
  }

  Future<void> _createTable(Database db, String macId) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS ${_table(macId, _empTable)} (
      employeeId INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      startDay TEXT,
      startWeek TEXT,
      payPeriod Text,
      salary TEXT,
      otherSalary Text,
      leave Text,
      hourlyRate TEXT,
      overtimeSalary TEXT,
      overtimeFixed TEXT,
      selectedOvertimeOption TEXT,
      isSelectedFixedHourlyRate TEXT,
      status TEXT,
      shift TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS ${_table(macId,_rulesTable)} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      empId TEXT,
      ruleId TEXT,
      ruleStatus INTEGER DEFAULT 0,
      param1 Text ,
      param2 Text ,
      param3 Text ,
      param4 Text,
      param5 Text,
      param6 Text,
      FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
    )
  ''');

    await db.execute('''
CREATE TABLE IF NOT EXISTS ${_table(macId,_specialTimeTable)} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  empId TEXT NOT NULL,
  ruleId TEXT,          
  date TEXT NOT NULL,   
  param1 TEXT,          
  param2 TEXT,         
  param3 TEXT,          
  param4 TEXT,          
  param5 TEXT,          
  param6 TEXT,        
  FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)}(employeeId) ON DELETE CASCADE
)
''');


    await db.execute('''
    CREATE TABLE IF NOT EXISTS ${_table(macId,_attendanceTable)} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      empId TEXT,
      date TEXT,
      in1 TEXT,
      out1 TEXT,
      in2 TEXT,
      out2 TEXT,
      in3 TEXT,
      out3 TEXT,
      week TEXT,
      weekID TEXT,
      FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
    )
  ''');

    await db.execute('''
      CREATE TABLE ${_table(macId,_leaveApplications)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employeeId TEXT,
        employeeName TEXT,
        approverName TEXT,
        deviceMAC TEXT,
        startDate TEXT,
        endDate TEXT,
        description TEXT,
        leaveCategory TEXT,
        leaveType TEXT,
        documentUrl TEXT,
        createdAt TEXT,
        status TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${_table(macId,_tasks)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        taskDescription TEXT,
        lastDate TEXT,
        documentUrl TEXT,
        deviceMac TEXT,
        employeeId TEXT,
        status TEXT,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_holidaysTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_generalDayTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_replaceDayTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        rdate TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_maternalLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_paternalLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_marriageLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_companyHolidayTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_sickLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_casualLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_earnedLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_otherLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_withoutPayLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_restLeaveTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_punchDocumentTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT ,
        CutSalary TEXT ,
        image_path TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${_table(macId,_latePunchDocumentTable)} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT ,
        startTime TEXT,
        endTime TEXT,
        CutSalary TEXT ,
        image_path TEXT,
        description TEXT,
        FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
  CREATE TABLE IF NOT EXISTS ${_table(macId, _payDetailsTable)} (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    empId INTEGER,

    standardPay REAL,
    overtimePay REAL,
    grandTotalPay REAL,
    normalOvertime TEXT,
    weekendOvertime TEXT,
    holidayOvertime TEXT,
    lateCount INTEGER,
    earlyDepartureCount INTEGER,
    totalLatenessHours INTEGER,
    missedPunch INTEGER,
    noReasonFull REAL,
    date TEXT,

    absentDeduction REAL DEFAULT 0.0,
    lateArrivalDeduction REAL DEFAULT 0.0,
    earlyDepartureDeduction REAL DEFAULT 0.0,
    missPunchDeduction REAL DEFAULT 0.0,
    leaveDeduction REAL DEFAULT 0.0,
    totalDeduction REAL DEFAULT 0.0,
    FOREIGN KEY (empId) REFERENCES ${_table(macId, _empTable)} (employeeId) ON DELETE CASCADE
  )
''');


    await db.execute('''
    CREATE TABLE ${_table(macId,_selectOption)} (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    option_name TEXT NOT NULL,
    option_id INTEGER NOT NULL,
    is_selected INTEGER NOT NULL,
    mainContainerId INTEGER NOT NULL,
    FOREIGN KEY (mainContainerId) REFERENCES MainContainerTable(id) ON DELETE CASCADE
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS ${_table(macId,_headerTable)} (
      id_index INTEGER PRIMARY KEY AUTOINCREMENT,
      id_name TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS ${_table(macId,_valueTable)} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      empId INTEGER,
      id_index INTEGER,
      value TEXT,
      mainContainerId INTEGER NOT NULL,
      FOREIGN KEY (empId) REFERENCES ${_table(macId,_empTable)} (employeeId) ON DELETE CASCADE
    )
  ''');

    // List of default `id_name` values
    List<String> defaultIdNames = [
      'name',
      'normalOvertime',
      'weekendOvertime',
      'holidayOvertime',
      'lateCount',
      'earlyDepartureCount',
      'totalLatenessHours',
      'missedPunch',
      'noReasonFull',
      'standardPay',
      'overtimePay',
      'grandTotalPay'
    ];

    // Insert default rows
    for (int i = 0; i < defaultIdNames.length; i++) {
      await db.insert(
        _table(macId,_headerTable),
        {
          //'id_index': i, // Incremental id_index
          'id_name': defaultIdNames[i], // Default id_name from the list
        },
      );
    }
  }

  /// Build full dynamic table name
  String _table(String macId, String baseName) => 'm${macId}_$baseName';


  /// Employee

  Future<int> getNextEmployeeId({required String macId}) async {
    final db = await database;

    // Query for the maximum employeeId excluding '999'
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT MAX(employeeId) as maxId FROM ${_table(macId,_empTable)} WHERE employeeId != ?
    ''', ['999']);

    // Calculate the next employeeId
    int maxId = result.first['maxId'] ?? 0; // Default to 0 if no rows are found
    int nextId = maxId + 1;

    return nextId;
  }

  // Future<int> insertOrUpdateEmployee(Map<String, dynamic> employee,
  //     {String? name,required String macId}) async {
  //   final db = await database;
  //
  //   final existingEmployee = await db.query(
  //     _table(macId, _empTable),
  //     where: 'employeeId = ?',
  //     whereArgs: [employee['employeeId']],
  //   );
  //
  //   if (existingEmployee.isNotEmpty) {
  //     return await db.update(
  //       _table(macId, _empTable),
  //       employee,
  //       where: 'employeeId = ?',
  //       whereArgs: [employee['employeeId']],
  //     );
  //   } else {
  //     return await db.insert(_table(macId, _empTable), employee);
  //   }
  // }

  Future<int> insertOrUpdateEmployee(
      Map<String, dynamic> employee, {
        String? name,
        required String macId,
      }) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      // Check if employee exists (same logic)
      final existingEmployee = await txn.query(
        _table(macId, _empTable),
        where: 'employeeId = ?',
        whereArgs: [employee['employeeId']],
      );

      if (existingEmployee.isNotEmpty) {
        // Update existing employee (same logic)
        return await txn.update(
          _table(macId, _empTable),
          employee,
          where: 'employeeId = ?',
          whereArgs: [employee['employeeId']],
        );
      } else {
        // Insert new employee (same logic)
        return await txn.insert(
          _table(macId, _empTable),
          employee,
        );
      }
    });
  }




  // Future<void> insertEmployee(Map<String, dynamic> employee,{required String macId}) async {
  //   final db = await database;
  //
  //   await db.insert(_table(macId, _empTable), employee);
  // }

  Future<bool> doesContainerNameExist(String containerName,{required String macId}) async {
    final db = await database;
    final result = await db.query(
      _table(macId, _empTable),
      where: 'name = ?',
      whereArgs: [containerName],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getEmployees({required String macId}) async {
    final db = await database;
    return await db.query(_table(macId, _empTable));
  }

  Future<Map<String, dynamic>?> getEmployeeById(int id,{required String macId}) async {
    final db = await database;
    List<Map<String, dynamic>> result =
    await db.query(_table(macId, _empTable), where: 'employeeId = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> deleteEmployee(int employeeId, {required String macId}) async {
    print("delete Employee #########");
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.delete(
        _table(macId, _empTable),
        where: 'employeeId = ?',
        whereArgs: [employeeId],
      );
    });
  }


  Future<void> clearEmployeeRulesTable({required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(_table(macId, _empTable));
    });
  }


  ///Attendance
  Future<void> insertOrUpdateAttendanceEntries(
      List<AttendanceEntry> entries,{required String macId}) async {
    final db = await database;

    for (final entry in entries) {
      // print(
      //     '🔍 Checking for existing entry: empId=${entry.empId}, date=${entry.date}');

      final result = await db.query(
        _table(macId, _attendanceTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [entry.empId, entry.date],
      );

      if (result.isNotEmpty) {
        // print(
        //     '📝 Existing record found. Updating entry for empId=${entry.empId}, date=${entry.date}');
        // print('➡️ Updating with values: ${entry.toMap()}');

        await db.update(
          _table(macId, _attendanceTable),
          entry.toMap()..remove('id'),
          where: 'empId = ? AND date = ?',
          whereArgs: [entry.empId, entry.date],
        );
      } else {
        // print(
        //     '➕ No existing record. Inserting new entry for empId=${entry.empId}, date=${entry.date}');
        // print('➡️ Inserting values: ${entry.toMap()}');

        await db.insert(
          _table(macId, _attendanceTable),
          entry.toMap(),
        );
      }
    }

    // print(
    //     '✅ insertOrUpdateAttendanceEntries complete. Total processed: ${entries.length}');
  }

  Future<int> insertAttendance(Map<String, dynamic> attendanceData,{required String macId}) async {
    final db = await database;
    return await db.insert(_table(macId, _attendanceTable), attendanceData);
  }

  Future<List<Map<String, dynamic>>> getAttendanceByMonth(
      int empId, int year, int month,{required String macId}) async {
    final db = await database;
    String monthString = month.toString().padLeft(2, '0');
    return await db.query(
      _table(macId, _attendanceTable),
      where: 'empId = ? AND date LIKE ?',
      whereArgs: [empId, '$year-$monthString%'],
    );
  }

  Future<List<String>> getDistinctWeekIDs(int empId,{required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT DISTINCT weekID FROM ${_table(macId,_attendanceTable)}
    WHERE empId = ?
    ORDER BY weekID
  ''', [empId]);

    return result.map((row) => row['weekID']?.toString() ?? '').toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceByWeekID(
      int empId, String weekID,{required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _table(macId, _attendanceTable),
      where: 'empId = ? AND weekID = ?',
      whereArgs: [empId, weekID],
    );

    // Handle null values
    return result.map((row) {
      return row.map((key, value) => MapEntry(key, value ?? ''));
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceByWeeks(int empId,{required String macId}) async {
    final weekIDs = await getDistinctWeekIDs(empId,macId: macId);
    final List<Map<String, dynamic>> allWeekData = [];

    for (String weekID in weekIDs) {
      final weekData = await getAttendanceByWeekID(empId, weekID,macId: macId);
      allWeekData.addAll(weekData);
    }

    return allWeekData;
  }

  Future<List<String>> getDistinctSemiIDs(int empId,{required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT DISTINCT week FROM ${_table(macId,_attendanceTable)}
    WHERE empId = ?
    ORDER BY week
  ''', [empId]);

    return result.map((row) => row['week']?.toString() ?? '').toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceBySemiID(
      int empId, String week,{required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _table(macId, _attendanceTable),
      where: 'empId = ? AND week = ?',
      whereArgs: [empId, week],
    );

    // Handle null values
    return result.map((row) {
      return row.map((key, value) => MapEntry(key, value ?? ''));
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceBySemi(int empId,{required String macId}) async {
    final semiIDs = await getDistinctSemiIDs(empId,macId: macId);

    final List<Map<String, dynamic>> allSemiData = [];

    for (String semiID in semiIDs) {
      final weekData = await getAttendanceBySemiID(empId, semiID,macId: macId);
      allSemiData.addAll(weekData);
    }

    return allSemiData;
  }

  Future<int> updateAttendance(
      int empId, String date, List<String> newTimes,{required String macId}) async {
    final db = await database;
    List<Map<String, dynamic>> existingData = await db.query(
      _table(macId, _attendanceTable),
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingData.isNotEmpty) {
      Map<String, dynamic> existingAttendanceData = existingData.first;
      Map<String, dynamic> updatedAttendanceData = {
        'in1': newTimes[0] != '00:00'
            ? newTimes[0]
            : existingAttendanceData['in1'],
        'out1': newTimes[1] != '00:00'
            ? newTimes[1]
            : existingAttendanceData['out1'],
        'in2': newTimes[2] != '00:00'
            ? newTimes[2]
            : existingAttendanceData['in2'],
        'out2': newTimes[3] != '00:00'
            ? newTimes[3]
            : existingAttendanceData['out2'],
        'in3': newTimes[4] != '00:00'
            ? newTimes[4]
            : existingAttendanceData['in3'],
        'out3': newTimes[5] != '00:00'
            ? newTimes[5]
            : existingAttendanceData['out3'],
      };

      return await db.update(
        _table(macId, _attendanceTable),
        updatedAttendanceData,
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      return 0;
    }
  }

  Future<int> deleteAttendanceByEmployeeId(int empId,{required String macId}) async {
    final db = await database;

    return await db.delete(
      _table(macId, _attendanceTable),
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  Future<int> getLastScanMonth(int empId,{required String macId}) async {
    final db = await database;

    final result = await db.query(
      _table(macId, _attendanceTable),
      columns: ['date'],
      where: 'empId = ?',
      whereArgs: [empId],
      orderBy: 'id DESC',
      // Get the last inserted entry based on ID
      limit: 1,
    );

    if (result.isNotEmpty) {
      // Parse the date from the last entry
      DateTime lastDate = DateTime.parse(result.first['date'] as String);
      return lastDate.month; // Return the month from the last entry's date
    }

    return DateTime.now().month;
  }

  ///Rule

  Future<int> insertOrUpdateRule(
      Map<String, dynamic> rule, {
        required String macId,
      }) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      // Check if the rule already exists
      final existingRule = await txn.query(
        _table(macId, _rulesTable),
        where: 'empId = ? AND ruleId = ?',
        whereArgs: [rule['empId'], rule['ruleId']],
      );

      final ruleToSave = Map<String, dynamic>.from(rule);
      ruleToSave.remove('id');

      if (existingRule.isNotEmpty) {
        // Update existing rule
        return await txn.update(
          _table(macId, _rulesTable),
          ruleToSave,
          where: 'empId = ? AND ruleId = ?',
          whereArgs: [rule['empId'], rule['ruleId']],
        );
      } else {
        // Insert new rule
        return await txn.insert(
          _table(macId, _rulesTable),
          ruleToSave,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }


  Future<int> deleteRule(int empId, String ruleId, {required String macId}) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      return await txn.delete(
        _table(macId, _rulesTable),
        where: 'empId = ? AND ruleId = ?',
        whereArgs: [empId.toString(), ruleId],
      );
    });
  }


  Future<List<Map<String, dynamic>>?> getRule(int empId,{required String macId}) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(
      _table(macId,_rulesTable),
      where: 'empId = ?',
      whereArgs: [empId.toString()],
    );
    if (result.isNotEmpty) {
      return result;
    }

    return null;
  }

  Future<Map<String, dynamic>?> getRuleDetail(int empId, int ruleId,{required String macId}) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(
      _table(macId,_rulesTable),
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [empId.toString(), ruleId.toString()],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> deleteAllRulesForEmployee(int empId, {required String macId}) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      return await txn.delete(
        _table(macId, _rulesTable),
        where: 'empId = ?',
        whereArgs: [empId.toString()],
      );
    });
  }


  Future<List<String>> getParamsForId0(int empId,{required String macId}) async {
    final db = await database;

    // Query the database for records with ruleId = 0
    List<Map<String, dynamic>> result = await db.query(
      _table(macId,_rulesTable),
      columns: ['param1', 'param2', 'param3', 'param4', 'param5', 'param6'],
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [empId.toString(), '0'], // Filter for ruleId = 0
    );

    if (result.isEmpty) {
      return [];
    }

    // Handle the case where there are results
    final row = result.first; // Assume only one row for ruleId = 0
    return [
      row['param1'],
      row['param2'],
      row['param3'],
      row['param4'],
      row['param5'],
      row['param6'],
    ].where((value) => value != null).map((value) => value.toString()).toList();
  }

  ///Sepecial Time Table

  Future<int> insertOrUpdateSpecialOne(
      Map<String, dynamic> oneDay, {
        required String macId,
      }) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      // Check if the special time entry already exists
      final existingEntry = await txn.query(
        _table(macId, _specialTimeTable),
        where: 'empId = ? AND ruleId = ? AND date = ?',
        whereArgs: [oneDay['empId'], oneDay['ruleId'], oneDay['date']],
      );

      if (existingEntry.isNotEmpty) {
        final existingId = existingEntry.first['id'];
        final updateData = Map<String, dynamic>.from(oneDay);
        updateData['id'] = existingId; // ensure same PK

        return await txn.update(
          _table(macId, _specialTimeTable),
          updateData,
          where: 'empId = ? AND ruleId = ? AND date = ?',
          whereArgs: [oneDay['empId'], oneDay['ruleId'], oneDay['date']],
        );
      } else {
        oneDay.remove('id');
        // Insert new row
        return await txn.insert(
          _table(macId, _specialTimeTable),
          oneDay,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }


  Future<List<Map<String, dynamic>>> getAllSpecialForEmployee(String empId,{required String macId}) async {
    final db = await database;

    return await db.query(
      _table(macId,_specialTimeTable),
      where: 'empId = ?',
      whereArgs: [empId],
      orderBy: 'date ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getAll({required String macId}) async {
    final db = await database;

    return await db.query(
      _table(macId,_specialTimeTable),
      orderBy: 'date ASC',  // Keep the ordering
    );
  }

  Future<List<Map<String, dynamic>>> getSpecialFromTo({
    required String empId,
    required String startDate, // 'YYYY-MM-DD'
    required String endDate,   // 'YYYY-MM-DD'
    required String macId,
  }) async {
    final db = await database;

    return await db.query(
      _table(macId,_specialTimeTable),
      where: 'empId = ? AND date BETWEEN ? AND ?',
      whereArgs: [empId, startDate, endDate],
      orderBy: 'date ASC',
    );
  }

  Future<int> deleteSpecialOneDay({
    required String empId,
    required String ruleId,
    required String date, // 'YYYY-MM-DD'
    required String macId,
  }) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      return await txn.delete(
        _table(macId, _specialTimeTable),
        where: 'empId = ? AND ruleId = ? AND date = ?',
        whereArgs: [empId, ruleId, date],
      );
    });
  }

  Future<int> deleteAllSpecialForEmployee({
    required String empId,
    required String macId,
  }) async {
    final db = await database;

    return await db.transaction<int>((txn) async {
      final count = await txn.delete(
        _table(macId, _specialTimeTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
      return count;
    });
  }





  /// Holiday

  Future<void> insertHoliday(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // check if a holiday already exists for this empId + date
      final existing = await txn.query(
        _table(macId, _holidaysTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existing.isEmpty) {
        // insert new row only if not already there
        await txn.insert(
          _table(macId, _holidaysTable),
          {'empId': empId, 'date': date},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      // else do nothing
    });
  }

  Future<void> deleteHolidays(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _holidaysTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getHolidays(int empId,{required String macId}) async {
    final db = await database;
    return await db.query(_table(macId,_holidaysTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkHolidayExists({
    required String macId,
    required int empId,
    required String date, // e.g., '2025-10-13'
  }) async {
    final db = await database;
    final tableName = _table(macId, _holidaysTable);

    // Use LIKE to match only the date part
    final result = await db.query(
      tableName,
      where: 'empId = ? AND date LIKE ?',
      whereArgs: [empId, '$date%'], // % matches the time part
    );

    // Debug: print full table
    final fullTable = await db.query(tableName);
    // print('Full table ($tableName):');
    // for (var row in fullTable) {
    //   print(row);
    // }

    return result.isNotEmpty;
  }
  ///General Day

  Future<void> insertGeneralDay(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.insert(
        _table(macId, _generalDayTable),
        {'empId': empId, 'date': date},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> deleteGeneralDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _generalDayTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getGeneralDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_generalDayTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkGeneralDayExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _generalDayTable);

    // Use LIKE to match only the date part
    final result = await db.query(
      tableName,
      where: 'empId = ? AND date LIKE ?',
      whereArgs: [empId, '$date%'], // % matches the time part
    );

    return result.isNotEmpty;
  }

  //replace day

  /// Insert or update a replace-day record for an (empId, date).
  /// If a row already exists for the same empId & date, it updates rdate.
  /// Example: insertReplaceDay(2109058927, '2025-08-15 00:00:00.000', rdate: '2025-09-05 00:00:00.000')
  Future<void> insertReplaceDay(int empId, String date, {String? rdate, required String macId}) async {
    final db = await database;
    final table = _table(macId, _replaceDayTable);

    final normalizedRdate = (rdate == null || rdate.trim().isEmpty) ? null : rdate;

    await db.transaction((txn) async {
      // Check if (empId, date) exists
      final existing = await txn.query(
        table,
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        // Update rdate (and date if needed)
        await txn.update(
          table,
          {'empId': empId, 'date': date, 'rdate': normalizedRdate},
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert new
        await txn.insert(
          table,
          {'empId': empId, 'date': date, 'rdate': normalizedRdate},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteReplaceDay(int empId, {String? date, String? rdate, required String macId}) async {
    final db = await database;
    final table = _table(macId, _replaceDayTable);

    await db.transaction((txn) async {
      String where = 'empId = ?';
      final args = <Object>[empId];

      if (date != null) {
        where += ' AND date = ?';
        args.add(date);
      }
      if (rdate != null) {
        where += ' AND rdate = ?';
        args.add(rdate);
      }

      await txn.delete(table, where: where, whereArgs: args);
    });
  }


  /// Delete by a time window on either the original date or the replacement date.
  /// Set [byReplacementDate] to true to apply the range on rdate instead of date.
  Future<void> deleteReplaceDayByTime(
      int empId,
      String startDate,
      String endDate, {
        bool byReplacementDate = false,
        required String macId,
      }) async {
    final db = await database;
    final table = _table(macId, _replaceDayTable);
    final column = byReplacementDate ? 'rdate' : 'date';

    await db.transaction((txn) async {
      await txn.delete(
        table,
        where: 'empId = ? AND $column >= ? AND $column <= ?',
        whereArgs: [empId, startDate, endDate],
      );
    });
  }


  /// Fetch all replace-days for an employee (includes both date and rdate).
  Future<List<Map<String, dynamic>>> getReplaceDay(int empId,{required String macId}) async {
    final db = await database;
    final table = _table(macId,_replaceDayTable);

    return await db.query(
      table,
      where: 'empId = ?',
      whereArgs: [empId],
      orderBy: 'date ASC, rdate ASC',
    );
  }

  ///maternal leave  day table

  Future<void> insertMaternalLeaveDay(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      final existingRecord = await txn.query(
        _table(macId, _maternalLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _maternalLeaveTable),
          {'empId': empId, 'date': date},
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        await txn.insert(
          _table(macId, _maternalLeaveTable),
          {'empId': empId, 'date': date},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteMaternalLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _maternalLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getMaternalLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_maternalLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkMaternalLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _maternalLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }

  Future<List<String>> getEmployeesWithMaternalLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _maternalLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];
    // print('rows : $rows');

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }


  ///paternal leave  day table

  Future<void> insertPaternalLeaveDay(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      final existingRecord = await txn.query(
        _table(macId, _paternalLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _paternalLeaveTable),
          {'empId': empId, 'date': date},
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        await txn.insert(
          _table(macId, _paternalLeaveTable),
          {'empId': empId, 'date': date},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deletePaternalLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _paternalLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getPaternalLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query( _table(macId, _paternalLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkPaternalLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _paternalLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }
  Future<List<String>> getEmployeesWithPaternalLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _paternalLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///marriage leave  day table

  Future<void> insertMarriageLeaveDay(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      final existingRecord = await txn.query(
        _table(macId, _marriageLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _marriageLeaveTable),
          {'empId': empId, 'date': date},
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _marriageLeaveTable),
          {'empId': empId, 'date': date},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteMarriageLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _marriageLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getMarriageLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId, _marriageLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkMarriageLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _marriageLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }

  Future<List<String>> getEmployeesWithMarriageLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _marriageLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }


  ///company Holiday Leave day table

  Future<void> insertCompanyHolidayLeaveDay(int empId, String date, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      final existingRecord = await txn.query(
        _table(macId, _companyHolidayTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _companyHolidayTable),
          {'empId': empId, 'date': date},
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _companyHolidayTable),
          {'empId': empId, 'date': date},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteCompanyHolidayLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _companyHolidayTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getCompanyHolidayLeaveDay(
      int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_companyHolidayTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkCompanyHolidayLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _companyHolidayTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }

  Future<List<String>> getEmployeesWithCompanyHoliday({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _companyHolidayTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///

  /// documents

  Future<void> insertOrUpdatePunchDocument(
      int empId,
      String date,
      String imagePath,
      String cutSalary, {
        required String macId,
      }) async {
    final db = await database;

    await db.transaction((txn) async {
      try {
        final existingRecord = await txn.query(
          _table(macId, _punchDocumentTable),
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );

        final data = {
          'empId': empId,
          'date': date,
          'image_path': imagePath,
          'CutSalary': cutSalary,
        };

        if (existingRecord.isNotEmpty) {
          await txn.update(
            _table(macId, _punchDocumentTable),
            data,
            where: 'empId = ? AND date = ?',
            whereArgs: [empId, date],
          );
        } else {
          await txn.insert(
            _table(macId, _punchDocumentTable),
            data,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      } catch (e) {
        print('Crash in insertOrUpdatePunchDocument: $e');
      }
    });
  }

  Future<void> insertPunchDocument(
      int empId,
      String date,
      String imagePath,
      String cutSalary, {
        required String macId,
      }) async {
    final db = await database;

    await db.transaction((txn) async {
      try {
        await txn.insert(
          _table(macId, _punchDocumentTable),
          {
            'empId': empId,
            'date': date,
            'image_path': imagePath,
            'CutSalary': cutSalary,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        print('✅ Punch document inserted successfully.');
      } catch (e) {
        print('❌ insertPunchDocument error: $e');
      }
    });
  }

  Future<void> insertPunchDocumentFromMap(
      Map<String, dynamic> data, {
        required String macId,
      }) async {
    final db = await database;

    await db.transaction((txn) async {
      try {
        await txn.insert(
          _table(macId, _punchDocumentTable),

          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        print('✅ Punch document inserted successfully from Map.');
      } catch (e) {
        print('❌ insertPunchDocumentFromMap error: $e');
      }
    });
  }

  Future<int> deletePunchDocumentByID(int id, {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.delete(
        _table(macId, _punchDocumentTable),
        where: 'empId = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> deletePunchDocumentByDate(String date, {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.delete(
        _table(macId, _punchDocumentTable),
        where: 'date = ?',
        whereArgs: [date],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getPunchDocumentsByEmpId(int empId,{required String macId}) async {
    final db = await database;
    return await db.query(
      _table(macId,_punchDocumentTable),
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  ///

  /// late punch documents

  Future<void> insertOrUpdateLatePunchDocument(
      Map<String, dynamic> latePunchData, {
        required String macId,
      }) async {
    final db = await database;

    await db.transaction((txn) async {
      try {
        if (latePunchData['empId'] == null || latePunchData['date'] == null) {
          throw ArgumentError('empId and date are required in latePunchData');
        }

        final int empId = latePunchData['empId'] is int
            ? latePunchData['empId'] as int
            : int.parse(latePunchData['empId'].toString());
        final String date = latePunchData['date'].toString();

        final Map<String, dynamic> values = {
          'empId': empId,
          'date': date,
          'startTime': latePunchData['startTime'],
          'endTime': latePunchData['endTime'],
          'CutSalary': latePunchData['CutSalary'] ?? 'No',
          'image_path': latePunchData['image_path'] ?? '',
          'description': latePunchData['description'] ?? '',
        };

        final existingRecord = await txn.query(
          _table(macId, _latePunchDocumentTable),
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );

        if (existingRecord.isNotEmpty) {
          await txn.update(
            _table(macId, _latePunchDocumentTable),
            values,
            where: 'empId = ? AND date = ?',
            whereArgs: [empId, date],
          );
          print('Late punch updated for empId=$empId date=$date');
        } else {
          await txn.insert(
            _table(macId, _latePunchDocumentTable),
            values,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          print('Late punch inserted for empId=$empId date=$date');
        }
      } catch (e, st) {
        print('insertOrUpdateLatePunchDocument error: $e\n$st');
      }
    });
  }

  Future<void> insertLatePunchDocument(
      Map<String, dynamic> latePunchData, {
        required String macId,
      }) async {
    final db = await database;

    await db.transaction((txn) async {
      try {
        if (latePunchData['empId'] == null || latePunchData['date'] == null) {
          throw ArgumentError('empId and date are required in latePunchData');
        }

        final int empId = latePunchData['empId'] is int
            ? latePunchData['empId'] as int
            : int.parse(latePunchData['empId'].toString());
        final String date = latePunchData['date'].toString();

        final Map<String, dynamic> values = {
          'empId': empId,
          'date': date,
          'startTime': latePunchData['startTime'],
          'endTime': latePunchData['endTime'],
          'CutSalary': latePunchData['CutSalary'] ?? 'No',
          'image_path': latePunchData['image_path'] ?? '',
          'description': latePunchData['description'] ?? '',
        };

        await txn.insert(
          _table(macId, _latePunchDocumentTable),
          values,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        print('✅ Late punch inserted for empId=$empId date=$date');
      } catch (e, st) {
        print('insertLatePunchDocument error: $e\n$st');
      }
    });
  }

  Future<int> deleteLatePunchDocumentByID(int id, {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.delete(
        _table(macId, _latePunchDocumentTable),
        where: 'empId = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> deleteLatePunchDocumentByDate(String date, {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.delete(
        _table(macId, _latePunchDocumentTable),
        where: 'date = ?',
        whereArgs: [date],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getLatePunchDocumentsByEmpId(int empId,{required String macId}) async {
    final db = await database;
    return await db.query(
      _table(macId,_latePunchDocumentTable),
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  ///sick
  Future<void> createOrUpdateSickLeaveDay(
      int empId, String date, String deductDay, String deductMoney,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if the record already exists in sickLeave table
      final existingRecord = await txn.query(
        _table(macId, _sickLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _sickLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _sickLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteSickLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _sickLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }

  Future<List<Map<String, dynamic>>> getSickLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_sickLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkSickLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _sickLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }

  Future<List<String>> getEmployeesWithSickLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _sickLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }
  ///casual leaves
  Future<void> createOrUpdateCasualLeaveDay(
      int empId, String date, String deductDay, String deductMoney,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if the record already exists in casualLeave table
      final existingRecord = await txn.query(
        _table(macId, _casualLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _casualLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _casualLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteCasualLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _casualLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getCasualLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_casualLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkCasualLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _casualLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }

  Future<List<String>> getEmployeesWithCasualLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _casualLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///earned leaves
  Future<void> createOrUpdateEarnedLeaveDay(
      int empId, String date, String deductDay, String deductMoney,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if the record already exists in earnedLeave table
      final existingRecord = await txn.query(
        _table(macId, _earnedLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _earnedLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _earnedLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteEarnedLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _earnedLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<List<Map<String, dynamic>>> getEarnedLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query( _table(macId,_earnedLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkEarnedLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _earnedLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }
  Future<List<String>> getEmployeesWithEarnedLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _earnedLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///otherLeave
  Future<void> createOrUpdateOtherLeaveDay(
      int empId, String date, String deductDay, String deductMoney,
      {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if the record already exists in otherLeave table
      final existingRecord = await txn.query(
        _table(macId, _otherLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update the existing record if found
        await txn.update(
          _table(macId, _otherLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert the record if it doesn't exist
        await txn.insert(
          _table(macId, _otherLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Map<String, dynamic>>> getOtherLeaveDay(int empId,
      {required String macId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      return await txn.query(
        _table(macId, _otherLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<void> deleteOtherLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    await db.delete(_table(macId,_otherLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<bool> checkOtherLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _otherLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }
  Future<List<String>> getEmployeesWithOtherLeaves({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _otherLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///withoutPayLeave
  Future<void> createOrUpdateWithoutPayLeaveDay(
      int empId, String date, String deductDay, String deductMoney,{required String macId}) async {
    final db = await database;

    // Check if the record already exists in otherLeave table
    final existingRecord = await db.query(
      _table(macId,_withoutPayLeaveTable),
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        _table(macId,_withoutPayLeaveTable),
        {
          'empId': empId,
          'date': date,
          'deductDay': deductDay,
          'deductMoney': deductMoney
        },
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert(_table(macId,_withoutPayLeaveTable), {
        'empId': empId,
        'date': date,
        'deductDay': deductDay,
        'deductMoney': deductMoney
      },conflictAlgorithm: ConflictAlgorithm.replace,);
    }
  }

  Future<List<Map<String, dynamic>>> getWithoutPayLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_withoutPayLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }

  Future<void> deleteWithoutPayLeaveDay(int empId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _withoutPayLeaveTable),
        where: 'empId = ?',
        whereArgs: [empId],
      );
    });
  }


  Future<bool> checkWithoutPayLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _withoutPayLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }
  Future<List<String>> getEmployeesWithWithoutPayLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _withoutPayLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  ///RestLeave
  Future<void> deleteRestLeaveDay(int empId, {required String macId}) async {
    final db = await database;
    await db.delete(
      _table(macId, _restLeaveTable),
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  Future<void> createOrUpdateRestLeaveDay(
      int empId, String date, String deductDay, String deductMoney, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if the record already exists
      final existingRecord = await txn.query(
        _table(macId, _restLeaveTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );

      if (existingRecord.isNotEmpty) {
        // Update existing record
        await txn.update(
          _table(macId, _restLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          where: 'empId = ? AND date = ?',
          whereArgs: [empId, date],
        );
      } else {
        // Insert new record
        await txn.insert(
          _table(macId, _restLeaveTable),
          {
            'empId': empId,
            'date': date,
            'deductDay': deductDay,
            'deductMoney': deductMoney,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }


  Future<List<Map<String, dynamic>>> getRestLeaveDay(int empId,{required String macId}) async {
    final db = await database;
    return await db
        .query(_table(macId,_restLeaveTable), where: 'empId = ?', whereArgs: [empId]);
  }



  Future<bool> checkRestLeaveExists({
    required String macId,
    required int empId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _restLeaveTable);

    List<Map<String,dynamic>> rows = await db.query(tableName, where: 'empId = ?', whereArgs: [empId]);

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) return true;
    }

    return false;
  }
  Future<List<String>> getEmployeesWithRestLeave({
    required String macId,
    required String date,
  }) async {
    final db = await database;
    final tableName = _table(macId, _restLeaveTable);

    // Query all rows from the table
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    // Collect employee IDs that match the given date
    List<String> empIds = [];

    for (final row in rows) {
      final data = jsonDecode(row['date']);
      final storedDate = data['date'].toString().split('T')[0];
      if (storedDate == date) {
        empIds.add(row['empId'].toString());
      }
    }

    return empIds;
  }

  /// attendance details

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  void _ensureDeductionFields(Map<String, dynamic> map) {
    // Ensure each deduction exists and is stored as double (so SQLite REAL receives a numeric)
    map['absentDeduction'] = _toDouble(map['absentDeduction']);
    map['lateArrivalDeduction'] = _toDouble(map['lateArrivalDeduction']);
    map['earlyDepartureDeduction'] = _toDouble(map['earlyDepartureDeduction']);
    map['missPunchDeduction'] = _toDouble(map['missPunchDeduction']);
    map['leaveDeduction'] = _toDouble(map['leaveDeduction']);

    // If totalDeduction is missing or null, compute it as the sum of the five fields
    if (map['totalDeduction'] == null) {
      map['totalDeduction'] = _toDouble(map['absentDeduction']) +
          _toDouble(map['lateArrivalDeduction']) +
          _toDouble(map['earlyDepartureDeduction']) +
          _toDouble(map['missPunchDeduction']) +
          _toDouble(map['leaveDeduction']);
    } else {
      // normalize provided totalDeduction to double
      map['totalDeduction'] = _toDouble(map['totalDeduction']);
    }
  }

  Future<int> insertOrUpdatePayDetails(Map<String, dynamic> payDetails,
      {required String macId}) async {
    final db = await database;

    // Ensure deduction fields and totalDeduction are present & normalized
    _ensureDeductionFields(payDetails);

    return await db.transaction((txn) async {
      // Check for an existing entry with the same date and empId
      final existingEntry = await txn.query(
        _table(macId, _payDetailsTable),
        where: 'empId = ? AND date = ?',
        whereArgs: [payDetails['empId'], payDetails['date']],
      );

      if (existingEntry.isNotEmpty) {
        // Update entry with the same date
        return await txn.update(
          _table(macId, _payDetailsTable),
          payDetails,
          where: 'empId = ? AND date = ?',
          whereArgs: [payDetails['empId'], payDetails['date']],
        );
      } else {
        // Insert new entry if no existing entry with the same date
        return await txn.insert(
          _table(macId, _payDetailsTable),
          payDetails,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> insertOrUpdatePayDetailsWithoutDate(
      Map<String, dynamic> data, {required String macId}) async {
    final db = await database;

    // Ensure deduction fields and totalDeduction are present & normalized
    _ensureDeductionFields(data);

    await db.transaction((txn) async {
      await txn.insert(
        _table(macId, _payDetailsTable),
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }


  Future<List<Map<String, dynamic>>> getPayDetailsByEmpId(int empId,
      {required String macId}) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _table(macId, _payDetailsTable),
      where: 'empId = ?',
      whereArgs: [empId],
    );

    return result;
  }

  Future<Map<String, int>> getIdNames({required String macId}) async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      _table(macId,_headerTable),
      columns: ['id_name', 'id_index'], // Fetch both id_name and id_index
    );

    // Convert to Map<String, int>
    return {
      for (var row in results) row['id_name'] as String: row['id_index'] as int,
    };
  }

  Future<void> saveOrUpdateOption(int mainContainerId, String optionName,
      int optionId, bool isSelected,{required String macId}) async {
    final db = await database;

    // Insert a new record
    await db.insert(
      _table(macId,_selectOption),
      {
        'mainContainerId': mainContainerId,
        'option_name': optionName,
        'option_id': optionId,
        'is_selected': isSelected ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteOptionsByContainer(int mainContainerId, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _table(macId, _selectOption),
        where: 'mainContainerId = ?',
        whereArgs: [mainContainerId],
      );
    });
  }


  Future<Map<String, bool>> loadSelectedOptions(int mainContainerId,{required String macId}) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      _table(macId,_selectOption),
      where: 'mainContainerId = ?',
      whereArgs: [mainContainerId],
    );

    return {
      for (var row in result) row['option_name']: row['is_selected'] == 1
    };
  }

  Future<List<Map<String, dynamic>>> getOptionsById(int containerId,{required String macId}) async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT o.option_name, o.option_id, o.is_selected, h.id_name
    FROM ${_table(macId, _selectOption)} o
    LEFT JOIN $_headerTable h ON o.option_id = h.id_index
    WHERE o.mainContainerId = ?
  ''', [containerId]);

    return result;
  }

  Future<Map<String, dynamic>?> getHeaderByName(String name,{required String macId}) async {
    final db = await database;
    final result = await db.query(
      _table(macId,_headerTable),
      where: "id_name = ?",
      whereArgs: [name],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> insertOrUpdateValueTable(Map<String, dynamic> data, {required String macId}) async {
    final db = await database;

    await db.transaction((txn) async {
      // Check if entry exists
      final existing = await txn.query(
        _table(macId, _valueTable),
        where: "empId = ? AND id_index = ? AND mainContainerId = ?",
        whereArgs: [data['empId'], data['id_index'], data['mainContainerId']],
      );

      if (existing.isNotEmpty) {
        // Update existing record
        await txn.update(
          _table(macId, _valueTable),
          {'value': data['value']},
          where: "empId = ? AND id_index = ? AND mainContainerId = ?",
          whereArgs: [data['empId'], data['id_index'], data['mainContainerId']],
        );
      } else {
        // Insert new record
        await txn.insert(
          _table(macId, _valueTable),
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }


  Future<List<Map<String, dynamic>>> getValueTableByEmpId(
      int empId, int mainContainerId,{required String macId}) async {
    final db = await database;
    return await db.query(
      _table(macId, _valueTable),
      where: "empId = ? AND mainContainerId = ?",
      whereArgs: [empId, mainContainerId],
    );
  }

  /// Delete all dynamic tables for all macIds and clear macIdsTable
  Future<void> deleteAllMacIdsData() async {
    final db = await database;

    // Fetch all macIds first
    final macIds = await db.query(_macIdsTable, columns: ['macId']);

    // List of all base table names
    final tables = [
      _empTable,
      _attendanceTable,
      _rulesTable,
      _specialTimeTable,
      _holidaysTable,
      _generalDayTable,
      _replaceDayTable,
      _maternalLeaveTable,
      _marriageLeaveTable,
      _paternalLeaveTable,
      _companyHolidayTable,
      _casualLeaveTable,
      _earnedLeaveTable,
      _sickLeaveTable,
      _otherLeaveTable,
      _withoutPayLeaveTable,
      _restLeaveTable,
      _punchDocumentTable,
      _payDetailsTable,
      _headerTable,
      _valueTable,
      _selectOption,
      _leaveApplications,
      _tasks
    ];

    // Loop over each macId
    for (final row in macIds) {
      final macId = row['macId'] as String;

      // Drop all dynamic tables for this macId
      for (final baseName in tables) {
        final tableName = _table(macId, baseName);
        await db.execute('DROP TABLE IF EXISTS $tableName');
      }
    }

    // Finally clear macIdsTable itself
    await db.delete(_macIdsTable);
  }

  /// Insert or update (Upsert) based on employeeId + deviceMAC + createdAt
  Future<void> insertOrUpdateApplication(LeaveApplication app, {required String macId}) async {
    final db = await database;

    final existing = await db.query(
      _table(macId, _leaveApplications),
      where: 'employeeId = ? AND deviceMAC = ? AND createdAt = ?',
      whereArgs: [app.employeeId, app.deviceMAC, app.createdAt],
    );

    if (existing.isNotEmpty) {
      final id = existing.first['id'] as int;
      await db.update(
        _table(macId, _leaveApplications),
        app.toJson(),
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await db.insert(_table(macId, _leaveApplications), app.toJson());
    }
  }

  /// Insert multiple leave applications using single upsert
  Future<void> insertMultipleApplications(List<LeaveApplication> apps, {required String macId}) async {
    final db = await database;

    // Optional: Use a transaction for batch safety
    await db.transaction((txn) async {
      for (var app in apps) {
        final existing = await txn.query(
          _table(macId, _leaveApplications),
          where: 'employeeId = ? AND deviceMAC = ? AND createdAt = ?',
          whereArgs: [app.employeeId, app.deviceMAC, app.createdAt],
        );

        if (existing.isNotEmpty) {
          final id = existing.first['id'] as int;
          await txn.update(
            _table(macId, _leaveApplications),
            app.toJson(),
            where: 'id = ?',
            whereArgs: [id],
          );
        } else {
          await txn.insert(_table(macId, _leaveApplications), app.toJson());
        }
      }
    });
  }


  /// Get all leave applications by deviceMAC
  Future<List<LeaveApplication>> getApplicationsByMac(String macId) async {
    final db = await database;
    final maps = await db.query(
      _table(macId,_leaveApplications),
      where: 'deviceMAC = ?',
      whereArgs: [macId],
    );
    return maps.map((map) => LeaveApplication.fromJson(map)).toList();
  }

  Future<LeaveApplication?> getSingleLeaveApplication({
    required int id,
    required String employeeId,
    required String deviceMAC,
    required String leaveType,
  }) async {
    final db = await database;

    final results = await db.query(
      _table(deviceMAC,_leaveApplications),
      where: 'id = ? AND employeeId = ? AND deviceMAC = ? AND leaveType = ?',
      whereArgs: [id, employeeId, deviceMAC, leaveType],
      limit: 1,
    );

    if (results.isNotEmpty) {
      return LeaveApplication.fromJson(results.first); // return the single matching row
    }
    return null; // no match found
  }

  Future<LeaveApplication?> getSingleLeaveApplicationOnlyId({
    required int id,
    required String employeeId,
    required String deviceMAC,
  }) async {
    final db = await database;

    final results = await db.query(
      _table(deviceMAC,_leaveApplications),
      where: 'id = ? AND employeeId = ? AND deviceMAC = ?',
      whereArgs: [id, employeeId, deviceMAC],
      limit: 1,
    );

    if (results.isNotEmpty) {
      return LeaveApplication.fromJson(results.first); // return the single matching row
    }
    return null; // no match found
  }

  Future<List<LeaveApplication>> getLeaveApplicationsFromEmployeeId({
    required String employeeId,
    required String deviceMAC,
  }) async {
    final db = await database;

    final results = await db.query(
      _table(deviceMAC,_leaveApplications),
      where: 'employeeId = ? AND deviceMAC = ?',
      whereArgs: [employeeId, deviceMAC],
    );

    // Convert each map (row) into a LeaveApplication object
    List<LeaveApplication> applications = results.map((r) {
      return LeaveApplication.fromJson(r);
    }).toList();

    return applications; // return all matching rows (can be empty)
  }




  /// Delete by ID
  Future<void> deleteApplication(int id,{required String macId}) async {
    final db = await database;
    await db.delete(
      _table(macId,_leaveApplications),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all leave applications for a deviceMAC
  Future<void> deleteApplicationsByMac(String macId) async {
    final db = await database;
    final count = await db.delete(
      _table(macId,_leaveApplications),
      where: 'deviceMAC = ?',
      whereArgs: [macId],
    );

  }

  /// Clear all data
  Future<void> clearMacDeviceLeaves({required String macId}) async {
    final db = await database;
    await db.delete(_table(macId,_leaveApplications));

  }


  /// Insert or update (Upsert) based on employeeId + deviceMAC + createdAt
  Future<void> insertOrUpdateTask(TaskModel task,{required String macId}) async {
    final db = await database;

    final existing = await db.query(
      _table(macId,_tasks),
      where: 'employeeId = ? AND deviceMac = ? AND createdAt = ?',
      whereArgs: [task.employeeId, task.deviceMac, task.createdAt],
    );

    if (existing.isNotEmpty) {
      final id = existing.first['id'] as int;
      await db.update(
        _table(macId,_tasks),
        task.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await db.insert(_table(macId,_tasks), task.toMap());
    }
  }

  /// Insert multiple tasks using single upsert logic
  Future<void> insertMultipleTasks(List<TaskModel> tasks,{required String macId}) async {
    for (var task in tasks) {
      await insertOrUpdateTask(task,macId: macId);
    }
    // print("✅ Inserted/Updated ${tasks.length} tasks.");
  }

  /// Get tasks by deviceMAC
  Future<List<TaskModel>> getTasksByMac(String macId) async {
    final db = await database;
    final maps = await db.query(
      _table(macId,_tasks),
      where: 'deviceMac = ?',
      whereArgs: [macId],
    );
    return maps.map((map) => TaskModel.fromMap(map)).toList();
  }

  /// Delete by ID
  Future<void> deleteTask(int id,{required String macId}) async {
    final db = await database;
    await db.delete(
      _table(macId,_tasks),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete by MAC ID
  Future<void> deleteTasksByMac(String macId) async {
    final db = await database;
    final count = await db.delete(
      _table(macId,_tasks),
      where: 'deviceMac = ?',
      whereArgs: [macId],
    );
    print("🗑️ Deleted $count tasks for deviceMAC=$macId");
  }


}
