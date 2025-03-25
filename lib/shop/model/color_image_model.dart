class ColorImageModel {
  ColorImageModel({
    this.id,
    this.productId,
    this.modelNumber,
    this.typeName,
    this.colorName,
    this.colorProductPrice,
    this.colorProductDescription,
    this.colorProductQuantity,
    this.colorImage,
    this.imgPath,
  });

  ColorImageModel.fromJson(dynamic json) {
    id = json['id'];
    productId = json['productId'];
    modelNumber = json['modelNumber'];
    typeName = json['typeName'];
    colorName = json['colorName'];
    colorProductPrice = json['colorProductPrice'];
    colorProductDescription = json['colorProductDescription'];
    colorProductQuantity = json['colorProductQuantity'];
    colorImage = json['colorImage'];
    imgPath = json['imgPath'];
  }
  num? id;
  num? productId;
  String? modelNumber;
  String? typeName;
  String? colorName;
  String? colorProductPrice;
  String? colorProductDescription;
  num? colorProductQuantity;
  String? colorImage;
  String? imgPath;
  ColorImageModel copyWith({
    num? id,
    num? productId,
    String? modelNumber,
    String? typeName,
    String? colorName,
    String? colorProductPrice,
    String? colorProductDescription,
    num? colorProductQuantity,
    String? colorImage,
    String? imgPath,
  }) =>
      ColorImageModel(
        id: id ?? this.id,
        productId: productId ?? this.productId,
        modelNumber: modelNumber ?? this.modelNumber,
        typeName: typeName ?? this.typeName,
        colorName: colorName ?? this.colorName,
        colorProductPrice: colorProductPrice ?? this.colorProductPrice,
        colorProductDescription:
            colorProductDescription ?? this.colorProductDescription,
        colorProductQuantity: colorProductQuantity ?? this.colorProductQuantity,
        colorImage: colorImage ?? this.colorImage,
        imgPath: imgPath ?? this.imgPath,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['productId'] = productId;
    map['modelNumber'] = modelNumber;
    map['typeName'] = typeName;
    map['colorName'] = colorName;
    map['colorProductPrice'] = colorProductPrice;
    map['colorProductDescription'] = colorProductDescription;
    map['colorProductQuantity'] = colorProductQuantity;
    map['colorImage'] = colorImage;
    map['imgPath'] = imgPath;
    return map;
  }
}
