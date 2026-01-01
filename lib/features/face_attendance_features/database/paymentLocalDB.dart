import 'dart:async';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/paymentModel.dart';
import '../models/payment_info.dart';

class PaymentLocalDB {
  static final PaymentLocalDB instance = PaymentLocalDB._init();
  static Database? _database;
  static Completer<Database>? _initCompleter;

  PaymentLocalDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<Database>();

    try {
      _database = await _initDB('payment.db');
      _initCompleter!.complete(_database!);
      return _database!;
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // ✅ Wrapped in transaction for atomicity
    await db.transaction((txn) async {
      // Payment table
      await txn.execute('''
        CREATE TABLE payment (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          package_name TEXT,
          duration_months INTEGER,
          currencies TEXT,
          allowMark INTEGER,
          features TEXT
        )
      ''');

      // Payment info table
      await txn.execute('''
        CREATE TABLE payment_info (
          email TEXT PRIMARY KEY,
          paymentStatus INTEGER,
          amount REAL,
          paymentTime TEXT,
          paymentExpireTime TEXT,
          currency TEXT,
          purpose TEXT,
          package_name TEXT
        )
      ''');

      // ✅ Batch for multiple index creation
      final batch = txn.batch();
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_payment_package_name ON payment(package_name)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_payment_info_email ON payment_info(email)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_payment_info_status ON payment_info(paymentStatus)'
      );
      batch.execute(
          'CREATE INDEX IF NOT EXISTS idx_payment_info_package ON payment_info(package_name)'
      );
      await batch.commit(noResult: true);
    });
  }

  // ================= Insert PaymentModel =================
  Future<int> insertPayment(PaymentModel model) async {
    final db = await instance.database;
    final currenciesJson = jsonEncode(model.currencies);
    final featuresJson = jsonEncode(model.features);

    return await db.insert(
      'payment',
      {
        'id': model.id,
        'package_name': model.package_name,
        'duration_months': model.duration_months,
        'currencies': currenciesJson,
        'allowMark': model.allowMark,
        'features': featuresJson,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ✅ Batch insert for multiple payments
  Future<void> insertMultiplePayments(List<PaymentModel> models) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var model in models) {
        final currenciesJson = jsonEncode(model.currencies);
        final featuresJson = jsonEncode(model.features);

        batch.insert(
          'payment',
          {
            'id': model.id,
            'package_name': model.package_name,
            'duration_months': model.duration_months,
            'currencies': currenciesJson,
            'allowMark': model.allowMark,
            'features': featuresJson,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  // ================= Fetch all PaymentModel =================
  Future<List<PaymentModel>> getAllPayments() async {
    final db = await instance.database;
    final result = await db.query('payment');

    return result.map((json) {
      final currencies = jsonDecode(json['currencies'] as String) as Map<String, dynamic>;
      final features = (json['features'] != null)
          ? (jsonDecode(json['features'] as String) as List<dynamic>).map((e) => e.toString()).toList()
          : <String>[];

      return PaymentModel(
        id: json['id'] as int,
        package_name: json['package_name'] as String?,
        duration_months: json['duration_months'] as int?,
        currencies: currencies.map((k, v) => MapEntry(k, v as num)),
        allowMark: json['allowMark'] as int,
        features: features,
      );
    }).toList();
  }

  // ================= Fetch PaymentModel by name =================
  Future<PaymentModel?> getPaymentByName(String packageName) async {
    final db = await instance.database;
    final result = await db.query(
      'payment',
      where: 'package_name = ?',
      whereArgs: [packageName],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final json = result.first;
      final currencies = jsonDecode(json['currencies'] as String) as Map<String, dynamic>;
      final features = (json['features'] != null)
          ? (jsonDecode(json['features'] as String) as List<dynamic>).map((e) => e.toString()).toList()
          : <String>[];

      return PaymentModel(
        id: json['id'] as int,
        package_name: json['package_name'] as String?,
        duration_months: json['duration_months'] as int?,
        currencies: currencies.map((k, v) => MapEntry(k, v as num)),
        allowMark: json['allowMark'] as int,
        features: features,
      );
    }
    return null;
  }

  // ================= Delete PaymentModel =================
  Future<int> deletePayment(String packageName) async {
    final db = await instance.database;
    return await db.delete(
      'payment',
      where: 'package_name = ?',
      whereArgs: [packageName],
    );
  }

  // ================= Clear all payments =================
  Future<void> clearAllPayments() async {
    final db = await instance.database;
    await db.delete('payment');
  }

  // ================= Insert PaymentInfo =================
  Future<int> insertPaymentInfo(PaymentInfo model) async {
    final db = await instance.database;
    return await db.insert(
      'payment_info',
      {
        'email': model.email,
        'paymentStatus': model.paymentStatus ? 1 : 0,
        'amount': model.amount ?? 0,
        'paymentTime': model.paymentTime,
        'paymentExpireTime': model.paymentExpireTime,
        'currency': model.currency,
        'purpose': model.purpose,
        'package_name': model.package_name
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ✅ Batch insert for multiple payment infos
  Future<void> insertMultiplePaymentInfos(List<PaymentInfo> models) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (var model in models) {
        batch.insert(
          'payment_info',
          {
            'email': model.email,
            'paymentStatus': model.paymentStatus ? 1 : 0,
            'amount': model.amount ?? 0,
            'paymentTime': model.paymentTime,
            'paymentExpireTime': model.paymentExpireTime,
            'currency': model.currency,
            'purpose': model.purpose,
            'package_name': model.package_name
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  // ================= Fetch all PaymentInfo =================
  Future<List<PaymentInfo>> getAllPaymentInfos() async {
    final db = await instance.database;
    final result = await db.query('payment_info');

    return result.map((row) {
      return PaymentInfo(
        email: row['email'] as String,
        paymentStatus: (row['paymentStatus'] as int) == 1,
        amount: (row['amount'] as num?) ?? 0,
        paymentTime: row['paymentTime'].toString(),
        paymentExpireTime: row['paymentExpireTime'].toString(),
        currency: row['currency'].toString(),
        purpose: row['purpose'].toString(),
        package_name: row['package_name'].toString(),
      );
    }).toList();
  }

  // ================= Fetch PaymentInfo by email =================
  Future<PaymentInfo?> getPaymentInfoByEmail(String email) async {
    final db = await instance.database;
    final result = await db.query(
      'payment_info',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final row = result.first;
      return PaymentInfo(
        email: row['email'] as String,
        paymentStatus: (row['paymentStatus'] == 1),
        amount: (row['amount'] as num?) ?? 0,
        paymentTime: row['paymentTime'].toString(),
        paymentExpireTime: row['paymentExpireTime'].toString(),
        currency: row['currency'].toString(),
        purpose: row['purpose'].toString(),
        package_name: row['package_name'].toString(),
      );
    }
    return null;
  }

  // ================= Delete PaymentInfo =================
  Future<int> deletePaymentInfo(String email) async {
    final db = await instance.database;
    return await db.delete(
      'payment_info',
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  // ================= Clear all payment infos =================
  Future<void> clearAllPaymentInfos() async {
    final db = await instance.database;
    await db.delete('payment_info');
  }

  // ✅ Clear both tables in one transaction
  Future<void> clearAllData() async {
    final db = await instance.database;

    await db.transaction((txn) async {
      await txn.delete('payment');
      await txn.delete('payment_info');
    });
  }

  Future close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _initCompleter = null;
    }
  }
}