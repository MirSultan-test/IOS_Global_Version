import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../network/api_integration.dart';
import '../userDataModel/UserData.dart';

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
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();

  File? selectedImageFile;

  @override
  void initState() {
    nameController.text = UserData.userName;
    emailController.text = UserData.userEmail;

    super.initState();
  }

  Future<void> _update(BuildContext context) async {
    var data = {
      'userId': UserData.userId,
      'photo': imageToBase64(selectedImageFile),
    };

    var res = await ChatApiIntegration.updateUser(data);
    var body = json.decode(res.body);

    if (res.statusCode == 200) {
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('photo', body['photo']);

        UserData.photo = body['photo'];

        Toaster.success(AppLocalizations.of(context)!.photoUpdateSuccessful);
      } catch (e) {
        print(e.toString());
        Toaster.error(AppLocalizations.of(context)!.photoUpdateFailed);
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
      Toaster.error('${AppLocalizations.of(context)!.failedToPick}');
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
      // Handle any errors that may occur during file reading or encoding
      Toaster.error(AppLocalizations.of(context)!.errorUpdatingData);
      return '';
    }
  }

  Uint8List? convertBase64ToUint8List(String base64String) {
    try {
      List<int> decodedBytes = base64Decode(base64String);
      return Uint8List.fromList(decodedBytes);
    } catch (e) {
      // Handle the exception, e.g., log an error message
      Toaster.error(AppLocalizations.of(context)!.errorUpdatingData);
      return null; // Return null or handle the error as needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.editProfile, context),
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
                          : (UserData.photo.isNotEmpty
                              ? MemoryImage(Uint8List.fromList(
                                  base64.decode(UserData.photo)))
                              : const AssetImage('assets/images/profile.png')
                                  as ImageProvider<Object>),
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
                            color: Colors
                                .blue, // You can change the color as per your preference
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors
                                .white, // You can change the icon color as per your preference
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Padding(
              //   padding: REdgeInsets.all(2.0),
              //   child: Text(
              //     'Full Name',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: nameController,
              //     decoration: const InputDecoration(
              //       hintText: 'Please input your order number',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: Text(
              //     'E-mail ',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: emailController,
              //     decoration: const InputDecoration(
              //       hintText: 'Please enter your email',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: REdgeInsets.all(2.0),
              //   child: Text(
              //     'Old Password',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: REdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: oldPasswordController,
              //     decoration: const InputDecoration(
              //       hintText: 'Input your current password',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: Text(
              //     'New Password',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: newPasswordController,
              //     decoration: const InputDecoration(
              //       hintText: 'Please enter new password',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: REdgeInsets.all(2.0),
              //   child: Text(
              //     'Confirm Password',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: REdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: confirmPasswordController,
              //     decoration: const InputDecoration(
              //       hintText: 'confirm your password',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: Text(
              //     'Your Address',
              //     style: txtHeadlineStyle,
              //   ),
              // ),
              // Padding(
              //   padding: const EdgeInsets.all(2.0),
              //   child: TextField(
              //     controller: addressController,
              //     decoration: const InputDecoration(
              //       hintText: 'Your address here',
              //       border: OutlineInputBorder(),
              //     ),
              //   ),
              // ),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    _update(context);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child:Text(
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
