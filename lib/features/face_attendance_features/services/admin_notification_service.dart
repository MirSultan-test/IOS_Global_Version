import 'dart:convert';

import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';

import '../localData/face_localdata.dart';

class AdminNotificationService {
  StompClient? _stompClient;
  bool _isConnected = false;
  bool _isConnecting = false;

  bool get isConnected => _isConnected;

  String get _socketUrl => FaceLocalData.webSocket;

  Function(String message)? onNotificationReceived;
  Function()? onConnected;
  Function()? onDisconnected;
  Function(dynamic error)? onError;

  Future<void> connect(String email) async {
    if (_isConnecting) return;
    _isConnecting = true;

    _stompClient = StompClient(
      config: StompConfig(
        url: _socketUrl,
        onConnect: (frame) => _onConnect(frame, email: email),
        onStompError: _onStompError,
        onWebSocketError: _onWebSocketError,
        onDisconnect: _onDisconnect,
        connectionTimeout:  Duration(seconds: 10),
        onDebugMessage: (msg) => print('[Notification WS DEBUG] $msg'),
        heartbeatIncoming:Duration(seconds: 10),
        heartbeatOutgoing: Duration(seconds: 10),
      ),
    );

    try {
      _stompClient!.activate();

    } catch (e) {
      _isConnecting = false;
      _isConnected = false;
      onError?.call(e);
    }
  }

  void _onConnect(StompFrame frame, {required String email}) {
    _isConnecting = false;
    _isConnected = true;
    final topic = '/topic/notifications/$email';

    // Send /app/connect message
    final connectPayload = jsonEncode({
      "email": email,
    });

    _stompClient!.send(
      destination: '/app/connect',
      body: connectPayload,
    );
    print('[Notification WS] Sent App Connect: $connectPayload');

    // Subscribe to notification topic
    print('[Notification WS] Subscribing to $topic');
    _stompClient!.subscribe(
      destination: topic,
      callback: (frame) {
        if (frame.body != null) {
          print('[Notification] Received: ${frame.body}');
          onNotificationReceived?.call(frame.body!);

          // Acknowledge notification as seen
          _sendNotificationSeen(frame.body!);
        }
      },
    );

    onConnected?.call();
  }

  /// Acknowledge notification as seen
  void _sendNotificationSeen(String notificationJson) {
    _stompClient!.send(
      destination: '/app/notification-seen',
      body: notificationJson,
    );
    print('[Notification WS] Sent Notification Seen: $notificationJson');
  }

  void _onStompError(StompFrame frame) {
    _isConnected = false;
    _isConnecting = false;
    print('[Notification WS ERROR] STOMP: ${frame.body}');
    onError?.call(frame.body);
  }

  void _onWebSocketError(dynamic error) {
    _isConnected = false;
    _isConnecting = false;
    print('[Notification WS ERROR] Socket: $error');
    onError?.call(error);
  }

  void _onDisconnect(StompFrame frame) {
    _isConnected = false;
    _isConnecting = false;
    print('[Notification WS] Disconnected');
    onDisconnected?.call();
  }

  void disconnect() {
    _stompClient?.deactivate();
    _isConnected = false;
    print('[Notification WS] Manually disconnected');
  }

  bool get isConnecting => _isConnecting;
}
