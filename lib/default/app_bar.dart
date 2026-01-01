import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../shop/cart_screen.dart';
import '../shop/provider/cart_provider.dart';
import 'package:badges/badges.dart' as bdg;


PreferredSizeWidget appBarWithCart(String title, BuildContext context) => AppBar(
  elevation: 0,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
  leading: IconButton(
    icon: const Icon(
      Icons.arrow_back_ios,
      color: Colors.black,
    ), // Change the icon as needed
    onPressed: () {
      Navigator.pop(context);
    },
  ),
  title: Text(
    title,
    style: TextStyle(color: Colors.black.withOpacity(0.6)),
  ),
  actions: [
    Padding(
      padding: const EdgeInsets.all(15.0),
      child: Consumer<CartProvider>(
        builder: (_, cart, ch) => bdg.Badge(
          //color: ColorsConsts.cartBadgeColor,
          badgeAnimation: const bdg.BadgeAnimation.slide(
            toAnimate: true,
          ),
          showBadge: true,
          stackFit: StackFit.passthrough,

          badgeContent: Text(
            cart.items.length.toString(),
            style: const TextStyle(color: Colors.white),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.add_shopping_cart,
              color: Colors.green,
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(CartScreen.routeName);
            },
          ),
        ),
      ),
    ),
  ],
);

//*********************appbar sultan for attendence******************//

PreferredSizeWidget appBar5(String title, BuildContext context, {List<Widget>? actions}) => AppBar(
  elevation: 0,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
  leading: IconButton(
    icon: const Icon(
      Icons.arrow_back_ios,
      color: Colors.black,
    ),
    onPressed: () {
      Navigator.pop(context);
    },
  ),
  title: Text(
    title,
    style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
  ),
  centerTitle: true,
  actions: actions,
);
