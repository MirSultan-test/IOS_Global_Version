import 'dart:typed_data';

class Employee {
  int? id;
  String? name;
  String employeeId;
  String? designation;
  String? address;
  String contactEmail;
  String? contactNumber;
  String? deviceName;
  double? salary;
  double? overtimeRate;
  String? startDate;
  String? startTime;

  List<double> embedding;
  Uint8List? imageFile;

  String? macAddress;
  String? employeeType;
  String? allowedAttendanceModes;
  String? allowedAttendanceActions;
  String? visibleDataTypes;
  String? addedBy;

  String? payPeriod;
  String? salaryRules;
  String? department;
  int? isLeader;
  String? listOfDevices;
  String? asAdmin;

  Employee({
    this.id,
    this.name,
    required this.employeeId,
    this.designation,
    this.address,
    required this.contactEmail,
    this.contactNumber,
    this.deviceName,
    this.salary,
    this.overtimeRate,
    this.startDate,
    this.startTime,
    required this.embedding,
    this.imageFile,
    this.macAddress,
    this.employeeType,
    this.allowedAttendanceModes,
    this.allowedAttendanceActions,
    this.visibleDataTypes,
    this.addedBy,
    this.payPeriod,
    this.salaryRules,
    this.department,
    this.isLeader = 0,
    this.listOfDevices,
    this.asAdmin,
  });

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      name: map['name'],
      employeeId: map['employeeId'],
      designation: map['designation'],
      address: map['address'],
      contactEmail: map['contactEmail'],
      contactNumber: map['contactNumber'],
      deviceName: map['deviceName'],
      salary: map['salary'],
      overtimeRate: map['overtimeRate'],
      startDate: map['startDate'],
      startTime: map['startTime'],
      embedding: List<double>.from(map['embedding']),
      imageFile: map['imageFile'],
      macAddress: map['macAddress'],
      employeeType: map['employeeType'],
      allowedAttendanceModes: map['allowedAttendanceModes'],
      allowedAttendanceActions: map['allowedAttendanceActions'],
      visibleDataTypes: map['visibleDataTypes'],
      addedBy: map['addedBy'],
      payPeriod: map['payPeriod'], // new
      salaryRules: map['salaryRules'], // new
      department: map['department'],
      isLeader: map["isLeader"],
      listOfDevices: map["listOfDevices"],
      asAdmin: map['asAdmin'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'employeeId': employeeId,
      'designation': designation,
      'address': address,
      'contactEmail': contactEmail,
      'contactNumber': contactNumber,
      'deviceName': deviceName,
      'salary': salary,
      'overtimeRate': overtimeRate,
      'startDate': startDate,
      'startTime': startTime,
      'embedding': embedding,
      'imageFile': imageFile,
      'macAddress': macAddress,
      'employeeType': employeeType,
      'allowedAttendanceModes': allowedAttendanceModes,
      'allowedAttendanceActions': allowedAttendanceActions,
      'visibleDataTypes': visibleDataTypes,
      'addedBy': addedBy,
      'payPeriod': payPeriod,
      'salaryRules': salaryRules,
      'department': department,
      'isLeader': isLeader,
      'listOfDevices': listOfDevices,
      'asAdmin': asAdmin,
    };
  }

  @override
  String toString() {
    return '''
Employee(
  id: $id,
  name: $name,
  employeeId: $employeeId,
  designation: $designation,
  address: $address,
  contactEmail: $contactEmail,
  contactNumber: $contactNumber,
  deviceName: $deviceName,
  salary: $salary,
  overtimeRate: $overtimeRate,
  startDate: $startDate,
  startTime: $startTime,
  embeddingLength: ${embedding.length},
  imageFile: ${imageFile != null ? 'Available' : 'Null'},
  macAddress: $macAddress,
  employeeType: $employeeType,
  allowedAttendanceModes: $allowedAttendanceModes,
  allowedAttendanceActions: $allowedAttendanceActions,
  visibleDataTypes: $visibleDataTypes,
  addedBy: $addedBy,
  payPeriod: $payPeriod,
  salaryRules: $salaryRules,
  department: $department,
  isLeader: $isLeader,
  listOfDevices: $listOfDevices,
  asAdmin: $asAdmin
)
''';
  }
}
