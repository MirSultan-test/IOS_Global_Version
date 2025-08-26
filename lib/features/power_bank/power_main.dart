import 'package:com.grozziie.printer/features/power_bank/setting_screen.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../route/route_name.dart';
import 'activities_screen.dart';
import 'find_device_screen.dart';

class PowerMain extends StatefulWidget {
  const PowerMain({super.key});

  @override
  _PowerMainState createState() => _PowerMainState();
}

class _PowerMainState extends State<PowerMain> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    ActivitiesScreen(),
    FindDeviceScreen(),
    SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: DColors.white,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.battery_charging_full),
            label: AppLocalizations.of(context)!.activities,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.location_on),
            label: AppLocalizations.of(context)!.findDevice,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: AppLocalizations.of(context)!.settings,
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        onTap: _onItemTapped,
      ),
    );
  }
}
