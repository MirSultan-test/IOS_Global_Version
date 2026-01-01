class PaymentInfo{

  final String email;
  final bool paymentStatus;
  final num? amount;
  final String? paymentTime;
  final String? paymentExpireTime;
  final String? currency;
  final String? purpose;
   String? package_name;

  PaymentInfo({
    required this.email,
    required this.paymentStatus,
     this.amount,
     this.paymentTime,
     this.paymentExpireTime,
     this.currency,
     this.purpose,
     this.package_name,
});

  factory PaymentInfo.fromJson(Map<String,dynamic> json)
  {
    return PaymentInfo(
      email: json['email'],
      paymentStatus: json['paymentStatus']==1?true:false,
      amount: json['amount'],
      paymentTime: json['paymentTime'],
      paymentExpireTime: json['paymentExpireTime'],
      currency: json['currency'],
      purpose: json['purpose'],
      package_name: json['package_name'],
    );
  }

  Map<String,dynamic> toJson()
  {
    final Map<String,dynamic> data = {};
    data['email'] = email;
    data['paymentStatus'] = paymentStatus?1:0;
    data['amount'] = amount;
    data['paymentTime'] = paymentTime;
    data['paymentExpireTime'] = paymentExpireTime;
    data['currency'] = currency;
    data['purpose'] = purpose;
    data['package_name'] = package_name;
    return data;
  }




}