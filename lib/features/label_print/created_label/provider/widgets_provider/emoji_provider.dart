import 'dart:convert';
import 'dart:typed_data';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../data_layer/local/model/redo_undo_model/emoji_state.dart';
import '../../../../../utility/global_context.dart';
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
  int _pasteCount = 0;

  EmojiProvider() {
    fetchData();
  }

  /// ================== Undo / Redo ==================
  void saveCurrentEmojiState() {
    final context = GlobalContext.context;
    if (context == null) return;

    final snapshot = EmojiState(
      emojiCodes: List.from(emojiCodes),
      selectedEmojis: List.from(selectedEmojis),
      emojiCodeOffsets: List.from(emojiCodeOffsets),
      updatedEmojiWidth: List.from(updatedEmojiWidth),
      emojiCodesContainerRotations: List.from(emojiCodesContainerRotations),
      isEmojiLock: List.from(isEmojiLock),
      selectedEmojiCategory: selectedEmojiCategory,
      showEmojiWidget: showEmojiWidget,
      showEmojiContainerFlag: showEmojiContainerFlag,
      selectedEmojiIndex: selectedEmojiIndex,
    );

    context.undoRedoProvider.addAction(
      ActionState(
        type: "Emoji",
        state: snapshot,
        restore: (emojiState) => _restoreEmojiState(emojiState),
      ),
    );
  }

  void _restoreEmojiState(EmojiState state) {
    showBorderContainerFlag('emoji', true, state.selectedEmojiIndex);
    emojiCodes = List.from(state.emojiCodes);
    selectedEmojis = List.from(state.selectedEmojis);
    emojiCodeOffsets = List.from(state.emojiCodeOffsets);
    updatedEmojiWidth = List.from(state.updatedEmojiWidth);
    emojiCodesContainerRotations = List.from(state.emojiCodesContainerRotations);
    isEmojiLock = List.from(state.isEmojiLock);
    showEmojiWidget = state.showEmojiWidget;
    showEmojiContainerFlag = state.showEmojiContainerFlag;
    selectedEmojiCategory = state.selectedEmojiCategory;

    notifyListeners();
  }

  /// ==================== COPY / PASTE ====================
  Future<void> copyEmojiWidget() async{
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = EmojiState(
      emojiCodes: [emojiCodes[selectedEmojiIndex]],
      selectedEmojis: [selectedEmojis[selectedEmojiIndex]],
      emojiCodeOffsets: [emojiCodeOffsets[selectedEmojiIndex]],
      updatedEmojiWidth: [updatedEmojiWidth[selectedEmojiIndex]],
      emojiCodesContainerRotations: [emojiCodesContainerRotations[selectedEmojiIndex]],
      isEmojiLock: [isEmojiLock[selectedEmojiIndex]],
      showEmojiWidget: showEmojiWidget,
      showEmojiContainerFlag: true,
      selectedEmojiCategory: selectedEmojiCategory,
      selectedEmojiIndex: 0,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "emoji", state: snapshot));
  }

  Future<void> pasteEmojiWidget(ClipboardItem clipboard) async{
    commonModel.clearAllBorder();
    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! EmojiState) return;
    final pastedState = clipboard.state as EmojiState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    emojiCodes.addAll(pastedState.emojiCodes);
    selectedEmojis.addAll(pastedState.selectedEmojis.cast<Uint8List>());
    emojiCodeOffsets.addAll(pastedState.emojiCodeOffsets.map((offset) => offset + shift));
    updatedEmojiWidth.addAll(pastedState.updatedEmojiWidth);
    emojiCodesContainerRotations.addAll(pastedState.emojiCodesContainerRotations);
    isEmojiLock.add(false);
    showEmojiWidget = pastedState.showEmojiWidget;
    showEmojiContainerFlag = pastedState.showEmojiContainerFlag;
    emojiBorder = true;
    selectedEmojiIndex = emojiCodes.length - 1;

    saveCurrentEmojiState();
    notifyListeners();
  }

  /// ================== API / Image Handling ==================
  void setEmojiContainer(bool flag) {
    showEmojiContainerFlag = flag;
    notifyListeners();
  }

  Future<void> fetchData() async {
    await fetchEmojiCategories();
    if (emojiCategories.isNotEmpty) {
      selectedCategory = emojiCategories.first.en;
      await fetchEmojiImages(selectedCategory!);
    }
    notifyListeners();
  }

  void getCategories(String categoriesName) async {
    selectedCategory = categoriesName;
    await fetchEmojiImages(selectedCategory!);
    notifyListeners();
  }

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

  /// ================== Widget Handlers ==================
  void setEmojiWidget(bool flag, Uint8List selectImage) {
    saveCurrentEmojiState();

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
    isEmojiLock.add(false);
    selectedEmojiIndex = emojiCodes.length - 1;

    saveCurrentEmojiState();
    notifyListeners();
  }

  void deleteEmojiItems(int iconIndex) {
    commonModel.clearAllBorder();
    if (iconIndex >= 0 && iconIndex < emojiCodes.length) {
      emojiCodes.removeAt(iconIndex);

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

      if (iconIndex < isEmojiLock.length) {
        isEmojiLock.removeAt(iconIndex);
      }

      saveCurrentEmojiState();
      notifyListeners();
    }
  }

  /// ==================== RESIZE HANDLING ====================
  void handleResizeGesture(DragUpdateDetails details, int? iconIndex) {
    double minEmojiWidth = 30.0;
    if (selectedEmojiIndex == iconIndex) {
      final newEmojiSize = updatedEmojiWidth[selectedEmojiIndex] + details.delta.dx;

      updatedEmojiWidth[selectedEmojiIndex] = newEmojiSize >= minEmojiWidth ? newEmojiSize : minEmojiWidth;
      notifyListeners();
    }
  }
}
