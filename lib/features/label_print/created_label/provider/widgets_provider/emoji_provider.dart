import 'dart:convert';
import 'dart:typed_data';
import '../common_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../utility/constants/global_variable.dart';
import '../../../../../utility/https_services/http_services.dart';
import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../../../data_layer/server/model/label_print/emoji_model.dart';

class EmojiProvider with ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();

  bool isCategoriesLoading = false;
  bool isImagesLoading = false;
  List<EmojiModelClass> emojiCategories = [];
  List<EmojiModelClass> emojiImages = [];
  String? selectedCategory;

  EmojiProvider() {
    fetchData();
  }

  /// set emoji container
  void setEmojiContainer(bool flag) {
    showEmojiContainerFlag = flag;
    notifyListeners();
  }

  /// load data first time
  Future<void> fetchData() async {
    await fetchEmojiCategories();
    if (emojiCategories.isNotEmpty) {
      selectedCategory = emojiCategories.first.en;
      await fetchEmojiImages(selectedCategory!);
    }
    notifyListeners();
  }

  /// get emoji image categories ways
  void getCategories(String categoriesName) async {
    selectedCategory = categoriesName;
    await fetchEmojiImages(selectedCategory!);
    notifyListeners();
  }

  /// fetch emoji categories to api
  Future<void> fetchEmojiCategories() async {
    try {
      isCategoriesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isCategoriesLoading = false;
        notifyListeners();
        return;
      }
      dynamic response = await DHttpServices.get(endpoint: 'iconCategoriesList');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        emojiCategories = jsonData.map((item) => EmojiModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isCategoriesLoading = false;
      notifyListeners();
    }
  }

  /// fetch Emoji Image to api
  Future<void> fetchEmojiImages(String categoriesName) async {
    try {
      isImagesLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isImagesLoading = false;
        notifyListeners();
        return;
      }
      dynamic response = await DHttpServices.get(endpoint: 'icons/$categoriesName');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        emojiImages = jsonData.map((item) => EmojiModelClass.fromJson(item)).toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      isImagesLoading = false;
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

  /// set emoji widget
  void setEmojiWidget(bool flag, Uint8List selectImage) {
    showEmojiWidget = flag;
    generateEmojiItems(selectImage);
    notifyListeners();
  }

  void generateEmojiItems(dynamic selectImage) {
    commonModel.generateBorderOff('emoji', true);

    emojiCodes.add('Icon');
    emojiCodeOffsets.add(Offset(0, (emojiCodes.length * 5).toDouble()));
    selectedEmojis.add(selectImage);
    emojiCodesContainerRotations.add(0);
    updatedEmojiWidth.add(50);
    selectedEmojiIndex = emojiCodes.length - 1;
    notifyListeners();
  }

  void deleteEmojiItems(int iconIndex) {
    commonModel.clearAllContainerBorder();
    if (iconIndex >= 0 && iconIndex < emojiCodes.length) {
      emojiCodes.removeAt(iconIndex);
      emojiBorder = false;

      if (iconIndex < emojiCodeOffsets.length) {
        emojiCodeOffsets.removeAt(iconIndex);
      }

      if (iconIndex < selectedEmojis.length) {
        selectedEmojis.removeAt(iconIndex);
      }

      if (iconIndex < updatedEmojiWidth.length) {
        updatedEmojiWidth.removeAt(iconIndex);
      }

      if (iconIndex < emojiCodesContainerRotations.length) {
        emojiCodesContainerRotations.removeAt(iconIndex);
      }

      notifyListeners();
    }
  }

  void handleResizeGesture(DragUpdateDetails details, int? iconIndex) {
    double minEmojiWidth = 30.0;
    if (selectedEmojiIndex == iconIndex) {
      final newEmojiSize = updatedEmojiWidth[selectedEmojiIndex] + details.delta.dx;

      updatedEmojiWidth[selectedEmojiIndex] = newEmojiSize >= minEmojiWidth ? newEmojiSize : minEmojiWidth;
      notifyListeners();
    }
  }
}
