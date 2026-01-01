import 'dart:convert';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../models/employee.dart';

class ResignDropdownTile extends StatefulWidget {
  final String addressJson;
  final double width;
  final Employee employee;
  final EmployeeProvider eProvider;
  const ResignDropdownTile({super.key, required this.addressJson, required this.width,required this.employee,required this.eProvider});

  @override
  State<ResignDropdownTile> createState() => _ResignDropdownTileState();
}

class _ResignDropdownTileState extends State<ResignDropdownTile> {
  late Map<String, dynamic> addressData;
  String? selectedStatus;

  @override
  void initState() {
    super.initState();
    addressData = parseAddressFromString(widget.addressJson);
    selectedStatus = addressData['type'] ?? 'active';
    print('addressData : $addressData');
  }

  Map<String, String> parseAddressFromString(String raw) {

    final Map<String, String> addressData = {
      'des': '',
      'apply': '',
      'shift_time': '',
      'type': 'active',
      'r_date': '',
    };

    if (raw.trim().isEmpty) return addressData;

    try {
      String s = raw.trim();

      // Try to fix single quotes if JSON malformed
      if (s.contains("'") && !s.contains('"')) {
        s = s.replaceAll("'", '"');
      }

      // Try to decode JSON
      final decoded = jsonDecode(s);

      if (decoded is Map) {
        decoded.forEach((key, value) {
            addressData[key] = value?.toString() ?? '';
        });
        return addressData;
      } else {
        // If not a map (like a list or plain text)
        addressData['des'] = decoded.toString();
        return addressData;
      }
    } catch (e) {
      // If decoding fails — treat input as plain text description
      addressData['des'] = raw;
      return addressData;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120.w,
      height: 45.h,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: Colors.white,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                icon: const SizedBox.shrink(), // hide default arrow
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,

                  filled: true,
                  fillColor: Colors.white,
                ),
                value: selectedStatus,
                onChanged: (val) async {
                  if (val == null) return;

                  setState(() {
                    selectedStatus = val;
                    addressData['type'] = val;
                    if (val == 'active') addressData['r_date'] = '';
                  });

                  if (val == 'resigned') {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        addressData['r_date'] =
                            picked.toIso8601String().split('T').first;
                      });

                      widget.employee.address = jsonEncode(addressData);

                      widget.eProvider.updateEmployee(widget.employee);

                    }
                    else
                      {

                        setState(() {
                          addressData['type'] = 'active';
                          selectedStatus = addressData['type'];
                        });
                      }
                  }
                  else
                    {
                      widget.employee.address = jsonEncode(addressData);

                      widget.eProvider.updateEmployee(widget.employee);
                    }
                },
                hint: Text(
                  "${AppLocalizations.of(context)!.selectStatus}",
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                style: TextStyle(fontSize: 14.sp, color: getStatusColor(selectedStatus)),

                items: [
                  DropdownMenuItem<String>(
                    value: 'active',
                    child: Row(
                      children: [
                        if (selectedStatus == 'active')
                          Icon(Icons.check, size: 16.sp, color: DColors.success),
                        if (selectedStatus == 'active') SizedBox(width: 4.w),
                        Text('${AppLocalizations.of(context)!.active}', style: TextStyle(fontSize: 12.sp, color: DColors.primary)),
                      ],
                    ),
                  ),
                  DropdownMenuItem<String>(
                    value: 'notice',
                    child: Row(
                      children: [
                        if (selectedStatus == 'notice')
                          Icon(Icons.check, size: 16.sp, color: DColors.warning),
                        // if (selectedStatus == 'notice') SizedBox(width: 4.w),
                        Text('${AppLocalizations.of(context)!.noticePeriod}', style: TextStyle(fontSize: 12.sp, color: DColors.primary)),
                      ],
                    ),
                  ),
                  DropdownMenuItem<String>(
                    value: 'resigned',
                    child: Row(
                      children: [
                        if (selectedStatus == 'resigned')
                          Icon(Icons.check, size: 16.sp, color: DColors.error),
                        if (selectedStatus == 'resigned') SizedBox(width: 4.w),
                        Text('${AppLocalizations.of(context)!.resigned}', style: TextStyle(fontSize: 12.sp, color: DColors.primary)),
                      ],
                    ),
                  ),
                ],

                selectedItemBuilder: (context) {
                  return ['active', 'notice', 'resigned'].map((status) {
                    String displayText;
                    if (status == 'active') {
                      displayText = '${AppLocalizations.of(context)!.active}';
                    } else if (status == 'notice') {
                      displayText = '${AppLocalizations.of(context)!.noticePeriod}';
                    } else {
                      displayText = '${AppLocalizations.of(context)!.resigned}';
                    }

                    // Append r_date if available
                    if (addressData['r_date'] != null && addressData['r_date']!.isNotEmpty) {
                      displayText += '\n${addressData['r_date']}';
                    }

                    return Text(
                      displayText,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: getStatusColor(selectedStatus),
                      ),
                    );
                  }).toList();
                },

              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: DColors.primary,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
  Color getStatusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'notice':
        return Colors.orange;
      case 'resigned':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

}