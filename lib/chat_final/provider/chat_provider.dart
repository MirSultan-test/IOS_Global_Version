import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_emoji/flutter_emoji.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../default/toaster.dart';
import '../../network/network.dart';
import '../../userDataModel/UserData.dart';
import '../model/chat_model.dart';

class ChatProvider with ChangeNotifier {
  List<ChatModel> chatList = [];
  String customerServiceId = '';
  String chatId = '';
  List<int> message_sentId = [];
  late StompClient stompClient;
  List<bool> uploadStatus = [];
  List<String> base64Chunks = [];
  Map<int, Uint8List?> videoThumbnails = {};
  Map<int, List<Map<String, dynamic>?>?> messageParts = {};
  Map<int, bool> retryMap = {};
  bool disableResend = false;

  Future<void> saveChatList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString =
      jsonEncode(chatList.map((chat) => chat.toJson()).toList());
      prefs.setString('chatList', jsonString);
      //print(prefs.getString('chatList'));
    } catch (e) {
      print('Error saving chat list: $e');
    }
  }

  Future<List<ChatModel>> loadChatList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('chatList');

      if (jsonString != null) {
        final List<dynamic> decodedList = jsonDecode(jsonString);
        for (var item in decodedList) {
          ChatModel chatModel = ChatModel.fromJson(item);
          chatList.add(chatModel);
          uploadStatus.add(true);
          message_sentId.add(uploadStatus.length); //0--1

          if (chatModel.msgType == 'video') {
            // Generate the video thumbnail
            final videoBytes = base64.decode(chatModel.message!);
            final Directory appDocDir =
            await getApplicationDocumentsDirectory();
            final String videoFilePath = '${appDocDir.path}/video.mp4';

            final File videoFile = File(videoFilePath);
            await videoFile.writeAsBytes(videoBytes);

            final thumbnailPath = await VideoThumbnail.thumbnailFile(
              video: videoFilePath,
              imageFormat: ImageFormat.JPEG,
              quality: 100,
              maxWidth: 100,
              maxHeight: 100,
            );
            videoThumbnails[chatList.length - 1] =
                Uint8List.fromList(File(thumbnailPath!).readAsBytesSync());
          }
        }
        notifyListeners();

        return chatList;
      } else {
        return [];
      }
    } catch (e) {
      Toaster.error('Error loading chat list: $e');
      return [];
    }
  }

  ChatProvider() {
    // Initialize the StompClient in the constructor
    stompClient = StompClient(
      config: StompConfig(
        url: Network().websocket,
        onConnect: onConnect,
        connectionTimeout: const Duration(seconds: 40),
        beforeConnect: () async {
          Toaster.error('waiting to connect...');
        },
        onWebSocketError: (dynamic error) =>
            Toaster.error("WebSocket Error: $error"),
        onStompError: (StompFrame frame) {
          Toaster.error("Stomp Error");
        },
      ),
    );
  }

  // server response
  void onConnect(StompFrame frame) {
    Toaster.success('connected');

    stompClient.send(
      destination: '/app/connectStatus',
      body: json.encode({"userId": UserData.userId}),
    );

    try {
      stompClient.subscribe(
        destination: '/topic/${UserData.userId}',
        callback: (frame) async {
          try {
            final Map<String, dynamic> body = json.decode(frame.body!);
            print('body of sent from user $body');

            String msgType = body['msgType'];

            int chatId = body['chatId'];

            int sentBy = body['sentBy'];

            int sentTo = body['sentTo'];

            int sentId = body['sentId'];

            int totalPart = body['totalPart'];

            int partNo = body['partNo'];

            if (msgType == "ans") {
              String messageType = body['message']; //

              if (partNo.toString() == totalPart.toString()) {
                uploadStatus[sentId] = true;
                await saveChatList();
                Toaster.success("Message Sent");
                notifyListeners();
              } else {
                sendMessageString(
                  base64Chunks[partNo],
                  messageType,
                  partNo,
                  totalPart,
                  sentId,
                  "null",
                );
              }
            } else {
              String message = body['message'];

              String timestamp = body['timestamp'];

              String fileType = body['fileName'] ?? 'N/A';

              answerSentPart(
                  "ans", sentTo, sentBy, totalPart, partNo, sentId, fileType);

              if (totalPart > 1) {
                if (!messageParts.containsKey(sentId)) {
                  messageParts[sentId] = List.generate(totalPart, (_) => null);
                }
                messageParts[sentId]![partNo - 1] = body;

                if (!messageParts[sentId]!.any((part) => part == null)) {
                  String combinedMessage = messageParts[sentId]!
                      .map((part) => part!['message'])
                      .join();

                  ChatModel data = ChatModel(
                    messageId: 0,
                    chatId: chatId,
                    sentBy: sentBy,
                    sentTo: sentTo,
                    sentId: sentId,
                    message: combinedMessage,
                    msgType: msgType,
                    partNo: partNo,
                    totalPart: totalPart,
                    timestamp: timestamp.toString(),
                    serverTimestamp: timestamp.toString(),
                    fileName: fileType,
                  );
                  addMessageFromServer(data);

                  if (msgType == 'video') {
                    final videoBytes = base64.decode(combinedMessage);
                    final Directory appDocDir =
                    await getApplicationDocumentsDirectory();
                    final String videoFilePath = '${appDocDir.path}/video.mp4';

                    final File videoFile = File(videoFilePath);
                    await videoFile.writeAsBytes(videoBytes);

                    final thumbnailPath = await VideoThumbnail.thumbnailFile(
                      video: videoFilePath,
                      imageFormat: ImageFormat.JPEG,
                      quality: 100,
                      maxWidth: 100,
                      maxHeight: 100,
                    );
                    // Save the video thumbnail data in the map
                    videoThumbnails[chatList.length - 1] = Uint8List.fromList(
                        File(thumbnailPath!).readAsBytesSync());
                  }
                  messageParts.remove(sentId);
                  uploadStatus.add(true);
                  notifyListeners();
                }
              } else {
                ChatModel data = ChatModel(
                  messageId: 0,
                  chatId: chatId,
                  sentBy: sentBy,
                  sentTo: sentTo,
                  sentId: sentId,
                  message: message,
                  msgType: msgType,
                  timestamp: timestamp,
                  serverTimestamp: timestamp,
                  fileName: fileType,
                );
                addMessageFromServer(data);
                uploadStatus.add(true);
                notifyListeners();
              }
            }
          } catch (e) {
            print("Error processing received message: $e");
          }
        },
      );
    } catch (e) {
      print("Error setting up subscriptions: $e");
    }
  }

  void answerSentPart(String answerType, int sentTo, int sentBy, int totalPart,
      int partNo, int sentId, String msgType) {
    //uploadStatus.length - 1
    final Map<String, dynamic> messageData = {
      "chatId": chatId,
      "sentId": sentId,
      "sentBy": sentTo,
      "sentTo": sentBy,
      "message": msgType,
      "msgType": answerType,
      "timestamp": "",
      "totalPart": totalPart,
      "partNo": partNo,
    };
    stompClient.send(
      destination: '/app/messages',
      body: json.encode(messageData),
    );
  }

  void connectWebSocket() {
    stompClient.activate();
  }

  void disconnectWebSocket() {
    stompClient.deactivate();
  }

  Future<void> chatRequest() async {
    var res =
    await Network().getDataOpenChat('channel/start/${UserData.userId}');

    final responseMessage = res.body;

    if (res.statusCode == 201) {
      if (responseMessage.contains("No customer service agent available")) {
        customerServiceId = "offline";
        chatId = "";

        final dateTime = DateTime.now();
        final formattedTime = DateFormat('hh:mm a').format(dateTime);
        ChatModel data = ChatModel(
            messageId: 0,
            chatId: 0,
            sentBy: 0,
            sentTo: 0,
            sentId: 0,
            message:
            "No customer service agent available to chat at this moment. Please try again...",
            msgType: "text",
            timestamp: formattedTime.toString(),
            serverTimestamp: formattedTime.toString(),
            fileName: "N/A");

        addMessage(data);
        uploadStatus.add(true);
        Toaster.error("No customer support available");
        notifyListeners();
      } else {
        // Your existing logic for handling a successful response
        final data = json.decode(responseMessage);
        customerServiceId = data["customerServiceId"].toString();
        chatId = data["chatId"].toString();

        print("customerServiceId : $customerServiceId");
        Toaster.success("customerServiceId : $customerServiceId");

        notifyListeners();
      }
    }
  }

  Future<void> clearServiceId() async {
    customerServiceId = '';
    chatId = '';
    chatList.clear();
    message_sentId.clear();
    uploadStatus.clear();
    base64Chunks.clear();

    notifyListeners();
  }

  void addMessageFromServer(ChatModel message) {
    chatList.add(message);
    //also need to store data in share preference

    saveChatList();

    notifyListeners();
  }

  void addMessage(ChatModel message) {
    chatList.add(message);

    notifyListeners();
  }

  Future<void> sendMessageString(String messages, String messageType,
      int partNo, int totalPartAngen, int SentId, String fileName) async {
    try {
      int nowId = 0;
      if (partNo == 0) {
        uploadStatus.add(false);
        message_sentId.add(uploadStatus.length);
        nowId = uploadStatus.length - 1;
      } else {
        nowId = SentId;
      }
      final dateTime = DateTime.now();
      final formattedTime = DateFormat('hh:mm a').format(dateTime);

      final Map<String, dynamic> messageData = {
        "chatId": chatId,
        "sentId": nowId,
        "sentBy": UserData.userId,
        "sentTo": customerServiceId,
        "message": messages,
        "msgType": messageType,
        "timestamp": formattedTime.toString(),
        "totalPart": totalPartAngen,
        "partNo": partNo + 1,
        "fileName": fileName,
      };

      initiateRetryTimer(nowId);

      print("totalPart: $totalPartAngen");
      print(
        "partNo change: ${partNo + 1}",
      );

      stompClient.send(
        destination: '/app/messages',
        body: json.encode(messageData),
      );
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  Future<void> sendMessageText(
      List<String> messages, String messageType) async {
    try {
      uploadStatus.add(false);
      //print('uploadStatus length${uploadStatus.length}');
      message_sentId.add(uploadStatus.length);
      final dateTime = DateTime.now();
      final formattedTime = DateFormat('hh:mm a').format(dateTime);

      messages.asMap().forEach((partNo, message) {
        final Map<String, dynamic> messageData = {
          "chatId": chatId,
          "sentId": uploadStatus.length - 1,
          "sentBy": UserData.userId,
          "sentTo": customerServiceId,
          "message": EmojiParser().unemojify(message),
          "msgType": messageType,
          "timestamp": formattedTime.toString(),
          "totalPart": 1,
          "partNo": partNo + 1,
        };
        initiateRetryTimer(uploadStatus.length - 1);

        print("totalPart: ${messages.length}");
        print(uploadStatus.length - 1);
        print(
          "partNo: ${partNo + 1}",
        );

        stompClient.send(
          destination: '/app/messages',
          body: json.encode(messageData),
        );
      });

      ChatModel data = ChatModel(
        messageId: 0,
        chatId: int.parse(chatId),
        sentBy: int.parse(UserData.userId),
        sentTo: int.parse(customerServiceId),
        sentId: uploadStatus.length,
        message: messages.join(''),
        msgType: messageType,
        timestamp: formattedTime.toString(),
        serverTimestamp: formattedTime.toString(),
      );
      addMessage(data);
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  void startTimer(int sentId) async {
    const Duration timeoutDuration = Duration(minutes: 1);
    await Future.delayed(timeoutDuration);
    retryMap[sentId] = true;
    disableResend = false;
    notifyListeners();
  }

// Call this method when you want to start the timer for a specific sentId
  void initiateRetryTimer(int sentId) {
    retryMap[sentId] = false;
    startTimer(sentId);
  }

  void reduceOneAfterIndex(int startIndex) {
    if (startIndex < message_sentId.length) {
      for (int i = startIndex; i < message_sentId.length; i++) {
        message_sentId[i] = message_sentId[i] - 1;
      }
    } else {
      print("Invalid start index");
    }
  }

  Map<int, bool> updateKeys(Map<int, bool> map) {
    Map<int, bool> updatedMap = {};
    int newKey = 0;

    map.forEach((key, value) {
      updatedMap[newKey] = value;
      newKey++;
    });

    return updatedMap;
  }
}