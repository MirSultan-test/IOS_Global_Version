import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:flutter/material.dart';
import '../../../common_function/function/image_compress.dart';
import '../../../route/route_name.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../utility/local_storage/local_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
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
        final compressImage = await compressBitmapData(cropImage.image);
        if (compressImage != null) {
          String profileImage = base64Encode(compressImage);
          LocalData.saveLocalData<String>("photo", profileImage);
          if (!context.mounted) return;
          if (profileImage.isNotEmpty) {
            await updateUSerData(context, profileImage);
          }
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

  /*Future<void> clearAllAppData(BuildContext context) async {
    try {
      // Clear Cache
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
        print("✅ Cache cleared.");
      }

      // Clear Shared Preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print("✅ Shared Preferences cleared.");

      // Delete known databases by name
      final dbPath = await getDatabasesPath();
      final dbNames = ['MainContainerDB.db'];
      print("✅Step 1");

      for (var dbName in dbNames) {
        print("✅Step 2");
        final fullPath = p.join(dbPath, dbName);
        print("✅Step 3");
        final dbFile = File(fullPath);
        print("✅Step 4");
        if (await dbFile.exists()) {
          print("✅Step 5");
          await dbFile.delete();
          print("✅ Deleted DB: $dbName");
        }
      }

      await Future.delayed(Duration(seconds: 3));
      print("🎉 All app data cleared!");
      Navigator.pushReplacementNamed(context, RouteNames.splashScreen);
      context.splashProvider.initializeLocalData();
      context.productRepository.initData();
    } catch (e) {
      print("❌ Error clearing data: $e");
    }
  }*/

  /* Future<void> clearAllAppData(BuildContext context) async {
    try {
      // Clear Cache
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
        print("✅ Cache cleared.");
      }

      // Clear Shared Preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print("✅ Shared Preferences cleared.");

      // Dynamically delete all DB files
      final dbPath = await getDatabasesPath();
      final directory = Directory(dbPath);
      final dbFiles = directory.listSync();

      final dbExtensions = ['.db', '-journal', '-shm', '-wal'];
      for (var file in dbFiles) {
        if (file is File && dbExtensions.any((ext) => file.path.contains(ext))) {
          await file.delete();
          print("✅ Deleted DB-related file: ${file.path}");
        }
      }

      await Future.delayed(Duration(seconds: 3));
      print("🎉 All app data cleared!");

      Navigator.pushReplacementNamed(context, RouteNames.splashScreen);
      context.splashProvider.initializeLocalData();
      context.productRepository.initData();
    } catch (e) {
      print("❌ Error clearing data: $e");
    }
  }*/

  /*Future<void> clearAllAppData(BuildContext context) async {
    try {
      // ✅ Clear Cache
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);

      // ✅ Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // ✅ Clear DB
      final dbPath = await getDatabasesPath();
      final dbDir = Directory(dbPath);
      final dbFiles = dbDir.listSync();
      for (final file in dbFiles) {
        if (file is File) await file.delete();
      }

      // ✅ Clear Document Directory
      final appDocDir = await getApplicationDocumentsDirectory();
      if (appDocDir.existsSync()) appDocDir.deleteSync(recursive: true);

      print("🎉 App data partially cleared (safe for Play Store).");


      // Suggest user to fully reset app
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Manual Reset Required"),
          content: Text(
              "To completely reset the app (like new install), please go to:\n\nSettings > Apps > Your App > Storage > Clear Data"),
          actions: [
            TextButton(
              onPressed: () {
                AppSettings.openAppSettings(
                  type: AppSettingsType.settings,
                  asAnotherTask: true,
                );
              },
              child: Text("Open Settings"),
            ),
          ],
        ),
      );



    } catch (e) {
      print("❌ Error while clearing: $e");
    }
  }*/
}
