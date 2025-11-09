

class ChatModel {
  ChatModel({
    this.messageId,
    this.chatId,
    this.sentBy,
    this.sentTo,
    this.sentId,
    this.message,
    this.msgType,
    this.timestamp,
    this.serverTimestamp,
    this.totalPart,
    this.partNo,
    this.fileName,
  });

  ChatModel.fromJson(dynamic json) {
    messageId = json['messageId'];
    chatId = json['chatId'];
    sentBy = json['sentBy'];
    sentTo = json['sentTo'];
    sentId = json['sentId'];
    // List<int> bytes = json['message'].codeUnits;
     //message = utf8.decode(bytes);
    message = json['message'];
    msgType = json['msgType'];
    timestamp = json['timestamp'];
    serverTimestamp = json['server_timestamp'];
    totalPart = json['totalPart'] ?? 1; // Ensure totalPart is at least 1
    partNo = json['partNo'] ?? 1; // Ensure partNo is at least 1
    fileName = json['fileName'];
  }
  num? messageId;
  num? chatId;
  num? sentBy;
  num? sentTo;
  num? sentId;
  String? message;
  String? msgType;
  String? timestamp;
  String? serverTimestamp;
  num? totalPart;
  num? partNo;
  dynamic fileName;
  ChatModel copyWith({
    num? messageId,
    num? chatId,
    num? sentBy,
    num? sentTo,
    num? sentId,
    String? message,
    String? msgType,
    String? timestamp,
    String? serverTimestamp,
    num? totalPart,
    num? partNo,
    dynamic fileName,
  }) =>
      ChatModel(
        messageId: messageId ?? this.messageId,
        chatId: chatId ?? this.chatId,
        sentBy: sentBy ?? this.sentBy,
        sentTo: sentTo ?? this.sentTo,
        sentId: sentId ?? this.sentId,
        message: message ?? this.message,
        msgType: msgType ?? this.msgType,
        timestamp: timestamp ?? this.timestamp,
        serverTimestamp: serverTimestamp ?? this.serverTimestamp,
        totalPart: totalPart ?? this.totalPart,
        partNo: partNo ?? this.partNo,
        fileName: fileName ?? this.fileName,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['messageId'] = messageId;
    map['chatId'] = chatId;
    map['sentBy'] = sentBy;
    map['sentTo'] = sentTo;
    map['sentId'] = sentId;
    map['message'] = message;
    map['msgType'] = msgType;
    map['timestamp'] = timestamp;
    map['server_timestamp'] = serverTimestamp;
    map['totalPart'] = totalPart;
    map['partNo'] = partNo;
    map['fileName'] = fileName;
    return map;
  }
}
