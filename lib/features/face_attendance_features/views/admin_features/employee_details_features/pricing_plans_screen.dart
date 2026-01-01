import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/security_and_password.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/paymentLocalDB.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paymentModel.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payment_info.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../data_layer/server/repository/auth/authentication_repository.dart';
import '../../../../../data_layer/server/repository/payment/payment_service.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../widgets/upgraded_option_card.dart';

class PricingPlansScreen extends StatefulWidget {
  final List<PaymentModel> options;

  const PricingPlansScreen({Key? key, required this.options}) : super(key: key);

  @override
  State<PricingPlansScreen> createState() => _PricingPlansScreenState();
}

class _PricingPlansScreenState extends State<PricingPlansScreen> {
  int selectedPlanIndex = -1;

  @override
  void initState() {
    super.initState();
    refreshProfileDetails();
    setCurrentOne();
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

  Future<void> setCurrentOne() async {
    print('--- setCurrentOne start ---');
    String emailToUse =
    LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
        ? LocalData.alternateEmail
        : LocalData.userEmail;

    print('LocalData.userEmail: $emailToUse');

    PaymentInfo? paymentInfo = await PaymentLocalDB.instance.getPaymentInfoByEmail(emailToUse);
    print('payment raw from db: $paymentInfo');

      print('paymentInfo null -> fetching from service...');
      await PaymentService.instance.isPaymentValidForSalaryCalculation(
        endPoint: "attendance/paymentInfo/",
        userEmail: emailToUse,
      );
      paymentInfo = await PaymentLocalDB.instance.getPaymentInfoByEmail(emailToUse);
      print('payment after service fetch: $paymentInfo');


    String planName = "FreeTrial";
    final rawPkg = (paymentInfo?.package_name ?? "").toString().trim();
    final extractedPkg = (rawPkg.toLowerCase() == 'null') ? "" : rawPkg;

    if (extractedPkg.isNotEmpty) {
      planName = extractedPkg;
      print('Using package from paymentInfo -> $planName');
    } else {
      print('No package in paymentInfo, using default -> $planName');
    }

    int foundIndex = -1;
    for (var i = 0; i < widget.options.length; i++) {
      final element = widget.options[i];
      final elementPlan = (element.package_name ?? '').trim();
      print('option[$i] plan="$elementPlan"  comparing to planName="$planName"');

      if (elementPlan.toLowerCase() == planName.toLowerCase()) {
        foundIndex = i;
        break;
      }
    }

    if (foundIndex >= 0) {
      setState(() {
        selectedPlanIndex = foundIndex;
      });
      print('Selected plan index set to $foundIndex');
    } else {
      print('Plan not found in options: $planName');
    }

    print('--- setCurrentOne end ---');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.chooseYourPlan}',
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            ...widget.options.asMap().entries.map((entry) {
              final index = entry.key;
              final e = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PricingPlanCard(
                  buyPlanName: e.package_name ?? '',
                  planName: (e.package_name?.toLowerCase().contains('freetrial') ?? false)
                      ? (e.package_name ?? '')
                      : "${e.package_name ?? ''} ${AppLocalizations.of(context)!.plan}",
                  duration: "${e.duration_months} ${AppLocalizations.of(context)!.months} ${AppLocalizations.of(context)!.plan}",
                  price: (e.currencies['USD'] ?? 0).toString(),
                  priceSubtext: "/${e.duration_months} ${AppLocalizations.of(context)!.months}",
                  isSelected: selectedPlanIndex == index,
                  features : e.features,
                  onTap: () async {
                    print("tap : ${e.package_name}");

                    // Don't allow tapping on FreeTrial
                    if (e.package_name == 'FreeTrial') {
                      return;
                    }

                    // Show loading dialog
                    CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.loading}');

                    setState(() {
                      selectedPlanIndex = index;
                    });

                    if(!LocalData.emailVerified)
                      {
                        Navigator.pop(context);
                        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseVerifyYourEmailFirst}");
                        if(LocalData.alternateEmail.isNotEmpty)
                          {
                            await Navigator.push(context, MaterialPageRoute(builder: (context)=>SecurityAndPassword()));
                            await refreshProfileDetails();
                          }
                        else
                          {
                            await Navigator.push(context, MaterialPageRoute(builder: (context)=>SecurityAndPassword()));
                            await refreshProfileDetails();

                          }
                        return;
                      }
                    String emailToUse =
                    LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
                        ? LocalData.alternateEmail
                        : LocalData.userEmail;


                    try {
                      // Wait for payment to complete
                      print('Starting payment process...');
                      await PaymentService.instance.makePayment(
                        context: context,
                        paymentUrl:
                        'https://grozziieget.zjweiting.com:3090/attendance/payment/${e.id}/${encryptEmail(emailToUse)}/attendance',
                      );
                      print('Payment process completed');

                      // Close loading dialog
                      Navigator.pop(context);

                      // Now check if payment was valid
                      print('Checking payment validity...');
                      bool isValid = await PaymentService.instance.isPaymentValidForSalaryCalculation(
                        endPoint: "attendance/paymentInfo/",
                        userEmail: emailToUse,
                      );
                      print('isValid: $isValid');

                      Navigator.pop(context);
                      // if (isValid) {
                      //   FaceLocalData.setFreeTrail(false);
                      //   DSnackBar.informationSnackBar(title: "Payment Successful");
                      //
                      //   if (Navigator.canPop(context)) {
                      //     Navigator.pop(context, true);
                      //   }
                      // } else {
                      //   DSnackBar.informationSnackBar(title: "Payment Unsuccessful");
                      // }
                    } catch (e) {
                      print('Error during payment process: $e');
                      Navigator.pop(context); // Close loading dialog
                      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.paymentError}");
                    }
                  },
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }



  String encryptEmail(String email) {
    String encoded = Uri.encodeComponent(email);
    String base64Encoded = base64Encode(utf8.encode(encoded));
    return base64Encoded;
  }
}
