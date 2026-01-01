// import 'dart:convert';
//
// import 'package:com.grozziie.printer/features/face_attendance_features/services/employeeMessageServices.dart';
// import 'package:flutter/material.dart';
//
// import '../models/messagemodel.dart';
//
// class EmployeeMessageProvider extends ChangeNotifier {
//   final EmployeeMessageServices _services = EmployeeMessageServices();
//
//   List<String> _message = [];
//
//   List<String> get messages => _message;
//
//   bool get isConnected => _services.isConnected;
//
//   bool get isConnecting => _services.isConnecting;
//
//   EmployeeMessageProvider() {
//     // _initService();
//   }
//
//   void _initService() {
//     _services.onConnected = () {
//       _addMessage("✅ Connected");
//       notifyListeners();
//     };
//     _services.onDisconnected = () {
//       _addMessage("❌ Disconnected");
//       notifyListeners();
//     };
//     _services.onMessageReceived = (rawJsonString) {
//       final Map<String, dynamic> decoded = jsonDecode(rawJsonString);
//
//       if (decoded.containsKey('payload')) {
//         String mixedMessage = decoded['payload'];
//
//         final String actualMessage = decodeBase64Message(mixedMessage);
//
//         // Optionally display or add to list
//         _addMessage("📩 $actualMessage");
//         notifyListeners();
//       }
//     };
//
//     _services.onError = (err) {
//       _addMessage("⚠️ Error: $err");
//       notifyListeners();
//     };
//   }
//
//   String decodeBase64Message(String base64String) {
//     final decodedBytes = base64.decode(base64String);
//     final decodedString = utf8.decode(decodedBytes);
//     return decodedString;
//   }
//
//   Future<void> connect() async {
//     _addMessage("🔌 Connecting...");
//     await _services.connect();
//     notifyListeners();
//   }
//
//   void disconnect() {
//     _services.disconnect();
//     notifyListeners();
//   }
//
//   void sendMessage(MessageModel model) {
//     final json = jsonEncode(model.toJson());
//     _services.sendMessage(json);
//     messages.add("📤 Sent to ${model.employeeIds}: ${model.message}");
//     notifyListeners();
//   }
//
//   void _addMessage(String msg) {
//     _message.add(msg);
//   }
//
//   @override
//   void dispose() {
//     _services.disconnect(); // or stompClient.deactivate()
//     super.dispose();
//   }
// }
