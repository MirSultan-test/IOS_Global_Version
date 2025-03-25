import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/shop/model/color_image_model.dart';
import 'package:com.grozziie.printer/shop/model/product_model.dart';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';
import 'package:com.grozziie.printer/videos/video_model.dart';
import '../../network/network.dart';

class ProductProvider with ChangeNotifier {
  ProductModel productModel = ProductModel();

  List<ProductModel> dotPrinterList = [];
  List<ProductModel> thermalPrinterList = [];
  List<ProductModel> attendanceMachineList = [];

  List<String> homeSliderImage = [];
  List<String> eventProductSliderImage = [];
  List<String> devicePageSliderImage = [];
  List<String> labelPageSliderImage = [];
  List<String> detailsPageSliderImage = [];

  List<ProductModel> eventProductList = [];
  List<ColorImageModel> colorImageModel = [];

  List<String> imageLinks = [];
  List<String> descriptionImageLinks = [];

  List<ProductModel> homeSliderLinkImage = [];
  List<ProductModel> eventProductSliderLinkImage = [];
  List<ProductModel> devicePageSliderLinkImage = [];
  List<ProductModel> labelPageSliderLinkImage = [];

  List<VideoModel> allFeatureVideosList = [];

  Future<void> getFeatureVideos() async {
    allFeatureVideosList.clear();

    var res = await Network().getDataOpen('showingVideo/${UserData.languageCode}');
    var body = json.decode(res.body);

    if (res.statusCode == 200) {
      // Check if 'data' is null or not a list
      var data = body['data'];
      if (data != null && data is List) {
        for (var item in data) {
          allFeatureVideosList.add(VideoModel.fromJson(item));
        }
      } else {
        print("No data available or 'data' is not a list.");
      }

      notifyListeners();
    } else {
      print('Failed to load data: ${res.statusCode}');
    }
  }

  Future<void> getEventProduct() async {
    eventProductList.clear();

    await Network().getDataOpen('eventProducts/${UserData.languageCode}');

    var res = await Network().getDataOpen('eventProducts/country/${UserData.languageCode}');

    var body = json.decode(res.body);
    if (res.statusCode == 200) {
      for (var item in body) {
        eventProductList.add(ProductModel.fromJson(item));
      }
      await getSliderImage();
      notifyListeners();
    } else {
      debugPrint('Server Error');
    }
  }

  Future<void> getSliderImage() async {
    homeSliderImage.clear();
    eventProductSliderImage.clear();
    devicePageSliderImage.clear();
    labelPageSliderImage.clear();
    homeSliderLinkImage.clear();
    eventProductSliderLinkImage.clear();
    devicePageSliderLinkImage.clear();
    labelPageSliderLinkImage.clear();
    for (var item in eventProductList) {
      switch (item.productImgRemark) {
        case '9':
          if (item.slideImageMark == UserData.nativeFlag) {
            homeSliderImage.add(item.productImg!);
            homeSliderLinkImage.add(item);
          }
          notifyListeners();
          break;
        case '2':
          eventProductSliderImage.add(item.productImg!);
          eventProductSliderLinkImage.add(item);
          break;
        case '3':
          devicePageSliderImage.add(item.productImg!);
          devicePageSliderLinkImage.add(item);
          break;
        case '4':
          labelPageSliderImage.add(item.productImg!);
          labelPageSliderLinkImage.add(item);
          break;
      }
      notifyListeners();
    }
  }

  Future<void> getAllProduct() async {
    await getDotProduct();
    await getThermalProduct();
    await getAttendanceProduct();
  }

  Future<void> getDotProduct() async {
    dotPrinterList.clear();
    var res = await Network().getDataOpen('mallProducts/region/Dot Printer/${UserData.languageCode}');
    var body = json.decode(res.body);
    if (res.statusCode == 200) {
      for (var item in body) {
        dotPrinterList.add(ProductModel.fromJson(item));
      }
      notifyListeners();
    }
  }

  Future<void> getThermalProduct() async {
    thermalPrinterList.clear();
    var res = await Network().getDataOpen('mallProducts/region/Thermal Printer/${UserData.languageCode}');
    var body = json.decode(res.body);

    if (res.statusCode == 200) {
      for (var item in body) {
        thermalPrinterList.add(ProductModel.fromJson(item));
      }

      notifyListeners();
    }
  }

  Future<void> getAttendanceProduct() async {
    attendanceMachineList.clear();
    var res = await Network().getDataOpen('mallProducts/region/Attendance Machine/${UserData.languageCode}');
    var body = json.decode(res.body);

    if (res.statusCode == 200) {
      for (var item in body) {
        attendanceMachineList.add(ProductModel.fromJson(item));
      }
      notifyListeners();
    }
  }

  List<String>? getImageLinks(ProductModel product) {
    imageLinks = product.allImages!.split(',');

    imageLinks = imageLinks.map((imageName) {
      return '${product.imgPath}/$imageName';
    }).toList();

    return imageLinks;
  }

  Future<List<String>?> getProductDetailsSlider(ProductModel product) async {
    detailsPageSliderImage = product.allImages!.split(',');
    detailsPageSliderImage.insert(0, product.allVideos!);

    detailsPageSliderImage = detailsPageSliderImage.map((imageName) {
      return '${product.imgPath}/$imageName'; // Customize the prefix text as needed
    }).toList();

    return detailsPageSliderImage;
  }

  List<String>? getDescriptionImageLinks(ProductModel product) {
    descriptionImageLinks = product.allDescriptionImages!.split(',');

    descriptionImageLinks = descriptionImageLinks.map((imageName) {
      return '${product.imgPath}/$imageName'; // Customize the prefix text as needed
    }).toList();

    return descriptionImageLinks;
  }

  getColorImageLinks(int modelId, String imageCategory) async {
    colorImageModel.clear();
    var res = await Network().getDataOpen('colorImg/productColor/$modelId/$imageCategory');
    var body = json.decode(res.body);
    if (res.statusCode == 200) {
      for (var item in body['data']) {
        colorImageModel.add(ColorImageModel.fromJson(item));
      }
      notifyListeners();
    }
  }

  List<String> getVideoLinks(ProductModel product) {
    List<String> videoLinks = product.allInstructionsVideos!.split(',');

    // Add a prefix text to each video name
    List<String> videoNamesWithPrefix = videoLinks.map((videoName) {
      return '${product.imgPath}/$videoName'; // Customize the prefix text as needed
    }).toList();

    return videoNamesWithPrefix;
  }
}
