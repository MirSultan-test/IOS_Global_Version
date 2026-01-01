// class PayPeriodModel {
//   final int? id;           // nullable, auto-increment
//   final String payPeriod;
//   final String deviceMAC;
//
//   PayPeriodModel({
//     this.id,
//     required this.payPeriod,
//     required this.deviceMAC,
//   });
//
//   /// Convert object → Map (for DB insert/update)
//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'payPeriod': payPeriod,
//       'deviceMAC': deviceMAC,
//     };
//   }
//
//   /// Convert Map → Object (for DB read)
//   factory PayPeriodModel.fromMap(Map<String, dynamic> map) {
//     return PayPeriodModel(
//       id: map['id'] as int?,
//       payPeriod: map['payPeriod'] as String,
//       deviceMAC: map['deviceMAC']??"",
//     );
//   }
//
//   @override
//   String toString() {
//     return 'PayPeriodModel(id: $id, payPeriod: $payPeriod, deviceMAC: $deviceMAC)';
//   }
// }
