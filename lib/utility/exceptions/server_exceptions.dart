
import 'package:http/http.dart' as http;
import '../global_context.dart';
import '../snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ServerExceptionHandler {
  static void handleError(http.Response response) {
    final globalContext = GlobalContext.navigatorKey.currentContext!;

    String message;
    switch (response.statusCode) {
      case 400:
        message = AppLocalizations.of(globalContext)!.status400;
        break;
      case 401:
        message = "${AppLocalizations.of(globalContext)!.status401}.";
        break;
      case 404:
        message = AppLocalizations.of(globalContext)!.status404;
        break;
      case 409:
        message = "${AppLocalizations.of(globalContext)!.status409}.";
        break;
      case 429:
        message = "${AppLocalizations.of(globalContext)!.status429}.";
        break;
      case 500:
        message = "${AppLocalizations.of(globalContext)!.status500}.";
        break;
      default:
        message = "${AppLocalizations.of(globalContext)!.status500}.";
        break;
    }
    DSnackBar.errorSnackBar(title: message);
  }
}
