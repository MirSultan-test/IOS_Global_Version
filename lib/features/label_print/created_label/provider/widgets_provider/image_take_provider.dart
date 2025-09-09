import 'dart:io';
import 'dart:typed_data';
import '../common_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../utility/constants/global_variable.dart';
import '../../../../../common_function/style/crop_image_screen/image_crop.dart';

class ImageTakeProvider extends ChangeNotifier {
  CommonFunctionProvider commonModel = CommonFunctionProvider();
  List<String> imagePaths = [];
  File? imageFile;
  ImagePicker imagePicker = ImagePicker();
  double imageContainerHeight = 100.0;
  double minImageContainerHeight = 50.0;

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
        final cropImage = await openCropScreen(context: context, filePath: pickedFiles.path);
        if (cropImage != null) {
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
        final cropImage = await openCropScreen(context: context, filePath: pickedFiles.path);
        if (cropImage != null) {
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
    selectedImageIndex = imageCodes.length - 1;
    notifyListeners();
  }

  void deleteImageCode(int imageIndex) {
    commonModel.clearAllContainerBorder();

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
    }
    notifyListeners();
  }

  void handleResizeGesture(DragUpdateDetails details, int? imageIndex) {
    if (selectedImageIndex == imageIndex) {
      final newImageSize = updateImageSize[selectedImageIndex] + details.delta.dx;

      updateImageSize[selectedImageIndex] = newImageSize >= minImageContainerHeight ? newImageSize : minImageContainerHeight;
    }
    notifyListeners();
  }
}
