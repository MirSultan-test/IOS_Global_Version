import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/internet_manager/network_manager.dart';
import '../../../../data_layer/server/repository/auth/authentication_repository.dart';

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
      final thermalList = await LocalData.getLocalData<String>("thermalList");
      final dotList = await LocalData.getLocalData<String>("dotList");
      if (thermalList == null) {
        printModels = await fetchModelInfo();
      }
      if (dotList == null) {
        dotPrintModels = await getDotHeightModel();
      }
      isLoading = false;
      notifyListeners();
      print("login response : $response");

      if (response?['status'] == 'success') {
        final data = response!['data'];

        // Save data to local storage
        await LocalData.saveLocalData<String>('userName', data?['userName']);
        await LocalData.saveLocalData<String>('userEmail', data?['userEmail']);

        await LocalData.saveLocalData<String>('userID', data?['userId']?.toString() ?? '');
        await LocalData.saveLocalData<String>('photo', data?['photo']?.toString() ?? '');
        await LocalData.saveLocalData<String>('password', passwordController.text);

        await LocalData.saveLocalData<String>('alternateEmail', data?['alternateEmail']??"");
        await LocalData.saveLocalData<bool>('emailVerified', data?['emailVerified']??false);
        LocalData.alternateEmail = data?['alternateEmail']??"";
        LocalData.userEmail = data?['userEmail']??"";
        LocalData.emailVerified = data?['emailVerified']??false;


        print('alternateEmail: ${LocalData.alternateEmail}');
        print('emailVerified: ${LocalData.emailVerified}');
        // check login
        await LocalData.saveLocalData<bool>('isLogin', true);
        await LocalData.initDataToVariable();

        if (!context.mounted) return;
        context.productRepository.geDiscountOffer();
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
