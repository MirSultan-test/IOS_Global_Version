import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:com.grozziie.printer/profile/provider/user_provider.dart';
import 'package:com.grozziie.printer/ui/signup_screen.dart';
import 'package:com.grozziie.printer/network/api_integration.dart';
import 'package:provider/provider.dart';
import '../default/toaster.dart';
import '../profile/model/address_model.dart';
import '../userDataModel/UserData.dart';
import '../utility/app_style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

bool isAdmin = false;

class SignInScreen extends StatefulWidget {
  static const routeName = '/signInScreen';

  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool isConnected = true;

  final TextEditingController email = TextEditingController();

  final TextEditingController password = TextEditingController();

  Future<void> handleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    isAdmin = Auth.checkAdmin(email.text, password.text);

    if (Auth.checkAdmin(email.text, password.text)) {
      Toaster.success(AppLocalizations.of(context)!.adminLoginSuccessfully);
      Navigator.pushNamed(context, BottomNavBar.routeName);
    } else {
      try {
        final response = await SignInUP().signIn(email.text, password.text, context);

        final prefs = await SharedPreferences.getInstance();
        prefs.setString('userName', response['userName']);
        prefs.setString('userEmail', response['userEmail']);
        prefs.setString('photo', response['photo'] ?? '');
        prefs.setInt('AngenlKeyUserID', response['userId'] ?? 0);
        prefs.setBool('isLogin', true);
        prefs.setString('password', password.text);

        context.read<UserProvider>().addresses.clear();
        for (var item in response['addresses']) {
          context.read<UserProvider>().addresses.add(AddressModel.fromJson(item));
        }
        await UserData.init();
        //Toaster.success(AppLocalizations.of(context)!.loginSuccessfully);
        Navigator.pushNamed(context, BottomNavBar.routeName);
      } catch (e) {
        _isLoading = false;
        setState(() {});
      } finally {
        _isLoading = false;
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(loginBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: screenHeight * 0.2),
                SizedBox(width: 100.w, height: 50, child: Image.asset(loginAppIcon)),
                SizedBox(height: screenHeight * 0.05),
                Text(
                  AppLocalizations.of(context)!.logIn,
                  style: TextStyle(
                    fontSize: 30.sp,
                    fontFamily: pSemiBold,
                    fontWeight: FontWeight.w600,
                    color: primaryBlue,
                  ),
                ),
                SizedBox(height: 20.h),
                InputEditText(
                  controller: email,
                  hintText: AppLocalizations.of(context)!.email,
                  textInputType: TextInputType.emailAddress,
                ),
                SizedBox(height: 17.h),
                InputEditText(
                    controller: password,
                    hintText: AppLocalizations.of(context)!.password,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      icon: Image.asset(
                        _isPasswordVisible
                            ? 'assets/icons/password_visible_icon.png'
                            : 'assets/icons/pass_icon.png',
                        color: Colors.black,
                        width: 50,
                      ),
                    ),
                    textInputType: TextInputType.text,
                    isPass: !_isPasswordVisible),
                SizedBox(height: 10.h),
                InkWell(
                  onTap: () {
                    Toaster.basic(AppLocalizations.of(context)!.fMessage);
                  },
                  child: Padding(
                    padding: REdgeInsets.only(right: 20.w),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        AppLocalizations.of(context)!.forgetPassword,
                        style: TextStyle(
                          fontFamily: pMedium,
                          fontWeight: FontWeight.w500,
                          fontSize: 14.sp,
                          color: kTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 17.h),
                ReusableButton(
                  height: 50.h,
                  width: 163.w,
                  buttonColor: primaryBlue,
                  text: AppLocalizations.of(context)!.logIn,
                  isLoading: _isLoading,
                  onPressed: () async {
                    if (email.text.isEmpty || password.text.isEmpty) {
                      Toaster.error(AppLocalizations.of(context)!.enterEmailAndPassword);
                      return;
                    }
                    await _checkConnectivity();
                    if (isConnected) {
                      await handleSignIn();
                    } else {
                      Toaster.error(AppLocalizations.of(context)!.noInternet);
                    }
                  },
                ),
                SizedBox(height: screenHeight * 0.12),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "${AppLocalizations.of(context)!.doNotHaveAccount}? ",
                        style: TextStyle(
                          fontFamily: pLight,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: Colors.black.withOpacity(0.4),
                        ),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context)!.createAccount,
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                          color: primaryBlue,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.pushNamed(context, SignUpScreen.routeName);
                          },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _checkConnectivity() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        isConnected = false;
      });
    } else {
      setState(() {
        isConnected = true;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    email.dispose();
    password.dispose();
  }
}

class Auth {
  static const String adminEmail = 'admin';
  static const String adminPassword = 'admin';

  static bool checkAdmin(String email, String password) {
    return email == adminEmail && password == adminPassword;
  }
}