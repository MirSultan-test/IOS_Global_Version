class mac_and_empid {
  String mac;
  String empId;
  String name;
  String listOfDevices;

  mac_and_empid({required this.mac, required this.empId,required this.name,required this.listOfDevices});

  factory mac_and_empid.fromJson(Map<String, dynamic> json) {
    return mac_and_empid(
      mac: json['mac'] as String,
      empId: json['empId'] as String,
      name: json['name'] as String,
      listOfDevices: json['listOfDevices'] as String
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mac': mac,
      'empId': empId,
      'name': name,
      'listOfDevices' : listOfDevices,
    };
  }
}