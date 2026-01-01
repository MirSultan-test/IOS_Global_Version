import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';
import '../../../../../common_function/style/crop_image_screen/image_crop.dart';

class LocalBackgroundProvider extends ChangeNotifier {
  File? imageFile;
  ImagePicker imagePicker = ImagePicker();

  void setLocalBackgroundImageContainerFlag(bool flag) {
    showLocalBackgroundImageContainerFlag = flag;
    notifyListeners();
  }

  void deletedLocalBackgroundImageContainerFlag(bool flag) {
    showLocalBackgroundImageWidget = flag;
    localBackgroundImage = null;
    notifyListeners();
  }

  Future<void> selectImageFormGallery(BuildContext context) async {
    try {
      final pickedFiles = await imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 50,
        source: ImageSource.gallery,
      );

      if (pickedFiles != null) {
        final cropImage = await openCropScreen(context: context, filePath: pickedFiles.path);
        if (cropImage != null) {
          showLocalBackgroundImageWidget = true;
          isLocalBackgroundImageTiger = true;
          localBackgroundImage = cropImage.image;
          notifyListeners();
        } else {
          debugPrint("Cropped image is null");
        }
      }
    } catch (e) {
      debugPrint('Error selecting image: $e');
    }
  }
}
