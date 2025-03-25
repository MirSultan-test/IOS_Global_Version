import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DatabaseHelper {
  static const _databaseName = 'employees.db';
  static const _databaseVersion = 1;
  static const _empTable = 'employees';
  static const _attendanceTable = 'attendance';
  static const _rulesTable = 'rules';
  static const _holidaysTable = 'holidays';
  static const _generalDayTable = 'generalDays';
  static const _replaceDayTable = 'replaceDays';
  static const _maternalLeaveTable = 'maternalLeave';
  static const _marriageLeaveTable = 'marriageLeave';
  static const _paternalLeaveTable = 'paternalLeave';
  static const _companyHolidayTable = 'companyHolidayLeave';
  static const _sickLeaveTable = 'sickLeave';
  static const _otherLeaveTable = 'otherLeave';
  static const _punchDocumentTable = 'punchDocument';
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
      onCreate: _createTable,
    );
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS $_empTable (
      employeeId INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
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
    CREATE TABLE IF NOT EXISTS $_rulesTable (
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
      FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $_attendanceTable (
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
      FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
    )
  ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_holidaysTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_generalDayTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_replaceDayTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_maternalLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_paternalLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_marriageLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_companyHolidayTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_sickLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_sickLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_otherLeaveTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT,
        deductDay TEXT,
        deductMoney TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_punchDocumentTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empId INTEGER,
        date TEXT ,
        CutSalary TEXT ,
        image_path TEXT,
        FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
      )
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $_payDetailsTable (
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
      FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
    )
  ''');

    await db.execute('''
    CREATE TABLE $_selectOption (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    option_name TEXT NOT NULL,
    option_id INTEGER NOT NULL,
    is_selected INTEGER NOT NULL,
    mainContainerId INTEGER NOT NULL,
    FOREIGN KEY (mainContainerId) REFERENCES MainContainerTable(id)
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $_headerTable (
      id_index INTEGER PRIMARY KEY AUTOINCREMENT,
      id_name TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS $_valueTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      empId INTEGER,
      id_index INTEGER,
      value TEXT,
      mainContainerId INTEGER NOT NULL,
      FOREIGN KEY (empId) REFERENCES $_empTable (employeeId)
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
        _headerTable,
        {
          //'id_index': i, // Incremental id_index
          'id_name': defaultIdNames[i], // Default id_name from the list
        },
      );
    }
  }

  /// Employee

  Future<int> getNextEmployeeId() async {
    final db = await database;

    // Query for the maximum employeeId excluding '999'
    List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT MAX(employeeId) as maxId FROM $_empTable WHERE employeeId != ?
    ''', ['999']);

    // Calculate the next employeeId
    int maxId = result.first['maxId'] ?? 0; // Default to 0 if no rows are found
    int nextId = maxId + 1;

    return nextId;
  }

  Future<int> insertOrUpdateEmployee(BuildContext context, Map<String, dynamic> employee) async {
    final db = await database;

    // Check if the employee with the same ID already exists
    final existingEmployee = await db.query(
      _empTable,
      where: 'employeeId = ?',
      whereArgs: [employee['employeeId']],
    );

    if (existingEmployee.isNotEmpty) {
      // If employee exists with the same ID, update it
      return await db.update(
        _empTable,
        employee,
        where: 'employeeId = ?',
        whereArgs: [employee['employeeId']],
      );
    } else {
      // Check if an employee with the same name already exists (only when inserting new records)
      final nameCheck = await db.query(
        _empTable,
        where: 'LOWER(name) = LOWER(?)',
        whereArgs: [employee['name']],
      );

      if (nameCheck.isNotEmpty) {
        // If employee exists with the same name but different ID
        throw Exception(AppLocalizations.of(context)!.sameNameAlreadyExists);
      } else {
        // Insert the new employee
        return await db.insert(_empTable, employee);
      }
    }
  }

  Future<List<Map<String, dynamic>>> getEmployees() async {
    final db = await database;
    return await db.query(_empTable);
  }

  Future<Map<String, dynamic>?> getEmployeeById(int id) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(_empTable, where: 'employeeId = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> deleteEmployee(int employeeId) async {
    final db = await database;

    // Delete the employee with the given employeeId
    return await db.delete(
      _empTable,
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
  }

  ///Attendance

  Future<int> insertAttendance(Map<String, dynamic> attendanceData) async {
    final db = await database;
    return await db.insert(_attendanceTable, attendanceData);
  }

  Future<List<Map<String, dynamic>>> getAttendanceByMonth(int empId, int year, int month) async {
    final db = await database;
    String monthString = month.toString().padLeft(2, '0');
    return await db.query(
      _attendanceTable,
      where: 'empId = ? AND date LIKE ?',
      whereArgs: [empId, '$year-$monthString%'],
    );
  }

  Future<List<String>> getDistinctWeekIDs(int empId) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT DISTINCT weekID FROM $_attendanceTable
    WHERE empId = ?
    ORDER BY weekID
  ''', [empId]);

    return result.map((row) => row['weekID']?.toString() ?? '').toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceByWeekID(int empId, String weekID) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _attendanceTable,
      where: 'empId = ? AND weekID = ?',
      whereArgs: [empId, weekID],
    );

    // Handle null values
    return result.map((row) {
      return row.map((key, value) => MapEntry(key, value ?? ''));
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceByWeeks(int empId) async {
    final weekIDs = await getDistinctWeekIDs(empId);
    final List<Map<String, dynamic>> allWeekData = [];

    for (String weekID in weekIDs) {
      final weekData = await getAttendanceByWeekID(empId, weekID);
      allWeekData.addAll(weekData);
    }

    return allWeekData;
  }

  Future<List<String>> getDistinctSemiIDs(int empId) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT DISTINCT week FROM $_attendanceTable
    WHERE empId = ?
    ORDER BY week
  ''', [empId]);

    return result.map((row) => row['week']?.toString() ?? '').toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceBySemiID(int empId, String week) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _attendanceTable,
      where: 'empId = ? AND week = ?',
      whereArgs: [empId, week],
    );

    // Handle null values
    return result.map((row) {
      return row.map((key, value) => MapEntry(key, value ?? ''));
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceBySemi(int empId) async {
    final semiIDs = await getDistinctSemiIDs(empId);

    final List<Map<String, dynamic>> allSemiData = [];

    for (String semiID in semiIDs) {
      final weekData = await getAttendanceBySemiID(empId, semiID);
      allSemiData.addAll(weekData);
    }

    return allSemiData;
  }

  Future<int> updateAttendance(int empId, String date, List<String> newTimes) async {
    final db = await database;
    List<Map<String, dynamic>> existingData = await db.query(
      _attendanceTable,
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingData.isNotEmpty) {
      Map<String, dynamic> existingAttendanceData = existingData.first;
      Map<String, dynamic> updatedAttendanceData = {
        'in1': newTimes[0] != '00:00' ? newTimes[0] : existingAttendanceData['in1'],
        'out1': newTimes[1] != '00:00' ? newTimes[1] : existingAttendanceData['out1'],
        'in2': newTimes[2] != '00:00' ? newTimes[2] : existingAttendanceData['in2'],
        'out2': newTimes[3] != '00:00' ? newTimes[3] : existingAttendanceData['out2'],
        'in3': newTimes[4] != '00:00' ? newTimes[4] : existingAttendanceData['in3'],
        'out3': newTimes[5] != '00:00' ? newTimes[5] : existingAttendanceData['out3'],
      };

      return await db.update(
        _attendanceTable,
        updatedAttendanceData,
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      return 0; // No existing data found
    }
  }

  Future<int> deleteAttendanceByEmployeeId(int empId) async {
    final db = await database;

    // Delete all attendance records for the given employee ID
    return await db.delete(
      _attendanceTable,
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  Future<int> getLastScanMonth(int empId) async {
    final db = await database;

    // Query to find the last inserted attendance entry based on ID for the specified employee
    final result = await db.query(
      _attendanceTable,
      columns: ['date'],
      where: 'empId = ?',
      whereArgs: [empId],
      orderBy: 'id DESC', // Get the last inserted entry based on ID
      limit: 1,
    );

    if (result.isNotEmpty) {
      // Parse the date from the last entry
      DateTime lastDate = DateTime.parse(result.first['date'] as String);
      return lastDate.month; // Return the month from the last entry's date
    }

    // Return the current month if no records are found
    return DateTime.now().month;
  }

  ///Rule

  Future<int> insertOrUpdateRule(Map<String, dynamic> rule) async {
    final db = await database;

    // Check if the rule already exists
    final existingRule = await db.query(
      _rulesTable,
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [rule['empId'], rule['ruleId']],
    );

    if (existingRule.isNotEmpty) {
      return await db.update(
        _rulesTable,
        rule,
        where: 'empId = ? AND ruleId = ?',
        whereArgs: [rule['empId'], rule['ruleId']],
      );
    } else {
      return await db.insert(_rulesTable, rule);
    }
  }

  Future<int> deleteRule(int empId, String ruleId) async {
    final db = await database;
    return await db.delete(
      _rulesTable,
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [empId.toString(), ruleId],
    );
  }

  Future<List<Map<String, dynamic>>?> getRule(int empId) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(
      _rulesTable,
      where: 'empId = ?',
      whereArgs: [empId.toString()],
    );
    if (result.isNotEmpty) {
      return result;
    }

    return null;
  }

  Future<Map<String, dynamic>?> getRuleDetail(int empId, int ruleId) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(
      _rulesTable,
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [empId.toString(), ruleId.toString()],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> deleteAllRulesForEmployee(int empId) async {
    final db = await database;

    // Delete all rules for the given employee ID
    return await db.delete(
      _rulesTable,
      where: 'empId = ?',
      whereArgs: [empId.toString()],
    );
  }

  Future<List<String>> getParamsForId0(int empId) async {
    final db = await database;

    // Query the database for records with ruleId = 0
    List<Map<String, dynamic>> result = await db.query(
      _rulesTable,
      columns: ['param1', 'param2', 'param3', 'param4', 'param5', 'param6'],
      where: 'empId = ? AND ruleId = ?',
      whereArgs: [empId.toString(), '0'], // Filter for ruleId = 0
    );

    // Check if result is empty and return an empty list if true
    if (result.isEmpty) {
      return []; // Return an empty list if no records are found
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
    ]
        .where((value) => value != null && value != '00:00') // Filter out null and '00:00'
        .map((value) => value.toString()) // Ensure all values are strings
        .toList();
  }

  /// Holiday

  Future<void> insertHoliday(int empId, String date) async {
    final db = await database;
    await db.insert('holidays', {'empId': empId, 'date': date});
  }

  Future<void> deleteHolidays(int empId) async {
    final db = await database;
    await db.delete('holidays', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getHolidays(int empId) async {
    final db = await database;
    return await db.query('holidays', where: 'empId = ?', whereArgs: [empId]);
  }

  ///General Day

  Future<void> insertGeneralDay(int empId, String date) async {
    final db = await database;
    await db.insert('generalDays', {'empId': empId, 'date': date});
  }

  Future<void> deleteGeneralDay(int empId) async {
    final db = await database;
    await db.delete('generalDays', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getGeneralDay(int empId) async {
    final db = await database;
    return await db.query('generalDays', where: 'empId = ?', whereArgs: [empId]);
  }

  ///Replace day table

  Future<void> insertReplaceDay(int empId, String date) async {
    final db = await database;

    // Check if the record already exists in replaceDays table
    final existingRecord = await db.query(
      'replaceDays',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        'replaceDays',
        {'empId': empId, 'date': date},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert('replaceDays', {'empId': empId, 'date': date});
    }
  }

  Future<void> deleteReplaceDay(int empId) async {
    final db = await database;
    await db.delete('replaceDays', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<void> deleteReplaceDayByTime(int empId, String startDate, String endDate) async {
    final db = await database;

    // Delete records between the start and end date for the given employee
    await db.delete(
      'replaceDays',
      where: 'empId = ? AND date >= ? AND date <= ?',
      whereArgs: [empId, startDate, endDate],
    );

    print("Deleted records for empId $empId from $startDate to $endDate.");
  }

  Future<List<Map<String, dynamic>>> getReplaceDay(int empId) async {
    final db = await database;
    return await db.query('replaceDays', where: 'empId = ?', whereArgs: [empId]);
  }

  ///maternal leave  day table

  Future<void> insertMaternalLeaveDay(int empId, String date) async {
    final db = await database;

    // Check if the record already exists in replaceDays table
    final existingRecord = await db.query(
      'maternalLeave',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        'maternalLeave',
        {'empId': empId, 'date': date},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert('maternalLeave', {'empId': empId, 'date': date});
    }
  }

  Future<void> deleteMaternalLeaveDay(int empId) async {
    final db = await database;
    await db.delete('maternalLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getMaternalLeaveDay(int empId) async {
    final db = await database;
    return await db.query('maternalLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  ///paternal leave  day table

  Future<void> insertPaternalLeaveDay(int empId, String date) async {
    final db = await database;

    // Check if the record already exists in replaceDays table
    final existingRecord = await db.query(
      'paternalLeave',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        'paternalLeave',
        {'empId': empId, 'date': date},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert('paternalLeave', {'empId': empId, 'date': date});
    }
  }

  Future<void> deletePaternalLeaveDay(int empId) async {
    final db = await database;
    await db.delete('paternalLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getPaternalLeaveDay(int empId) async {
    final db = await database;
    return await db.query('paternalLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  ///marriage leave  day table

  Future<void> insertMarriageLeaveDay(int empId, String date) async {
    final db = await database;

    // Check if the record already exists in replaceDays table
    final existingRecord = await db.query(
      'marriageLeave',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        'marriageLeave',
        {'empId': empId, 'date': date},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert('marriageLeave', {'empId': empId, 'date': date});
    }
  }

  Future<void> deleteMarriageLeaveDay(int empId) async {
    final db = await database;
    await db.delete('marriageLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getMarriageLeaveDay(int empId) async {
    final db = await database;
    return await db.query('marriageLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  ///company Holiday Leave day table

  Future<void> insertCompanyHolidayLeaveDay(int empId, String date) async {
    final db = await database;

    // Check if the record already exists in replaceDays table
    final existingRecord = await db.query(
      'companyHolidayLeave',
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        'companyHolidayLeave',
        {'empId': empId, 'date': date},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert('companyHolidayLeave', {'empId': empId, 'date': date});
    }
  }

  Future<void> deleteCompanyHolidayLeaveDay(int empId) async {
    final db = await database;
    await db.delete('companyHolidayLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getCompanyHolidayLeaveDay(int empId) async {
    final db = await database;
    return await db.query('companyHolidayLeave', where: 'empId = ?', whereArgs: [empId]);
  }

  ///

  /// documents

  Future<void> insertOrUpdatePunchDocument(int empId, String date, String imagePath, String cutSalary) async {
    final db = await database;

    // Check if the record already exists in punchDocument table
    final existingRecord = await db.query(
      _punchDocumentTable,
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        _punchDocumentTable,
        {
          'empId': empId,
          'date': date,
          'image_path': imagePath,
          'CutSalary': cutSalary,
        },
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db.insert(
        _punchDocumentTable,
        {
          'empId': empId,
          'date': date,
          'image_path': imagePath,
          'CutSalary': cutSalary,
        },
      );
    }
  }

  Future<int> deletePunchDocumentByID(int id) async {
    final db = await database;
    return await db.delete(
      _punchDocumentTable,
      where: 'empId = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePunchDocumentByDate(String date) async {
    final db = await database;
    return await db.delete(
      _punchDocumentTable,
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  Future<List<Map<String, dynamic>>> getPunchDocumentsByEmpId(int empId) async {
    final db = await database;
    return await db.query(
      _punchDocumentTable,
      where: 'empId = ?',
      whereArgs: [empId],
    );
  }

  ///sick
  Future<void> createOrUpdateSickLeaveDay(int empId, String date, String deductDay, String deductMoney) async {
    final db = await database;

    // Check if the record already exists in sickLeave table
    final existingRecord = await db.query(
      _sickLeaveTable,
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        _sickLeaveTable,
        {'empId': empId, 'date': date, 'deductDay': deductDay, 'deductMoney': deductMoney},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db
          .insert(_sickLeaveTable, {'empId': empId, 'date': date, 'deductDay': deductDay, 'deductMoney': deductMoney});
    }
  }

  Future<void> deleteSickLeaveDay(int empId) async {
    final db = await database;
    await db.delete(_sickLeaveTable, where: 'empId = ?', whereArgs: [empId]);
  }

  Future<List<Map<String, dynamic>>> getSickLeaveDay(int empId) async {
    final db = await database;
    return await db.query(_sickLeaveTable, where: 'empId = ?', whereArgs: [empId]);
  }

  ///otherLeave
  Future<void> createOrUpdateOtherLeaveDay(int empId, String date, String deductDay, String deductMoney) async {
    final db = await database;

    // Check if the record already exists in otherLeave table
    final existingRecord = await db.query(
      _otherLeaveTable,
      where: 'empId = ? AND date = ?',
      whereArgs: [empId, date],
    );

    if (existingRecord.isNotEmpty) {
      // Update the existing record if found
      await db.update(
        _otherLeaveTable,
        {'empId': empId, 'date': date, 'deductDay': deductDay, 'deductMoney': deductMoney},
        where: 'empId = ? AND date = ?',
        whereArgs: [empId, date],
      );
    } else {
      // Insert the record if it doesn't exist
      await db
          .insert(_otherLeaveTable, {'empId': empId, 'date': date, 'deductDay': deductDay, 'deductMoney': deductMoney});
    }
  }

  Future<List<Map<String, dynamic>>> getOtherLeaveDay(int empId) async {
    final db = await database;
    return await db.query(_otherLeaveTable, where: 'empId = ?', whereArgs: [empId]);
  }

  Future<void> deleteOtherLeaveDay(int empId) async {
    final db = await database;
    await db.delete(_otherLeaveTable, where: 'empId = ?', whereArgs: [empId]);
  }

  /// attendance details

  Future<int> insertOrUpdatePayDetails(Map<String, dynamic> payDetails) async {
    final db = await database;

    // Check for an existing entry with the same date
    final existingEntry = await db.query(
      _payDetailsTable,
      where: 'empId = ? AND date = ?',

      whereArgs: [payDetails['empId'], payDetails['date']], // Look for entries by date
    );

    if (existingEntry.isNotEmpty) {
      // Update entry with the same date
      return await db.update(
        _payDetailsTable,
        payDetails,
        where: 'empId = ? AND date = ?',
        whereArgs: [payDetails['empId'], payDetails['date']],
      );
    } else {
      // Insert new entry if no existing entry with the same date
      return await db.insert(_payDetailsTable, payDetails);
    }
  }

  Future<void> insertOrUpdatePayDetailsWithoutDate(Map<String, dynamic> data) async {
    final db = await database;

    await db.insert(
      _payDetailsTable,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getPayDetailsByEmpId(int empId) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.query(
      _payDetailsTable,
      where: 'empId = ?',
      whereArgs: [empId],
    );

    return result;
  }

  Future<Map<String, int>> getIdNames() async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      _headerTable,
      columns: ['id_name', 'id_index'], // Fetch both id_name and id_index
    );

    // Convert to Map<String, int>
    return {
      for (var row in results) row['id_name'] as String: row['id_index'] as int,
    };
  }

  Future<void> saveOrUpdateOption(int mainContainerId, String optionName, int optionId, bool isSelected) async {
    final db = await database;

    // Insert a new record
    await db.insert(
      _selectOption,
      {
        'mainContainerId': mainContainerId,
        'option_name': optionName,
        'option_id': optionId,
        'is_selected': isSelected ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteOptionsByContainer(int mainContainerId) async {
    final db = await database;

    await db.delete(
      _selectOption,
      where: 'mainContainerId = ?',
      whereArgs: [mainContainerId],
    );
  }

  Future<Map<String, bool>> loadSelectedOptions(int mainContainerId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      _selectOption,
      where: 'mainContainerId = ?',
      whereArgs: [mainContainerId],
    );

    return {for (var row in result) row['option_name']: row['is_selected'] == 1};
  }

  Future<List<Map<String, dynamic>>> getOptionsById(int containerId) async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT o.option_name, o.option_id, o.is_selected, h.id_name
    FROM $_selectOption o
    LEFT JOIN $_headerTable h ON o.option_id = h.id_index
    WHERE o.mainContainerId = ?
  ''', [containerId]);

    return result;
  }

  Future<Map<String, dynamic>?> getHeaderByName(String name) async {
    final db = await database;
    final result = await db.query(
      _headerTable,
      where: "id_name = ?",
      whereArgs: [name],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> insertOrUpdateValueTable(Map<String, dynamic> data) async {
    final db = await database;

    // Check if entry exists
    final existing = await db.query(
      _valueTable,
      where: "empId = ? AND id_index = ? AND mainContainerId = ?",
      whereArgs: [data['empId'], data['id_index'], data['mainContainerId']],
    );

    if (existing.isNotEmpty) {
      // Update existing record
      await db.update(
        _valueTable,
        {'value': data['value']},
        where: "empId = ? AND id_index = ? AND mainContainerId = ?",
        whereArgs: [data['empId'], data['id_index'], data['mainContainerId']],
      );
    } else {
      // Insert new record
      await db.insert(_valueTable, data);
    }
  }

  Future<List<Map<String, dynamic>>> getValueTableByEmpId(int empId, int mainContainerId) async {
    final db = await database;
    return await db.query(
      _valueTable,
      where: "empId = ? AND mainContainerId = ?",
      whereArgs: [empId, mainContainerId],
    );
  }
}
