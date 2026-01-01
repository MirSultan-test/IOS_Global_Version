import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../route/route_name.dart';
import 'view/online_printer_home.dart';
import 'view/add_shop.dart';
import 'view/batch_print.dart';

class OnlinePrinterMain extends StatefulWidget {
  const OnlinePrinterMain({super.key});

  @override
  _OnlinePrinterMainState createState() => _OnlinePrinterMainState();
}

class _OnlinePrinterMainState extends State<OnlinePrinterMain> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = [OnlinePrinterHome(), AddShop(), BatchPrint()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.popAndPushNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: BottomNavigationBar(
            backgroundColor: DColors.primary,
            selectedFontSize: 12,
            unselectedFontSize: 10,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/home_icon.png',
                  width: 12.0,
                  height: 12.0,
                  color: DColors.white,
                ),
                label: AppLocalizations.of(context)!.home,
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/plus.png',
                  width: 12.0,
                  height: 12.0,
                  color: DColors.white,
                ),
                label: AppLocalizations.of(context)!.addShop,
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/printerIcon.png',
                  width: 12.0,
                  height: 12.0,
                  color: DColors.white,
                ),
                label: AppLocalizations.of(context)!.batchPrint,
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: DColors.white,
            showUnselectedLabels: true,
            unselectedItemColor: DColors.white.withOpacity(0.5),
            onTap: _onItemTapped,
          ),
        ),
      ),
    );
  }
}
