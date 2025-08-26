import 'package:http/http.dart' as http;
import '../snackbar_toast/snack_bar.dart';

class ServerExceptionHandler {
  static void handleError(http.Response response) {
    String message;
    switch (response.statusCode) {
      case 400:
        message = "Invalid input data. must need 8 digits";
        break;
      case 401:
        message = "The password is not correct. Please try again.";
        break;
      case 404:
        message = "Invalid email address";
        break;
      case 409:
        message = "Email already exists.";
        break;
      case 429:
        message = "Too many requests. Please wait.";
        break;
      case 500:
        message = "Something went wrong. Please try again later.";
        break;
      default:
        message = "Something went wrong. Please try again later.";
        break;
    }
    DSnackBar.errorSnackBar(title: message);
  }
}
