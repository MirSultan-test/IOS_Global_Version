import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/data_layer/server/repository/payment/payment_service.dart';

class GetPaymentUi {
  Future<void> paymentCropSection(
      {required BuildContext context, required String userEmail, required VoidCallback setAllPageCrop}) async {
    final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'cropPayment/1');

    if (result['allowMarkPdf'] == 1) {
      bool isValid = await PaymentService.instance.isPaymentValid(endPoint: "/cropPaymentInfo/", userEmail: userEmail);

      if (isValid) {
        setAllPageCrop();
      } else {
        var connectivityResult = await Connectivity().checkConnectivity();
        if (connectivityResult == ConnectivityResult.none) {
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseConnectTheInternet);
        } else {
          await PaymentService.instance
              .showPaymentDialog(context: context, pdfAmount: result['pdfAmount']!, userEmail: userEmail);
        }
      }
    } else {
      setAllPageCrop();
    }
  }
}
