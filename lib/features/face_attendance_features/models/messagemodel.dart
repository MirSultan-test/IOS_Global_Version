class MessageModel {
  final List<String> employeeIds;
  final String message;
  final DateTime timeStamp;

  MessageModel(
      {required this.employeeIds,
      required this.message,
      required this.timeStamp});

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      employeeIds: List<String>.from(json['employeeId']),
      message: json['message'],
      timeStamp: DateTime.parse(json['timeStamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeIds,
      'message': message,
      'timeStamp': timeStamp.toIso8601String(),
    };
  }
}
