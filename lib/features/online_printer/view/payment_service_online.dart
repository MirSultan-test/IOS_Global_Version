import 'dart:convert';
import 'package:com.grozziie.printer/features/online_printer/view/payment_model_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_info_online.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PaymentServiceOnline {
  PaymentServiceOnline._();
  static final PaymentServiceOnline instance = PaymentServiceOnline._();

  static const String _baseUrl = 'https://grozziieget.zjweiting.com:8033/tht';

  // ================= API Endpoints =================

  /// Get pricing plans for a specific country and platform
  String _getPricingEndpoint(String countryCode, String platform) {
    return '$_baseUrl/grozziiePrinter/pricing/country/$countryCode/platform/${platform.toLowerCase()}';
  }

  /// Get user payment info
  String _getPaymentInfoEndpoint(String email) {
    return '$_baseUrl/printerUserPaymentInfo/$email';
  }

  /// Add payment record
  String get _addPaymentEndpoint => '$_baseUrl/printerUserPaymentInfo/add';

  // ================= Public Methods =================

  /// Fetch pricing plans from API
  Future<List<PaymentModelOnline>> fetchPricingPlans({
    required String countryCode,
    required String platform,
  }) async {
    try {
      final url = _getPricingEndpoint(countryCode, platform);

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final List<PaymentModelOnline> plans = [];

        if (jsonResponse is List) {
          for (final item in jsonResponse) {
            plans.add(PaymentModelOnline.fromJson(item));
          }
        } else if (jsonResponse['data'] != null) {
          final data = jsonResponse['data'];
          if (data is List) {
            for (final item in data) {
              plans.add(PaymentModelOnline.fromJson(item));
            }
          } else if (data['packages'] is List) {
            for (final item in data['packages']) {
              plans.add(PaymentModelOnline.fromJson(item));
            }
          }
        }
        return plans;
      } else {
        throw Exception('Failed to fetch pricing plans: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching pricing plans: $e');
      return _getDefaultPlans(platform);
    }
  }

  /// Fetch user's payment info from API
  Future<PaymentInfoOnline?> fetchUserPaymentInfo(String email) async {
    try {
      final url = _getPaymentInfoEndpoint(email);

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return PaymentInfoOnline.fromJson(jsonResponse);
      } else if (response.statusCode == 404) {
        return PaymentInfoOnline(lazada: [], shopee: [], tiktok: []);
      } else {
        throw Exception('Failed to fetch payment info: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching payment info: $e');
      return null;
    }
  }

  /// Check if user has valid payment for a specific platform and shop
  Future<PaymentValidationResult> checkPaymentValidity({
    required String email,
    required String platform,
    String? shopName,
  }) async {
    try {
      final paymentInfo = await fetchUserPaymentInfo(email);

      if (paymentInfo == null) {
        return PaymentValidationResult(
          isValid: false,
          reason: PaymentInvalidReason.noPaymentInfo,
        );
      }

      // Get records for the specified platform
      List<PaymentRecordOnline> platformRecords;
      switch (platform.toLowerCase()) {
        case 'lazada':
          platformRecords = paymentInfo.lazada;
          break;
        case 'shopee':
          platformRecords = paymentInfo.shopee;
          break;
        case 'tiktok':
          platformRecords = paymentInfo.tiktok;
          break;
        default:
          return PaymentValidationResult(
            isValid: false,
            reason: PaymentInvalidReason.invalidPlatform,
          );
      }

      if (platformRecords.isEmpty) {
        return PaymentValidationResult(
          isValid: false,
          reason: PaymentInvalidReason.noPaymentForPlatform,
        );
      }

      // Find the specific shop record or use the first valid one
      PaymentRecordOnline? record;
      if (shopName != null && shopName.isNotEmpty) {
        try {
          record = platformRecords.firstWhere(
            (r) => r.shopName.toLowerCase() == shopName.toLowerCase(),
          );
        } catch (e) {
          record = platformRecords.firstWhere(
            (r) => r.isValid,
            orElse: () => platformRecords.first,
          );
        }
      } else {
        try {
          record = platformRecords.firstWhere((r) => r.isValid);
        } catch (e) {
          record = platformRecords.first;
        }
      }

      if (record.isValid) {
        return PaymentValidationResult(
          isValid: true,
          record: record,
          remainingDays: record.remainingDays,
        );
      } else {
        return PaymentValidationResult(
          isValid: false,
          reason: PaymentInvalidReason.expired,
          record: record,
        );
      }
    } catch (e) {
      return PaymentValidationResult(
        isValid: false,
        reason: PaymentInvalidReason.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Add/Create a new payment record after successful payment
  Future<bool> addPaymentRecord({
    required String email,
    required String shopPlatform,
    required String shopName,
    required PaymentModelOnline selectedPlan,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final expireTime = _calculateExpireTime(now, selectedPlan.durationMonths);

      final payload = {
        'email': email,
        'shopPlatform': shopPlatform.toLowerCase(),
        'shopName': shopName,
        'paymentTime': '${now.toIso8601String().split('.')[0]}Z',
        'paymentExpireTime': '${expireTime.toIso8601String().split('.')[0]}Z',
        'amount': selectedPlan.amount,
        'currency': 'USD',
      };


      final response = await http
          .post(
            Uri.parse(_addPaymentEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Get pricing plans (alias for fetchPricingPlans)
  Future<List<PaymentModelOnline>> getPlanInfoIfInternetThenServerIfNotThenLocalAll(
    String countryCode,
    String platform,
  ) async {
    return await fetchPricingPlans(
      countryCode: countryCode,
      platform: platform,
    );
  }

  // ================= Private Helper Methods =================

  DateTime _calculateExpireTime(DateTime startTime, int durationMonths) {
    return DateTime(
      startTime.year,
      startTime.month + durationMonths,
      startTime.day,
      startTime.hour,
      startTime.minute,
      startTime.second,
    );
  }

  List<PaymentModelOnline> _getDefaultPlans(String platform) {
    final now = DateTime.now();
    return [
      PaymentModelOnline(
        id: 1,
        countryCode: 'MY',
        platform: platform.toLowerCase(),
        packageName: '1 Month',
        amount: 10,
        duration: '1',
        facilities: ['Unlimited prints', 'All order types', 'Priority support'],
        createdAt: now,
        updatedAt: now,
      ),
      PaymentModelOnline(
        id: 2,
        countryCode: 'MY',
        platform: platform.toLowerCase(),
        packageName: '3 Months',
        amount: 25,
        duration: '3',
        facilities: ['Unlimited prints', 'All order types', 'Priority support', 'Save 17%'],
        createdAt: now,
        updatedAt: now,
      ),
      PaymentModelOnline(
        id: 3,
        countryCode: 'MY',
        platform: platform.toLowerCase(),
        packageName: '6 Months',
        amount: 45,
        duration: '6',
        facilities: ['Unlimited prints', 'All order types', 'Priority support', 'Save 25%'],
        createdAt: now,
        updatedAt: now,
      ),
      PaymentModelOnline(
        id: 4,
        countryCode: 'MY',
        platform: platform.toLowerCase(),
        packageName: '12 Months',
        amount: 80,
        duration: '12',
        facilities: ['Unlimited prints', 'All order types', 'Priority support', 'Save 33%'],
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  String encryptEmail(String email) {
    String encoded = Uri.encodeComponent(email);
    String base64Encoded = base64Encode(utf8.encode(encoded));
    return base64Encoded;
  }
}

class PaymentValidationResult {
  final bool isValid;
  final PaymentInvalidReason? reason;
  final PaymentRecordOnline? record;
  final int? remainingDays;
  final String? errorMessage;

  PaymentValidationResult({
    required this.isValid,
    this.reason,
    this.record,
    this.remainingDays,
    this.errorMessage,
  });

  String get message {
    if (isValid) {
      return ' $remainingDays';
    }

    switch (reason) {
      case PaymentInvalidReason.noPaymentInfo:
        return 'No payment information found.';
      case PaymentInvalidReason.noPaymentForPlatform:
        return 'No payment found for this platform.';
      case PaymentInvalidReason.expired:
        return 'Payment has expired.';
      case PaymentInvalidReason.invalidPlatform:
        return 'Invalid platform specified.';
      case PaymentInvalidReason.error:
        return errorMessage ?? 'An error occurred.';
      default:
        return 'Payment invalid.';
    }
  }
}

enum PaymentInvalidReason {
  noPaymentInfo,
  noPaymentForPlatform,
  expired,
  invalidPlatform,
  error,
}
