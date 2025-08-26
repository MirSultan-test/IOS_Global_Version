import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../network/api_integration.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';

class EditProfileScreen extends StatefulWidget {
  static const String routeName = '/editProfileScreen';
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  File? selectedImageFile;

  @override
  void initState() {
    nameController.text = LocalData.userName;
    emailController.text = LocalData.userEmail;
    super.initState();
  }

  Future<void> _update(BuildContext context) async {
    var data = {
      'userId': LocalData.userId,
      'photo': imageToBase64(selectedImageFile),
    };

    var res = await ChatApiIntegration.updateUser(data);
    var body = json.decode(res.body);

    if (res.statusCode == 200) {
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('photo', body['photo']);

        LocalData.photo = body['photo'];

        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.photoUpdateSuccessful);
      } catch (e) {
        print(e.toString());
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.photoUpdateFailed);
      }
    }
  }

  Future<void> _selectImages() async {
    final imagePicker = ImagePicker();
    try {
      final pickedImage = await imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 10,
        source: ImageSource.gallery,
      );

      if (pickedImage != null) {
        setState(() {
          selectedImageFile = File(pickedImage.path);
        });
      }
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
    }
  }

  String imageToBase64(File? imageFile) {
    if (imageFile == null) {
      return '';
    }

    try {
      List<int> imageBytes = imageFile.readAsBytesSync();
      String base64String = base64Encode(imageBytes);
      return base64String;
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.errorUpdatingData);
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.editProfile),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      backgroundImage: (selectedImageFile != null)
                          ? FileImage(selectedImageFile!)
                          : (LocalData.photo.isNotEmpty
                              ? MemoryImage(Uint8List.fromList(base64.decode(LocalData.photo)))
                              : const AssetImage('assets/images/profile.png') as ImageProvider<Object>),
                      radius: 55,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          _selectImages();
                        },
                        child: Container(
                          padding: REdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    _update(context);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.update,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
