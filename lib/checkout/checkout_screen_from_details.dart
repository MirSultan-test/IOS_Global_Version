import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/profile/user_address.dart';
import 'package:com.grozziie.printer/userDataModel/UserData.dart';
import 'package:provider/provider.dart';
import '../default/app_bar.dart';
import '../profile/provider/user_provider.dart';
import '../shop/model/color_image_model.dart';
import '../utility/constants.dart';
import 'card_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CheckoutScreenFromDetails extends StatefulWidget {
  ColorImageModel product;
  int qty;

  static const routeName = '/checkoutScreenFromDetails';

  CheckoutScreenFromDetails(
      {Key? key, required this.product, required this.qty})
      : super(key: key);
  @override
  State<CheckoutScreenFromDetails> createState() =>
      _CheckoutScreenFromDetailsState();
}

class _CheckoutScreenFromDetailsState extends State<CheckoutScreenFromDetails> {
  bool accept = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.checkout, context),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppLocalizations.of(context)!.deliverTo}:',
              style: txtProductFocusStyle,
            ),
            const SizedBox(
              height: 4,
            ),
            Text(
              UserData.userName,
              style: txtHeadlineStyle,
            ),
            const SizedBox(
              height: 8,
            ),
            TextField(
              enabled: false, // Disable editing
              maxLines: null, // Allow unlimited lines
              decoration: InputDecoration(
                hintText: context.watch<UserProvider>().addresses.isNotEmpty
                    ? context.watch<UserProvider>().addresses.any((address) => address.addressType == true)
                    ? context.watch<UserProvider>().addresses
                    .firstWhere((address) => address.addressType == true)
                    .detailedAddress
                    : AppLocalizations.of(context)!.noAddressFound
                    : AppLocalizations.of(context)!.noAddressFound,
                border: const OutlineInputBorder(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  flex: 3,
                  child: CheckboxListTile(
                    title:  Text(AppLocalizations.of(context)!.billToSameAddress),
                    value: accept,
                    onChanged: (bool? value) {
                      setState(() {
                        accept = value!;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Colors.green,
                    checkColor: Colors.white,
                  ),
                ),
                Flexible(
                  flex: 1,
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, UserAddress.routeName);
                    },
                    child: const Icon(Icons.edit),
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ListView(
                    //   shrinkWrap: true,
                    //   physics: const NeverScrollableScrollPhysics(),
                    //   children: checkoutProduct(),
                    // ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            // Left side: Product Image
                            Container(
                              width: 120.w,
                              //height: 120.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Image.network(
                                  "https://grozziieget.zjweiting.com:8033/tht/colorImages/${widget.product.colorImage!}",
                                ),
                              ),
                            ),
                            SizedBox(width: 4.h),

                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    widget.product.modelNumber!,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${AppLocalizations.of(context)!.colorFamily} :${widget.product.colorName}',
                                    overflow: TextOverflow.clip,
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                  Text(
                                    '\$${(double.parse(widget.product.colorProductPrice!) * widget.qty).round()}',
                                    style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${AppLocalizations.of(context)!.qty}: ${widget.qty}',
                                    style: txtHeadlineStyle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: Colors.grey,
                          thickness: 0.5,
                        ),
                      ],
                    ),
                    Text(
                      AppLocalizations.of(context)!.orderSummary,
                      style: txtProductFocusStyle,
                    ),
                    ListTile(
                      dense: true,
                      leading:  Text(
                        AppLocalizations.of(context)!.totalPrice,
                        style: txtHeadline2Style,
                      ),
                      trailing: Text(
                        '\$${(double.parse(widget.product.colorProductPrice!) * widget.qty).round()}',
                        style: txtProfileHeaderStyle,
                      ),
                    ),
                     ListTile(
                      dense: true,
                      leading: Text(
                        AppLocalizations.of(context)!.deliveryCharge,
                        style: txtHeadline2Style,
                      ),
                      trailing: const Text(
                        '\$5',
                        style: txtProfileHeaderStyle,
                      ),
                    ),
                    ListTile(
                      dense: true,
                      leading:   Text(
                        AppLocalizations.of(context)!.totalPayable,
                        style: txtHeadline2Style,
                      ),
                      trailing: Text(
                        '\$${(double.parse(widget.product.colorProductPrice!) * widget.qty).round() + 5}',
                        style: txtBigStyle,
                      ),
                    ),
                    Container(
                      height: 40.h,
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, CardScreen.routeName);
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            AppLocalizations.of(context)!.next,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
