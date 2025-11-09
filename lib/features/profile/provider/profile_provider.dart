import 'dart:convert';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../route/route_name.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utility/local_storage/local_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../common_function/style/crop_image_screen/image_crop.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/common_function/style/dialog/dialog.dart';
import 'package:com.grozziie.printer/utility/https_services/http_services.dart';
import '../../../data_layer/server/repository/auth/authentication_repository.dart';

class ProfileProvider extends ChangeNotifier {
  String? profileImage;
  String printModelName = 'none';
  String selectedCountry = LocalData.languageCode;
  final authRepo = AuthenticationRepository();

  Future<void> getData() async {
    final localName = await LocalData.getLocalData<String>('nativePrinterName');
    if (localName != null) await getDeviceModel(localName);
  }

  Future<void> selectImages(BuildContext context) async {
    final imagePicker = ImagePicker();

    final pickedImage = await imagePicker.pickImage(
      maxHeight: 800,
      maxWidth: 800,
      imageQuality: 10,
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      if (!context.mounted) return;
      final cropImage = await openCropScreen(context: context, filePath: pickedImage.path);
      if (cropImage != null) {
        String profileImage = base64Encode(cropImage.image);
        LocalData.saveLocalData<String>("photo", profileImage);
        if (!context.mounted) return;
        if (profileImage.isNotEmpty) {
          await updateUSerData(context, profileImage);
        }
      } else {
        debugPrint("Cropped image is null");
      }
    }
    notifyListeners();
  }

  Future<void> updateUSerData(BuildContext context, String profileImage) async {
    try {
      authRepo.updateUserData(context: context, imageData: profileImage);
    } catch (error) {
      debugPrint('Failed to updated data: ${error.toString()}');
    }
  }

  Future<void> changeLanguage(BuildContext context, String newValue) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: 16.h),
              Text('${AppLocalizations.of(context)!.loading}...'),
            ],
          ),
        );
      },
    );
    selectedCountry = newValue;
    await context.languageProvider.changeCountry(newValue, context);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    notifyListeners();
  }

  // getDevice model name
  Future<void> getDeviceModel(String nativeData) async {
    try {
      // Call the API to fetch data
      final response = await DHttpServices.get(endpoint: 'allModelInfo');

      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);

        // Find the first object where sliderImageMark matches nativePrinterName
        Map<String, dynamic>? matchedModel = jsonResponse.firstWhere(
          (model) => model['sliderImageMark'] == nativeData,
          orElse: () => null,
        );
        printModelName = matchedModel?['modelNo'] ?? "none";

        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load model info from API: $e');
    }
  }

  Future<void> deleteUser(BuildContext context) async {
    PrimaryDialog.warningDialog(
        context: context,
        tittle: AppLocalizations.of(context)!.deleteAccount,
        message: AppLocalizations.of(context)!.deleteMessage,
        buttonTittle: AppLocalizations.of(context)!.delete,
        onPressedDiscard: () async {
          final response = await authRepo.deleteUser();
          if (response?.statusCode == 200) {
            await LocalData.destroyer();
            if (!context.mounted) return;
            DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.deleteAccount);
            Navigator.pushReplacementNamed(context, RouteNames.signInScreen);
          }
        });
  }
}
