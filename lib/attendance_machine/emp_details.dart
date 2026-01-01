import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/calculation/attendance_display_page.dart';
import 'package:com.grozziie.printer/attendance_machine/pay_period.dart';
import 'package:com.grozziie.printer/attendance_machine/ruleslist.dart';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:jiffy/jiffy.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../common_function/style/app_bar/app_bar.dart';
import '../common_function/style/button/primary_button.dart';
import '../default/app_bar.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import '../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'database/attendance_db.dart';
import 'emp_list.dart';

class EmpDetails extends StatefulWidget {
  final int employeeIndex;

  const EmpDetails({super.key, required this.employeeIndex});

  @override
  State<EmpDetails> createState() => _EmpDetailsState();
}

class _EmpDetailsState extends State<EmpDetails> {
  Map<String, dynamic>? employeeData;
  File? selectedImageFile;
  bool isEditing = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController salaryController = TextEditingController();
  TextEditingController otherSalaryController = TextEditingController();
  TextEditingController overtimeController = TextEditingController();
  TextEditingController selectedShift = TextEditingController();
  TextEditingController _selectedStatus = TextEditingController();
  String payPeriod = '';

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    Map<String, dynamic>? employeeData = await databaseHelper.getEmployeeById(widget.employeeIndex);

    if (employeeData != null) {
      setState(() {
        this.employeeData = employeeData;

        // Initialize text controllers with employee data
        nameController.text = employeeData['name'] ?? '';
        idController.text = employeeData['employeeId'].toString();

        salaryController.text = ((double.tryParse(employeeData['salary'] ?? '0') ?? 0) +
                (double.tryParse(employeeData['otherSalary'] ?? '0') ?? 0))
            .toString();

        //workingDayController.text = employeeData['hourlyRate'] ?? '';
        final shiftValue = employeeData['shift'];
        if (shiftValue == 'Morning') {
          selectedShift.text = AppLocalizations.of(context)!.morning;
        } else if (shiftValue == 'Night') {
          selectedShift.text = AppLocalizations.of(context)!.night;
        } else {
          selectedShift.text = AppLocalizations.of(context)!.morning; // default fallback
        }
        _selectedStatus.text = employeeData['status'] ?? 'Active';
        payPeriod = employeeData['payPeriod'] ?? '';
      });
    }
  }

  Future<void> _saveEmployeeData() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();

    if (employeeData != null) {
      // Create a new map without the 'id' field
      Map<String, dynamic> updatedEmployeeData = {
        'name': nameController.text,
        'employeeId': idController.text,
        // 'salary': salaryController.text,
        // 'otherSalary': otherSalaryController.text,
        //'hourlyRate': workingDayController.text,
        'status': _selectedStatus.text,
        //'overtime': overtimeController.text,
        'shift': selectedShift.text,
      };

      try {
        await databaseHelper.insertOrUpdateEmployee(context, updatedEmployeeData);

        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.employeeDataAddedSuccessfully);

        setState(() {
          isEditing = false;
        });

        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EmpList(),
          ),
        );
      } catch (e) {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
      }
    }
  }

  final ValueNotifier<String?> localizedItemsValue = ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    if (employeeData == null) {
      return Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.employee),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    DateTime now = DateTime.now();
    String month = DateFormat('MMMM', Localizations.localeOf(context).toString()).format(now);
    String day = now.day.toString(); // Get day of the month

    String localizedPayPeriod;
    switch (payPeriod) {
      case 'weekly':
        localizedPayPeriod = AppLocalizations.of(context)!.weekly;
        break;
      case 'monthly':
        localizedPayPeriod = AppLocalizations.of(context)!.monthly;
        break;
      default:
        localizedPayPeriod = '';
        break;
    }

    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.employee),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingMd),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                              backgroundColor: Colors.grey[200],
                              backgroundImage: AssetImage('assets/icons/profilepic.png'),
                              radius: 55)
                        ],
                      ),
                    ],
                  ),
                  SizedBox(width: DSizes.spaceBtwItems),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 25.h),
                        Text(
                          '${employeeData!['name']}',
                          style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10.h),
                      ],
                    ),
                  )
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // January 01
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 120.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        //spacing: DSizes.spaceBtwItems,
                        children: [
                          Container(
                            height: 50,
                            decoration: const BoxDecoration(
                                color: DColors.primary,
                                borderRadius:
                                    BorderRadius.vertical(bottom: Radius.zero, top: Radius.circular(8))),
                            child: Center(
                                child: Text(month,
                                    style: TextStyle(
                                        color: DColors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                          ),
                          Text(day,
                              //textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: DColors.primary, fontWeight: FontWeight.bold, fontSize: 48)),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 10),

                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 120.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            // Working Hours
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10), color: Color(0xFFccd9e1)),
                                  child: Image.asset(
                                    'assets/icons/Vector.png',
                                    width: 50.0,
                                    height: 50.0,
                                  ),
                                ),
                                Text(AppLocalizations.of(context)!.workingDay,
                                    style:
                                        Theme.of(context).textTheme.bodySmall!.apply(color: DColors.primary)),
                                Text(
                                  AppLocalizations.of(context)!.hours,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(color: DColors.primary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),

                            // Over Time
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10), color: Color(0xFFccd9e1)),
                                  child: Image.asset('assets/icons/Vector-1.png', width: 50, height: 50),
                                ),
                                Text(
                                  AppLocalizations.of(context)!.overTimeFixed,
                                  style: Theme.of(context).textTheme.bodySmall!.apply(color: DColors.primary),
                                ),
                                Text(
                                  AppLocalizations.of(context)!.hours,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(color: DColors.primary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              _buildDetailTile(
                icon: Image.asset(
                  'assets/icons/emp22.png',
                  width: 25.0,
                  height: 25.0,
                ),
                title: AppLocalizations.of(context)!.employeeID,
                child: _buildEditableText(
                  context: context,
                  controller: idController,
                  enabled: false,
                ),
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),
              _buildDetailTile(
                icon: Image.asset(
                  'assets/icons/Vector-2.png',
                  width: 25.0,
                  height: 25.0,
                ),
                title: AppLocalizations.of(context)!.employeeName,
                child: _buildEditableText(
                  context: context,
                  controller: nameController,
                  enabled: isEditing,
                ),
              ),
              // Divider(color: Colors.grey.shade200, thickness: 1),
              // _buildDetailTile(
              //   icon: Image.asset('assets/icons/emp3.png'),
              //   title: AppLocalizations.of(context)!.salary,
              //   child: _buildEditableText(
              //     context: context,
              //     controller: salaryController,
              //     enabled: false,
              //   ),
              // ),
              Divider(color: Colors.grey.shade200, thickness: 1),
              _buildDetailTile(
                icon: Image.asset('assets/icons/emp193.png'),
                title: AppLocalizations.of(context)!.shift,
                child: _buildDropdown(
                  context: context,
                  controller: selectedShift,
                  enabled: isEditing,
                  items: ['Morning', 'Night'],
                ),
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),
              ListTile(
                contentPadding: EdgeInsets.all(0),
                leading: Image.asset('assets/icons/Group_189.png', width: 24.0, height: 24.0),
                title: Text(
                  AppLocalizations.of(context)!.payPeriod,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(localizedPayPeriod, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(width: 10),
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
                      builder: (context) => PayPeriod(
                        empID: widget.employeeIndex,
                      ),
                    ),
                  );
                },
              ),
              Divider(color: Colors.grey.shade200, thickness: 1),
              ListTile(
                contentPadding: EdgeInsets.all(0),
                leading: Image.asset(
                  'assets/icons/att_new.png',
                  width: 24.0,
                  height: 24.0,
                ),
                title: Text(AppLocalizations.of(context)!.salaryRules,
                    style: Theme.of(context).textTheme.bodyLarge),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.list, style: Theme.of(context).textTheme.bodyLarge),
                    SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.black,
                      size: 20,
                    ),
                  ],
                ),
                onTap: () async {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Rules(
                        empID: widget.employeeIndex,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 10),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //     children: [
              //       SizedBox(
              //         width: MediaQuery.of(context).size.width / 3,
              //         child: ElevatedButton(
              //           onPressed: () {
              //             var month = Jiffy.now().MMMM;
              //             Navigator.push(
              //               context,
              //               MaterialPageRoute(
              //                 builder: (context) => AttendanceDisplayPage(
              //                   empID: widget.employeeIndex,
              //                   month: month.toString(),
              //                 ),
              //               ),
              //             );
              //           },
              //           style: ElevatedButton.styleFrom(
              //             padding: const EdgeInsets.symmetric(
              //                 vertical: 7, horizontal: 16),
              //           ),
              //           child: Text(
              //             AppLocalizations.of(context)!.pastData,
              //             style: const TextStyle(
              //                 fontSize: 18, fontWeight: FontWeight.bold),
              //           ),
              //         ),
              //       ),
              //       const SizedBox(width: 8),
              //       if (isEditing)
              //         SizedBox(
              //           width: MediaQuery.of(context).size.width / 3,
              //           child: ElevatedButton(
              //             onPressed: _saveEmployeeData,
              //             style: ElevatedButton.styleFrom(
              //               padding: const EdgeInsets.symmetric(
              //                   vertical: 7,
              //                   horizontal: 20), // Adjust padding as needed
              //             ),
              //             child: Text(
              //               AppLocalizations.of(context)!.update,
              //               style: const TextStyle(
              //                   fontSize: 18, fontWeight: FontWeight.bold),
              //             ),
              //           ),
              //         )
              //       else
              //         SizedBox(
              //           width: MediaQuery.of(context).size.width / 3,
              //           child: ElevatedButton(
              //             onPressed: () {
              //               setState(() {
              //                 isEditing = true;
              //               });
              //               // Navigator.of(context).pop(); // Close dialog,
              //             },
              //             style: ElevatedButton.styleFrom(
              //               padding: const EdgeInsets.symmetric(
              //                   vertical: 7,
              //                   horizontal: 16), // Adjust padding as needed
              //               backgroundColor: Color(0xFFFFFFFF),
              //             ),
              //             child: Text(
              //               AppLocalizations.of(context)!.edit,
              //               style: const TextStyle(
              //                   fontSize: 18,
              //                   color: Color(0xFF004368),
              //                   fontWeight: FontWeight.bold),
              //             ),
              //           ),
              //         ),
              //     ],
              //   ),
              // )
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: () {
                    var month = Jiffy.now().MMMM;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttendanceDisplayPage(
                          empID: widget.employeeIndex,
                          month: month.toString(),
                        ),
                      ),
                    );
                  },
                  tittleText: Text(AppLocalizations.of(context)!.pastData),
                ),
              ),
            ),
            const SizedBox(width: 16),
            if (isEditing)
              Flexible(
                child: PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: _saveEmployeeData,
                  tittleText: Text(AppLocalizations.of(context)!.update),
                ),
              )
            else
              Flexible(
                child: CancelButton(
                  height: DSizes.buttonHeight,
                  onPressed: () async {
                    setState(() {
                      isEditing = true;
                    });
                  },
                  tittle: AppLocalizations.of(context)!.edit,
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildEditableText({
    required BuildContext context,
    required TextEditingController controller,
    TextEditingController? suffix,
    required bool enabled,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            decoration: const InputDecoration(
              floatingLabelBehavior: FloatingLabelBehavior.never,
            ),
            style: TextStyle(fontSize: 16, color: enabled ? Colors.black : Colors.grey),
          ),
        ),
        if (suffix != null)
          Expanded(
            child: TextField(
              controller: suffix,
              enabled: enabled,
              decoration: const InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
              style: TextStyle(
                fontSize: 16,
                color: enabled ? Colors.black : Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildDetailTile({
    required Widget icon,
    required String title,
    required Widget child,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // Fixed width for the icon
        SizedBox(width: 24, child: icon),
        const SizedBox(width: DSizes.spaceBtwItems),

        Expanded(flex: 1, child: Text(title, style: context.bodyMedium)),

        Expanded(flex: 1, child: child),
      ],
    );
  }

  Widget _buildDropdown({
    required BuildContext context,
    required TextEditingController controller,
    required bool enabled,
    required List<String> items,
  }) {
    // Create a map for localization
    final Map<String, String> localizedItems = {
      'Morning': AppLocalizations.of(context)!.morning, // Localized string for "Morning"
      'Night': AppLocalizations.of(context)!.night, // Localized string for "Night"
    };

    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        items: items
            .map<DropdownItem<String>>(
              (String value) => DropdownItem<String>(
                value: value,
                child: Row(
                  children: [
                    Text(
                      localizedItems[value] ?? value,
                    ), // Use localized value
                  ],
                ),
              ),
            )
            .toList(),
        valueListenable: localizedItemsValue,
        onChanged: enabled
            ? (newValue) {
                setState(() {
                  controller.text = newValue!;
                  localizedItemsValue.value = newValue;
                });
              }
            : null,
        hint: Text(
          controller.text,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        underline: SizedBox(),
        buttonStyleData: ButtonStyleData(
          height: 50,
          width: MediaQuery.of(context).size.width / 2,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(Icons.arrow_drop_down),
          iconSize: 20,
          iconEnabledColor: Colors.black,
          iconDisabledColor: Colors.grey,
        ),
        dropdownStyleData: DropdownStyleData(
          width: MediaQuery.of(context).size.width / 2,
          maxHeight: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey),
            color: Colors.white,
          ),
          scrollbarTheme: ScrollbarThemeData(
            radius: const Radius.circular(40),
            thickness: MaterialStateProperty.all<double>(6),
            thumbVisibility: MaterialStateProperty.all<bool>(true),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 20),
          selectedMenuItemBuilder: null,
        ),
      ),
    );
  }
}
