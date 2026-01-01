class PaymentInfoOnline {
  final List<PaymentRecordOnline> lazada;
  final List<PaymentRecordOnline> shopee;
  final List<PaymentRecordOnline> tiktok;

  PaymentInfoOnline({
    required this.lazada,
    required this.shopee,
    required this.tiktok,
  });

  factory PaymentInfoOnline.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>? ?? json;

    List<PaymentRecordOnline> _parseList(String key) {
      if (result[key] is List) {
        return (result[key] as List)
            .map((e) => PaymentRecordOnline.fromJson(e))
            .toList();
      }
      return [];
    }

    return PaymentInfoOnline(
      lazada: _parseList('lazada'),
      shopee: _parseList('shopee'),
      tiktok: _parseList('tiktok'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "lazada": lazada.map((e) => e.toJson()).toList(),
      "shopee": shopee.map((e) => e.toJson()).toList(),
      "tiktok": tiktok.map((e) => e.toJson()).toList(),
    };
  }

  /// Get all payment records across all platforms
  List<PaymentRecordOnline> get allRecords => [...lazada, ...shopee, ...tiktok];

  /// Get payment record for specific platform and shop
  PaymentRecordOnline? getRecordForShop(String platform, String shopName) {
    List<PaymentRecordOnline> platformRecords;
    switch (platform.toLowerCase()) {
      case 'lazada':
        platformRecords = lazada;
        break;
      case 'shopee':
        platformRecords = shopee;
        break;
      case 'tiktok':
        platformRecords = tiktok;
        break;
      default:
        return null;
    }
    
    try {
      return platformRecords.firstWhere(
        (record) => record.shopName.toLowerCase() == shopName.toLowerCase(),
      );
    } catch (e) {
      return platformRecords.isNotEmpty ? platformRecords.first : null;
    }
  }

  /// Check if any valid payment exists for a platform
  bool hasValidPaymentForPlatform(String platform) {
    List<PaymentRecordOnline> platformRecords;
    switch (platform.toLowerCase()) {
      case 'lazada':
        platformRecords = lazada;
        break;
      case 'shopee':
        platformRecords = shopee;
        break;
      case 'tiktok':
        platformRecords = tiktok;
        break;
      default:
        return false;
    }
    
    return platformRecords.any((record) => record.isValid);
  }
}

/// Single payment record
class PaymentRecordOnline {
  final int id;
  final String email;
  final String shopPlatform;
  final String shopName;
  final String createTime;
  final String updateTime;
  final String paymentTime;
  final String paymentExpireTime;
  final num amount;
  final String currency;

  PaymentRecordOnline({
    required this.id,
    required this.email,
    required this.shopPlatform,
    required this.shopName,
    required this.createTime,
    required this.updateTime,
    required this.paymentTime,
    required this.paymentExpireTime,
    required this.amount,
    required this.currency,
  });

  factory PaymentRecordOnline.fromJson(Map<String, dynamic> json) {
    return PaymentRecordOnline(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      shopPlatform: json['shopPlatform'] ?? '',
      shopName: json['shopName'] ?? '',
      createTime: json['createTime'] ?? '',
      updateTime: json['updateTime'] ?? '',
      paymentTime: json['paymentTime'] ?? '',
      paymentExpireTime: json['paymentExpireTime'] ?? '',
      amount: json['amount'] ?? 0,
      currency: (json['currency'] ?? '').toString().toUpperCase(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "email": email,
      "shopPlatform": shopPlatform,
      "shopName": shopName,
      "createTime": createTime,
      "updateTime": updateTime,
      "paymentTime": paymentTime,
      "paymentExpireTime": paymentExpireTime,
      "amount": amount,
      "currency": currency,
    };
  }

  /// Check if payment is still valid (not expired)
  bool get isValid {
    if (paymentExpireTime.isEmpty) return false;
    
    final expireDate = DateTime.tryParse(paymentExpireTime);
    if (expireDate == null) return false;
    
    return expireDate.isAfter(DateTime.now());
  }

  /// Get remaining days until expiration
  int get remainingDays {
    if (paymentExpireTime.isEmpty) return 0;
    
    final expireDate = DateTime.tryParse(paymentExpireTime);
    if (expireDate == null) return 0;
    
    final remaining = expireDate.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }
}
