import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import '../../color_code.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PaymentScreen extends StatefulWidget {
  static const routeName = '/paymentScreen';
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool saveForNextPayment = false;

  TextEditingController cardHolderNameController = TextEditingController();

  TextEditingController cardNumberController = TextEditingController();

  TextEditingController cardPassword = TextEditingController();

  TextEditingController expiryDateController = TextEditingController();

  TextEditingController cVVController = TextEditingController();

  @override
  void dispose() {
    cardHolderNameController.dispose();
    cardNumberController.dispose();
    cardPassword.dispose();
    expiryDateController.dispose();
    cVVController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.payment, context),
      body: Padding(
        padding: REdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 140.h,
                width: 250.w,
                child: Image.asset('assets/images/payment_card_image.png',fit:BoxFit.cover,alignment: Alignment.center),
              ),
              SizedBox(height: 10.h),
              reusableTexteditingField(AppLocalizations.of(context)!.cardHolderName,
                  AppLocalizations.of(context)!.enterYourNameOnCard, cardHolderNameController),
              SizedBox(height: 10.h),

              reusableTexteditingField(
                  AppLocalizations.of(context)!.cardNumber, AppLocalizations.of(context)!.enterCardNumber, cardNumberController),

              SizedBox(height: 10.h),

              SizedBox(
                height: 80,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 160.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.expiredDate,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: HexColor("5C5C5C"),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SizedBox(
                            height: 40.h,
                            child: TextField(
                              controller: expiryDateController,
                              decoration: InputDecoration(
                                hintText: 'MM/YY',
                                border: const OutlineInputBorder(),
                                contentPadding: REdgeInsets.symmetric(
                                    vertical: 10, horizontal: 10),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 150.h,
                      width: 160.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CVV',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: HexColor("5C5C5C"),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SizedBox(
                            height: 40.h,
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: '1234',
                                border: const OutlineInputBorder(),
                                contentPadding: REdgeInsets.symmetric(
                                    vertical: 10, horizontal: 10),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              SizedBox(
                height: 35.h,
                width: double.infinity,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      saveForNextPayment = !saveForNextPayment;
                    });
                  },
                  child: Row(
                    children: [
                      Container(
                        height: 18.h,
                        width: 20.w,
                        decoration: BoxDecoration(
                          border: Border.all(color:Colors.grey, width: 2),
                          borderRadius:  BorderRadius.all(Radius.circular(5.r))
                        ),
                        child: Visibility(
                          visible: saveForNextPayment, // Show the "done" icon when true
                          child: const Icon(
                            Icons.done,
                            size: 16,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      SizedBox(width: 15.w),
                      Text(AppLocalizations.of(context)!.saveForNextPayment,style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: HexColor("5C5C5C"),
                      ),)
                    ],
                  ),
                ),
              ),
              SizedBox(height: 50.h),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        color: Colors.grey.shade100,
        padding: REdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text:  TextSpan(
                children: [
                  TextSpan(
                    text: '${AppLocalizations.of(context)!.total}\n',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const TextSpan(
                    text: '\$326',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            ReusableButton(
              height: 40.h,
                width: 180.w,
                buttonColor: primaryBlue,
                text: AppLocalizations.of(context)!.makePayment,
                onPressed: (){}
            )
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget reusableTexteditingField(
      String labelText, String hintText, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: HexColor("5C5C5C"),
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          height: 40.h,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              border: const OutlineInputBorder(),
              contentPadding:
                  REdgeInsets.symmetric(vertical: 10, horizontal: 10),
            ),
          ),
        ),
      ],
    );
  }
}
