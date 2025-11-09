import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/bottom_nav_provider.dart';
import '../../chat_final/provider/chat_provider.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';

class BottomNavBarScreen extends StatefulWidget {
  const BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen> {
  @override
  void initState() {
    context.bottomProvider.currentIndex = 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BottomNavProvider>(
      builder: (context, bottomProvider, child) {
        return WillPopScope(
          onWillPop: () async {
            bottomProvider.showExitToast(context);
            return false;
          },
          child: Scaffold(
            body: Stack(
              children: [
                bottomProvider.pages[bottomProvider.currentIndex],
                bottomProvider.currentIndex == 1
                    ? SizedBox.shrink()
                    : Positioned(
                        left: bottomProvider.floatingLocation.dx,
                        top: bottomProvider.floatingLocation.dy,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            bottomProvider.moveChatHead(context, details);
                          },
                          onTap: () {
                            Navigator.pushNamed(context, RouteNames.chatScreen);
                          },
                          child: Stack(
                            children: [
                              Container(
                                width: 60.h,
                                height: 60.h,
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(100), color: DColors.primary),
                                child: Image.asset('assets/icons/messenger_icon.png'),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Consumer<ChatProvider>(
                                  builder: (context, chatProvider, child) {
                                    if (chatProvider.newMessageCount > 0) {
                                      return Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                        child: Text(
                                          chatProvider.newMessageCount.toString(),
                                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ],
            ),

            /// Bottom bar section
            bottomNavigationBar: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: BottomNavigationBar(
                currentIndex: bottomProvider.currentIndex,
                onTap: (index) => bottomProvider.updateIndex(context, index),
                backgroundColor: DColors.primary,
                unselectedItemColor: Colors.white38,
                selectedItemColor: Colors.white,
                items: [
                  BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: AppLocalizations.of(context)!.home),
                  BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: AppLocalizations.of(context)!.shop),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.account_circle_outlined), label: AppLocalizations.of(context)!.profile),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
