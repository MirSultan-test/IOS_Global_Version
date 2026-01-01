// import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
// import 'package:stomp_dart_client/stomp.dart';
// import 'package:stomp_dart_client/stomp_config.dart';
// import 'package:stomp_dart_client/stomp_frame.dart';
//
// class EmployeeMessageServices {
//   StompClient? _stompClient;
//   final loginService = AdminLoginService();
//
//   bool _isConnected = false;
//   bool _isConnecting = false;
//   final String _socketUrl = 'ws://192.168.1.32:8181/ws';
//
//   Function(String message)? onMessageReceived;
//   Function()? onConnected;
//   Function()? onDisconnected;
//   Function(dynamic error)? onError;
//
//   bool get isConnected => _isConnected;
//
//   bool get isConnecting => _isConnecting;
//
//   Future<void> connect() async {
//     if (_isConnecting) {
//       print('[WebSocket] Already connecting...');
//       return;
//     }
//
//     print('[WebSocket] Starting connection...');
//     _isConnecting = true;
//
//     _stompClient = StompClient(
//       config: StompConfig(
//         url: _socketUrl,
//         onConnect: _onConnect,
//         onStompError: _onStompError,
//         onWebSocketError: _onWebSocketError,
//         onDisconnect: _onDisconnect,
//         onDebugMessage: (msg) => print('[WebSocket DEBUG] $msg'),
//       ),
//     );
//
//     try {
//       _stompClient!.activate();
//       print('[WebSocket] Client activated');
//     } catch (e) {
//       _isConnecting = false;
//       print('[WebSocket ERROR] Activation failed: $e');
//       onError?.call(e);
//     }
//   }
//
//   void _onConnect(StompFrame frame) {
//     _isConnected = true;
//     _isConnecting = false;
//
//     print('[WebSocket] Connected ✅');
//     print('[WebSocket] Subscribing to /topic/chat');
//
//     onConnected?.call();
//
//     _stompClient!.subscribe(
//       destination: '/topic/chat',
//       callback: (frame) {
//         print('[WebSocket] Message received: ${frame.body}');
//         if (frame.body != null) {
//           onMessageReceived?.call(frame.body!);
//         } else {
//           print('[WebSocket] Received empty frame');
//         }
//       },
//     );
//   }
//
//   void _onStompError(StompFrame frame) {
//     _isConnected = false;
//     _isConnecting = false;
//
//     print('[WebSocket ERROR] STOMP Error: ${frame.body}');
//     onError?.call(frame.body);
//   }
//
//   void _onWebSocketError(dynamic error) {
//     _isConnected = false;
//     _isConnecting = false;
//
//     print('[WebSocket ERROR] WebSocket failure: $error');
//     onError?.call(error);
//   }
//
//   void _onDisconnect(StompFrame frame) {
//     _isConnected = false;
//     _isConnecting = false;
//
//     print('[WebSocket] Disconnected ❌');
//     onDisconnected?.call();
//   }
//
//   void disconnect() {
//     try {
//       _stompClient?.deactivate();
//       _isConnected = false;
//       print('[WebSocket] Client manually disconnected');
//     } catch (e) {
//       print('[WebSocket ERROR] Disconnect failed: $e');
//       onError?.call(e);
//     }
//   }
//
//   void sendMessage(String message) {
//     if (_isConnected && _stompClient != null) {
//       try {
//         _stompClient!.send(destination: '/app/messages', body: message);
//         print('[WebSocket] Message sent: $message');
//       } catch (e) {
//         print('[WebSocket ERROR] Send failed: $e');
//         onError?.call(e);
//       }
//     } else {
//       print('[WebSocket] Cannot send — not connected');
//     }
//   }
// }
