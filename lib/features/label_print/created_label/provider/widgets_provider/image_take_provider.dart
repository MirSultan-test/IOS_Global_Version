import 'dart:io';
import 'dart:typed_data';
import '../common_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../utility/global_context.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../../common_function/style/crop_image_screen/image_crop.dart';
import '../../../../../data_layer/local/model/redo_undo_model/image_state.dart';
import '../../../../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../../../../common_function/function/clipboard_service/clipboard_service.dart';

class ImageTakeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();
  List<String> imagePaths = [];
  File? imageFile;
  ImagePicker imagePicker = ImagePicker();
  double imageContainerHeight = 100.0;
  double minImageContainerHeight = 50.0;
  int _pasteCount = 0;

  /// ==================== UNDO / REDO ====================
  void saveCurrentImageState() {
    final context = GlobalContext.context;
    if (context == null) return;

    final snapshot = ImageState(
      imageCodes: List.from(imageCodes),
      imageOffsets: List.from(imageOffsets),
      updateImageSize: List.from(updateImageSize),
      imageCodesContainerRotations: List.from(imageCodesContainerRotations),
      isImageLock: List.from(isImageLock),
      showImageWidget: showImageWidget,
      showImageContainerFlag: showImageContainerFlag,
      selectedImageIndex: selectedImageIndex,
    );

    context.undoRedoProvider.addAction(
      ActionState(
        type: "Image",
        state: snapshot,
        restore: (imageState) => _restoreImageState(imageState),
      ),
    );
  }

  void _restoreImageState(ImageState state) {
    showBorderContainerFlag('image', state.showImageContainerFlag, state.selectedImageIndex);

    imageCodes = List.from(state.imageCodes);
    imageOffsets = List.from(state.imageOffsets);
    updateImageSize = List.from(state.updateImageSize);
    imageCodesContainerRotations = List.from(state.imageCodesContainerRotations);
    isImageLock = List.from(state.isImageLock);
    showImageWidget = state.showImageWidget;
    showImageContainerFlag = state.showImageContainerFlag;
    notifyListeners();
  }

  /// ==================== COPY / PASTE ====================
  Future<void> copyImageWidget() async {
    final context = GlobalContext.context;
    if (context == null) return;
    _pasteCount = 0;

    final snapshot = ImageState(
      imageCodes: [imageCodes[selectedImageIndex]],
      imageOffsets: [imageOffsets[selectedImageIndex]],
      updateImageSize: [updateImageSize[selectedImageIndex]],
      imageCodesContainerRotations: [imageCodesContainerRotations[selectedImageIndex]],
      isImageLock: [isImageLock[selectedImageIndex]],
      showImageWidget: true,
      showImageContainerFlag: true,
      selectedImageIndex: 0,
    );

    context.copyPasteProvider.copy(ClipboardItem(type: "image", state: snapshot));
  }

  Future<void> pasteImageWidget(ClipboardItem clipboard) async {
    commonModel.clearAllBorder();
    final context = GlobalContext.context;
    if (context == null) return;

    if (clipboard.state is! ImageState) return;
    final pastedState = clipboard.state as ImageState;

    _pasteCount++;
    Offset shift = Offset(10.0 * _pasteCount, 50.0 * _pasteCount);

    imageCodes.addAll(pastedState.imageCodes);
    imageOffsets.addAll(pastedState.imageOffsets.map((offset) => offset + shift).toList());
    updateImageSize.addAll(pastedState.updateImageSize);
    imageCodesContainerRotations.addAll(pastedState.imageCodesContainerRotations);
    isImageLock.add(false);

    showImageWidget = pastedState.showImageWidget;
    showImageContainerFlag = pastedState.showImageContainerFlag;
    imageBorder = true;
    selectedImageIndex = imageCodes.length - 1;

    saveCurrentImageState();
    notifyListeners();
  }

  /// ==================== CORE ACTIONS ====================
  void setShowImageWidget(bool flag) {
    showImageContainerFlag = flag;
    notifyListeners();
  }

  Future<void> selectImageFormGallery(BuildContext context) async {
    try {
      final pickedFiles = await imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 20,
        source: ImageSource.gallery,
      );

      if (pickedFiles != null) {
        if (!context.mounted) return;
        final cropImage = await openCropScreen(context: context, filePath: pickedFiles.path);
        if (cropImage != null) {
          saveCurrentImageState();
          generateImageCode(cropImage.image);
        } else {
          debugPrint("Cropped image is null");
        }
      }
    } catch (e) {
      debugPrint('Error selecting image: $e');
    }
  }

  Future<void> selectImageFormCamera(BuildContext context) async {
    try {
      final pickedFiles = await imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 20,
        source: ImageSource.camera,
      );

      if (pickedFiles != null) {
        if (!context.mounted) return;
        final cropImage = await openCropScreen(context: context, filePath: pickedFiles.path);
        if (cropImage != null) {
          saveCurrentImageState();
          generateImageCode(cropImage.image);
        } else {
          debugPrint("Cropped image is null");
        }
      }
    } catch (e) {
      debugPrint('Error selecting image: $e');
    }
  }

  void generateImageCode(Uint8List cropImage) {
    showImageWidget = true;
    commonModel.generateBorderOff('image', true);
    imageCodes.add(cropImage);
    imageOffsets.add(Offset(0, (imageCodes.length * 5).toDouble()));
    imageCodesContainerRotations.add(0);
    updateImageSize.add(100);
    isImageLock.add(false);
    selectedImageIndex = imageCodes.length - 1;

    saveCurrentImageState();
    notifyListeners();
  }

  void deleteImageCode(int imageIndex) {
    commonModel.clearAllBorder();

    if (imageIndex >= 0 && imageIndex < imageCodes.length) {
      imageCodes.removeAt(imageIndex);

      if (imageIndex < imageOffsets.length) {
        imageOffsets.removeAt(imageIndex);
      }

      if (imageIndex < imageCodesContainerRotations.length) {
        imageCodesContainerRotations.removeAt(imageIndex);
      }

      if (imageIndex < updateImageSize.length) {
        updateImageSize.removeAt(imageIndex);
      }

      if (imageIndex < isImageLock.length) {
        isImageLock.removeAt(imageIndex);
      }
    }

    saveCurrentImageState();
    notifyListeners();
  }

  /// ==================== RESIZE HANDLING ====================
  void handleResizeGesture(DragUpdateDetails details, int? imageIndex) {
    if (selectedImageIndex == imageIndex) {
      final newImageSize = updateImageSize[selectedImageIndex] + details.delta.dx;

      updateImageSize[selectedImageIndex] =
          newImageSize >= minImageContainerHeight ? newImageSize : minImageContainerHeight;
    }
    notifyListeners();
  }
}
