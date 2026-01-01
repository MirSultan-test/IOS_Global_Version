import 'dart:convert';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/paymentLocalDB.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/paymentModel.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payment_info.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/payperiod.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/url_launcher/url_launcher.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  Future<void> makePayment({required BuildContext context, required String paymentUrl}) async {
    try {
      await DUrlLauncherHelper.launchWebsite(paymentUrl, mode: LaunchMode.inAppBrowserView);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<Map<String, int>> fetchPdfAmount({required String endPoint}) async {
    final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      int allowMarkPdf = jsonResponse['allowMark'];

      // Extract the region code from the language code
      String regionCode = LocalData.languageCode.split('-').last;

      // Find a key in the JSON that matches the region code
      String? matchedKey = jsonResponse.keys.firstWhere(
        (key) => key.substring(0, 2).toUpperCase() == regionCode,
        orElse: () => 'SGD',
      );

      // Return both allowMarkPdf and matched key's value
      return {
        'allowMarkPdf': allowMarkPdf,
        'pdfAmount': jsonResponse[matchedKey],
      };
    } else {
      throw Exception('Failed to load PDF amount');
    }
  }

  // Future<PaymentModel?> fetchSalaryCalculation({required String endPoint}) async {
  //   final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint));
  //
  //   if (response.statusCode == 200) {
  //     final jsonResponse = jsonDecode(response.body);
  //
  //     // print("jsonResponse : $jsonResponse");
  //    return PaymentModel.fromJson(jsonResponse['data']);
  //   } else {
  //     throw Exception('Failed to load packages ');
  //   }
  // }
  Future<bool> checkPaymentOnOrOff({required String endPoint}) async {
    final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      print('jsonResponse : $jsonResponse value is : ${jsonResponse['data']['allEnabled']}');
      return jsonResponse['data']['allEnabled'];
    } else {
      return false;
    }
    return false;
  }

  Future<bool> isPaymentValid({required String endPoint, required String userEmail}) async {
    try {
      final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint + userEmail));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        int paymentStatus = jsonResponse['paymentStatus'];
        String? paymentTime = jsonResponse['paymentTime'];

        // Save API response to local storage
        await _savePaymentInfoToLocal(paymentStatus, paymentTime);

        // Validate the fetched payment information
        return _validatePayment(paymentStatus, paymentTime);
      } else {
        throw Exception('Failed to fetch payment information');
      }
    } catch (e) {
      debugPrint("API error: $e. Falling back to local data.");

      // Fetch data from local storage in case of an API failure
      final localData = await _getPaymentInfoFromLocal();
      if (localData != null) {
        int paymentStatus = localData['paymentStatus'];
        String? paymentTime = localData['paymentTime'];
        return _validatePayment(paymentStatus, paymentTime);
      } else {
        debugPrint("Error: No local data found.");
        return false;
      }
    }
  }

  Future<bool> isPaymentValidForSalaryCalculation({required String endPoint, required String userEmail}) async {
    final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
    try {
      final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint + userEmail));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        PaymentInfo paymentInfo = PaymentInfo.fromJson(jsonResponse['data']);

        // Save API response to local storage
        await _savePaymentInfoToLocalSalaryCalculation(paymentInfo);

        // Validate the fetched payment information
        return _validatePaymentSalaryCalculation(paymentInfo);
      } else {
        throw Exception('Failed to fetch payment information');
      }
    } catch (e) {
      debugPrint("API error: $e. Falling back to local data.");

      PaymentInfo? paymentInfo = await paymentLocalDB.getPaymentInfoByEmail(userEmail);
      if(paymentInfo==null)
        {
          return false;
        }
      else {
        return _validatePaymentSalaryCalculation(paymentInfo);
      }
    }
  }

  Future<int> getMaxEmployees({required String endPoint, required String planName}) async {
    try {
      final url = "${Env.zBaseUrl}$endPoint$planName";
      print('url : $url');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);


        return jsonResponse['data']['max_employee'];
      } else {
        debugPrint("Failed: ${response.statusCode}");
        return 50;
      }
    } catch (e) {
      debugPrint("API error: $e");
      return 50;
    }
  }


  /// Local Storage save data
  Future<void> _savePaymentInfoToLocal(int paymentStatus, String? paymentTime) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('paymentStatus', paymentStatus);
    if (paymentTime != null) {
      prefs.setString('paymentTime', paymentTime);
    }
  }

  /// Local Storage save data
  Future<void> _savePaymentInfoToLocalSalaryCalculation(PaymentInfo paymentInfo) async {

    final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;

    await  paymentLocalDB.insertPaymentInfo(paymentInfo);

  }

  Future<Map<String, dynamic>?> _getPaymentInfoFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('paymentStatus') && prefs.containsKey('paymentTime')) {
      return {
        'paymentStatus': prefs.getInt('paymentStatus'),
        'paymentTime': prefs.getString('paymentTime'),
      };
    }
    return null;
  }

  Future<PaymentInfo?> _getPaymentInfoFromLocalSalaryCalculation({required String email}) async {
    final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
    return await paymentLocalDB.getPaymentInfoByEmail(email);
  }

  // Future<List<Map<String,dynamic>>> getPlanInfoIfInternetThenServerIfNotThenLocal() async{
  //     List<Map<String,dynamic>> now = [];
  //     final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
  //
  //     try {
  //
  //       List<PaymentModel> temp = await getAllPackagesFromApi(endPoint: "attendance/Payment/");
  //       for(PaymentModel now in temp)
  //         {
  //           await paymentLocalDB.insertPayment(now);
  //         }
  //
  //     } catch (e) {
  //       print('problem getting from api : $e');
  //     }
  //
  //
  //
  //
  //     List<PaymentModel> allPacks = await paymentLocalDB.getAllPayments();
  //     allPacks.sort(_compare);
  //
  //     for(int i =0;i<allPacks.length;i++)
  //       {
  //         if(allPacks[i].package_name!='FreeTrial') {
  //           now.add({'plan':allPacks[i].package_name,'price':allPacks[i].currencies['USD'],'id':allPacks[i].id,"duration_months":allPacks[i].duration_months,"package_name":allPacks[i].package_name});
  //         }
  //       }
  //     // print("now plans : $now");
  //
  //     if(now.isEmpty)
  //       {
  //         now = [
  //           {"plan":"Monthly","price":10},{"plan":"3 Months","price":30},{"plan":"6 Months","price":60},{"plan":"12 Months","price":100}, {"plan":"2 Years","price":150},];
  //       }
  //
  //     return now;
  // }

  Future<List<PaymentModel>> getPlanInfoIfInternetThenServerIfNotThenLocalAll() async {
    final PaymentLocalDB paymentLocalDB = PaymentLocalDB.instance;
    List<PaymentModel> allPacks = [];

    try {
      // Try to get plans from API
      List<PaymentModel> temp = await getAllPackagesFromApi(endPoint: "attendance/Payment/");

      // Insert each plan into local DB
      for (PaymentModel plan in temp) {
        await paymentLocalDB.insertPayment(plan);
      }

    } catch (e) {
      print('Problem getting from API: $e');
    }

    // Get all plans from local DB
    allPacks = await paymentLocalDB.getAllPayments();
    allPacks.sort(_compare);

    // If no plans, provide default plans
    if (allPacks.isEmpty) {
      allPacks = [
        PaymentModel(
          id: 1,
          package_name: "Monthly",
          duration_months: 1,
          currencies: {"USD": 10},
          allowMark: 0,
          features: [],
        ),
        PaymentModel(
          id: 2,
          package_name: "3 Months",
          duration_months: 3,
          currencies: {"USD": 30},
          allowMark: 0,
          features: [],
        ),
        PaymentModel(
          id: 3,
          package_name: "6 Months",
          duration_months: 6,
          currencies: {"USD": 60},
          allowMark: 0,
          features: [],
        ),
        PaymentModel(
          id: 4,
          package_name: "12 Months",
          duration_months: 12,
          currencies: {"USD": 100},
          allowMark: 0,
          features: [],
        ),
        PaymentModel(
          id: 5,
          package_name: "2 Years",
          duration_months: 24,
          currencies: {"USD": 150},
          allowMark: 0,
          features: [],
        ),
      ];
    }

    return allPacks;
  }

  int _compare(PaymentModel a, PaymentModel b) {
    return a.duration_months!.compareTo(b.duration_months!);
  }

  Future<List<PaymentModel>> getAllPackagesFromApi({required String endPoint}) async{
    try {
      final response = await http.get(Uri.parse(Env.zBaseUrl + endPoint ));
      if (response.statusCode == 200) {
        List<PaymentModel> all = [];
        final jsonResponse = jsonDecode(response.body);

        for(final temp in jsonResponse['data']['packages'])
          {
            PaymentModel tempPaymentModel = PaymentModel.fromJson(temp);
            all.add(tempPaymentModel);
          }

        return all;
      } else {
        throw Exception('Failed to fetch payment information');
      }
    } catch (e) {
      throw Exception('Api don\'t have data');
    }
  }


  bool _validatePayment(int paymentStatus, String? paymentTime) {
    if (paymentStatus == 1) {
      if (paymentTime != null) {
        // Parse and check if within 1 year
        DateTime paymentDate = DateTime.parse(paymentTime);
        DateTime currentDate = DateTime.now();
        Duration difference = currentDate.difference(paymentDate);

        // Check if payment is within 1 year (365 days)
        if (difference.inDays <= 365) {
          return true;
        }
      } else {
        debugPrint("Error: paymentTime is null in the local data.");
      }
    }
    return false;
  }


  bool _validatePaymentSalaryCalculation(PaymentInfo paymentInfo) {
    debugPrint('---- _validatePaymentSalaryCalculation START ----');
    debugPrint('Payment Status: ${paymentInfo.paymentStatus}');
    debugPrint('Payment Expire Time (raw): ${paymentInfo.paymentExpireTime}');

    if (paymentInfo.paymentStatus) {
      if (paymentInfo.paymentExpireTime != null) {
        DateTime? expireDateTime = DateTime.tryParse(paymentInfo.paymentExpireTime!);
        debugPrint('Parsed Expire DateTime: $expireDateTime');

        if (expireDateTime != null) {
          FaceLocalData.setExpireTime(expireDateTime.toIso8601String());
          bool isAfterNow = expireDateTime.isAfter(DateTime.now());
          bool isSameMoment = expireDateTime.isAtSameMomentAs(DateTime.now());
          debugPrint('Is after now: $isAfterNow');
          debugPrint('Is same moment as now: $isSameMoment');

          bool result = isAfterNow || isSameMoment;
          debugPrint('Validation result: $result');
          debugPrint('---- _validatePaymentSalaryCalculation END ----');
          FaceLocalData.setFreeTrail(false);
          return result;
        } else {
          debugPrint('Expire DateTime parsing failed!');
          debugPrint('---- _validatePaymentSalaryCalculation END ----');
          return false;
        }
      } else {
        debugPrint('Payment Expire Time is NULL!');
        debugPrint('---- _validatePaymentSalaryCalculation END ----');
        return false;
      }
    }

    debugPrint('Payment Status is FALSE!');
    debugPrint('---- _validatePaymentSalaryCalculation END ----');
    return false;
  }


  /// Show plan dialog
  Future<void> showPaymentDialog(
      {required BuildContext context, required int pdfAmount, required String userEmail}) async {
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text('Active Plan', style: Theme.of(context).textTheme.titleSmall!.copyWith(color: primaryBlue)),
          ),
          content: SizedBox(
            width: 250,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "\$",
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 40,
                          color: primaryBlue,
                        ),
                      ),
                      TextSpan(
                        text: pdfAmount.toString(),
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 60,
                          color: primaryBlue,
                        ),
                      ),
                      TextSpan(
                        text: "/Year",
                        style: TextStyle(
                          fontFamily: pSemiBold,
                          fontSize: 30,
                          color: primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                Text("Upgrade to our 1-year plan and unlock \n Premium selection",
                    style: TextStyle(fontFamily: pRegular, fontSize: 12.sp), textAlign: TextAlign.center, maxLines: 2),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(DSizes.spaceBtwItems),
              child: Center(
                  child: PrimaryButton(
                      height: DSizes.buttonHeight,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        PaymentService.instance
                            .makePayment(context: dialogContext, paymentUrl: 'https://grozziieget.zjweiting.com:3090/');
                      },
                      tittleText: Text(
                        'Start plan for 1 year',
                      ))),
            ),
          ],
        );
      },
    );
  }

  final ValueNotifier<String?> selectedPlanNotifier = ValueNotifier<String?>("Basic");
  dynamic moneyOfThisPlan =3.67 ;
  int duration  = 3;
  dynamic planId = 6;

  /// Show plan dialog
  Future<void> showPaymentDialogForSalaryCalculation(
      {required BuildContext context, required String userEmail,required List<Map<String,dynamic>> planMap}) async {

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter DsetState) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Spacer(flex: 2,),
                    Text('Active Plan',
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(color: primaryBlue)),
                    // Spacer(flex: 1,),
                    // IconButton(onPressed: (){
                    //   Navigator.pop(context);
                    // }, icon: Icon(Icons.close)),
                  ],
                ),
              ),
              content: SizedBox(
                width: 250,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    DropdownButtonHideUnderline(
                      child: DropdownButton2<String>(
                        isExpanded: true,
                        valueListenable: selectedPlanNotifier,
                        hint: Text(
                          'Select Plans',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: DColors.fBlack,
                          ),
                        ),
                        items: planMap.map((mp) => DropdownItem<String>(
                          value: mp['plan'],
                          child: Text(
                            mp['plan'].toString(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: DColors.fBlack,
                            ),
                          ),
                        ))
                            .toList(),
                        onChanged: (newValue) {
                          final selectedPlanData = planMap.firstWhere(
                                (plan) => plan['plan'] == newValue,
                            orElse: () => {"plan": "", "price": 0},
                          );

                          DsetState(() {
                            moneyOfThisPlan = selectedPlanData['price'];
                            planId = selectedPlanData['id'];
                            duration = selectedPlanData['duration_months'];

                          });

                          selectedPlanNotifier.value = newValue;

                        },
                        buttonStyleData: ButtonStyleData(
                          height: 50.h,
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: Colors.grey.shade400),
                            color: Colors.white,
                          ),
                        ),
                        // iconStyleData: IconStyleData(
                        //   icon: Icon(Icons.bolt, color: DColors.primary),
                        //   iconSize: 24,
                        // ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 300,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: Colors.white,
                          ),
                          offset: const Offset(0, 0),
                          scrollbarTheme: ScrollbarThemeData(
                            radius: const Radius.circular(40),
                            thickness: MaterialStateProperty.all(6),
                            thumbVisibility: MaterialStateProperty.all(true),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "\$$moneyOfThisPlan",
                            style: TextStyle(
                              // fontFamily: pSemiBold,
                              fontSize: 45.sp,
                              fontWeight: FontWeight.w500,
                              color: primaryBlue,
                            ),
                          ),
                          TextSpan(
                            text: "/$duration months",
                            style: TextStyle(
                              fontFamily: pSemiBold,
                              fontSize: 20.sp,
                              color: primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10.h),
                    Text("Upgrade to our ${selectedPlanNotifier.value} plan and unlock \n Premium selection",
                        style: TextStyle(fontFamily: pRegular, fontSize: 12.sp),
                        textAlign: TextAlign.center,
                        maxLines: 2),
                  ],
                ),
              ),
              actions: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(DSizes.spaceBtwItems),
                      child: Center(
                        child: PrimaryButton(
                          height: DSizes.buttonHeight,
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            PaymentService.instance
                                .makePayment(context: dialogContext, paymentUrl: 'https://grozziieget.zjweiting.com:3090/attendance/payment/$planId/${encryptEmail(LocalData.userEmail)}/attendance');

                            // https://grozziieget.zjweiting.com:3090/attendance/payment/7/c216JTQwZ21haWwuY29t/attendance
                          },
                          tittleText: Text('Start plan for ${selectedPlanNotifier.value}',style: TextStyle(fontSize: 16.sp),),
                        ),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationThickness: 2,
                            color: DColors.fBlack,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),


                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Future<void> showPaymentDialogForSalaryCalculation(
  //     {required BuildContext context, required String userEmail,required List<Map<String,dynamic>> planMap}) async {
  //
  //   await showDialog(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return StatefulBuilder(
  //         builder: (BuildContext context, StateSetter DsetState) {
  //           return AlertDialog(
  //             contentPadding: const EdgeInsets.all(20),
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //             title: Center(
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   // Spacer(flex: 2,),
  //                   Text('Active Plan',
  //                       style: Theme.of(context).textTheme.titleSmall!.copyWith(color: primaryBlue)),
  //                   // Spacer(flex: 1,),
  //                   // IconButton(onPressed: (){
  //                   //   Navigator.pop(context);
  //                   // }, icon: Icon(Icons.close)),
  //                 ],
  //               ),
  //             ),
  //             content: SizedBox(
  //               width: 250,
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: <Widget>[
  //                   DropdownButtonHideUnderline(
  //                     child: DropdownButton2<String>(
  //                       customButton: Container(
  //                         padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
  //                         decoration: BoxDecoration(
  //                           color: Colors.white,
  //                           borderRadius: BorderRadius.circular(12),
  //                           border: Border.all(width: 1, color: DColors.fborder),
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black.withOpacity(0.05),
  //                               blurRadius: 2,
  //                               offset: Offset(0, 1),
  //                             ),
  //                           ],
  //                         ),
  //                         child: Row(
  //                           // mainAxisSize: MainAxisSize.min,
  //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                           children: [
  //                             Text(
  //                               selectedPlanNotifier.value??"N/A",
  //                               style: TextStyle(
  //                                 fontSize: 12.sp,
  //                                 color: DColors.black,
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                             SizedBox(width: 8.sp),
  //                             Icon(
  //                               Icons.chevron_right,
  //                               color: DColors.primary.withOpacity(0.6),
  //                               size: 20.sp,
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       isExpanded: true,
  //                       valueListenable: selectedPlanNotifier,
  //                       hint: Text(
  //                         'Select Plans',
  //                         style: TextStyle(
  //                           fontSize: 14.sp,
  //                           fontWeight: FontWeight.w500,
  //                           color: DColors.fBlack,
  //                         ),
  //                       ),
  //                       items: planMap.map((mp) {
  //                         final itemValue = mp['plan'].toString();
  //                         final isSelected = itemValue == selectedPlanNotifier.value; // Check for selection
  //
  //                         return DropdownItem<String>(
  //                           value: itemValue,
  //                           child: Padding(
  //                             padding: const EdgeInsets.symmetric(horizontal: 8.0), // Optional: Add some padding
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text(
  //                                   itemValue,
  //                                   style: TextStyle(
  //                                     fontSize: 14.sp,
  //                                     fontWeight: FontWeight.w500,
  //                                     color: DColors.fBlack,
  //                                   ),
  //                                 ),
  //
  //                                 if (isSelected)
  //                                   const Icon(
  //                                     Icons.check,
  //                                     color:DColors.primary,
  //                                     size: 20,
  //                                   ),
  //                               ],
  //                             ),
  //                           ),
  //                         );
  //                       }).toList(),
  //                       // items: planMap.map((mp) => DropdownItem<String>(
  //                       //   value: mp['plan'],
  //                       //   child: Text(
  //                       //     mp['plan'].toString(),
  //                       //     style: TextStyle(
  //                       //       fontSize: 14.sp,
  //                       //       fontWeight: FontWeight.w500,
  //                       //       color: DColors.fBlack,
  //                       //     ),
  //                       //   ),
  //                       // ))
  //                       //     .toList(),
  //                       onChanged: (newValue) {
  //                         final selectedPlanData = planMap.firstWhere(
  //                               (plan) => plan['plan'] == newValue,
  //                           orElse: () => {"plan": "", "price": 0},
  //                         );
  //
  //                         DsetState(() {
  //                           moneyOfThisPlan = selectedPlanData['price'];
  //                           planId = selectedPlanData['id'];
  //                           duration = selectedPlanData['duration_months'];
  //
  //                         });
  //
  //                         selectedPlanNotifier.value = newValue;
  //
  //                       },
  //                       buttonStyleData: ButtonStyleData(
  //                         height: 50.h,
  //                         padding: EdgeInsets.symmetric(horizontal: 10.w),
  //                         decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(9),
  //                           border: Border.all(color: Colors.grey.shade400),
  //                           color: Colors.white,
  //                         ),
  //                       ),
  //                       // iconStyleData: IconStyleData(
  //                       //   icon: Icon(Icons.bolt, color: DColors.primary),
  //                       //   iconSize: 24,
  //                       // ),
  //                       dropdownStyleData: DropdownStyleData(
  //                         maxHeight: 300,
  //                         decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(9),
  //                           color: Colors.white,
  //                         ),
  //                         offset: const Offset(0, 0),
  //                         scrollbarTheme: ScrollbarThemeData(
  //                           radius: const Radius.circular(40),
  //                           thickness: MaterialStateProperty.all(6),
  //                           thumbVisibility: MaterialStateProperty.all(true),
  //                         ),
  //                       ),
  //                       menuItemStyleData: const MenuItemStyleData(
  //                         padding: EdgeInsets.symmetric(horizontal: 10),
  //                       ),
  //                     ),
  //                   ),
  //                   SizedBox(height: 20),
  //                   Text.rich(
  //                     TextSpan(
  //                       children: [
  //                         TextSpan(
  //                           text: "\$$moneyOfThisPlan",
  //                           style: TextStyle(
  //                             // fontFamily: pSemiBold,
  //                             fontSize: 45.sp,
  //                             fontWeight: FontWeight.w500,
  //                             color: primaryBlue,
  //                           ),
  //                         ),
  //                         TextSpan(
  //                           text: "/$duration months",
  //                           style: TextStyle(
  //                             fontFamily: pSemiBold,
  //                             fontSize: 20.sp,
  //                             color: primaryBlue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     textAlign: TextAlign.center,
  //                   ),
  //                   SizedBox(height: 10.h),
  //                   Text("Upgrade to our ${selectedPlanNotifier.value} plan and unlock \n Premium selection",
  //                       style: TextStyle(fontFamily: pRegular, fontSize: 12.sp),
  //                       textAlign: TextAlign.center,
  //                       maxLines: 2),
  //                 ],
  //               ),
  //             ),
  //             actions: [
  //               Column(
  //                 children: [
  //                   Padding(
  //                     padding: const EdgeInsets.all(DSizes.spaceBtwItems),
  //                     child: Center(
  //                       child: PrimaryButton(
  //                         height: DSizes.buttonHeight,
  //                         onPressed: () {
  //                           Navigator.pop(dialogContext);
  //                           PaymentService.instance
  //                               .makePayment(context: dialogContext, paymentUrl: 'https://grozziieget.zjweiting.com:3090/attendance/payment/$planId/${encryptEmail(LocalData.userEmail)}/attendance');
  //
  //                           // https://grozziieget.zjweiting.com:3090/attendance/payment/7/c216JTQwZ21haWwuY29t/attendance
  //                         },
  //                         tittleText: Text('Start plan for ${selectedPlanNotifier.value}',style: TextStyle(fontSize: 16.sp),),
  //                       ),
  //                     ),
  //                   ),
  //                   Center(
  //                     child: TextButton(
  //                       onPressed: () {
  //                         Navigator.pop(context);
  //                       },
  //                       child: const Text(
  //                         'Close',
  //                         style: TextStyle(
  //                           decoration: TextDecoration.underline,
  //                           decorationThickness: 2,
  //                           color: DColors.fBlack,
  //                           fontWeight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //
  //
  //                 ],
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  String encryptEmail(String email) {
    // Step 1: URL encode the email (so '@' becomes %40)
    String encoded = Uri.encodeComponent(email);

    // Step 2: Base64 encode the result
    String base64Encoded = base64Encode(utf8.encode(encoded));

    return base64Encoded;
  }
}
