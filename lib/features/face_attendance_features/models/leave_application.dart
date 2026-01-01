class LeaveApplication {
  final int? id;
  final String employeeId;
  final String employeeName;
  final String approverName;
  final String deviceMAC;
  final String startDate;
  String endDate;
  final String description;
  final String leaveCategory;
  final String leaveType;
  final String documentUrl;
  final String? createdAt;
  final String status;

  LeaveApplication({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.approverName,
    required this.deviceMAC,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.leaveCategory,
    required this.leaveType,
    required this.documentUrl,
    this.createdAt,
    required this.status,
  });

  factory LeaveApplication.fromJson(Map<String, dynamic> json) {
    // print('full json : json');
    // json.forEach((key, value) {
    //   print("$key: $value  (type: ${value.runtimeType})");
    // });

    return LeaveApplication(
      id: json['id'],
      employeeId: json['employeeId'],
      employeeName: json['employeeName'],
      approverName: json['approverName'],
      deviceMAC: json['deviceMAC'],
      startDate: json['startDate'],
      endDate: json['endDate']??"",
      description: json['description'],
      leaveCategory: json['leaveCategory'],
      leaveType: json['leaveType'],
      documentUrl: json['documentUrl'],
      createdAt: json['createdAt'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'approverName': approverName,
      'deviceMAC': deviceMAC,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
      'leaveCategory': leaveCategory,
      'leaveType': leaveType,
      'documentUrl': documentUrl,
      'createdAt': createdAt,
      'status': status,
    };
  }
  Map<String, dynamic> toJsonWithOutCreatedAt() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'approverName': approverName,
      'deviceMAC': deviceMAC,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
      'leaveCategory': leaveCategory,
      'leaveType': leaveType,
      'documentUrl': documentUrl,
      'status': status,
    };
  }
  Map<String, dynamic> toJsonWithOutCreatedAtAndID() {
    return {
      'employeeId': employeeId,
      'employeeName': employeeName,
      'approverName': approverName,
      'deviceMAC': deviceMAC,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
      'leaveCategory': leaveCategory,
      'leaveType': leaveType,
      'documentUrl': documentUrl,
      'status': status,
    };
  }
  @override
  String toString() {
    return '''
LeaveApplication(
  id: $id,
  employeeId: $employeeId,
  employeeName: $employeeName,
  approverName: $approverName,
  deviceMAC: $deviceMAC,
  startDate: $startDate,
  endDate: $endDate,
  description: $description,
  leaveCategory: $leaveCategory,
  leaveType: $leaveType,
  documentUrl: $documentUrl,
  createdAt: $createdAt,
  status: $status
)''';
  }
}
