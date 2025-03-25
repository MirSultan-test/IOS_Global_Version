import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../default/app_bar.dart';
import 'Commands/backlight_setup.dart';
import 'Commands/column_position.dart';
import 'Commands/repless_ribbon.dart';
import 'Commands/set_arival.dart';
import 'Commands/set_password.dart';
import 'Commands/setup_music.dart';
import 'Commands/setup_paper.dart';
import 'Commands/setup_period.dart';
import 'Commands/team_setup.dart';
import 'Commands/time_and_date.dart';
import 'Commands/week_setup.dart';
import 'Commands/working_time.dart';
import 'Commands/working_mode.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Commands extends StatefulWidget {
  static const routeName = '/command_list';
  const Commands({super.key});

  @override
  State<Commands> createState() => _CommandsState();
}

class _CommandsState extends State<Commands> {
  // Initialize rules list with localized strings
  List<String> rules(BuildContext context) {
    return [
      AppLocalizations.of(context)!.aboutMachine,
      AppLocalizations.of(context)!.columnPosition,
      AppLocalizations.of(context)!.replaceRibbon,
      AppLocalizations.of(context)!.backlightSetup,
      AppLocalizations.of(context)!.setupPaper,
      AppLocalizations.of(context)!.setPassword,
      AppLocalizations.of(context)!.payPeriod,
      AppLocalizations.of(context)!.setWorkingTime,
      AppLocalizations.of(context)!.musicTimeSetting,
      AppLocalizations.of(context)!.setTimeDate,
      AppLocalizations.of(context)!.setupTeam,
      AppLocalizations.of(context)!.weekSetup,
      AppLocalizations.of(context)!.setMiddleTime,
    ];
  }

  void _navigateToPage(BuildContext context, int ruleId) {
    Widget destination;

    switch (ruleId) {
      case 0:
        destination = WorkingMode();
        break;
      case 1:
        destination = ColumnPosition();
        break;
      case 2:
        destination = ReplaceRibbon();
        break;
      case 3:
        destination = BacklightSetup();
        break;
      case 4:
        destination = SetupPaper();
        break;
      case 5:
        destination = SetupPassword();
        break;
      case 6:
        destination = SetupPeriod();
        break;
      case 7:
        destination = WorkingTime();
        break;
      case 8:
        destination = SetupMusic();
        break;
      case 9:
        destination = TimeDateSetup();
        break;
      case 10:
        destination = TeamSetupScreen();
        break;
      case 11:
        destination = WeekSetupScreen();
        break;
      case 12:
        destination = RestTimeSetupScreen();
        break;
      default:
        Fluttertoast.showToast(
          msg: "Please select function again",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.deviceSettings, context),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: rules(context).length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${index + 1}.  ', // Serial number
                                  style: const TextStyle(fontWeight: FontWeight.w500), // Bold font for serial number
                                ),
                                TextSpan(
                                  text: rules(context)[index], // Rule title from localized strings
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16.0),
                      ],
                    ),
                    onTap: () {
                      _navigateToPage(context, index);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
