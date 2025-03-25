import 'package:com.grozziie.printer/checkout/payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../default/app_bar.dart';
import '../utility/app_style.dart';

class CardScreen extends StatefulWidget {
  static const routeName = '/cardScreen';
  const CardScreen({super.key});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  String? selectedCard;

  bool isExpanded1 = false;

  bool isExpanded2 = false;

  bool isExpanded3 = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.paymentMethod, context),
      body: SingleChildScrollView(
        child: Padding(
          padding: REdgeInsets.all(15),
          child: Column(
            children: [
              // Image Container
              Center(
                child: SizedBox(
                  height: 180.h,
                  width: 350.w,
                  child: Image.asset('assets/images/payment_card_image.png',
                      fit: BoxFit.cover),
                ),
              ),
              SizedBox(height: 20.h),
              // text
              Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    AppLocalizations.of(context)!.selectedPaymentMethod,
                    style: TextStyle(
                        fontSize: 20.sp,
                        fontFamily: pRegular,
                        color: const Color(0xff000000).withOpacity(0.8)),
                  )),
              SizedBox(height: 20.h),

              ExpansionPanelList(
                elevation: 1,
                expandedHeaderPadding: const EdgeInsets.all(0),
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    isExpanded1 = !isExpanded1;
                  });
                },
                children: [
                  ExpansionPanel(
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return reusableList('assets/icons/credit_card_icon.png',
                          AppLocalizations.of(context)!.creditOrDebitCard);
                    },
                    body: Container(
                        margin: REdgeInsets.only(left: 75, bottom: 10),
                        //color: Colors.red,
                        child: Column(
                          children: [
                            buildRadioCard(
                              value: 'Visa',
                              imagePath: 'assets/icons/visa_icon.png',
                            ),
                            buildRadioCard(
                              value: 'Master',
                              imagePath: 'assets/icons/master_card_icon.png',
                            ),
                            SizedBox(
                              height: 55.h,
                              child: Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 2,
                                    color: Colors.grey.shade50,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(width: 10.w),
                                    const Icon(Icons.add, size: 30),
                                    SizedBox(width: 40.w),
                                    Text(
                                      AppLocalizations.of(context)!.addCard,
                                      style: bodyMedium,
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )),
                    isExpanded: isExpanded1,
                  ),
                ],
              ),

              SizedBox(
                height: 10.h,
              ),

              ExpansionPanelList(
                elevation: 1,
                expandedHeaderPadding: const EdgeInsets.all(0),
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    isExpanded2 = !isExpanded2;
                  });
                },
                children: [
                  ExpansionPanel(
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return reusableList('assets/icons/online_icon.png',
                          AppLocalizations.of(context)!.online);
                    },
                    body: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      //crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCard = 'google';
                            });
                          },
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'google',
                                groupValue: selectedCard,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedCard = value;
                                  });
                                },
                              ),
                              Image.asset('assets/icons/google_pay.png',
                                  width: 30, height: 50),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCard = 'we_chat';
                            });
                          },
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'we_chat',
                                groupValue: selectedCard,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedCard = value;
                                  });
                                },
                              ),
                              Image.asset('assets/icons/wechat_pay.png',
                                  width: 30, height: 30),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCard = 'iPhone_pay';
                            });
                          },
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'iPhone_pay',
                                groupValue: selectedCard,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedCard = value;
                                  });
                                },
                              ),
                              Image.asset('assets/icons/apple_pay.png',
                                  width: 50, height: 50),
                            ],
                          ),
                        ),
                      ],
                    ),
                    isExpanded: isExpanded2,
                  ),
                ],
              ),

              SizedBox(
                height: 10.h,
              ),

              ExpansionPanelList(
                elevation: 1,
                expandedHeaderPadding: const EdgeInsets.all(0),
                expansionCallback: (int index, bool isExpanded) {},
                children: [
                  ExpansionPanel(
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return reusableList('assets/icons/cash_on_delivery.png',
                          AppLocalizations.of(context)!.cashOnDelivery);
                    },
                    body: Text(AppLocalizations.of(context)!.cashOnDelivery),
                    isExpanded: isExpanded3,
                  ),
                ],
              ),

              SizedBox(
                height: 80.h,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ReusableButton(
            height: 45.h,
            width: 240.w,
            buttonColor: primaryBlue,
            text: AppLocalizations.of(context)!.placeOrder,
            onPressed: () {
              Navigator.pushNamed(context, PaymentScreen.routeName);
            }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget reusableList(String imagePath, String tittle) {
    return ListTile(
      leading: Image.asset(imagePath, height: 25.h, width: 25.w),
      title: Text(
        tittle,
        style: TextStyle(
          fontSize: 15.sp,
          fontFamily: pLight,
          color: Colors.black.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget buildRadioCard({
    required String value,
    required String imagePath,
  }) {
    return SizedBox(
      height: 55.h,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 2,
            color: Colors.grey.shade50,
          ),
        ),
        child: InkWell(
          onTap: () {
            setState(() {
              selectedCard = value;
            });
          },
          child: Row(
            children: [
              Radio<String>(
                value: value,
                groupValue: selectedCard,
                onChanged: (String? newValue) {
                  setState(() {
                    selectedCard = newValue;
                  });
                },
              ),
              Image.asset(
                imagePath,
                height: 50.h,
                width: 60.w,
              ),
              const SizedBox(width: 10), // Adjust this spacing as needed
            ],
          ),
        ),
      ),
    );
  }
}
