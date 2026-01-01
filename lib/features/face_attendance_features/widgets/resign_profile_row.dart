import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/rules.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/employee_details_features/employee_qr_page.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/constants/icon_string.dart';
import '../database/facedatabasehelper.dart';
import '../models/employee.dart';
import '../provider/daily_attendance_provider.dart';
import '../provider/employee_payperiod_and_rule_provider.dart';
import '../provider/employee_provider.dart';
import '../views/admin_features/add_employee_features/add_employee.dart';
import '../views/admin_features/employee_details_features/employee_details.dart';
import '../views/employee_features/leaves_features/leave_application_form.dart';

class ResignProfileRow extends StatefulWidget {
  final Employee employee;
  // final int index;
  final bool? subAdmin;

  // NEW
  final bool selectionMode;
  final bool selected;
  final ValueChanged<bool?>? onSelectChanged;
  final VoidCallback? onTapRow;
  final VoidCallback? onLongPressRow;

  const ResignProfileRow({
    Key? key,
    required this.employee,
    required this.subAdmin,

    // NEW (for multi-select support)
    this.selectionMode = false,
    this.selected = false,
    this.onSelectChanged,
    this.onTapRow,
    this.onLongPressRow,
  }) : super(key: key);

  @override
  State<ResignProfileRow> createState() => _ResignProfileRowState();
}

class _ResignProfileRowState extends State<ResignProfileRow> {
  bool _isGenerating = false;

  // Function to generate QR code from string, save to directory and share
  Future<void> generateAndShareQRCode(
      BuildContext context, String qrData) async {
    // Create a QR painting for conversion to image
    final qrPainter = QrPainter(
      data: qrData,
      version: QrVersions.auto,
      color: Colors.black,
      emptyColor: Colors.white,
      gapless: true,
    );

    // Generate the QR code as an image
    final qrSize = 320.0;
    final imageSize = Size(qrSize, qrSize);
    final imageRecorder = ui.PictureRecorder();
    final canvas = Canvas(imageRecorder);

    // Paint white background and the QR code
    canvas.drawColor(Colors.white, BlendMode.src);
    qrPainter.paint(canvas, imageSize);

    // Convert to image
    final picture = imageRecorder.endRecording();
    final img = await picture.toImage(qrSize.toInt(), qrSize.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception("Failed to generate QR code image");
    }

    final pngBytes = byteData.buffer.asUint8List();

    // Save the QR code to file
    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/qrcode_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(filePath);
    await file.writeAsBytes(pngBytes);

    // Show success message
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('QR code saved to: $filePath')),
    // );

    // Share the file using ShareParams and SharePlus.instance
    try {
      final params = ShareParams(
        text: 'QR Code for: $qrData',
        subject: 'Shared QR Code',
        files: [XFile(file.path)],
      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        print('QR code successfully shared');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('Share dialog was dismissed');
      }
    } catch (e) {
      print('Error sharing QR code: $e');
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)?.errorSharingQrCode}');

    }
  }

  Future<bool> isValidImage(Uint8List data) async {
    try {
      await decodeImageFromList(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  Future<void> _handleNavigate(BuildContext context) async {
    final empPay_Rule = Provider.of<EmployeePayperiodAndRuleProvider>(
        context, listen: false);

    Map<String, dynamic>? payPeriodForThisEmployee;
    if (widget.employee.payPeriod == '999') {
      payPeriodForThisEmployee = await faceDatabaseHelper().getEmployeeById(999,macId: FaceLocalData.adminMacId);
    } else {
      payPeriodForThisEmployee =
      await faceDatabaseHelper().getEmployeeById(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    }

    List<Map<String, dynamic>>? rulesEmployee;
    if (widget.employee.payPeriod == '999') {
      rulesEmployee = await faceDatabaseHelper().getRule(999,macId: FaceLocalData.adminMacId);
    } else {
      rulesEmployee = await faceDatabaseHelper().getRule(int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);
    }
    final now = rulesEmployee?.map((e) => RulesModel.fromMap(e)).toList();

    if (payPeriodForThisEmployee != null) {
      empPay_Rule.setEmpPayPeriodMap(payPeriodForThisEmployee);
    }
    if (now != null) {
      empPay_Rule.setEmpRules(now);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EmployeeDetails(employee: widget.employee)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey _key = GlobalKey();

    if (_isGenerating) {
      return const Center(child: CircularProgressIndicator());
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () {
        // Parent can flip into selection mode
        if (widget.onLongPressRow != null) {
          widget.onLongPressRow!();
        } else if (widget.onSelectChanged != null) {
          widget.onSelectChanged!(true); // select on first long-press
        }
      },
      onTap: () async {
        if (widget.selectionMode) {
          // toggle checkbox instead of navigating
          widget.onSelectChanged?.call(!widget.selected);
          return;
        }
        // allow parent to override tap
        if (widget.onTapRow != null) {
          widget.onTapRow!();
        } else {
          await _handleNavigate(context);
        }
      },
      child: Container(
        height: 60.h,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(0),
          border: Border(
            left: BorderSide(
              color: (widget.subAdmin ?? false) ? DColors.primary : const Color(0x1A004368),
              width: (widget.subAdmin ?? false) ? 2.0 : 1.0,
            ),
            top: const BorderSide(color: Color(0x1A004368), width: 1.0),
            right: const BorderSide(color: Color(0x1A004368), width: 1.0),
            bottom: const BorderSide(color: Color(0x1A004368), width: 1.0),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // NEW: leading checkbox in selection mode
            if (widget.selectionMode)
              Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: Checkbox(
                  value: widget.selected,
                  onChanged: widget.onSelectChanged,
                ),
              ),

            // // Avatar
            // FutureBuilder<bool>(
            //   future: isValidImage(widget.employee.imageFile!),
            //   builder: (context, snapshot) {
            //     if (snapshot.connectionState == ConnectionState.waiting ||
            //         !snapshot.hasData || snapshot.data == false) {
            //       return CircleAvatar(
            //         radius: 20.h,
            //         backgroundImage: AssetImage(DIcons.profile_image),
            //       );
            //     }
            //     return CircleAvatar(
            //       radius: 20.h,
            //       backgroundImage: MemoryImage(widget.employee.imageFile!),
            //     );
            //   },
            // ),

            // Avatar (static, no FutureBuilder)
            CircleAvatar(
              radius: 20.h,
              backgroundImage: (widget.employee.imageFile != null &&
                  widget.employee.imageFile!.isNotEmpty)
                  ? MemoryImage(widget.employee.imageFile!) as ImageProvider
                  : AssetImage(DIcons.profile_image),
            ),


            SizedBox(width: 12.w),

            // Name (Expanded to avoid overflow)
            Text(
              widget.employee.name!.split('<').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: DColors.primary,
              ),
            ),
            Text(
              widget.employee.contactEmail.split('|').length>1? "(${widget.employee.contactEmail.split('|').last})" :"",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: DColors.primary,
              ),
            ),
            Spacer(),

            // Row menu
            GestureDetector(
              key: _key,
              behavior: HitTestBehavior.opaque,
              onTap: () => _showPopupMenu(context, _key),
              child: SvgPicture.asset(
                DIcons.row_icon,
                height: 24.h,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // @override
  // Widget build(BuildContext context) {
  //   // print("salary : ${widget.employee.salary}");
  //
  //   final GlobalKey _key = GlobalKey();
  //
  //   return _isGenerating
  //       ? Center(
  //           child: CircularProgressIndicator(),
  //         )
  //       : GestureDetector(
  //           onTap: () async {
  //             final empPay_Rule = Provider.of<EmployeePayperiodAndRuleProvider>(
  //                 context,
  //                 listen: false);
  //
  //             Map<String, dynamic>? payPeriodForThisEmployee;
  //             if (widget.employee.payPeriod == '999') {
  //               payPeriodForThisEmployee =
  //                   await faceDatabaseHelper().getEmployeeById(999);
  //             } else {
  //               payPeriodForThisEmployee = await faceDatabaseHelper()
  //                   .getEmployeeById(int.parse(widget.employee.employeeId));
  //             }
  //
  //             List<Map<String, dynamic>>? rulesEmployee;
  //             if (widget.employee.payPeriod == '999') {
  //               rulesEmployee = await faceDatabaseHelper().getRule(999);
  //             } else {
  //               rulesEmployee = await faceDatabaseHelper()
  //                   .getRule(int.parse(widget.employee.employeeId));
  //             }
  //             List<RulesModel>? now =
  //                 rulesEmployee?.map((e) => RulesModel.fromMap(e)).toList();
  //
  //             if (payPeriodForThisEmployee != null)
  //               empPay_Rule.setEmpPayPeriodMap(payPeriodForThisEmployee);
  //             if (now != null) empPay_Rule.setEmpRules(now);
  //
  //             Navigator.push(
  //               context,
  //               MaterialPageRoute(
  //                   builder: (context) => EmployeeDetails(
  //                         employee: widget.employee,
  //                       )),
  //             );
  //           },
  //           child: Container(
  //             height: 60.h,
  //             margin: EdgeInsets.symmetric(vertical: 6),
  //             padding: EdgeInsets.symmetric(horizontal: 12),
  //             decoration: BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.circular(0),
  //               border: Border(
  //                 left: BorderSide(
  //                   color: widget.subAdmin!=null&&widget.subAdmin!?DColors.primary:Color(0x1A004368), // Your desired color
  //                   width: widget.subAdmin!=null&&widget.subAdmin!?2.0:1.0,               // Adjust thickness as needed
  //                 ),
  //                 top:BorderSide(
  //                   color: Color(0x1A004368), // Your desired color
  //                   width: 1.0,               // Adjust thickness as needed
  //                 ),
  //                 right: BorderSide(
  //                   color: Color(0x1A004368), // Your desired color
  //                   width: 1.0,               // Adjust thickness as needed
  //                 ),
  //                 bottom: BorderSide(
  //                   color: Color(0x1A004368), // Your desired color
  //                   width: 1.0,               // Adjust thickness as needed
  //                 ),
  //               ),
  //             ),
  //
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 FutureBuilder<bool>(
  //                   future: isValidImage(widget.employee.imageFile!),
  //                   builder: (context, snapshot) {
  //                     // While waiting for result
  //                     if (snapshot.connectionState == ConnectionState.waiting) {
  //                       return CircleAvatar(
  //                         radius: 20.h,
  //                         backgroundImage: AssetImage(DIcons.profile_image),
  //                       );
  //                     }
  //
  //                     // If there's an error or image is not valid
  //                     if (!snapshot.hasData || snapshot.data == false) {
  //                       return CircleAvatar(
  //                         radius: 20.h,
  //                         backgroundImage: AssetImage(DIcons.profile_image),
  //                       );
  //                     }
  //
  //                     // Valid image
  //                     return CircleAvatar(
  //                       radius: 20.h,
  //                       backgroundImage:
  //                           MemoryImage(widget.employee.imageFile!),
  //                     );
  //                   },
  //                 ),
  //                 SizedBox(width: 20.w),
  //                 Expanded(
  //                   child: Text(
  //                     widget.employee.name!.split('<').first!,
  //                     style: TextStyle(
  //                         fontSize: 12.sp,
  //                         fontWeight: FontWeight.w600,
  //                         color: DColors.primary),
  //                   ),
  //                 ),
  //                 GestureDetector(
  //                   key: _key,
  //                   onTap: () => _showPopupMenu(context, _key),
  //                   child: SvgPicture.asset(
  //                     DIcons.row_icon,
  //                     height: 24.h,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         );
  // }

  void _showPopupMenu(BuildContext context, GlobalKey key) async {
    final RenderBox renderBox =
    key.currentContext?.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(
      Offset.zero,
    ); // Get the position of the widget
    final size = renderBox.size; // Get the size of the widget
    print("${size.height},${size.width}");
    final selection = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        (MediaQuery.of(context).size.width / 2), // X position, centered
        offset.dy - 10 + 2 * size.height, // Y position, just below the widget
        (MediaQuery.of(context).size.width / 2),
        offset.dy + size.height + 100,
      ),
      items: [
        // PopupMenuItem(
        //   value: 'mark_as_admin',
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       ListTile(
        //         leading: SvgPicture.asset(DIcons.employeeAdmin, height: 20.sp),
        //         minLeadingWidth: 20,
        //         dense: true,
        //         title: Text(
        //           'Mark As Admin',
        //           style: TextStyle(fontSize: 12.sp),
        //         ),
        //         titleTextStyle: TextStyle(
        //           fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
        //           fontWeight: FontWeight.w500,
        //           color: DColors.primary,
        //         ),
        //       ),
        //       // Bottom border for the first item
        //       // Divider(
        //       //     height: 1, thickness: 1, color: Colors.grey.withOpacity(0.2)),
        //     ],
        //   ),
        // ),
        // PopupMenuItem(
        //   value: 'share',
        //   child: ListTile(
        //     leading: Icon(Icons.qr_code_2_rounded,
        //         // weight: 15,
        //         color: DColors.primary,
        //         size: 20.sp),
        //     minLeadingWidth: 20,
        //     dense: true,
        //     title: Text(
        //       'Share QR',
        //       style: TextStyle(fontSize: 12.sp),
        //     ),
        //     titleTextStyle: TextStyle(
        //       fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
        //       fontWeight: FontWeight.w500,
        //       color: DColors.primary,
        //     ),
        //   ),
        // ),
        // PopupMenuItem(
        //   value: 'apply',
        //   child: ListTile(
        //     leading: Icon(Icons.assignment_outlined,
        //         // weight: 15,
        //         color: DColors.primary,
        //         size: 20.sp),
        //     minLeadingWidth: 20,
        //     dense: true,
        //     title: Text(
        //       'Apply for Leave',
        //       style: TextStyle(fontSize: 12.sp),
        //     ),
        //     titleTextStyle: TextStyle(
        //       fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
        //       fontWeight: FontWeight.w500,
        //       color: DColors.primary,
        //     ),
        //   ),
        // ),
        PopupMenuItem(
          value: 'download excel',
          child: ListTile(
            leading: SvgPicture.asset(DIcons.xls_download,height: 20.sp,),
            minLeadingWidth: 20,
            dense: true,
            title: Text(
              '${AppLocalizations.of(context)?.share}',
              style: TextStyle(fontSize: 12.sp),
            ),
            titleTextStyle: TextStyle(
              fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: SvgPicture.asset(DIcons.remove_overtime, height: 20.sp),
            minLeadingWidth: 20,
            dense: true,
            title: Text(
              '${AppLocalizations.of(context)?.remove}',
              style: TextStyle(fontSize: 12.sp),
            ),
            titleTextStyle: TextStyle(
              fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ),
      ],
      elevation: 8.0,
    );

    if (selection == 'mark_as_admin') {
      _showAdminConfirmationDialog(context);
    } else if (selection == 'delete') {
      // Close menu before opening the delete dialog
      _showDeleteDialog(context);
    } else if (selection == 'share') {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => EmployeeQrPage(
                  show: true,
                  empId: widget.employee.employeeId,
                  data:
                  "employeeId-${widget.employee.employeeId} ; macId-${widget.employee.macAddress}")));
    }
    else if( selection == 'download excel') {
      await CreateExcelFileAndSaveToDownload();

    }
    else if (selection == 'apply') {
      Navigator.push(context, MaterialPageRoute(builder: (context)=>LeaveApplicationForm(employee: widget.employee,isFromAdmin: true,)));
    }
  }

  void _showDeleteDialog(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(
      context,
      listen: false,
    );

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with question mark
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade100,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.sure,
                      height: 30.sp,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title text
                Text(
                  '${AppLocalizations.of(context)?.areYouSure}?',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)?.doYouWantToDeleteThisItem} ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.labelSmall?.fontWeight,
                    color: DColors.black.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Delete button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final dailyAttendanceProvider =
                          Provider.of<DailyAttendanceProvider>(context,
                              listen: false);

                          print('id : ${widget.employee.employeeId}');

                          employeeProvider.deleteEmployee(
                              widget.employee.employeeId,
                              widget.employee.macAddress!);
                          final faceDatabaseHelper databaseHelper =
                          faceDatabaseHelper();
                          if (widget.employee.addedBy!.contains("@")) {
                            await FaceLocalData.resetEmployee();
                          }
                          await databaseHelper.deleteEmployee(
                              int.parse(widget.employee.employeeId),macId: FaceLocalData.adminMacId);

                          dailyAttendanceProvider.resetOvertimeLoaded();
                          Navigator.of(context).pop();
                          // startSyncIfNeeded();
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(width: 1, color: DColors.primary),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: DColors.primary),
                          ),
                        ),
                        child: Text('${AppLocalizations.of(context)?.remove}'),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: DColors.primary.withOpacity(0.1),
                          foregroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child:  Text('${AppLocalizations.of(context)?.cancel}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAdminConfirmationDialog(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(
      context,
      listen: false,
    );

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with question mark
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade100,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.sure,
                      height: 30.sp,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title text
                Text(
                  '${AppLocalizations.of(context)?.areYouSure}?',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)?.doYouWantToAssignThisEmployeeAsAdmin} ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight:
                    Theme.of(context).textTheme.labelSmall?.fontWeight,
                    color: DColors.black.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Delete button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final dailyAttendanceProvider =
                          Provider.of<DailyAttendanceProvider>(context,
                              listen: false);

                          await dailyAttendanceProvider.setAdMinAsEmployee(widget.employee);
                          DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.employeAssignAsAdminSuccessfully}");

                          Navigator.pop(context);

                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(width: 1, color: DColors.primary),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: DColors.primary),
                          ),
                        ),
                        child: Text('${AppLocalizations.of(context)?.assign}'),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: DColors.primary.withOpacity(0.1),
                          foregroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child:  Text('${AppLocalizations.of(context)?.cancel}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void startSyncIfNeeded() async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(seconds: 1)); // Optional delay for app setup

    final hasPendingSync = await provider.hasPendingSync();

    // print('hasPending: $hasPendingSync');

    if (hasPendingSync) {
      // final result = await InternetConnectionChecker.instance
      //     .hasConnection;

      final List<InternetAddress> result;
      try {
        result = await InternetAddress.lookup('www.google.com');
      } catch (e) {
        DSnackBar.errorSnackBar(
            title: "${AppLocalizations.of(context)?.noInternetConnectionChangesSavedLocally}.");
        return;
      }

      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        // Network available, sync now
        await provider.syncing();
      } else {
        // No network, notify user

        DSnackBar.errorSnackBar(
            title: "${AppLocalizations.of(context)?.noInternetConnectionChangesSavedLocally}.");
      }

      // // Set a one-time timer to run after 5 seconds
      // Timer(Duration(seconds: 2), () async {
      //   print("Timer tick at ${DateTime.now().second}");
      //   await provider.syncing();
      // });
    }
  }

  Future<void> CreateExcelFileAndSaveToDownload() async {
    /// need to export in excel function in here
    try {
      var excel = ex.Excel.createExcel();
      var sheet = excel[excel.sheets.keys.first];

      print('test1');
      List<String> headers = [
        "${AppLocalizations.of(context)?.id}",
        "${AppLocalizations.of(context)?.name}",
        "${AppLocalizations.of(context)?.id}",
        "${AppLocalizations.of(context)?.employeeID}",
        "${AppLocalizations.of(context)?.designation}",
        "${AppLocalizations.of(context)?.address}",
        "${AppLocalizations.of(context)?.contactEmail}",
        "${AppLocalizations.of(context)?.contactNumber}",
        "${AppLocalizations.of(context)?.deviceName}",
        // "Salary",
        // "Overtime Rate",
        "${AppLocalizations.of(context)?.startDate}",
        "${AppLocalizations.of(context)?.startTime}",
        // "Embedding",
        // "Image File",
        "${AppLocalizations.of(context)?.macAddress}",
        "${AppLocalizations.of(context)?.employeeType}",
        // "Allow Attendance Modes",
        // "Allow Attendance Actions",
        // "Visible Data Types",
        // "Added By",
        // "Pay Period",
        // "Salary Rules",
        "${AppLocalizations.of(context)?.department}",
        "${AppLocalizations.of(context)?.isLeader}"
      ];
      print('test2');


      sheet.appendRow(headers);

      print('test3');

      var profile = widget.employee;
      // Add rows from your displayed column
      String onlyAddress = "";
      try{
        Map<String, dynamic> tempAddress = jsonDecode(profile.address ?? "{}");
        onlyAddress = tempAddress['des']??"";
      }
      catch(e)
      {
        onlyAddress = profile.address ??"";
        print('error address parsing');
      }

      List<String> row = [
        profile.id.toString(),
        profile.name!.split("<").first,
        profile.employeeId.toString(),
        profile.contactEmail.toString().split('|').length>1?profile.contactEmail.toString().split('|').last:"",
        profile.designation.toString(),
        onlyAddress.toString(),
        profile.contactEmail.toString(),
        profile.contactNumber.toString(),
        profile.deviceName.toString(),
        // profile.salary.toString(),
        // profile.overtimeRate.toString(),
        profile.startDate.toString(),
        profile.startTime.toString(),
        // profile.embedding, // Assuming this is a list or complex object
        // profile.imageFile, // Assuming this is a file path or URL
        profile.macAddress.toString(),
        profile.employeeType.toString(),
        // profile.allowedAttendanceModes.toString(),
        // profile.allowedAttendanceActions.toString(),
        // profile.visibleDataTypes.toString(),
        // profile.addedBy.toString(),
        // profile.payPeriod, // Assuming this is a list or complex object
        // profile.salaryRules, // Assuming this is a list or complex object
        profile.department.toString(),
        profile.isLeader == 0 ? "${AppLocalizations.of(context)?.no}" : "${AppLocalizations.of(context)?.yes}",
      ];

      sheet.appendRow(row);





      final storageStatus =
      await Permission.storage.request();
      print('storageStatus: $storageStatus');
      final manageStorageStatus = await Permission
          .manageExternalStorage
          .request();
      print('ManageStorageStatus: $storageStatus');


      if (storageStatus.isGranted ||
          manageStorageStatus.isGranted) {
        Directory? downloadsDir = Directory('/storage/emulated/0/Download');
        if(Platform.isIOS)
        {
          downloadsDir = await getApplicationDocumentsDirectory();
        }
        print('test4');

        // Generate dynamic file name
        String timestamp = DateFormat('yyyyMMdd_HHmmss')
            .format(DateTime.now());
        String outputPath =
            '${downloadsDir.path}/${widget.employee.name?.split("<").first}_${DateTime
            .now().toIso8601String().split('T').first}_${timestamp}.xlsx';
        print('full download Path  : $outputPath');

        print('test5');


        File(outputPath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(excel.encode()!);
        print('test6');

        final box = context.findRenderObject() as RenderBox?;
        await Future.delayed(Duration(milliseconds: 20));
        // Share the file using ShareParams and SharePlus.instance
        final params = ShareParams(
          text: 'employee Data',
          subject: 'employee Data',
          files: [XFile(outputPath)],
          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,

        );

        final result = await SharePlus.instance.share(params);

        if (result.status == ShareResultStatus.success) {
          print('employee Data successfully shared');
        } else if (result.status == ShareResultStatus.dismissed) {
          print('employee Data was dismissed');
        }


        // Navigator.of(context).pop();

        DSnackBar.successSnackBar(
            title: "${AppLocalizations.of(context)?.downloadAndShareSuccessfully}");
      } else {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!
                .permissionDenied);
      }
    }
    catch (e) {
      throw Exception("Error creating excel file");
    }
  }
}
