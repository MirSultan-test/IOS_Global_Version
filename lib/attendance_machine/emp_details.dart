import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/calculation/attendance_display_page.dart';
import 'package:com.grozziie.printer/attendance_machine/emp_list.dart';
import 'package:com.grozziie.printer/attendance_machine/pay_period.dart';
import 'package:com.grozziie.printer/attendance_machine/ruleslist.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:jiffy/jiffy.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../default/app_bar.dart';
import 'database/attendance_db.dart';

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
    Map<String, dynamic>? employeeData =
        await databaseHelper.getEmployeeById(widget.employeeIndex);

    if (employeeData != null) {
      setState(() {
        this.employeeData = employeeData;

        // Initialize text controllers with employee data
        nameController.text = employeeData['name'] ?? '';
        idController.text = employeeData['employeeId'].toString();

        salaryController.text =
            ((double.tryParse(employeeData['salary'] ?? '0') ?? 0) +
                    (double.tryParse(employeeData['otherSalary'] ?? '0') ?? 0))
                .toString();

        //workingDayController.text = employeeData['hourlyRate'] ?? '';
        selectedShift.text = employeeData['shift'] ?? 'Morning';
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
        await databaseHelper.insertOrUpdateEmployee(
            context, updatedEmployeeData);

        Toaster.success(
          AppLocalizations.of(context)!.employeeDataAddedSuccessfully,
        );

        isEditing = false;

        Navigator.of(context).pop();
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => EmpList(),
            ));

      } catch (e) {
        Toaster.error(e.toString());
      }
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedImageFile = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (employeeData == null) {
      return Scaffold(
        appBar: appBar2(AppLocalizations.of(context)!.employee, context),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    DateTime now = DateTime.now();
    String month =
        DateFormat('MMMM', Localizations.localeOf(context).toString())
            .format(now);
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
        localizedPayPeriod = ''; // Default or handle unknown payPeriod
        break;
    }

    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.employee, context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.symmetric(horizontal: 5),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 30),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.grey[
                                    200], // Set your desired background color here
                                backgroundImage:
                                    AssetImage('assets/icons/profilepic.png'),
                                radius: 55,
                              )
                              // Positioned(
                              //   bottom: 0,
                              //   right: 0,
                              //   child: InkWell(
                              //     onTap: _pickImage,
                              //     child: CircleAvatar(
                              //       backgroundColor:
                              //           Theme.of(context).primaryColor,
                              //       child: const Icon(
                              //         Icons.camera_alt,
                              //         color: Colors.white,
                              //       ),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 25.h),
                          Text(
                            '${employeeData!['name']}',
                            style: TextStyle(
                                fontSize: 24.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10.h),
                        ],
                      ),
                    )
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // January 01
                    Expanded(
                      flex: 1,
                      child: Container(
                        // width: 150.h,
                        height: 115.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        //padding: EdgeInsets.all(16),
                        margin: REdgeInsets.all(8),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 15, horizontal: 8),
                              decoration: const BoxDecoration(
                                color: Color(0xFF004368),
                                borderRadius: BorderRadius.vertical(
                                    bottom: Radius.zero,
                                    top: Radius.circular(8)),
                              ),
                              child: Center(
                                child: Text(
                                  month,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  color: Color(0xFF004368),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 36.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Working Hours and Over Time in the same container
                    Expanded(
                      flex: 2,
                      child: Container(
                        // width: 190.h,
                        height: 115.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: REdgeInsets.all(16),
                        margin: REdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            // Working Hours
                            Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Color(0xFFccd9e1),
                                  ),
                                  padding: REdgeInsets.all(10),
                                  child: Image.asset(
                                    'assets/icons/Vector.png',
                                    width: 25.0,
                                    height: 25.0,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppLocalizations.of(context)!.workingDay,
                                  style: const TextStyle(
                                    color: Color(0xFF004368),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppLocalizations.of(context)!.hours,
                                  style: TextStyle(
                                    color: Color(0xFF004368),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 2), // Spacing between columns
                            // Over Time
                            Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Color(0xFFccd9e1),
                                  ),
                                  padding: REdgeInsets.all(10),
                                  child: Image.asset(
                                    'assets/icons/Vector-1.png',
                                    width: 25.0,
                                    height: 25.0,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppLocalizations.of(context)!.overTimeFixed,
                                  style: TextStyle(
                                    color: Color(0xFF004368),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppLocalizations.of(context)!.hours,
                                  style: TextStyle(
                                    color: Color(0xFF004368),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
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
                const SizedBox(height: 10),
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
                Divider(color: Colors.grey.shade200, thickness: 1),
                _buildDetailTile(
                  icon: Image.asset(
                    'assets/icons/emp3.png',
                    width: 25.0,
                    height: 25.0,
                  ),
                  title: AppLocalizations.of(context)!.salary,
                  child: _buildEditableText(
                    context: context,
                    controller: salaryController,
                    enabled: false,
                  ),
                ),
                Divider(color: Colors.grey.shade200, thickness: 1),
                _buildDetailTile(
                  icon: Image.asset(
                    'assets/icons/emp193.png',
                    width: 25.0,
                    height: 25.0,
                  ),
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
                  dense: true,
                  contentPadding:
                      REdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
                  horizontalTitleGap: 0.0,
                  leading: Image.asset(
                    'assets/icons/Group_189.png',
                    width: 25.0,
                    height: 25.0,
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.payPeriod,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localizedPayPeriod),
                      const SizedBox(
                        width: 10,
                      ),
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
                  dense: true,
                  contentPadding:
                      REdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
                  horizontalTitleGap: 0.0,
                  leading: Image.asset(
                    'assets/icons/att_new.png',
                    width: 25.0,
                    height: 25.0,
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.salaryRules,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppLocalizations.of(context)!.list),
                      SizedBox(
                        width: 10,
                      ),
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
                const SizedBox(height: 70),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 3,
                        child: ElevatedButton(
                          onPressed: () {
                            var now = DateTime.now();
                            var month = Jiffy(now).MMMM;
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
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 7, horizontal: 16),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.pastData,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isEditing)
                        SizedBox(
                          width: MediaQuery.of(context).size.width / 3,
                          child: ElevatedButton(
                            onPressed: _saveEmployeeData,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                  horizontal: 20), // Adjust padding as needed
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.update,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          width: MediaQuery.of(context).size.width / 3,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isEditing = true;
                              });
                              // Navigator.of(context).pop(); // Close dialog,
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                  horizontal: 16), // Adjust padding as needed
                              backgroundColor: Color(0xFFFFFFFF),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.edit,
                              style: const TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF004368),
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              ],
            ),
          ),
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
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: TextStyle(
                fontSize: 16, color: enabled ? Colors.black : Colors.grey),
          ),
        ),
        if (suffix != null)
          Expanded(
            child: TextField(
              controller: suffix,
              enabled: enabled,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: TextStyle(
                  fontSize: 16, color: enabled ? Colors.black : Colors.grey),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // Fixed width for the icon
          Container(
            width: 25,
            child: icon,
          ),
          const SizedBox(width: 16.0),
          // Title with a flexible width
          Expanded(
            child: Container(
              alignment: Alignment.centerLeft,
              width: double.infinity, // Ensures it takes up all available space
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign
                    .right, // Align text to the right within its container
              ),
            ),
          ),
          const SizedBox(width: 16.0),
          // The child is centered within its container
          Padding(
            padding: const EdgeInsets.all(0),
            child: Container(
              alignment: Alignment.center,
              width: 100.h,
              child: child,
            ),
          ),
        ],
      ),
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
      'Morning': AppLocalizations.of(context)!
          .morning, // Localized string for "Morning"
      'Night':
          AppLocalizations.of(context)!.night, // Localized string for "Night"
    };

    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: controller.text,
        icon: const Icon(Icons.arrow_drop_down),
        onChanged: enabled
            ? (newValue) {
                setState(() {
                  controller.text = newValue!;
                });
              }
            : null,
        items: items
            .map<DropdownMenuItem<String>>(
              (String value) => DropdownMenuItem<String>(
                value: value,
                child: Row(
                  children: [
                    Text(localizedItems[value] ?? value), // Use localized value
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            )
            .toList(),
        isExpanded: true,
      ),
    );
  }
}
