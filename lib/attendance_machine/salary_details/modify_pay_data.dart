import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../default/app_bar.dart';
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
    switch (option.trim()) {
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
          dynamicControllers[label] = TextEditingController();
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
        payDetailsData[key] = controller.text.trim();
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
        final header = await databaseHelper.getHeaderByName(label.trim()); // Trim header name before use
        if (header != null) {
          await databaseHelper.insertOrUpdateValueTable({
            'empId': widget.employeeIndex,
            'id_index': header['id_index'], // Use the `id_index` from `_headerTable`
            'value': controller.text.trim(), // Trim input before saving
            'mainContainerId': containerId!
          });
        }
      }
    }

    Toaster.success(AppLocalizations.of(context)!.dataSavedSuccessfully);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: appBar2(AppLocalizations.of(context)!.modifyPayData, context),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: dynamicFields.map((field) {
              final label = field['label'];
              final headerName = optionHeaders['$label']; // Get the header name from optionHeaders
              return inputField(_translateOption(label, context), dynamicControllers[label]!, headerName);
            }).toList(),
          ),
        ),
        /*floatingActionButton: FloatingActionButton(
          backgroundColor: Theme.of(context).primaryColor,
          onPressed: _saveData,
          child: const Icon(Icons.save),
        ),*/
        bottomNavigationBar:  Padding(
          padding: REdgeInsets.all(20.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveData,
              style: ElevatedButton.styleFrom(
                padding: REdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xff004368)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.save,
                style: TextStyle(fontSize: 18.sp, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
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
            ),
          ),
        ],
      ),
    );
  }
}