import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../utility/internet_manager/network_manager.dart';
import '../../../../data_layer/server/model/authentication/user_model.dart';
import '../../../../data_layer/server/repository/auth/authentication_repository.dart';

class SignUpProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isConnected = true;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  final authRepo = AuthenticationRepository();

  final GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  void setPasswordVisible() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  void setConfirmPasswordVisible() {
    isConfirmPasswordVisible = !isConfirmPasswordVisible;
    notifyListeners();
  }

  Future<void> performSignUp(BuildContext context) async {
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
      if (!signUpFormKey.currentState!.validate()) {
        isLoading = false;
        notifyListeners();
        return;
      }

      UserModel user = UserModel(
          username: userNameController.text,
          email: emailController.text,
          userPassword: confirmPasswordController.text,
          role: "user");

      // account creation
      final response = await authRepo.signUp(user);

      if (response!['status'] == 'success') {
        // login
        final response = await authRepo.signIn(email: emailController.text, password: confirmPasswordController.text);
        if (response?['status'] == 'success') {
          final data = response!['data'];

          // Save data to local storage
          await LocalData.saveLocalData<String>('userName', data?['userName']);
          await LocalData.saveLocalData<String>('userEmail', data?['userEmail']);
          await LocalData.saveLocalData<String>('userID', data?['userId']?.toString() ?? '');
          await LocalData.saveLocalData<String>('photo', data?['photo']?.toString() ?? '');
          await LocalData.saveLocalData<String>('password', user.userPassword);

          // check login
          await LocalData.saveLocalData<bool>('isLogin', true);
          await LocalData.initDataToVariable();

          debugPrint('UserData: ${LocalData.userId}.');

          // loading off
          isLoading = false;
          notifyListeners();

          if (!context.mounted) return;
          //context.chatProvider.updateChatHistory(0);
          context.chatProvider.updateChatHistoryAll();
          context.chatProvider.connectWebSocket();
          DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.accountCreatedSuccessfully);
          Navigator.pushReplacementNamed(context, RouteNames.mainScreen);
        }
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Internal error: ${e.toString()}');
    }
  }

  @override
  void dispose() {
    userNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
