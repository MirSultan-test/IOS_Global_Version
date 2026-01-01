import 'package:com.grozziie.printer/attendance_machine/add_emp.dart';
import 'package:com.grozziie.printer/attendance_machine/emp_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../common_function/style/app_bar/app_bar.dart';
import '../common_function/style/dialog/dialog.dart';
import '../default/app_bar.dart';
import 'att_main.dart';
import 'database/attendance_db.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EmpList extends StatefulWidget {
  static const routeName = '/empList';
  const EmpList({Key? key}) : super(key: key);

  @override
  State<EmpList> createState() => _EmpListState();
}

class _EmpListState extends State<EmpList> {
  List<Map<String, dynamic>> employeeList = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    List<Map<String, dynamic>> allEmployees =
        await databaseHelper.getEmployees();

    // Filter out employees with employeeId 999
    employeeList = allEmployees
        .where((employee) => employee['employeeId'] != 999)
        .toList();

    setState(() {});
  }

  Future<void> _deleteEmployee(int employeeId) async {
    final DatabaseHelper databaseHelper = DatabaseHelper();
    await databaseHelper.deleteEmployee(employeeId);
    await databaseHelper.deleteMaternalLeaveDay(employeeId);
    await databaseHelper.deletePaternalLeaveDay(employeeId);
    await databaseHelper.deleteMarriageLeaveDay(employeeId);
    await databaseHelper.deleteCompanyHolidayLeaveDay(employeeId);
    await databaseHelper.deleteSickLeaveDay(employeeId);
    await databaseHelper.deleteOtherLeaveDay(employeeId);
    await databaseHelper.deleteReplaceDay(employeeId);
    await databaseHelper.deleteHolidays(employeeId);
    await databaseHelper.deleteGeneralDay(employeeId);
    await databaseHelper.deleteAttendanceByEmployeeId(employeeId);
    await databaseHelper.deleteAllRulesForEmployee(employeeId);
    await databaseHelper.deletePunchDocumentByID(employeeId);

    // Reload the employee list after deletion
    _loadEmployees();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.employeeList),
      body: Stack(
        children: [
          // If there are employees, show the list
          if (employeeList.isNotEmpty)
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: ListView.builder(
                  itemCount: employeeList.length,
                  itemBuilder: (context, index) {
                    final employee = employeeList[index];
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 1,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12.0, vertical: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EmpDetails(
                                employeeIndex: employee['employeeId'],
                              ),
                            ),
                          );
                        },
                        child: ListTile(
                          title: Text('${employee['name']}'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'delete') {
                                _showDeleteConfirmation(
                                    context, employee['employeeId']);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    const Icon(Icons.delete, color: Colors.red),
                                    const SizedBox(width: 8),
                                    Text(AppLocalizations.of(context)!.delete),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          // If no employees, show a centered message
          else
            Center(
              child: Text(
                AppLocalizations.of(context)!.noEmployeeFound,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          // Positioned button at the bottom
          Positioned(
            left: 20,
            right: 20,
            bottom: 20 + MediaQuery.of(context).viewPadding.bottom,
            child: ElevatedButton(
              onPressed: () async {
                _loadEmployees();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEmp(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
              ),
              child: Text(
                AppLocalizations.of(context)!.addNewEmployee,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int employeeId) {
    PrimaryDialog.warningDialog(
        context: context,
        tittle: AppLocalizations.of(context)!.confirmDelete,
        message: AppLocalizations.of(context)!.areYouSure,
        buttonTittle: AppLocalizations.of(context)!.delete,
        onPressedDiscard: () async {
          await _deleteEmployee(employeeId);
          Navigator.of(context).pop();
        });

    // showDialog(
    //   context: context,
    //   builder: (context) => AlertDialog(
    //     title: Text(AppLocalizations.of(context)!.confirmDelete),
    //     content: Text(AppLocalizations.of(context)!.areYouSure),
    //     actions: [
    //       TextButton(
    //         onPressed: () {
    //           Navigator.of(context).pop();
    //         },
    //         child: Text(AppLocalizations.of(context)!.cancel),
    //       ),
    //       TextButton(
    //         onPressed: () async {
    //           await _deleteEmployee(employeeId);
    //           Navigator.of(context).pop();
    //         },
    //         child: Text(AppLocalizations.of(context)!.delete),
    //       ),
    //     ],
    //   ),
    // );
  }
}
