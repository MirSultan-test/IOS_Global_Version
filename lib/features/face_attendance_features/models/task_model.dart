class TaskModel {
  int? id;
  String? title;
  String? taskDescription;
  DateTime? lastDate;
  String? documentUrl;
  String? deviceMac;
  String? employeeId;
  String? status;
  String? createdAt;

  TaskModel({
    this.id,
    this.title,
    this.taskDescription,
    this.lastDate,
    this.documentUrl,
    this.deviceMac,
    this.employeeId,
    this.status,
    this.createdAt,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      taskDescription: map['taskDescription'],
      lastDate: map['lastDate'] is String
          ? DateTime.tryParse(map['lastDate'])
          : (map['lastDate'] is DateTime ? map['lastDate'] : null),
      documentUrl: map['documentUrl'],
      deviceMac: map['deviceMac'],
      employeeId: map['employeeId'],
      status: map['status'],
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'taskDescription': taskDescription,
      'lastDate': lastDate?.toIso8601String(),
      'documentUrl': documentUrl,
      'deviceMac': deviceMac,
      'employeeId': employeeId,
      'status': status,
      'createdAt': createdAt,
    };
  }
  @override
  String toString() {
    return 'TaskModel(id: $id, title: $title, taskDescription: $taskDescription, lastDate: $lastDate, documentUrl: $documentUrl, deviceMac: $deviceMac, employeeId: $employeeId, status: $status, createdAt: $createdAt)';
  }
}
