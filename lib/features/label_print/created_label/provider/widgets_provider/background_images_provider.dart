import 'dart:convert';
import 'dart:typed_data';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../utility/constants/global_variable.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../utility/https_services/http_services.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import 'package:com.grozziie.printer/data_layer/server/model/label_print/background_image.dart';

import '../../../../authentication/signing/provider/signing_provider.dart';

class BackgroundImagesProvider extends ChangeNotifier {
  bool isBackCategoriesLoading = false;
  bool isBackImagesLoading = false;
  List<BackgroundImageModelClass> backCategories = [];
  List<BackgroundImageModelClass> backImages = [];

  List<AdminBackgroundImageModelClass> adminCategories = [];
  List<AdminBackgroundImageModelClass> adminBackImages = [];

  String? selectedBackCategory;

  BackgroundImagesProvider() {
    fetchData();
  }

  void setBackgroundImageContainerFlag(bool flag) {
    showBackgroundImageContainerFlag = flag;
    notifyListeners();
  }

  /// load data first time
  Future<void> fetchData() async {
    if (!isAdmin) {
      // public background
      await fetchBackCategories();
      if (backCategories.isNotEmpty) {
        selectedBackCategory = backCategories.first.allBackgroundCategoris;
        await fetchBackImages(selectedBackCategory!);
      }
    } else {
      // public background
      await fetchBackCategories();
      if (backCategories.isNotEmpty) {
        selectedBackCategory = backCategories.first.allBackgroundCategoris;
        await fetchBackImages(selectedBackCategory!);
      }

      // admin background
      await fetchAdminBackCategories();
      if (adminCategories.isNotEmpty) {
        selectedBackCategory = adminCategories.first.allBackgroundCategoris;
        await fetchAdminBackImages(selectedBackCategory!);
      }
    }

    notifyListeners();
  }

  /// get emoji image categories ways
  void getCategories(String categoriesName) async {
    selectedBackCategory = categoriesName;
    await fetchBackImages(selectedBackCategory!);
    notifyListeners();
  }

//* ------ public background image section  ------------ *//
  /// fetch emoji categories to api
  Future<void> fetchBackCategories() async {
    try {
      isBackCategoriesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isBackCategoriesLoading = false;
        notifyListeners();
        return;
      }
      dynamic response = await DHttpServices.get(endpoint: 'BackgroundCategories');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        backCategories = jsonData.map((item) => BackgroundImageModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isBackCategoriesLoading = false;
      notifyListeners();
    }
  }

  /// fetch Emoji Image to api
  Future<void> fetchBackImages(String categoriesName) async {
    try {
      isBackImagesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isBackImagesLoading = false;
        notifyListeners();
        return;
      }
      dynamic response = await DHttpServices.get(endpoint: 'backgroundImgs/$categoriesName');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        backImages = jsonData.map((item) => BackgroundImageModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isBackImagesLoading = false;
      notifyListeners();
    }
  }

  //* ------ admin background image section  ------------ *//
  void getAdminCategories(String categoriesName) async {
    selectedBackCategory = categoriesName;
    await fetchAdminBackImages(selectedBackCategory!);
    notifyListeners();
  }

  /// fetch emoji categories to api
  Future<void> fetchAdminBackCategories() async {
    try {
      isBackCategoriesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isBackCategoriesLoading = false;
        notifyListeners();
        return;
      }
      dynamic response = await DHttpServices.get(endpoint: 'adminBackgroundCategories');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        adminCategories = jsonData.map((item) => AdminBackgroundImageModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isBackCategoriesLoading = false;
      notifyListeners();
    }
  }

  /// fetch Emoji Image to api
  Future<void> fetchAdminBackImages(String categoriesName) async {
    try {
      isBackImagesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isBackImagesLoading = false;
        notifyListeners();
        return;
      }

      dynamic response = await DHttpServices.get(endpoint: 'adminBackgroundImgs/$categoriesName');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        adminBackImages = jsonData.map((item) => AdminBackgroundImageModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isBackImagesLoading = false;
      notifyListeners();
    }
  }

  Future<Uint8List?> downloadImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Failed to download image');
      }
    } catch (e) {
      debugPrint('Error downloading image: $e');
      return null;
    }
  }

  Future<void> setBackgroundImagesWidget(BuildContext context, String imageUrl, int paperWidth, int paperHeight) async {
    selectedImage = await downloadImage(imageUrl);
    showBackgroundImageWidget = true;
    isServerBackgroundImageTiger = true;
    if (!context.mounted) return;
    context.dashBoardProvider
        .calculateLabelDimensions(context: context, paperWidth: paperWidth, paperHeight: paperHeight);
  }

  void setPaperSet(int paperWidth, int paperHeight) {
    mainPaperWidth = paperWidth;
    mainPaperHeight = paperHeight;
    notifyListeners();
  }
}
