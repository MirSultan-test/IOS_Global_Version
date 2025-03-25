import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:com.grozziie.printer/profile/provider/user_provider.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:com.grozziie.printer/language_provider/language_provider.dart';
import 'package:com.grozziie.printer/profile/user_address.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../default/toaster.dart';
import '../network/api_integration.dart';
import '../userDataModel/UserData.dart';
import '../utility/constants.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../utility/luncher.dart';
import '../utility/url_lancher.dart';
import 'about_us.dart';

String printModelName = 'none';
class ProfileScreen extends StatefulWidget {
  static const String routeName = '/profilePage';

  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String selectedLanguage = UserData.systemLanguage;
  String selectedCountry = UserData.languageCode;
  bool dropdownDisabled = false;
  File? selectedImageFile;

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          AppLocalizations.of(context)!.profile,
          style: const TextStyle(color: Color(0xFF004368)),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: REdgeInsets.only(left: 10),
          child: Column(
            children: [
              // profile section
              Padding(
                padding: REdgeInsets.symmetric(horizontal: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              backgroundImage: (selectedImageFile != null)
                                  ? FileImage(selectedImageFile!)
                                  : (UserData.photo.isNotEmpty
                                      ? MemoryImage(Uint8List.fromList(base64.decode(UserData.photo)))
                                      : const AssetImage('assets/images/profile.png') as ImageProvider<Object>),
                              radius: 55,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          UserData.userName,
                          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          UserData.userEmail,
                          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w300),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            SizedBox(
                              width: 95.w,
                              height: 25.h,
                              child: ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(primaryBlue),
                                ),
                                onPressed: () async {
                                  await _selectImages();
                                },
                                child: Center(
                                  child: Text(
                                    AppLocalizations.of(context)!.editProfile,
                                    maxLines: 1,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: kWhiteColor, fontFamily: pLight, fontSize: 12.sp),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 5.w),
                            SizedBox(
                              width: 115.w,
                              height: 25.h,
                              child: ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(kWhiteColor),
                                  foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
                                  elevation: MaterialStateProperty.all<double>(0),
                                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.0),
                                      side: const BorderSide(color: primaryBlue, width: 1.0),
                                    ),
                                  ),
                                ),
                                onPressed: () async {
                                  await deleteDialog();
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.deleteAccount,
                                  maxLines: 1,
                                  softWrap: true,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: primaryBlue, fontFamily: pLight, fontSize: 12.sp),
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    )
                  ],
                ),
              ),
              SizedBox(height: 10.h),

              // device section
              ListTile(
                  dense: true,
                  contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 20.0),
                  horizontalTitleGap: 0.0,
                  leading: const Icon(Icons.print),
                  title: Text(AppLocalizations.of(context)!.myDevice, style: txtProfileHeaderStyle),
                  trailing: Text(printModelName)),
              Divider(color: Colors.grey.shade200, thickness: 1),

              // language section
              UserData.languageCode != 'zh-CN'
                  ? ListTile(
                      dense: true,
                      contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                      horizontalTitleGap: 0.0,
                      leading: const Icon(Icons.map),
                      title: Text(
                        AppLocalizations.of(context)!.switchLanguage,
                        style: txtProfileHeaderStyle,
                      ),
                      trailing: IgnorePointer(
                        ignoring: dropdownDisabled, // Set this to true while the function is executing
                        child: DropdownButton<String>(
                          underline: Container(),
                          value: selectedCountry,
                          elevation: 0,
                          alignment: Alignment.centerRight,
                          onChanged: (newValue) async {
                            setState(() {
                              selectedCountry = newValue!;
                              dropdownDisabled = true; // Disable the dropdown while the function is executing
                            });
                            dropdownDisabled ? _showProgressDialog() : null;

                            await context.read<LanguageProvider>().changeCountry(newValue!, context);
                            setState(() {
                              dropdownDisabled = false; // Enable the dropdown after the function is finished
                            });

                            Navigator.of(context).pop();
                          },
                          items: [
                            //'zh-CN',
                            'th-TH',
                            'fil-PH',
                            'vi-VN',
                            'ms-MY',
                            'id-ID',
                            'en-US'
                          ]
                              .map<DropdownMenuItem<String>>(
                                (String value) => DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(
                                    value == 'th-TH'
                                        ? 'ภาษาไทย'
                                        : value == 'fil-PH'
                                            ? 'Tagalog'
                                            : value == 'vi-VN'
                                                ? 'Tiếng Việt'
                                                : value == 'ms-MY'
                                                    ? 'Malay'
                                                    : value == 'id-ID'
                                                        ? 'Indonesian'
                                                        : value == 'en-US'
                                                            ? 'English'
                                                            : '',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    )
                  : Container(),
              Divider(color: Colors.grey.shade200, thickness: 1),

              // address section
              ListTile(
                dense: true,
                contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.home_work),
                title: Text(AppLocalizations.of(context)!.myAddress, style: txtProfileHeaderStyle),
                onTap: () {
                  Navigator.pushNamed(context, UserAddress.routeName);
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),

              // business cooperation section
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.handshake_outlined),
                title: Text(AppLocalizations.of(context)!.businessCooperation, style: txtProfileHeaderStyle),
                onTap: () async{
                  /*Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              DWebViewPage(url: "https://printernoble.com/", appBarName: AppLocalizations.of(context)!.businessCooperation)));*/
                  await DUrlLauncherHelper.launchWebsite("https://printernoble.com/");
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),

              // help center section
              ListTile(
                dense: true,
                contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.help),
                title: Text(AppLocalizations.of(context)!.helpCenter, style: txtProfileHeaderStyle),
                onTap: () async{
                  /*Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              DWebViewPage(url: 'https://www.wowomart.com/pages/apps-helps', appBarName: AppLocalizations.of(context)!.helpCenter)));*/
                  await DUrlLauncherHelper.launchWebsite("https://www.wowomart.com/pages/apps-helps");
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),

              // feedback section
              ListTile(
                dense: true,
                contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.feedback),
                title: Text(AppLocalizations.of(context)!.feedback, style: txtProfileHeaderStyle),
                onTap: () async{
                 /* Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              DWebViewPage(url: "https://printernoble.com/investment/", appBarName: AppLocalizations.of(context)!.feedback)));*/
                  await DUrlLauncherHelper.launchWebsite("https://printernoble.com/investment/");

                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),

              ListTile(
                dense: true,
                contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.warning_rounded),
                title: Text(
                  AppLocalizations.of(context)!.aboutUs,
                  style: txtProfileHeaderStyle,
                ),
                onTap: () {
                  Navigator.pushNamed(context, AboutUs.routeName);
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),

              ListTile(
                dense: true,
                contentPadding: REdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                horizontalTitleGap: 0.0,
                leading: const Icon(Icons.logout_rounded),
                title: Text(
                  AppLocalizations.of(context)!.logOut,
                  style: txtProfileHeaderStyle,
                ),
                onTap: () {
                  UserData.destroyer();
                  Navigator.pushNamed(context, '/');
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),
              SizedBox(height: 80.h)
            ],
          ),
        ),
      ),
    );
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
        await _cropImage(File(pickedImage.path));
      }
    } catch (e) {
      Toaster.error(AppLocalizations.of(context)!.failedToPick);
    }
  }

  Future<void> _cropImage(File imageFile) async {
    File? croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 10,
      maxWidth: 800,
      maxHeight: 800,
      androidUiSettings: AndroidUiSettings(
        toolbarColor: Theme.of(context).primaryColor,
        toolbarTitle: AppLocalizations.of(context)!.cropImage,
        toolbarWidgetColor: Colors.white,
        statusBarColor: Theme.of(context).primaryColor,
        backgroundColor: Theme.of(context).primaryColor,
        hideBottomControls: true,
      ),
      iosUiSettings: IOSUiSettings(
        title: AppLocalizations.of(context)!.cropImage,
      ),
    );

    if (croppedFile != null) {
      // Update the state with the cropped image
      setState(() {
        selectedImageFile = croppedFile;
      });
      await _update(context);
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
      Toaster.error(AppLocalizations.of(context)!.failedToPick);
      return '';
    }
  }

  Uint8List? convertBase64ToUint8List(String base64String) {
    try {
      List<int> decodedBytes = base64Decode(base64String);
      return Uint8List.fromList(decodedBytes);
    } catch (e) {
      return null;
    }
  }

  void _showProgressDialog() {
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
  }

  Future<void> deleteDialog() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsPadding: REdgeInsets.only(bottom: 25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Column(
            children: [
              Icon(
                Icons.warning_rounded,
                size: 60,
                color: const Color(0xff004368).withOpacity(0.8),
              ),
              Text(
                AppLocalizations.of(context)!.areYouSure,
                style: TextStyle(
                  fontFamily: pMedium,
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          content: Text(
            AppLocalizations.of(context)!.dMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: pLight, fontSize: 15.sp),
          ),
          actions: [
            ReusableButton(
                width: 115.w,
                height: 35.h,
                buttonColor: primaryBlue,
                text: AppLocalizations.of(context)!.delete,
                onPressed: () async {
                  await UserProvider().deleteAccount();

                  UserData.destroyer();

                  if (!mounted) return;

                  Navigator.pop(context);

                  Navigator.pushNamed(context, '/');
                }),
            Padding(
              padding: REdgeInsets.only(right: 18),
              child: SizedBox(
                width: 115.w,
                height: 35.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(const Color(0xff004368).withOpacity(0.1)),
                    foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
                    elevation: MaterialStateProperty.all<double>(0),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.cancel,
                    style: TextStyle(color: primaryBlue, fontFamily: pBold, fontSize: 20.sp),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
