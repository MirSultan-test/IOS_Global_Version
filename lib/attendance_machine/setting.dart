import 'package:com.grozziie.printer/attendance_machine/att_main.dart';
import 'package:com.grozziie.printer/attendance_machine/pay_period.dart';
import 'package:com.grozziie.printer/attendance_machine/ruleslist.dart';
import 'package:com.grozziie.printer/attendance_machine/salary_details/select_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../utility/local_storage/local_data.dart';
import 'database/attendance_db.dart';

class Setting extends StatefulWidget {
  static const routeName = '/setting';
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  String payPeriod = 'monthly';
  String scanTime = '1';
  int _selectedScanTime = LocalData.scanTime;
  bool _printBorder = LocalData.printBorder;

  final DatabaseHelper databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    Map<String, dynamic>? employeeData = await databaseHelper.getEmployeeById(999);

    if (employeeData != null) {
      setState(() {
        payPeriod = employeeData['payPeriod'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dText = Theme.of(context).textTheme;
    String localizedPayPeriod;
    switch (payPeriod) {
      case 'weekly':
        localizedPayPeriod = AppLocalizations.of(context)!.weekly;
        break;
      case 'monthly':
        localizedPayPeriod = AppLocalizations.of(context)!.monthly;
        break;
      case 'hourly':
        localizedPayPeriod = AppLocalizations.of(context)!.hourly;
        break;
      case 'semiMonthly':
        localizedPayPeriod = AppLocalizations.of(context)!.semiMonthly;
        break;
      default:
        localizedPayPeriod = ''; // Default or handle unknown payPeriod
        break;
    }
    // Map for scan time labels
    final Map<int, String> scanTimeLabels = {
      1: AppLocalizations.of(context)!.faster,
      3: AppLocalizations.of(context)!.precious,
    };
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.settings),
      body: Column(
        children: [
          ListTile(
            leading: Image.asset('assets/icons/Group_189.png', width: 25.0, height: 25.0),
            title: Text(AppLocalizations.of(context)!.payPeriod, style: dText.bodyLarge),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(localizedPayPeriod, style: dText.bodyLarge),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.black,
                  size: 20,
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PayPeriod(
                    empID: 999,
                  ),
                ),
              );
            },
          ),
          Divider(color: Colors.grey.shade200, thickness: 1),

          ListTile(
            leading: Image.asset('assets/icons/att_new.png', width: 25.0, height: 25.0),
            title: Text(AppLocalizations.of(context)!.salaryRules, style: dText.bodyLarge),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context)!.list, style: dText.bodyLarge),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.black,
                  size: 20,
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Rules(
                    empID: 999,
                  ),
                ),
              );
            },
          ),
          Divider(color: Colors.grey.shade200, thickness: 1),

          /// New camera capture time input field with global controller
          ListTile(
            leading: Image.asset('assets/icons/att_new.png', width: 25.0, height: 25.0),
            title: Text(AppLocalizations.of(context)!.scanMood, style: dText.bodyLarge),
            trailing: SizedBox(
              width: 80.w, // Adjust width based on your design needs
              child: DropdownButton<int>(
                value: _selectedScanTime, // The selected value from dropdown
                onChanged: (int? newValue) async {
                  _selectedScanTime = newValue!;
                  // Update the global controller or any other state as needed
                  //globalScanTimeController.text = _selectedScanTime.toString();
                  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
                  sharedPreferences.setInt('scanTime', _selectedScanTime);
                  LocalData.scanTime = _selectedScanTime;
                  setState(() {});
                },
                items: [1, 3].map<DropdownMenuItem<int>>((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text(
                      scanTimeLabels[value]!,
                      style: dText.bodyLarge,
                    ),
                  );
                }).toList(),
                isExpanded: true,
                underline: Container(),
              ),
            ),
          ),
          Divider(color: Colors.grey.shade200, thickness: 1),

          /// New camera capture time input field with global controller
          if (isBluetooth)
            ListTile(
              leading: Image.asset('assets/icons/Group_189.png', width: 25.0, height: 25.0),
              title: Text(AppLocalizations.of(context)!.printBorder, style: dText.bodyLarge),
              trailing: SizedBox(
                width: 80.w,
                child: DropdownButton<bool>(
                  elevation: 1,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  value: _printBorder,
                  onChanged: (bool? newValue) async {
                    setState(() {
                      _printBorder = newValue!;
                    });

                    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
                    sharedPreferences.setBool('printBorder', _printBorder);

                    // Update any other necessary state or global variables
                    LocalData.printBorder = _printBorder;
                  },
                  items: [
                    DropdownMenuItem<bool>(
                      value: true, // "Yes"
                      child: Text(AppLocalizations.of(context)!.yes, style: dText.bodyLarge),
                    ),
                    DropdownMenuItem<bool>(
                      value: false, // "No"
                      child: Text(AppLocalizations.of(context)!.no, style: dText.bodyLarge),
                    ),
                  ],
                  isExpanded: true,
                  underline: Container(), // Removes the underline
                ),
              ),
            ),
          if (isBluetooth) Divider(color: Colors.grey.shade200, thickness: 1),

          if (isBluetooth)
            ListTile(
              leading: Image.asset('assets/icons/model.png', width: 25.0, height: 25.0),
              title: Text(AppLocalizations.of(context)!.paySlipModel, style: dText.bodyLarge),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppLocalizations.of(context)!.modelList, style: dText.bodyLarge),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black,
                    size: 20,
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SelectModel()),
                );
              },
            ),
          if (isBluetooth)
            Divider(
              color: Colors.grey.shade200,
              thickness: 1,
            ),
          ListTile(
            dense: true,
            leading: Image.asset('assets/icons/Group_189.png', width: 25.0, height: 25.0),
            title: Text(AppLocalizations.of(context)!.exportTo, style: dText.bodyLarge),
            trailing: Text(
                '${AppLocalizations.of(context)!.storage}/${AppLocalizations.of(context)!.download}',
                style: dText.bodySmall),
          ),
          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
          ),
        ],
      ),
    );
  }
}
