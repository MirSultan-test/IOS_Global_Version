class DeviceModel {
  final int? id;
   String? deviceName;
   String? macAddress;
   String? ipAddress;
   String? firmwareVersion;
   String? connectionStatus;
   String? lastSynced;
   String? storageAvailable;
  String? registeredEmployees;
   int? battery_percentage;
   String? createdAt;

  DeviceModel(
      {this.id,
      this.deviceName,
      this.macAddress,
      this.ipAddress,
      this.firmwareVersion,
      this.connectionStatus,
      this.lastSynced,
      this.storageAvailable,
      this.registeredEmployees,
      this.battery_percentage,
        this.createdAt
      });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deviceName': deviceName,
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'firmwareVersion': firmwareVersion,
      'connectionStatus': connectionStatus,
      'lastSynced': lastSynced,
      'storageAvailable': storageAvailable,
      'registeredEmployees': registeredEmployees,
      'battery_percentage': battery_percentage,
      'createdAt' :createdAt
    };
  }

  factory DeviceModel.fromMap(Map<String, dynamic> map) {
    return DeviceModel(
        id: map['id'],
        deviceName: map['deviceName'],
        macAddress: map['macAddress'],
        ipAddress: map['ipAddress'],
        firmwareVersion: map['firmwareVersion'],
        connectionStatus: map['connectionStatus'],
        lastSynced: map['lastSynced'],
        storageAvailable: map['storageAvailable'],
        registeredEmployees: map['registeredEmployees'],
        battery_percentage: map['battery_percentage'],
        createdAt: map['createdAt']
    );
  }
}
