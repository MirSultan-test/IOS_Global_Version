import 'dart:convert';
import 'package:com.grozziie.printer/features/authentication/security/views/security_and_password.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data_layer/server/repository/auth/authentication_repository.dart';
import '../../../route/route_name.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utility/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utility/constants/icon_string.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/features/profile/provider/profile_provider.dart';

import '../../face_attendance_features/provider/time_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          toolbarHeight: 30,
          automaticallyImplyLeading: false,
          title: Center(child: Text(AppLocalizations.of(context)!.profile, style: Theme.of(context).textTheme.titleSmall))),
      body: Padding(
        padding: EdgeInsets.all(DSizes.paddingMd),
        child: SingleChildScrollView(
          child: Consumer<ProfileProvider>(
            builder: (context, profileValue, child) {
              return Column(
                children: [
                  /// image delete upload user data section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // profile image
                      FutureBuilder<String?>(
                        future: LocalData.getLocalData<String>('photo'),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              radius: 56.r,
                              child: CircularProgressIndicator(),
                            );
                          }
                          final userPhoto = snapshot.data;
                          return CircleAvatar(
                            backgroundImage: userPhoto != null && userPhoto.isNotEmpty
                                ? MemoryImage(base64Decode(userPhoto))
                                : const AssetImage('assets/images/profile.png') as ImageProvider,
                            radius: 56.r,
                          );
                        },
                      ),
                      SizedBox(width: 10.w),

                      // profile name
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // user name
                          Text(LocalData.userName, style: Theme.of(context).textTheme.bodyLarge),
                          SizedBox(height: 8.h),

                          Text(LocalData.userEmail, style: Theme.of(context).textTheme.bodyLarge),
                          SizedBox(height: 10.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // edit button
                              InkWell(
                                onTap: () async {
                                  await profileValue.selectImages(context);
                                },
                                child: Container(
                                  height: 26.h,
                                  width: 110.w,
                                  decoration:
                                  BoxDecoration(color: DColors.primary, borderRadius: BorderRadius.circular(3)),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(context)!.editProfile,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelSmall!.copyWith(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),

                              // delete button
                              InkWell(
                                onTap: () async {
                                  await profileValue.deleteUser(context);
                                },
                                child: Container(
                                  height: 26.h,
                                  width: 110.w,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: DColors.primary),
                                      color: DColors.white,
                                      borderRadius: BorderRadius.circular(3)),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(context)!.deleteAccount,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelSmall!.copyWith(color: DColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                  SizedBox(height: DSizes.spaceBtwItems.h),

                  // /// device name show section
                  // ListTile(
                  //     leading: const Icon(Icons.print),
                  //     title: Text(AppLocalizations.of(context)!.myDevice,
                  //         style: Theme.of(context).textTheme.bodyLarge),
                  //     contentPadding: EdgeInsets.all(0),
                  //     trailing: Text(profileValue.printModelName,
                  //         style: Theme.of(context).textTheme.bodyLarge)),
                  // Divider(color: Colors.grey.shade200, thickness: 1),

                  /// language section
                  LocalData.languageCode != 'zh-CN'
                      ? ListTile(
                          contentPadding: EdgeInsets.all(0),
                          leading: SvgPicture.asset(DIcons.switch_country),
                          title: Text(
                            AppLocalizations.of(context)!.switchLanguage,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          trailing: DropdownButton<String>(
                              underline: Container(),
                              value: LocalData.languageCode,
                              alignment: Alignment.bottomRight,
                              onChanged: (newValue) async {
                                profileValue.changeLanguage(context, newValue!);
                                final tProvider = Provider.of<TimeProvider>(context,listen: false);
                                tProvider.setLocale(newValue.split("-").first);
                              },
                              items: ['th-TH', 'fil-PH', 'vi-VN', 'ms-MY', 'id-ID', 'ja-JP', 'pt-BR', 'en-SG', 'en-US']
                                  .map<DropdownMenuItem<String>>((String value) => DropdownMenuItem<String>(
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
                                                              : value == 'ja-JP'
                                                                  ? '日本語'
                                                                  : value == 'pt-BR'
                                                                      ? 'Português'
                                                                      : value == 'en-SG'
                                                                          ? 'en-Singapore'
                                                                          : value == 'en-US'
                                                                              ? 'en-US'
                                                                              : '',
                                          style: Theme.of(context).textTheme.bodyLarge,
                                        ),
                                      ))
                                  .toList()),
                        )
                      : Container(),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  /*/// address section
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: const Icon(Icons.home_work),
                    title: Text(AppLocalizations.of(context)!.myAddress, style: Theme.of(context).textTheme.bodyLarge),
                    onTap: () {
                      Navigator.pushNamed(context, RouteNames.addressScreen);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),*/

                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.mail_verified),
                    title: Text(AppLocalizations.of(context)!.verifiedEmail,
                        style: Theme.of(context).textTheme.bodyLarge),
                    onTap: () async {
                      if(LocalData.emailVerified)
                      {
                        return;
                      }

                      await Navigator.pushNamed(context, RouteNames.securityAndPasswordScreen,);
                      // else
                      //   {
                      //     await Navigator.push(context, MaterialPageRoute(builder: (context)=>SecurityAndPassword()));
                      //   }


                      await refreshProfileDetails();
                    },
                    trailing: Text(LocalData.emailVerified?LocalData.alternateEmail.isEmpty?LocalData.userEmail:LocalData.alternateEmail:"Not Verified", style: TextStyle(color: LocalData.emailVerified?DColors.success:DColors.warning)),
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  // business cooperation section
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.handShake),
                    title: Text(AppLocalizations.of(context)!.businessCooperation,
                        style: Theme.of(context).textTheme.bodyLarge),
                    onTap: () async {
                      await DUrlLauncherHelper.launchWebsite("https://printernoble.com/",
                          mode: LaunchMode.inAppBrowserView);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  // help center section
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.help_center),
                    title: Text(AppLocalizations.of(context)!.helpCenter, style: Theme.of(context).textTheme.bodyLarge),
                    onTap: () async {
                      // await DUrlLauncherHelper.launchWebsite(
                      //     "https://www.wowomart.com/pages/apps-helps",
                      //     mode: LaunchMode.inAppBrowserView);
                      await DUrlLauncherHelper.launchWebsite("https://printernoble.com/appshelp/",
                          mode: LaunchMode.inAppBrowserView);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  // feedback section
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.feedback),
                    title: Text(AppLocalizations.of(context)!.feedback, style: Theme.of(context).textTheme.bodyLarge),
                    onTap: () async {
                      await DUrlLauncherHelper.launchWebsite("https://printernoble.com/investment/",
                          mode: LaunchMode.inAppBrowserView);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  // about us
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.about_us1),
                    title: Text(
                      AppLocalizations.of(context)!.aboutUs,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    onTap: () {
                      Navigator.pushNamed(context, RouteNames.aboutUsScreen);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),

                  // logout screen
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: SvgPicture.asset(DIcons.logout5),
                    title: Text(
                      AppLocalizations.of(context)!.logOut,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    onTap: () {
                      LocalData.destroyer();
                      Navigator.pushReplacementNamed(context, RouteNames.signInScreen);
                    },
                  ),
                  Divider(color: Colors.grey.shade200, thickness: 1),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> refreshProfileDetails() async{
    final authRepo = AuthenticationRepository();

    final response = await authRepo.signIn(email: LocalData.userEmail, password: LocalData.password);

    print("Refresh response : $response");

    if (response?['status'] == 'success') {
      final data = response!['data'];

      // Save data to local storage
      await LocalData.saveLocalData<String>('userName', data?['userName']);
      await LocalData.saveLocalData<String>('userEmail', data?['userEmail']);

      await LocalData.saveLocalData<String>('userID', data?['userId']?.toString() ?? '');
      await LocalData.saveLocalData<String>('photo', data?['photo']?.toString() ?? '');

      await LocalData.saveLocalData<String>('alternateEmail', data?['alternateEmail']??"");
      await LocalData.saveLocalData<bool>('emailVerified', data?['emailVerified']??false);
      LocalData.userEmail = data?['userEmail']??"";
      LocalData.alternateEmail = data?['alternateEmail']??"";
      LocalData.emailVerified = data?['emailVerified']??false;


      print('alternateEmail: ${LocalData.alternateEmail}');
      print('emailVerified: ${LocalData.emailVerified}');
      // check login
      await LocalData.saveLocalData<bool>('isLogin', true);
      await LocalData.initDataToVariable();

      debugPrint('UserData: ${LocalData.userId}.');
    }
    if(mounted)
    {
      setState(() {

      });
    }
  }
}
