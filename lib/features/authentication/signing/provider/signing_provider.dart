import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/internet_manager/network_manager.dart';
import '../../../../data_layer/server/repository/auth/authentication_repository.dart';

/*class SignInProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isConnected = true;
  bool isPasswordVisible = false;

  final authRepo = AuthenticationRepository();
  final signInFormKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void setPasswordVisible() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  /// Customer login
  Future<void> customerLogin(BuildContext context) async {
    try {
      // loading start
      isLoading = true;
      notifyListeners();

      // check internet connection
      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        if (!context.mounted) return;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
        isLoading = false;
        notifyListeners();
        return;
      }

      // check validation
      if (!signInFormKey.currentState!.validate()) {
        isLoading = false;
        notifyListeners();
        return;
      }

      // login
      final response = await authRepo.signIn(email: emailController.text, password: passwordController.text);
      isLoading = false;
      notifyListeners();

      if (response?['status'] == 'success') {
        final data = response!['data'];

        // Save data to local storage
        await LocalData.saveLocalData<String>('userName', data?['userName']);
        await LocalData.saveLocalData<String>('userEmail', data?['userEmail']);
        await LocalData.saveLocalData<String>('userID', data?['userId']?.toString() ?? '');
        await LocalData.saveLocalData<String>('photo', data?['photo']?.toString() ?? '');
        await LocalData.saveLocalData<String>('password', passwordController.text);

        // check login
        await LocalData.saveLocalData<bool>('isLogin', true);
        await LocalData.initDataToVariable();

        debugPrint('UserData: ${LocalData.userId}.');
        if (!context.mounted) return;
        //context.chatProvider.updateChatHistory(0);
        context.chatProvider.updateChatHistoryAll();
        context.chatProvider.connectWebSocket();
        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.loginSuccessfully);
        Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Internal error: ${e.toString()}');
    }
  }

  /// Admin login
  Future<void> adminLogin(BuildContext context) async {
    try {
      // loading start
      isLoading = true;
      notifyListeners();

      // check internet connection
      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        if (!context.mounted) return;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
        isLoading = false;
        notifyListeners();
        return;
      }

      // check validation
      if (!signInFormKey.currentState!.validate()) {
        isLoading = false;
        notifyListeners();
        return;
      }

      if (!context.mounted) return;
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.adminLoginSuccessfully);
      isLoading = false;
      isAdmin = true;
      notifyListeners();
      Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Internal error: ${e.toString()}');
    }
  }

  void performSignIn(BuildContext context) async {
    if (!Auth.checkAdmin(emailController.text, passwordController.text)) {
      await customerLogin(context);
    } else {
      await adminLogin(context);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

// Admin login
bool isAdmin = false;

class Auth {
  static const String adminEmail = 'admin@gmail.com';
  static const String adminPassword = 'THTAdmin1@';

  static bool checkAdmin(String email, String password) {
    return email == adminEmail && password == adminPassword;
  }
}*/

bool isAdmin = false;

class SignInProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isConnected = true;
  bool isPasswordVisible = false;

  final authRepo = AuthenticationRepository();
  final signInFormKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void setPasswordVisible() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  /// Customer login
  Future<void> customerLogin(BuildContext context) async {
    try {
      // loading start
      isLoading = true;
      notifyListeners();

      // check internet connection
      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        if (!context.mounted) return;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
        isLoading = false;
        notifyListeners();
        return;
      }

      // check validation
      if (!signInFormKey.currentState!.validate()) {
        isLoading = false;
        notifyListeners();
        return;
      }

      // login
      final response = await authRepo.signIn(email: emailController.text, password: passwordController.text);
      isLoading = false;
      notifyListeners();

      if (response?['status'] == 'success') {
        final data = response!['data'];

        // Save data to local storage
        await LocalData.saveLocalData<String>('userName', data?['userName']);
        await LocalData.saveLocalData<String>('userEmail', data?['userEmail']);

        await LocalData.saveLocalData<String>('userID', data?['userId']?.toString() ?? '');
        await LocalData.saveLocalData<String>('photo', data?['photo']?.toString() ?? '');
        await LocalData.saveLocalData<String>('password', passwordController.text);

        // check login
        await LocalData.saveLocalData<bool>('isLogin', true);
        await LocalData.initDataToVariable();

        debugPrint('UserData: ${LocalData.userId}.');
        if (!context.mounted) return;
        context.productRepository.geDiscountOffer();
        //context.chatProvider.updateChatHistory(0);
        //context.chatProvider.updateChatHistoryAll();
        //context.chatProvider.connectWebSocket();
        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.loginSuccessfully);
        Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Internal error: ${e.toString()}');
    }
  }

  /// Admin login
  Future<void> adminLogin(BuildContext context) async {
    try {
      // loading start
      isLoading = true;
      notifyListeners();

      // check internet connection
      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        if (!context.mounted) return;
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
        isLoading = false;
        notifyListeners();
        return;
      }

      // check validation
      if (!signInFormKey.currentState!.validate()) {
        isLoading = false;
        notifyListeners();
        return;
      }

      final response = await authRepo.signIn(email: emailController.text, password: passwordController.text);

      if (response?['status'] == 'success') {
        if (!context.mounted) return;
        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.adminLoginSuccessfully);
        Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
      } else {
        isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Internal error: ${e.toString()}');
    }
  }

  void performSignIn(BuildContext context) async {
    bool isAdminUser = await checkAdmin(emailController.text, passwordController.text);

    if (!isAdminUser) {
      await customerLogin(context);
    } else {
      await adminLogin(context);
    }
  }

  Future<bool> checkAdmin(String email, String password) async {
    const String adminEmail = 'admintht@gmail.com';

    if (email == adminEmail) {
      isAdmin = true;
      return true;
    } else {
      isAdmin = false;
      return false;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
