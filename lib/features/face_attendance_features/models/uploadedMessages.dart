class UploadedMessages {
  final int messageId;
  final int chatId;
  final int sentBy;
  final int sentTo;
  final int sentId;
  final String message;
  final String msgType;
  final String timestamp;
  final String serverTimestamp;
  final int totalPart;
  final int partNo;
  final String fileName;
  final String status;

  UploadedMessages({
    required this.messageId,
    required this.chatId,
    required this.sentBy,
    required this.sentTo,
    required this.sentId,
    required this.message,
    required this.msgType,
    required this.timestamp,
    required this.serverTimestamp,
    required this.totalPart,
    required this.partNo,
    required this.fileName,
    required this.status,
  });

  factory UploadedMessages.fromJson(Map<String, dynamic> json) {
    return UploadedMessages(
      messageId: json['messageId'],
      chatId: json['chatId'],
      sentBy: json['sentBy'],
      sentTo: json['sentTo'],
      sentId: json['sentId'],
      message: json['message'],
      msgType: json['msgType'],
      timestamp: json['timestamp'],
      serverTimestamp: json['server_timestamp'],
      totalPart: json['totalPart'],
      partNo: json['partNo'],
      fileName: json['fileName'],
      status: json['status'],
    );
  }
}
