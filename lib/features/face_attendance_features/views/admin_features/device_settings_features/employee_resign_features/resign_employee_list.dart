import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/resign_profile_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../widgets/profile_row.dart';

class ResignEmployeeList extends StatefulWidget {
  const ResignEmployeeList({super.key});

  @override
  State<ResignEmployeeList> createState() => _ResignEmployeeListState();
}

class _ResignEmployeeListState extends State<ResignEmployeeList> {
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};
  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
        builder: (context, provider, child) {
          final resignedEmployees = provider.profiles.where((e) {
            final raw = e.address;

            if (raw == null || raw.toString().trim().isEmpty) return false;

            try {
              // Try decoding JSON
              final decoded = jsonDecode(raw);

              if (decoded is Map && decoded['type']?.toString().toLowerCase() == 'resigned') {
                return true;
              }
            } catch (err) {
              // If not valid JSON (plain text like "rangpur"), ignore
              return false;
            }

            return false;
          }).toList();

          return Scaffold(
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)!.resignEmployeeList,
                style: TextStyle(
                  fontSize: 20.sp,
                  color: Colors.black.withOpacity(0.6),
                ),
              ),
              centerTitle: true,
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Expanded(
                    child: resignedEmployees.isEmpty?Center(child: Text('${AppLocalizations.of(context)!.noDataAvailable}'),):ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: resignedEmployees.length,
                      itemBuilder: (context, index) {
                        List<dynamic> decoded = jsonDecode(resignedEmployees[index].asAdmin!);
                        String adminEmail = decoded[0].toString();
                        Map<dynamic, dynamic> Mapdecoded = decoded[1];

                        // Convert entire map with possible nested map
                        Map<String, dynamic> nowMap = Map<String, dynamic>.from(Mapdecoded);

                        // Safely extract and cast Management map
                        final managementMap = Map<String, bool>.from(nowMap['Management'] ?? {});

                        // Determine if isSubAdmin
                        bool isSubAdmin =
                            (nowMap['Home'] as bool? ?? false) ||
                                (nowMap['Attendance'] as bool? ?? false) ||
                                (nowMap['Add Employee'] as bool? ?? false) ||
                                (nowMap['Employee List'] as bool? ?? false) ||
                                managementMap.values.any((v) => v == true);
                        final bool isSelected = _selectedIds.contains(resignedEmployees[index].employeeId);

                        return InkWell(
                          onLongPress: () {
                            setState(() => _selectionMode = true);
                            setState(() {
                              _selectedIds.add(resignedEmployees[index].employeeId);
                            });
                          },
                          onTap: () {
                            if (_selectionMode) {
                              setState(() {
                                if (isSelected) {
                                  _selectedIds.remove(resignedEmployees[index].employeeId);
                                  if (_selectedIds.isEmpty) _selectionMode = false;
                                } else {
                                  _selectedIds.add(resignedEmployees[index].employeeId);
                                }
                              });
                            } else {
                              // normal tap behavior (e.g., open details)
                            }
                          },
                          child: ResignProfileRow(
                            employee: resignedEmployees[index],
                            subAdmin: isSubAdmin,
                            selectionMode: _selectionMode,
                            selected: isSelected,
                            onSelectChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selectedIds.add(resignedEmployees[index].employeeId);
                                } else {
                                  _selectedIds.remove(resignedEmployees[index].employeeId);
                                  if (_selectedIds.isEmpty) _selectionMode = false;
                                }
                              });
                            },
                            onLongPressRow: () {
                              setState(() {
                                _selectionMode = true;
                                _selectedIds.add(resignedEmployees[index].employeeId);
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),

                ],
              ),
            ),

          );
        }
    );
  }
}
