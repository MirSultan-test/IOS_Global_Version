class NotificationModel {
  final int? id;
  final String? title;
  final String? content;
  final bool? seen;
  final String? receiver;
  final String? type;
  final DateTime? date;
  final String? mac;

  NotificationModel({
    this.id,
    this.title,
    this.content,
    this.seen,
    this.receiver,
    this.type,
    this.date,
    this.mac
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      seen: (json['seen'] ?? 0) == 1,
      receiver: json['receiver'],
      type: json['type'],
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      mac: json['mac']
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'seen': (seen ?? false) ? 1 : 0,
      'receiver': receiver,
      'type': type,
      'date': date?.toIso8601String(), // cleaner null handling
      'mac':mac
    };
  }
}
