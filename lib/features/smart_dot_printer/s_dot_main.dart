import 'package:com.grozziie.printer/features/smart_dot_printer/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../route/route_name.dart';
import 'activities_screen.dart';
import 'create_model.dart';
import 'model.dart';

class SDotMain extends StatefulWidget {
  const SDotMain({super.key});

  @override
  _SDotMainState createState() => _SDotMainState();
}

class _SDotMainState extends State<SDotMain> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    CreateModel(),
    AllModel(),
    ActivitiesScreen(),
    SettingsScreenSDot(),
  ];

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
        bottomNavigationBar: BottomNavigationBar(
          //backgroundColor: DColors.white,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Image.asset('assets/icons/smart_dot/create_img.png', width: 25.0, height: 25.0),
              label: AppLocalizations.of(context)!.createAndPrint,
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/icons/smart_dot/model.png', width: 25.0, height: 25.0),
              label: AppLocalizations.of(context)!.model,
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/icons/smart_dot/activities.png', width: 25.0, height: 25.0),
              label: AppLocalizations.of(context)!.activities,
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/icons/smart_dot/settings.png', width: 25.0, height: 25.0),
              label: AppLocalizations.of(context)!.settings,
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Theme.of(context).primaryColor,
          showUnselectedLabels: true,
          unselectedItemColor: Theme.of(context).primaryColor.withOpacity(0.5),
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
