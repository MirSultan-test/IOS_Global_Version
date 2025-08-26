// import 'package:com.grozziie.printer/default/toaster.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../default/app_bar.dart';
// import '../database/attendance_db.dart';
// import 'database/insert_local_data_class.dart';
// import 'model/local_widget_container_model.dart';
//
// class ModifyPayDataManual extends StatefulWidget {
//   final int employeeIndex;
//
//   ModifyPayDataManual({Key? key, required this.employeeIndex}) : super(key: key);
//
//   @override
//   State<ModifyPayDataManual> createState() => _ModifyPayDataManualState();
// }
//
// class _ModifyPayDataManualState extends State<ModifyPayDataManual> {
//   final Map<String, TextEditingController> dynamicControllers = {};
//   List<Map<String, dynamic>> dynamicFields = [];
//   Map<String, dynamic>? employeeDetails = {};
//   Map<String, String> optionHeaders = {}; // Store the option headers
//
//   int? containerId;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadDynamicFields();
//   }
//
//   Future<void> _loadDynamicFields() async {
//     try {
//       // Retrieve the main container ID
//       containerId = await _getContainerId();
//
//       // Retrieve all widget containers for the given ID
//       List<WidgetContainerModelClass2> widgetContainers =
//           await LocalDataBaseSave2.retrieveAllWidgetContainers2(containerId!);
//
//       if (widgetContainers.isNotEmpty) {
//         // Populate dynamic fields and initialize controllers
//         setState(() {
//           for (var widgetData in widgetContainers) {
//             if (widgetData.type == 'Text') {
//               final contentData = widgetData.contentData;
//               dynamicFields.add({'label': contentData, 'value': ''});
//               dynamicControllers[contentData] = TextEditingController();
//             }
//           }
//         });
//
//         // Load data from database and populate controllers
//         await _loadDatabaseData(containerId!); // Pass the containerId for fetching options
//       } else {
//         if (kDebugMode) {
//           print('No dynamic fields found for Main Container ID: $containerId');
//         }
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('Error loading dynamic fields: $e');
//       }
//     }
//   }
//
//   Future<int> _getContainerId() async {
//     // Retrieve container ID from SharedPreferences or database
//     final prefs = await SharedPreferences.getInstance();
//     int? savedId = prefs.getInt('selectedContainerId');
//     if (savedId == null) {
//       throw Exception("Container ID not found.");
//     }
//     return savedId;
//   }
//
//   Future<void> _loadDatabaseData(int containerId) async {
//     final DatabaseHelper databaseHelper = DatabaseHelper();
//
//     // Retrieve pay details for the employee
//     final List<Map<String, dynamic>> payDetailsResults =
//         await databaseHelper.getPayDetailsByEmpId(widget.employeeIndex);
//
//     // Retrieve additional employee data
//     employeeDetails = await databaseHelper.getEmployeeById(widget.employeeIndex);
//
//     // Load header options based on containerId and option_id
//     await _loadOptionHeaders(containerId);
//
//     // Retrieve additional values from _valueTable
//     final List<Map<String, dynamic>> valueTableResults =
//         await databaseHelper.getValueTableByEmpId(widget.employeeIndex, containerId);
//
//     // Combine all data into dynamic fields
//     setState(() {
//       // Populate pay details data
//       if (payDetailsResults.isNotEmpty) {
//         final Map<String, dynamic> payDetails = payDetailsResults.first;
//         for (var field in dynamicFields) {
//           final label = field['label'];
//           if (payDetails.containsKey(label)) {
//             dynamicControllers[label]?.text = payDetails[label]?.toString() ?? '';
//           }
//         }
//       }
//
//       // Populate value table data
//       for (var valueEntry in valueTableResults) {
//         final idIndex = valueEntry['id_index'];
//         final header = optionHeaders['$idIndex']; // Map id_index to label
//         if (header != null && dynamicControllers.containsKey(header)) {
//           dynamicControllers[header]?.text = valueEntry['value'] ?? '';
//         }
//       }
//     });
//   }
//
//   // Method to load headers based on containerId and option_id
//   Future<void> _loadOptionHeaders(int containerId) async {
//     final DatabaseHelper databaseHelper = DatabaseHelper();
//     final List<Map<String, dynamic>> options = await databaseHelper.getOptionsById(containerId);
//
//     // Populate the header names map
//     setState(() {
//       for (var option in options) {
//         final optionId = option['option_id'];
//         final optionName = option['option_name'];
//         final headerName = option['id_name'] ?? ''; // Get the header name
//
//         // Store the header name mapped by the option_id
//         optionHeaders['$optionId'] = headerName;
//       }
//     });
//   }
//
//   Future<void> _saveData() async {
//     final DatabaseHelper databaseHelper = DatabaseHelper();
//
//     // Save the pay details in the `_payDetailsTable`
//     final Map<String, String> payDetailsData = {};
//     dynamicControllers.forEach((key, controller) {
//       if ([
//         "standardPay",
//         "overtimePay",
//         "grandTotalPay",
//         "normalOvertime",
//         "weekendOvertime",
//         "holidayOvertime",
//         "lateCount",
//         "earlyDepartureCount",
//         "totalLatenessHours",
//         "missedPunch",
//         "noReasonFull",
//         "date"
//       ].contains(key)) {
//         payDetailsData[key] = controller.text;
//       }
//     });
//
//     if (payDetailsData.isNotEmpty) {
//       await databaseHelper.insertOrUpdatePayDetails({
//         'empId': widget.employeeIndex,
//         ...payDetailsData,
//       });
//     }
//
//     // Save additional field values in `_valueTable`
//     for (var field in dynamicFields) {
//       final label = field['label'];
//       final controller = dynamicControllers[label];
//       if (controller != null) {
//         final header = await databaseHelper.getHeaderByName(label); // Retrieve `id_index` from `_headerTable`
//         if (header != null) {
//           await databaseHelper.insertOrUpdateValueTable({
//             'empId': widget.employeeIndex,
//             'id_index': header['id_index'], // Use the `id_index` from `_headerTable`
//             'value': controller.text,
//             'mainContainerId': containerId!
//           });
//         }
//       }
//     }
//
//     Toaster.success("Data saved successfully");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       child: Scaffold(
//         appBar: appBar2("Modify Pay Data", context),
//         body: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: ListView(
//             children: dynamicFields.map((field) {
//               final label = field['label'];
//               final headerName = optionHeaders['$label']; // Get the header name from optionHeaders
//               return inputField(label, dynamicControllers[label]!, headerName);
//             }).toList(),
//           ),
//         ),
//         floatingActionButton: FloatingActionButton(
//           backgroundColor: Theme.of(context).primaryColor,
//           onPressed: _saveData,
//           child: const Icon(Icons.save),
//         ),
//       ),
//     );
//   }
//
//   Widget inputField(String label, TextEditingController controller, String? headerName) {
//     // Check if the label belongs to employeeDetails
//     bool isEmployeeDetailField = dynamicFields.any((field) {
//       return field['label'] == label && employeeDetails?.containsKey(label) == true;
//     });
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (headerName != null && headerName.isNotEmpty)
//             Text(
//               headerName, // Display the header name
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           TextField(
//             controller: controller,
//             enabled: !isEmployeeDetailField, // Disable if it's an employee detail field
//             decoration: InputDecoration(
//               labelText: label,
//               border: const OutlineInputBorder(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
