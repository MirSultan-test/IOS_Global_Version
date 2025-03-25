import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:com.grozziie.printer/shop/web_view_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'chat_final/chat_screen.dart';
import 'profile/profile_screen.dart';
import 'shop/shop_screen.dart';
import 'ui/base_screen.dart';
import 'utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BottomNavBar extends StatefulWidget {
  static const routeName = '/bottom_nav_bar';

  const BottomNavBar({super.key});

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  late List<Map<String, Object>> _pages;
  int _selectedPageIndex = 0;
  bool isBackPressed = false;
  final GlobalKey _floatingKey = GlobalKey();
  bool chatHeadOpened = false;
  late Size floatingSize;
  Offset floatingLocation = const Offset(300, 500);

  int mark = 1;
  String? link;

  @override
  void initState() {
    super.initState();
    _pages = [
      {'page': const BaseScreen()},
      {'page': const ShopScreen()},
      {'page': const ProfileScreen()},
    ];
    _fetchData();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => getFloatingSize());
  }

  Future<void> _fetchData() async {
    final response = await http.get(Uri.parse("https://grozziieget.zjweiting.com:8033/tht/mallProducts/showShopify"));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        mark = data[0]['mark'];
        link = data[0]['link'];
      });
    } else {
      throw Exception("Failed to load data");
    }
  }

  void _selectPage(int index) async {
    setState(() {
      _selectedPageIndex = index;
    });

    if (index == 1 && mark == 1) {
      //Navigate to the WebViewScreen
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DWebViewPageShopify(url: "https://www.wowomart.com")),
      );
    }
  }

  void getFloatingSize() async {
    RenderBox floatingBox = _floatingKey.currentContext!.findRenderObject() as RenderBox;
    floatingSize = floatingBox.size;
  }

  void onDragUpdate(BuildContext context, DragUpdateDetails dragUpdateDetails) {
    setState(() {
      chatHeadOpened = false;
    });

    RenderBox box = context.findRenderObject() as RenderBox;
    Offset offset = box.globalToLocal(dragUpdateDetails.localPosition);

    double startX = 0;
    double endX = context.size!.width - floatingSize.width;
    double startY = MediaQuery.of(context).padding.top;
    double endY = context.size!.height - floatingSize.height - kBottomNavigationBarHeight;

    if (startX < offset.dx && offset.dx < endX) {
      if (startY < offset.dy && offset.dy < endY) {
        setState(() {
          floatingLocation = Offset(offset.dx, offset.dy);
        });
      }
    }
  }

  void onDragEnd(BuildContext context, DragEndDetails dragEndDetails) {
    double pointX = context.size!.width / 2;

    if ((floatingLocation.dx + floatingSize.width / 2) < pointX) {
      setState(() {
        floatingLocation = Offset(0, floatingLocation.dy);
      });
    } else {
      setState(() {
        floatingLocation = Offset(context.size!.width - floatingSize.width, floatingLocation.dy);
      });
    }

    double endY = context.size!.height - floatingSize.height - kBottomNavigationBarHeight;
    if (floatingLocation.dy > endY) {
      setState(() {
        floatingLocation = Offset(floatingLocation.dx, endY);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _showExitToast();
        return false;
      },
      child: Scaffold(
        extendBody: true,
        body: GestureDetector(
          onVerticalDragUpdate: (DragUpdateDetails details) => onDragUpdate(context, details),
          onHorizontalDragUpdate: (DragUpdateDetails details) => onDragUpdate(context, details),
          onVerticalDragEnd: (DragEndDetails details) => onDragEnd(context, details),
          onHorizontalDragEnd: (DragEndDetails details) => onDragEnd(context, details),
          child: Stack(
            children: [
              _pages[_selectedPageIndex]['page'] as Widget,
              AnimatedPositioned(
                duration: const Duration(milliseconds: 100),
                left: floatingLocation.dx,
                top: floatingLocation.dy,
                child: SizedBox(height: 60, width: 60, child: chatHead()),
              ),
            ],
          ),
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15.0)),
          child: BottomAppBar(
            clipBehavior: Clip.antiAlias,
            color: Colors.transparent,
            elevation: 0,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.8), // Shadow color
                    blurRadius: 1,
                    spreadRadius: 8,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              height: kBottomNavigationBarHeight * 1.2,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                child: BottomNavigationBar(
                  onTap: _selectPage,
                  backgroundColor: Colors.transparent,
                  unselectedItemColor: Colors.white38,
                  selectedItemColor: Colors.white,
                  currentIndex: _selectedPageIndex,
                  showUnselectedLabels: false,
                  items: [
                    BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: AppLocalizations.of(context)!.home),
                    BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag), label: AppLocalizations.of(context)!.shop),
                    BottomNavigationBarItem(
                        icon: const Icon(Icons.account_circle_outlined), label: AppLocalizations.of(context)!.profile),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showExitToast() {
    if (isBackPressed) {
      SystemNavigator.pop();
    } else {
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context)!.pressBackAgain,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      isBackPressed = true;
      Timer(const Duration(seconds: 2), () {
        isBackPressed = false;
      });
    }
  }

  Widget chatHead() {
    return GestureDetector(
      key: _floatingKey,
      onTap: () {
        Navigator.pushNamed(context, ChatScreen.routeName);
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: primaryBlue,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
            )
          ],
        ),
        child: Image.asset('assets/icons/messenger_icon.png'),
      ),
    );
  }
}
