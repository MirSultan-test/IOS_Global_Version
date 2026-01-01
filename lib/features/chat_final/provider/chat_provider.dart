import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_emoji/flutter_emoji.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:stomp_dart_client/stomp_frame.dart';
import '../../../network/network.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../model/chat_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
  int newMessageCount = 0;
  bool addMsg = true;

  Future<List<ChatModel>> loadChatList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('chatList');
      chatList.clear();

      if (jsonString != null) {
        final List<dynamic> decodedList = jsonDecode(jsonString);
        for (var item in decodedList) {
          ChatModel chatModel = ChatModel.fromJson(item);
          chatList.add(chatModel);
          uploadStatus.add(true);
          message_sentId.add(uploadStatus.length);

          if (chatModel.msgType == 'video') {
            try {
              final videoBytes = base64.decode(chatModel.message!);
              final Directory appDocDir = await getApplicationDocumentsDirectory();
              final String videoFilePath = '${appDocDir.path}/video.mp4';

              final File videoFile = File(videoFilePath);
              await videoFile.writeAsBytes(videoBytes);

              final thumbnailPath = await VideoThumbnail.thumbnailFile(
                video: videoFilePath,
                thumbnailPath: '${appDocDir.path}/thumbnail.jpg',
                quality: 100,
                maxHeight: 100,
                maxWidth: 100,
              );

              if (thumbnailPath != null) {
                videoThumbnails[chatList.length - 1] =
                    Uint8List.fromList(File(thumbnailPath.path).readAsBytesSync());
              }
            } catch (e) {
              print("Error processing video for message: $e");
            }
          }
        }
        notifyListeners();

        return chatList;
      } else {
        return [];
      }
    } catch (e) {
      // Toaster.error('Error loading chat list: $e');
      return [];
    }
  }

  Future<void> updateChatHistoryAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load local chat history
      final localJsonString = prefs.getString('chatList');
      List<ChatModel> localChatList = [];

      if (localJsonString != null) {
        List<dynamic> decodedList = jsonDecode(localJsonString);
        localChatList = decodedList.map((item) => ChatModel.fromJson(item)).toList();
      }

      // Fetch history from API
      var res = await Network().getDataOpenChat('messages/userMessages/${LocalData.userId}');

      if (res.statusCode == 200) {
        List<dynamic> historyList = jsonDecode(res.body);
        List<ChatModel> fetchedChatList = historyList.map((item) => ChatModel.fromJson(item)).toList();

        // Merging multi-part media messages
        Map<int, List<ChatModel?>> mediaParts = {};
        List<ChatModel> completeMessages = [];

        for (var msg in fetchedChatList) {
          if (msg.msgType == "image" || msg.msgType == "video" || msg.msgType == "file") {
            if (msg.partNo != null && msg.totalPart != null) {
              if (!mediaParts.containsKey(msg.sentId)) {
                mediaParts[msg.sentId!.toInt()] = List<ChatModel?>.filled(msg.totalPart!.toInt(), null);
              }
              mediaParts[msg.sentId!]![msg.partNo!.toInt() - 1] = msg;

              // Check if all parts are received
              if (!mediaParts[msg.sentId!]!.contains(null)) {
                // Merge media message
                String combinedMessage = mediaParts[msg.sentId!]!.map((part) => part?.message ?? '').join();
                ChatModel mergedMsg = mediaParts[msg.sentId!]![0]!.copyWith(message: combinedMessage);
                completeMessages.add(mergedMsg);
                mediaParts.remove(msg.sentId);
              }
            }
          } else {
            completeMessages.add(msg);
          }
        }

        // Extract last 2-3 messages for comparison
        List<String> lastLocalMessages = localChatList.reversed.take(3).map((e) => e.message ?? "").toList();
        List<String> lastFetchedMessages =
            completeMessages.reversed.take(3).map((e) => e.message ?? "").toList();

        if (!listEquals(lastLocalMessages, lastFetchedMessages) || lastLocalMessages.isEmpty) {
          chatList = completeMessages;
          await saveChatList();
          newMessageCount++;

          uploadStatus.clear();
          message_sentId.clear();

          uploadStatus.add(true);
          message_sentId.add(uploadStatus.length);
          notifyListeners();
        }

        print('done');
      }
    } catch (e, stacktrace) {
      print("Error updating chat history: $e");
      print("Stacktrace: $stacktrace");
    }
  }

  // Future<void> updateChatHistory(int page, {int depth = 0}) async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final localJsonString = prefs.getString('chatList');
  //     List<ChatModel> localChatList = [];
  //
  //     if (localJsonString != null) {
  //       localChatList = (jsonDecode(localJsonString) as List).map((item) => ChatModel.fromJson(item)).toList();
  //
  //       if (chatList.isEmpty) {
  //         chatList.addAll(localChatList);
  //       }
  //     }
  //
  //     print("User ID: ${UserData.userId}");
  //
  //     var res = await Network()
  //         .getDataOpenChat('messages/userMessages/${UserData.userId}/textMgsOnly/desc?page=$page&size=5');
  //
  //     if (res.statusCode == 200) {
  //       List<ChatModel> fetchedChatList =
  //           (jsonDecode(res.body) as List).map((item) => ChatModel.fromJson(item)).toList();
  //
  //       if (fetchedChatList.isEmpty) return;
  //
  //       Map<int, ChatModel> localMessageMap = {
  //         for (var msg in chatList)
  //           if (msg.messageId != null) msg.messageId!.toInt(): msg
  //       };
  //
  //       List<ChatModel> newMessages = [];
  //       for (var msg in fetchedChatList) {
  //         if (msg.messageId != null && !localMessageMap.containsKey(msg.messageId)) {
  //           newMessages.add(msg);
  //         }
  //       }
  //
  //       // If there are new messages, proceed to fetch more if necessary
  //       if (newMessages.isNotEmpty) {
  //         if (newMessages.length == 5 && depth < 10) {
  //           await updateChatHistory(page + 1, depth: depth + 1);
  //         }
  //
  //         // Add new messages to chatList without removing old ones
  //         chatList.addAll(newMessages);
  //
  //         // Sort the chatList by messageId to ensure messages are in order
  //         chatList.sort((a, b) => (a.messageId ?? 0).compareTo(b.messageId ?? 0));
  //
  //         // Save the updated chat list after adding new messages
  //         await saveChatList();
  //
  //         // Update the new message count and notify listeners
  //         newMessageCount += newMessages.length;
  //         notifyListeners();
  //       }
  //
  //       // Debugging Logs
  //       print("Fetched Messages Count: ${fetchedChatList.length}");
  //       print("New Messages Count: ${newMessages.length}");
  //       print("Total ChatList Count: ${chatList.length}");
  //     }
  //   } catch (e, stackTrace) {
  //     print("Error updating chat history: $e");
  //     print("Stack trace: $stackTrace");
  //     // Optionally, show a user-friendly error or take fallback action here
  //   }
  // }

  // Future<void> updateChatHistory(int page, {int depth = 0}) async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final localJsonString = prefs.getString('chatList');
  //
  //     // Load local chat list from SharedPreferences
  //     List<ChatModel> localChatList = localJsonString != null
  //         ? (jsonDecode(localJsonString) as List).map((item) => ChatModel.fromJson(item)).toList()
  //         : [];
  //
  //     // If local chatList is empty, initialize it from local storage
  //     if (chatList.isEmpty) {
  //       chatList.addAll(localChatList);
  //     }
  //
  //     // Step 1: Get the last local text message sentId from SharedPreferences
  //     num? lastLocalSentId;
  //     if (chatList.isNotEmpty) {
  //       var textMessages = chatList.where((msg) => msg.msgType == 'text').toList();
  //       if (textMessages.isNotEmpty) {
  //         // Sort messages by sentId to get the last one
  //         textMessages.sort((a, b) => (b.sentId ?? 0).compareTo(a.sentId ?? 0));
  //         lastLocalSentId = textMessages.last.sentId;
  //       }
  //     }
  //
  //     print("Last Local Sent ID: $lastLocalSentId");
  //
  //     // Step 2: Fetch new messages from API
  //     var res = await Network().getDataOpenChat('messages/userMessages/${LocalData.userId}?page=$page&size=5');
  //
  //     if (res.statusCode == 200) {
  //       List<ChatModel> fetchedMessages =
  //           (jsonDecode(res.body) as List).map((item) => ChatModel.fromJson(item)).toList();
  //
  //       if (fetchedMessages.isEmpty) return;
  //
  //       // Step 3: Filter only text messages
  //       List<ChatModel> fetchedTextMessages = fetchedMessages.where((msg) => msg.msgType == 'text').toList();
  //
  //       // Step 4: Add only new messages based on sentId (no duplicates)
  //       List<ChatModel> newMessages = [];
  //       for (var msg in fetchedTextMessages) {
  //         if (msg.sentId != null && !chatList.any((existingMsg) => existingMsg.sentId == msg.sentId)) {
  //           // If the sentId does not exist in chatList, add the message
  //           newMessages.add(msg);
  //         }
  //       }
  //
  //       // Step 5: Add new messages to chatList (without modifying existing ones)
  //       if (newMessages.isNotEmpty) {
  //         chatList.addAll(newMessages);
  //
  //         // Step 6: Save the updated chat list back to SharedPreferences
  //         await saveChatList();
  //
  //         // Step 7: Update the new message count and notify listeners
  //         newMessageCount += newMessages.length;
  //         uploadStatus.clear();
  //         message_sentId.clear();
  //
  //         uploadStatus.add(true);
  //         message_sentId.add(uploadStatus.length);
  //
  //         notifyListeners();
  //       }
  //
  //       // Step 8: Check if we need to fetch more messages (based on length of fetched messages)
  //       if (fetchedTextMessages.length == 5 && depth < 10) {
  //         await updateChatHistory(page + 1, depth: depth + 1);
  //       }
  //
  //       // Debugging Logs
  //       print("Fetched Messages Count: ${fetchedMessages.length}");
  //       print("Fetched Text Messages Count: ${fetchedTextMessages.length}");
  //       print("New Messages Count: ${newMessages.length}");
  //       print("Total ChatList Count: ${chatList.length}");
  //     }
  //   } catch (e, stackTrace) {
  //     print("Error updating chat history: $e");
  //     print("Stack trace: $stackTrace");
  //     // Optionally, show a user-friendly error or take fallback action here
  //   }
  // }

  // Future<void> updateChatHistory(int page, {int depth = 0}) async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final localJsonString = prefs.getString('chatList');
  //     List<ChatModel> localChatList = localJsonString != null
  //         ? (jsonDecode(localJsonString) as List)
  //         .map((item) => ChatModel.fromJson(item))
  //         .toList()
  //         : [];
  //
  //     if (chatList.isEmpty) {
  //       chatList.addAll(localChatList);
  //     }
  //
  //     print("User ID: ${UserData.userId}");
  //
  //     // Get the last local text message ID
  //     num? lastLocalTextMessageId;
  //     if (chatList.isNotEmpty) {
  //       // Filter for text messages only and get the last one
  //       var textMessages = chatList.where((msg) => msg.msgType == 'text').toList();
  //       if (textMessages.isNotEmpty) {
  //         textMessages.sort((a, b) => (b.messageId ?? 0).compareTo(a.messageId ?? 0));
  //         lastLocalTextMessageId = textMessages.last.messageId;
  //       }
  //     }
  //
  //     // API call for messages
  //     var res = await Network().getDataOpenChat('messages/userMessages/${UserData.userId}?page=$page&size=5');
  //
  //     if (res.statusCode == 200) {
  //       List<ChatModel> fetchedMessages = (jsonDecode(res.body) as List)
  //           .map((item) => ChatModel.fromJson(item))
  //           .toList();
  //
  //       if (fetchedMessages.isEmpty) return;
  //
  //       // Filter for text messages only (for matching purposes)
  //       List<ChatModel> fetchedTextMessages = fetchedMessages.where((msg) => msg.msgType == 'text').toList();
  //
  //       // Check if we found the matching text message
  //       bool foundMatchingMessage = false;
  //       if (lastLocalTextMessageId != null && fetchedTextMessages.isNotEmpty) {
  //         foundMatchingMessage = fetchedTextMessages.any((msg) => msg.messageId == lastLocalTextMessageId);
  //       }
  //
  //       // Create a map of existing message IDs to avoid duplicates
  //       Map<int, ChatModel> localMessageMap = {
  //         for (var msg in chatList)
  //           if (msg.messageId != null && msg.msgType == 'text')
  //             msg.messageId!.toInt(): msg
  //       };
  //
  //       List<ChatModel> newMessages = [];
  //       for (var msg in fetchedMessages) {
  //         if (msg.messageId != null && msg.msgType == 'text') {
  //           // For text messages, check if they already exist in the local list
  //           if (!localMessageMap.containsKey(msg.messageId)) {
  //             newMessages.add(msg);
  //           }
  //         }
  //       }
  //
  //       // If we have new messages
  //       if (newMessages.isNotEmpty) {
  //         // Add new messages to chatList
  //         chatList.addAll(newMessages);
  //
  //         // Sort the chatList by messageId
  //         chatList.sort((a, b) => (a.messageId ?? 0).compareTo(b.messageId ?? 0));
  //
  //         // Save the updated chat list
  //         await saveChatList();
  //
  //         // Update the new message count and notify listeners
  //         newMessageCount += newMessages.length;
  //
  //         uploadStatus.clear();
  //         message_sentId.clear();
  //
  //         uploadStatus.add(true);
  //         message_sentId.add(uploadStatus.length);
  //
  //         notifyListeners();
  //       }
  //
  //       // If we didn't find a matching message and fetched the maximum number of messages,
  //       // and we haven't exceeded the depth limit, fetch more messages
  //       if (!foundMatchingMessage && fetchedTextMessages.length == 5 && depth < 10) {
  //         await updateChatHistory(page + 1, depth: depth + 1);
  //       }
  //
  //       // Debugging Logs
  //       print("Fetched Messages Count: ${fetchedMessages.length}");
  //       print("Fetched Text Messages Count: ${fetchedTextMessages.length}");
  //       print("New Messages Count: ${newMessages.length}");
  //       print("Total ChatList Count: ${chatList.length}");
  //       print("Found Matching Message: $foundMatchingMessage");
  //     }
  //   } catch (e, stackTrace) {
  //     print("Error updating chat history: $e");
  //     print("Stack trace: $stackTrace");
  //     // Optionally, show a user-friendly error or take fallback action here
  //   }
  // }

  Future<void> saveChatList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(chatList.map((chat) => chat.toJson()).toList());
      prefs.setString('chatList', jsonString);
    } catch (e) {
      print('Error saving chat list: $e');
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
          //Toaster.error('waiting to connect...');
        },
        // onWebSocketError: (dynamic error) => Toaster.error("WebSocket Error"),
        // onStompError: (StompFrame frame) {
        //   Toaster.error("Stomp Error");
        // },
      ),
    );
  }

  // server response
  void onConnect(StompFrame frame) {
    //Toaster.success('connected');

    stompClient.send(
      destination: '/app/connectStatus',
      body: json.encode({"userId": LocalData.userId, "deviceId": LocalData.userId}),
    );

    try {
      stompClient.subscribe(
        destination: '/topic/${LocalData.userId}',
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
              String messageType = body['message'];

              if (partNo.toString() == totalPart.toString()) {
                uploadStatus[sentId] = true;
                await saveChatList();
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

              answerSentPart("ans", sentTo, sentBy, totalPart, partNo, sentId, fileType);

              if (totalPart > 1) {
                if (!messageParts.containsKey(sentId)) {
                  messageParts[sentId] = List.generate(totalPart, (_) => null);
                }
                messageParts[sentId]![partNo - 1] = body;

                if (!messageParts[sentId]!.any((part) => part == null)) {
                  String combinedMessage = messageParts[sentId]!.map((part) => part!['message']).join();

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
                    final Directory appDocDir = await getApplicationDocumentsDirectory();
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
                    videoThumbnails[chatList.length - 1] =
                        Uint8List.fromList(File(thumbnailPath.path).readAsBytesSync());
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

  void answerSentPart(
      String answerType, int sentTo, int sentBy, int totalPart, int partNo, int sentId, String msgType) {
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

  Future<void> chatRequest(BuildContext context) async {
    var res = await Network().getDataOpenChat('channel/start/${LocalData.userId}');

    final responseMessage = res.body;

    print('responseMessage $responseMessage');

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
                AppLocalizations.of(context)!.noCustomerServiceAgentAvailableToChatAtThisMomentPleaseTryAgain,
            msgType: "text",
            timestamp: formattedTime.toString(),
            serverTimestamp: formattedTime.toString(),
            fileName: "N/A");

        addMessage(data);
        uploadStatus.add(true);
        DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.noCustomerSupportAvailable);
        notifyListeners();
      } else {
        // Your existing logic for handling a successful response
        final data = json.decode(responseMessage);
        customerServiceId = data["customerServiceId"].toString();
        chatId = data["chatId"].toString();

        //print("customerServiceId : $customerServiceId");
        //Toaster.success("customerServiceId : $customerServiceId");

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
    saveChatList();
    addMsg ? newMessageCount++ : null;
    notifyListeners();
  }

  void addMessage(ChatModel message) {
    chatList.add(message);
    notifyListeners();
  }

  void clearBadge() {
    newMessageCount = 0;
    addMsg = true;
    notifyListeners();
  }

  Future<void> sendMessageString(String messages, String messageType, int partNo, int totalPartAngen,
      int SentId, String fileName) async {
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
        "sentBy": LocalData.userId,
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

  Future<void> sendMessageText(List<String> messages, String messageType) async {
    try {
      uploadStatus.add(false);
      message_sentId.add(uploadStatus.length);
      final dateTime = DateTime.now();
      final formattedTime = DateFormat('hh:mm a').format(dateTime);

      messages.asMap().forEach((partNo, message) {
        final Map<String, dynamic> messageData = {
          "chatId": chatId,
          "sentId": uploadStatus.length - 1,
          "sentBy": LocalData.userId,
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

        print(messageData.toString());

        stompClient.send(
          destination: '/app/messages',
          body: json.encode(messageData),
        );
      });

      ChatModel data = ChatModel(
        messageId: 0,
        chatId: int.parse(chatId),
        sentBy: int.parse(LocalData.userId),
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
    const Duration timeoutDuration = Duration(milliseconds: 90000);
    await Future.delayed(timeoutDuration);
    retryMap[sentId] = true;
    disableResend = false;
    notifyListeners();
  }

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
