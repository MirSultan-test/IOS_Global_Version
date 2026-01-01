import 'package:com.grozziie.printer/attendance_machine/Commands/display_week_format.dart';
import 'package:flutter/material.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import 'Commands/dst_setting.dart';
import 'Commands/backlight_setup.dart';
import 'Commands/column_position.dart';
import 'Commands/country_Specific_Factory_Settings.dart';
import 'Commands/print_format.dart';
import 'Commands/repless_ribbon.dart';
import 'Commands/set_password.dart';
import 'Commands/setup_music.dart';
import 'Commands/setup_paper.dart';
import 'Commands/setup_period.dart';
import 'Commands/time_and_date.dart';
import 'Commands/working_time.dart';
import 'Commands/working_mode.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'command_tutorial/time_and_date_t.dart';
import 'command_tutorial/working_time_t.dart';

class Commands extends StatefulWidget {
  static const routeName = '/command_list';
  const Commands({super.key});

  @override
  State<Commands> createState() => _CommandsState();
}

class _CommandsState extends State<Commands> {
  List<String> rules(BuildContext context) {
    return [
      AppLocalizations.of(context)!.setTimeDate,
      AppLocalizations.of(context)!.setWorkingTime,
      AppLocalizations.of(context)!.setPassword,
      AppLocalizations.of(context)!.payPeriod,
      AppLocalizations.of(context)!.aboutMachine,
      AppLocalizations.of(context)!.printFormat,
      AppLocalizations.of(context)!.setupPaper,
      AppLocalizations.of(context)!.columnPosition,
      AppLocalizations.of(context)!.replaceRibbon,
      AppLocalizations.of(context)!.backlightSetup,
      AppLocalizations.of(context)!.musicTimeSetting,
      AppLocalizations.of(context)!.dSTSetting,
      AppLocalizations.of(context)!.displayWeekFormat,
      //AppLocalizations.of(context)!.countrySpecificFactorySettings,
    ];
  }

  void _navigateToPage(BuildContext context, int ruleId) {
    Widget destination;

    switch (ruleId) {
      case 0:
        destination = TimeDateSetup();
        //destination = TimeDateSetupT();
        break;
      case 1:
        destination = WorkingTime();
        //destination = WorkingTimeT();
        break;
      case 2:
        destination = SetupPassword();
        break;
      case 3:
        destination = SetupPeriod();
        break;
      case 4:
        destination = WorkingMode();
        break;
      case 5:
        destination = PrintFormat();
        break;
      case 6:
        destination = SetupPaper();
        break;
      case 7:
        destination = ColumnPosition();
        break;
      case 8:
        destination = ReplaceRibbon();
        break;
      case 9:
        destination = BacklightSetup();
        break;
      case 10:
        destination = SetupMusic();
        break;
      case 11:
        destination = DstSetting();
        break;
      case 12:
        destination = WeekFormatPage();
        break;
      // case 13:
      //   destination = CountrySpecificFactorySettings();
      //   break;
      // case 10:
      //   destination = WeekSetupScreen();
      // case 10:
      //   destination = TeamSetupScreen();
      //   break;
      // case 10:
      //   destination = WeekSetupScreen();
      //   break;
      // case 11:
      //   destination = RestTimeSetupScreen();
      //   break;
      default:
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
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
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.deviceSettings),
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
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500), // Bold font for serial number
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
