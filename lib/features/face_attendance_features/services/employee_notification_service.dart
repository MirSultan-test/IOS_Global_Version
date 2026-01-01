import 'dart:convert';

import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';

import '../localData/face_localdata.dart';

class EmployeeNotificationService {
  StompClient? _stompClient;
  bool _isConnected = false;
  bool _isConnecting = false;

  bool get isConnected => _isConnected;
  // final String _socketUrl = FaceLocalData.webSocket;
  String get _socketUrl => FaceLocalData.webSocket;

  Function(String message)? onNotificationReceived;
  Function()? onConnected;
  Function()? onDisconnected;
  Function(dynamic error)? onError;

  Future<void> connect(String macId, String employeeId) async {
    if (_isConnecting) return;
    _isConnecting = true;

    _stompClient = StompClient(
      config: StompConfig(

        url: _socketUrl,
        onConnect: (frame) =>
            _onConnect(frame, macId: macId, employeeId: employeeId),
        onStompError: _onStompError,
        onWebSocketError: _onWebSocketError,
        connectionTimeout:  Duration(seconds: 10),
        onDisconnect: _onDisconnect,
        onDebugMessage: (msg) => print('[Notification WS DEBUG] $msg'),
      ),
    );

    try {
      _stompClient!.activate();

    } catch (e) {
      _isConnected = false;
      _isConnecting = false;
      onError?.call(e);
    }
  }

  void _onConnect(StompFrame frame,
      {required String macId, required String employeeId}) {
    _isConnecting = false;
    _isConnected = true;
    final topic = '/topic/notifications/$macId/$employeeId';

    // Send /app/connect message
    final connectPayload = jsonEncode({
      "mac": macId,
      "employeeId": employeeId,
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
