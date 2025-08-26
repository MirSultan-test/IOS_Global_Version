// class ProductModel {
//   int? id;
//   String? productCountryName;
//   String? productName;
//   String? productPrice;
//   String? productOriginalPrice;
//   String?  productDescription;
//   String? modelNumber;
//   String? printerColor;
//   String? connectorType;
//   String? stockQuantity;
//   String? imgPath;
//   String? productImgLink;
//   String? productImgRemark;
//   String? relatedImgLink;
//   String? relatedImgRemark;
//   String? descriptionImgRemark;
//   String? shelfStartTime;
//   String? shelfEndTime;
//   String? afterSalesText;
//   String? afterSalesInstruction;
//   String? inventoryText;
//   String? productImg;
//   String? slideImageMark;
//   String? invoiceFile;
//   String? allImages;
//   String? allDescriptionImages;
//   String? allVideos;
//   String? allInstructionsImage;
//   String? allInstructionsVideos;
//   String? date;
//   String? time;
//   String? link;
//   int? mark;
//
//   ProductModel(
//       {this.id,
//       this.productCountryName,
//       this.productName,
//       this.productPrice,
//       this.productOriginalPrice,
//       this.productDescription,
//       this.modelNumber,
//       this.printerColor,
//       this.connectorType,
//       this.stockQuantity,
//       this.imgPath,
//       this.productImgLink,
//       this.productImgRemark,
//       this.relatedImgLink,
//       this.relatedImgRemark,
//       this.descriptionImgRemark,
//       this.shelfStartTime,
//       this.shelfEndTime,
//       this.afterSalesText,
//       this.afterSalesInstruction,
//       this.inventoryText,
//       this.productImg,
//       this.slideImageMark,
//       this.invoiceFile,
//       this.allImages,
//       this.allDescriptionImages,
//       this.allVideos,
//       this.allInstructionsImage,
//       this.allInstructionsVideos,
//       this.date,
//       this.time,
//       this.mark,
//       this.link
//       });
//
//   ProductModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     productCountryName = json['productCountryName'];
//     productName = json['productName'];
//     productPrice = json['productPrice'];
//     productOriginalPrice = json['productOriginalPrice'];
//     productDescription = json['productDescription'];
//     modelNumber = json['modelNumber'];
//     printerColor = json['printerColor'];
//     connectorType = json['connectorType'];
//     stockQuantity = json['stockQuantity'];
//     imgPath = json['imgPath'];
//     productImgLink = json['productImgLink'];
//     productImgRemark = json['productImgRemark'];
//     relatedImgLink = json['relatedImgLink'];
//     relatedImgRemark = json['relatedImgRemark'];
//     descriptionImgRemark = json['descriptionImgRemark'];
//     shelfStartTime = json['shelfStartTime'];
//     shelfEndTime = json['shelfEndTime'];
//     afterSalesText = json['afterSalesText'];
//     afterSalesInstruction = json['afterSalesInstruction'];
//     inventoryText = json['inventoryText'];
//     productImg = (json['imgPath'] ?? "") + '/' + (json['productImg'] ?? "");
//     slideImageMark = json['slideImageMark'];
//     invoiceFile = json['invoiceFile'];
//     allImages = json['allImages'] ?? "";
//     allDescriptionImages = json['allDescriptionImages'] ?? "";
//     allVideos = json['allVideos'];
//     allInstructionsImage =
//         (json['imgPath'] ?? "") + '/' + (json['allInstructionsImage'] ?? "");
//     allInstructionsVideos = json['allInstructionsVideos'] ?? "";
//     date = json['date'];
//     time = json['time'];
//     mark = json['mark'];
//     link = json['link'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['productCountryName'] = productCountryName;
//     data['productName'] = productName;
//     data['productPrice'] = productPrice;
//     data['productOriginalPrice'] = productOriginalPrice;
//     data['productDescription'] = productDescription;
//     data['modelNumber'] = modelNumber;
//     data['printerColor'] = printerColor;
//     data['connectorType'] = connectorType;
//     data['stockQuantity'] = stockQuantity;
//     data['imgPath'] = imgPath;
//     data['productImgLink'] = productImgLink;
//     data['productImgRemark'] = productImgRemark;
//     data['relatedImgLink'] = relatedImgLink;
//     data['relatedImgRemark'] = relatedImgRemark;
//     data['descriptionImgRemark'] = descriptionImgRemark;
//     data['shelfStartTime'] = shelfStartTime;
//     data['shelfEndTime'] = shelfEndTime;
//     data['afterSalesText'] = afterSalesText;
//     data['afterSalesInstruction'] = afterSalesInstruction;
//     data['inventoryText'] = inventoryText;
//     data['productImg'] = productImg;
//     data['slideImageMark'] = slideImageMark;
//     data['invoiceFile'] = invoiceFile;
//     data['allImages'] = allImages;
//     data['allDescriptionImages'] = allDescriptionImages;
//     data['allVideos'] = allVideos;
//     data['allInstructionsImage'] = allInstructionsImage;
//     data['allInstructionsVideos'] = allInstructionsVideos;
//     data['date'] = date;
//     data['time'] = time;
//     data['mark'] = mark;
//     data['link'] = link;
//     return data;
//   }
// }
