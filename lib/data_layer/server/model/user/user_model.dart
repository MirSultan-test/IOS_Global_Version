class AddressModel {
  AddressModel({
    this.id,
    this.fullName,
    this.phoneNumber,
    this.stateArea,
    this.postalCode,
    this.detailedAddress,
    this.addressLabel,
    this.addressType,
  });

  AddressModel.fromJson(dynamic json) {
    id = json['id'];
    fullName = json['fullName'];
    phoneNumber = json['phoneNumber'];
    stateArea = json['stateArea'];
    postalCode = json['postalCode'];
    detailedAddress = json['detailedAddress'];
    addressLabel = json['addressLabel'];
    addressType = json['addressType'];
  }
  num? id;
  String? fullName;
  String? phoneNumber;
  String? stateArea;
  String? postalCode;
  String? detailedAddress;
  String? addressLabel;
  bool? addressType;
  AddressModel copyWith({
    num? id,
    String? fullName,
    String? phoneNumber,
    String? stateArea,
    String? postalCode,
    String? detailedAddress,
    String? addressLabel,
    bool? addressType,
  }) =>
      AddressModel(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        stateArea: stateArea ?? this.stateArea,
        postalCode: postalCode ?? this.postalCode,
        detailedAddress: detailedAddress ?? this.detailedAddress,
        addressLabel: addressLabel ?? this.addressLabel,
        addressType: addressType ?? this.addressType,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['fullName'] = fullName;
    map['phoneNumber'] = phoneNumber;
    map['stateArea'] = stateArea;
    map['postalCode'] = postalCode;
    map['detailedAddress'] = detailedAddress;
    map['addressLabel'] = addressLabel;
    map['addressType'] = addressType;
    return map;
  }
}
