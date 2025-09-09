import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../shop/shop_screen.dart';
import '../../../utility/url_launcher/web_view_screen.dart';
import '../../base_section/view/base_screen.dart';
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/features/profile/view/profile_screen.dart';

class BottomNavProvider extends ChangeNotifier {
  int? mark;
  int currentIndex = 0;
  bool isBackPressed = false;
  Offset floatingLocation = const Offset(300, 500);

  // init screen
  List<Widget> pages = [
    BaseScreen(),
    ShopScreen(),
    ProfileScreen(),
  ];

  BottomNavProvider() {
    _initializeData();
    currentIndex = 0;
  }

  // get data api for show screen
  Future<void> _initializeData() async {
    mark = await _fetchData();
    _updatePages();
    notifyListeners();
  }

  // change screen according to api data
  void _updatePages() {
    pages = [
      BaseScreen(),
      ShopScreen(),
      ProfileScreen(),
    ];
  }

  void updateIndex(BuildContext context, int newIndex) {
    if (newIndex == 1 && mark == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DWebViewPage(url: "https://www.wowomart.com")),
      );
    } else {
      currentIndex = newIndex;
      notifyListeners();
    }
  }

  Future<int?> _fetchData() async {
    try {
      final response = await http.get(Uri.parse("${Env.zBaseUrl}mallProducts/showShopify"));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data[0]['mark'];
      } else {
        mark = 1;
        throw Exception("Failed to load data");
      }
    } catch (e) {
      debugPrint("Error: $e");
      mark = 1;
      return null;
    }
  }

  void moveChatHead(BuildContext context, DragUpdateDetails details) {
    final screenSize = MediaQuery.of(context).size;
    const double bottomNavHeight = kBottomNavigationBarHeight;
    final double maxX = screenSize.width - 60.h;
    final double maxY = screenSize.height - bottomNavHeight - 60.h;

    double newDx = floatingLocation.dx + details.delta.dx;
    double newDy = floatingLocation.dy + details.delta.dy;

    // Boundary check
    if (newDx < 0) newDx = 0;
    if (newDx > maxX) newDx = maxX;
    if (newDy < 0) newDy = 0;
    if (newDy > maxY) newDy = maxY;

    floatingLocation = Offset(newDx, newDy);
    notifyListeners();
  }

  void showExitToast(BuildContext context) {
    if (isBackPressed) {
      SystemNavigator.pop();
    } else {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pressBackAgain);
      isBackPressed = true;

      Timer(const Duration(seconds: 2), () {
        isBackPressed = false;
      });
    }
  }
}
