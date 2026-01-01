import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../default/app_bar.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../database/attendance_db.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ModifyPayData extends StatefulWidget {
  final int employeeIndex;

  ModifyPayData({Key? key, required this.employeeIndex}) : super(key: key);

  @override
  State<ModifyPayData> createState() => _ModifyPayDataState();
}

class _ModifyPayDataState extends State<ModifyPayData> {
  final Map<String, TextEditingController> dynamicControllers = {};
  List<Map<String, dynamic>> dynamicFields = [];
  Map<String, dynamic>? employeeDetails = {};
  Map<String, String> optionHeaders = {}; // Store the option headers
  final DatabaseHelper dbHelper = DatabaseHelper();
  int? containerId;

  @override
  void initState() {
    super.initState();
    _loadDynamicFields();
  }

  String _translateOption(String option, BuildContext context) {
    switch (option) {
      case 'name':
        return AppLocalizations.of(context)!.name;
      case 'normalOvertime':
        return AppLocalizations.of(context)!.normalOvertime;
      case 'weekendOvertime':
        return AppLocalizations.of(context)!.weekendOvertime;
      case 'holidayOvertime':
        return AppLocalizations.of(context)!.holidayOvertime;
      case 'lateCount':
        return AppLocalizations.of(context)!.lateCount;
      case 'earlyDepartureCount':
        return AppLocalizations.of(context)!.earlyDepartureCount;
      case 'totalLatenessHours':
        return AppLocalizations.of(context)!.totalLatenessHours;
      case 'missedPunch':
        return AppLocalizations.of(context)!.missedPunch;
      case 'noReasonFull':
        return AppLocalizations.of(context)!.noReasonFull;
      case 'standardPay':
        return AppLocalizations.of(context)!.standardPay;
      case 'overtimePay':
        return AppLocalizations.of(context)!.overtimePay;
      case 'grandTotalPay':
        return AppLocalizations.of(context)!.grandtotalPay;
      default:
        return option;
    }
  }

  Future<void> _loadDynamicFields() async {
    try {
      // Retrieve the main container ID
      containerId = await _getContainerId();

      // Load option headers (field metadata)
      await _loadOptionHeaders(containerId!);

      // Initialize dynamic fields and controllers
      setState(() {
        dynamicFields.clear();
        dynamicControllers.clear();

        for (var entry in optionHeaders.entries) {
          String label = entry.value; // The field name
          dynamicFields.add({'label': label, 'value': ''});
          dynamicControllers[label] = TextEditingController(); // Create controller for each field
        }
      });

      // Load data from the database
      await _loadDatabaseData(containerId!);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading dynamic fields: $e');
      }
    }
  }

  Future<List<Map<String, dynamic>>> getIdNames() async {
    final db = await dbHelper.database;
    return await db.query(
      'headerTable',
      columns: ['id_name', 'id_index'],
    );
  }

  Future<int> _getContainerId() async {
    // Retrieve container ID from SharedPreferences or database
    final prefs = await SharedPreferences.getInstance();
    int? savedId = prefs.getInt('selectedContainerId');
    if (savedId == null) {
      throw Exception("Container ID not found.");
    }
    containerId = savedId;
    return savedId;
  }

  Future<void> _loadDatabaseData(int containerId) async {
    final DatabaseHelper databaseHelper = DatabaseHelper();

    // Retrieve pay details for the employee
    final List<Map<String, dynamic>> payDetailsResults =
        await databaseHelper.getPayDetailsByEmpId(widget.employeeIndex);

    // Retrieve additional employee data
    final Map<String, dynamic>? employeeDetailsResult = await databaseHelper.getEmployeeById(widget.employeeIndex);

    // Check if employeeDetails exists
    if (employeeDetailsResult != null) {
      employeeDetails = employeeDetailsResult;
    } else {
      debugPrint("No employee details found for index: ${widget.employeeIndex}");
    }

    // Load header options based on containerId and option_id
    await _loadOptionHeaders(containerId);

    // Retrieve additional values from _valueTable
    final List<Map<String, dynamic>> valueTableResults =
        await databaseHelper.getValueTableByEmpId(widget.employeeIndex, containerId);

    // Combine all data into dynamic fields
    setState(() {
      // Populate employee details
      if (employeeDetails != null) {
        for (var field in dynamicFields) {
          final label = field['label'];
          if (employeeDetails!.containsKey(label)) {
            dynamicControllers[label]?.text = employeeDetails![label]?.toString() ?? '';
          }
        }
      }

      // Populate pay details data
      if (payDetailsResults.isNotEmpty) {
        final Map<String, dynamic> payDetails = payDetailsResults.first;
        for (var field in dynamicFields) {
          final label = field['label'];
          if (payDetails.containsKey(label)) {
            dynamicControllers[label]?.text = payDetails[label]?.toString() ?? '';
          }
        }
      }

      // Populate value table data
      for (var valueEntry in valueTableResults) {
        final idIndex = valueEntry['id_index'];
        final header = optionHeaders['$idIndex']; // Map id_index to label
        if (header != null && dynamicControllers.containsKey(header)) {
          dynamicControllers[header]?.text = valueEntry['value'] ?? '';
        }
      }
    });
  }

  // Method to load headers based on containerId and option_id
  Future<void> _loadOptionHeaders(int containerId) async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    final List<Map<String, dynamic>> options = await databaseHelper.getOptionsById(containerId);

    // Populate the header names map
    setState(() {
      for (var option in options) {
        final optionId = option['option_id'];
        final optionName = option['option_name'];
        final headerName = option['id_name'] ?? ''; // Get the header name

        // Store the header name mapped by the option_id
        optionHeaders['$optionId'] = headerName;
      }
    });
  }

  Future<void> _saveData() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();

    // Save the pay details in the `_payDetailsTable`
    final Map<String, String> payDetailsData = {};
    dynamicControllers.forEach((key, controller) {
      if ([
        "standardPay",
        "overtimePay",
        "grandTotalPay",
        "normalOvertime",
        "weekendOvertime",
        "holidayOvertime",
        "lateCount",
        "earlyDepartureCount",
        "totalLatenessHours",
        "missedPunch",
        "noReasonFull",
        "date"
      ].contains(key)) {
        payDetailsData[key] = controller.text;
      }
    });

    if (payDetailsData.isNotEmpty) {
      await databaseHelper.insertOrUpdatePayDetails({
        'empId': widget.employeeIndex,
        ...payDetailsData,
      });
    }

    // Save additional field values in `_valueTable`
    for (var field in dynamicFields) {
      final label = field['label'];
      final controller = dynamicControllers[label];
      if (controller != null) {
        final header = await databaseHelper.getHeaderByName(label);
        if (header != null) {
          await databaseHelper.insertOrUpdateValueTable({
            'empId': widget.employeeIndex,
            'id_index': header['id_index'],
            'value': controller.text.trim(),
            'mainContainerId': containerId!
          });
        }
      }
    }

    DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.dataSavedSuccessfully);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.modifyPayData),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: dynamicFields.isNotEmpty
              ? ListView(
                  children: dynamicFields.map((field) {
                    final label = field['label'];
                    final headerName = optionHeaders['$label']; // Get the header name from optionHeaders
                    return inputField(_translateOption(label, context), dynamicControllers[label]!, headerName);
                  }).toList(),
                )
              : Center(
                  child: Text(
                    "Select Model From Setting First",
                    style: bodySmall,
                  ),
                ),
        ),
        bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
          child: dynamicFields.isNotEmpty ? PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: _saveData,
              tittleText: Text(AppLocalizations.of(context)!.update)):SizedBox(),
        ));
  }

  Widget inputField(String label, TextEditingController controller, String? headerName) {
    // Check if the label belongs to employeeDetails
    bool isEmployeeDetailField = dynamicFields.any((field) {
      return field['label'] == label && employeeDetails?.containsKey(label) == true;
    });

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headerName != null && headerName.isNotEmpty)
            Text(
              headerName, // Display the header name
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          TextField(
            controller: controller,
            enabled: !isEmployeeDetailField, // Disable if it's an employee detail field
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.never,
            ),
          ),
        ],
      ),
    );
  }
}
