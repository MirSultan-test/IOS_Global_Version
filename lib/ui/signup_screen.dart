import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../default/toaster.dart';
import '../network/api_integration.dart';
import '../userDataModel/UserData.dart';
import '../userDataModel/user_model.dart';
import '../utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'signin_screen.dart';

class SignUpScreen extends StatefulWidget {
  static const routeName = '/signUpScreen';

  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool isConnected = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _userName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  Future<void> performSignUp() async {
    try {
      _isLoading = true;
      setState(() {});

      UserModel user = UserModel(
          username: _userName.text, email: _email.text, userPassword: _confirmPassword.text, role: "user");

      // Register in app database
      await SignInUP().signUp(user, context);

      // Save user data locally
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('userName', _userName.text);
      prefs.setString('userEmail', _email.text);
      prefs.setString('password', _confirmPassword.text);
      await UserData.init();

      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 100.h),
                  Text(
                    AppLocalizations.of(context)!.createNewAccount,
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontFamily: pSemiBold,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xff7B7B7B),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // username field
                  InputEditText(
                    controller: _userName,
                    hintText: AppLocalizations.of(context)!.userName,
                    textInputType: TextInputType.text,
                    validator: validateUserName,
                  ),
                  SizedBox(height: 17.h),

                  // email field
                  InputEditText(
                    controller: _email,
                    hintText: AppLocalizations.of(context)!.email,
                    textInputType: TextInputType.emailAddress,
                    validator: validateEmail,
                  ),
                  SizedBox(height: 17.h),

                  // password field
                  InputEditText(
                    controller: _password,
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
                        width: 24,
                        height: 24,
                      ),
                    ),
                    textInputType: TextInputType.text,
                    isPass: !_isPasswordVisible,
                    validator: validatePassword,
                  ),
                  SizedBox(height: 17.h),

                  // confirm password field
                  InputEditText(
                    controller: _confirmPassword,
                    hintText: AppLocalizations.of(context)!.confirmPassword,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                      icon: Image.asset(
                        _isConfirmPasswordVisible
                            ? 'assets/icons/password_visible_icon.png'
                            : 'assets/icons/pass_icon.png',
                        color: Colors.black,
                        width: 24,
                        height: 24,
                      ),
                    ),
                    textInputType: TextInputType.text,
                    isPass: !_isConfirmPasswordVisible,
                    validator: validateConfirmPassword,
                  ),
                  SizedBox(height: 40.h),

                  _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.red,
                    ),
                  )
                      : ReusableButton(
                    text: AppLocalizations.of(context)!.createAccount,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await _checkConnectivity();
                        if (isConnected) {
                          await performSignUp();
                        } else {
                          Toaster.error(AppLocalizations.of(context)!.noInternet);
                        }
                      }
                    },
                    height: 45.h,
                    width: 260.w,
                    buttonColor: primaryBlue,
                  ),
                  SizedBox(height: 18.h),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${AppLocalizations.of(context)!.alreadyHaveAccount}? ',
                          style: TextStyle(
                            fontFamily: pLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                            color: Colors.black.withOpacity(0.4),
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context)!.logIn,
                          style: TextStyle(
                            fontFamily: pSemiBold,
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                            color: const Color(0xff004368),
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SignInScreen(),
                                  ));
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
      ),
    );
  }

  String? validateUserName(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.userNameInput;
    }
    if (value.length < 3) {
      return AppLocalizations.of(context)!.userNameRequire;
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.enterEmail;
    }
    String pattern = r'^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$';
    RegExp regex = RegExp(pattern);
    if (!regex.hasMatch(value)) {
      return AppLocalizations.of(context)!.enterValidEmail;
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.enterPassword;
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.enterValidPassword;
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.confirmPassword;
    }
    if (value != _password.text) {
      return AppLocalizations.of(context)!.passwordNotMatch;
    }
    return null;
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
    _userName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
  }
}