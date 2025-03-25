import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/checkout/checkout_screen.dart';
import 'package:com.grozziie.printer/shop/provider/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../default/app_bar.dart';
import '../default/toaster.dart';
import '../utility/constants.dart';

class CartScreen extends StatefulWidget {
  static const routeName = '/cartScreen';

  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.cart, context),
      body: SizedBox(
        height: 750,
        width: double.infinity,
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cartProduct(),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () {
            //Navigator.pushNamed(context, CheckoutScreen.routeName);
            Toaster.basic("This Service Is Not Available .......");
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child:Text(
            AppLocalizations.of(context)!.checkout,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  List<Card> cartProduct() {
    List<Card> allCartProduct = [];

    for (CartItem cartItem in context.read<CartProvider>().items) {
      allCartProduct.add(Card(
        elevation: 3,
        margin: REdgeInsets.symmetric(horizontal: 15, vertical: 5),
        shadowColor: Colors.grey.shade400,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Left side: Product Image
            Container(
              width: 60.w,
              height: 60.h,
              margin: REdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl:
                      "https://grozziieget.zjweiting.com:8033/tht/colorImages/${cartItem.product.colorImage!}",
                  placeholder: (context, url) => const SizedBox(
                    width: 24,
                    height: 24,
                    child: Align(
                      alignment: Alignment.center,
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
            SizedBox(width: 4.h),

            Expanded(
              child: Padding(
                padding: REdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cartItem.product.modelNumber!,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              context
                                  .read<CartProvider>()
                                  .removeItem(cartItem.product);
                            });
                          },
                          child: const Icon(
                            Icons.delete,
                          ),
                        )
                      ],
                    ),
                    Text(
                      '${AppLocalizations.of(context)!.colorFamily} : ${cartItem.product.colorName}',
                      overflow: TextOverflow.clip,
                      maxLines: 2,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${(double.parse(cartItem.product.colorProductPrice!) * cartItem.quantity).toStringAsFixed(2)}',
                          style: TextStyle(
                              fontSize: 18.sp, fontWeight: FontWeight.bold),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.qty,
                              style: txtHeadlineStyle,
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    decrementQuantity(cartItem);
                                  },
                                  child: const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: Icon(
                                        Icons.remove_circle_outline,
                                        //color: Color(0xffC3C3C3),
                                      )),
                                ),
                                Container(
                                    margin: const EdgeInsets.only(
                                        left: 10, right: 10),
                                    child: Text(
                                      '${cartItem.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: Color(0xff888888),
                                      ),
                                    )),
                                GestureDetector(
                                  onTap: () {
                                    incrementQuantity(cartItem);
                                  },
                                  child: SizedBox(
                                      height: 24.h,
                                      width: 24.h,
                                      child: const Icon(
                                        Icons.add_circle_outline,
                                        //color: Colors.red,
                                      )),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ));
    }

    return allCartProduct;
  }

  //int qty = 1;

  void incrementQuantity(CartItem cartItem) {
    setState(() {
      cartItem.quantity = cartItem.quantity + 1;
    });
  }

  void decrementQuantity(CartItem cartItem) {
    if (cartItem.quantity > 1) {
      setState(() {
        cartItem.quantity = cartItem.quantity - 1;
      });
    }
  }
}
