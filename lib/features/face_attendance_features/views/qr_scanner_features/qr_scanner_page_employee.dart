import 'dart:async';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/phonelog.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_side_leave_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/navigation_features/employee_navigation_page.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/qr_scanner_features/scanner_overlay_painter.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart'
    as ml_qr;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

// For processing gallery images

import '../../../../utility/constants/colors.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../database/all_attendance_database.dart';
import '../../localData/face_localdata.dart';
import '../../provider/employee_provider.dart';
import '../../provider/leave_application_provider.dart';
import '../../provider/task_provider.dart';
import '../../provider/time_provider.dart';
import '../../services/employee_api_service.dart';

class QRScannerPageEmployee extends StatefulWidget {
  const QRScannerPageEmployee({Key? key}) : super(key: key);

  @override
  State<QRScannerPageEmployee> createState() => _QRScannerPageEmployeeState();
}

class _QRScannerPageEmployeeState extends State<QRScannerPageEmployee>
    with SingleTickerProviderStateMixin {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  final ImagePicker _imagePicker = ImagePicker();
  final employeeApiService = EmployeeApiService();

  String? deviceSerialNo = '';
  String employeeId = "";
  String macId = "";

  // Animation controller for the scanning line
  late AnimationController _animationController;
  late Animation<double> _animation;
  Timer? _navigationTimer;
  bool loading = false;

  @override
  void initState() {
    super.initState();

    _animationControlling();
  }

  void _animationControlling() {
    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    // Create a tween animation that goes from -1 to 1
    _animation = Tween<double>(begin: -1, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Make the animation repeat in reverse when it completes
    _animationController.repeat(reverse: true);
  }

  Future<void> parseQrData(String scannedData) async{
    if(!scannedData.contains('employeeId')) {
      scannedData =  await unshiftLetters(scannedData);
    }

    final parts = scannedData.split(';');
    final Map<String, String> dataMap = {};

    for (var part in parts) {
      final keyValue = part.trim().split('-');
      print('keyValue : $keyValue');
      if (keyValue.length == 2) {
        final key = keyValue[0].trim();
        final value = keyValue[1].trim();

        if (key == 'employeeId') {
          employeeId = value;
        } else if (key == 'macId') {
          macId = value;
        }
      }
    }

    print('✅ Scanned employeeId: $employeeId');
    print('✅ Scanned macId: $macId');
  }

  Future<String> unshiftLetters(String input) async{
    return input.split('').map((char) {
      if (char.contains(RegExp(r'[a-z]'))) {
        // shift lowercase letters backward
        int code = char.codeUnitAt(0);
        code = ((code - 97 - 1 + 26) % 26) + 97; // 'a' = 97
        return String.fromCharCode(code);
      } else if (char.contains(RegExp(r'[A-Z]'))) {
        // shift uppercase letters backward
        int code = char.codeUnitAt(0);
        code = ((code - 65 - 1 + 26) % 26) + 65; // 'A' = 65
        return String.fromCharCode(code);
      } else {
        // leave digits and symbols unchanged
        return char;
      }
    }).join('');
  }


  Future<void> pickImageFromGallery() async {
    try {
      setState(() {
        loading = true;
      });

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        File? imageFile = File(pickedFile.path);
        final inputImage = ml_qr.InputImage.fromFile(imageFile);
        final barcodeScanner =
            ml_qr.BarcodeScanner(formats: [ml_qr.BarcodeFormat.qrCode]);

        try {
          final List<ml_qr.Barcode> barcodes =
              await barcodeScanner.processImage(inputImage);

          if (barcodes.isNotEmpty) {
            final String? qrData = barcodes.first.displayValue;
            print(
                'fullcode:${barcodes.last.rawValue}');
             String code =
                barcodes.first.rawValue ?? '';
            debugPrint('Barcode found! $code');
            code = await unshiftLetters(code);
            setState(() {
              deviceSerialNo = code;
            });
            String tsoTime = code.split("time-").last;
            print('iso time : $tsoTime');
            DateTime? createdTime ;
            bool expire = true;
            try {
              createdTime = DateTime.parse(tsoTime);
              DateTime now = DateTime.now();
              if (now.difference(createdTime) > Duration(days: 1)) {
                DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.qrExpired}", duration: 3);
                return;
              } else {
                expire = false;
              }
            } catch (e) {
              print("Qr Time parse problems");
              DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.qrExpired}",duration: 3);
              return;
            }

            await sendRequestToServer(qrData!);
          } else {
            DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.noQrFoundInthisImage}.');
          }
        } catch (e) {
          DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.errorProcessingImage}");
        } finally {
          await barcodeScanner.close();
        }
      }
    } catch (e) {
      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.errorPickingImage}");
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> sendRequestToServer(String qrData) async {
    print('qrData: $qrData');

    setState(() => loading = true);

    await parseQrData(qrData);
    await Future.delayed(Duration(milliseconds: 1));

    if (!_isEmployeeIdAvailable()) {
      _showNotRegisteredMessage();
      return;
    }

    final success = await _fetchAndValidateEmployee();
    if (success) {
      await _saveLocalEmployeeData();
      _navigateToEmployeePage();
    } else {
      _showDeviceNotFoundMessage();
    }

    setState(() => loading = false);
  }

  bool _isEmployeeIdAvailable() => employeeId.isNotEmpty;

  void _showNotRegisteredMessage() {
    DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.youAreNotRegisteredYet}");
    setState(() => loading = false);
  }

  Future<bool> _fetchAndValidateEmployee() async {
    print("onlY MacAddress: $macId");
    await faceDatabaseHelper().ensureMacIdInitialized(macId);
    await AllAttendanceDatabase().ensureMacIdInitialized(macId);
    await Provider.of<TimeProvider>(context, listen: false).initialize();
    final provider =
        Provider.of<EmployeeAttendanceProvider>(context, listen: false);

    await provider.fetchAndSetEmployee(
        deviceMac: macId, employeeId: employeeId);
    final leaveProv = Provider.of<EmployeeSideLeaveProvider>(context, listen: false);

    await Future.wait([
      provider.loadEmployee(),
      provider.loadAttendance(context,macId: macId),
      leaveProv.fetchLeaveForEmployee(
        employeeId: employeeId,
        deviceMAC: macId,
      ),
    ], eagerError: true);


    final phoneLog =
        await employeeApiService.checkForPreviousCreate(LocalData.userEmail);
    if (phoneLog == null) {
      await employeeApiService.savePhoneLog(PhoneLog(
        empId: employeeId,
        deviceMAC: macId,
        email: LocalData.userEmail,
        valid: true,
      ));
    } else {
      await employeeApiService.updatePhoneLogValidity(
        email: LocalData.userEmail,
        value: true,
      );
    }

    final epProvider =
        await Provider.of<EmployeeProvider>(context, listen: false);

    await Future.delayed(Duration(milliseconds: 100));

    final lAprovider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    final taskProvider = await Provider.of<TaskProvider>(context, listen: false);


    await Future.wait([
      lAprovider.getAllApplication(macId),
      taskProvider.fetchAllTasksFromServer(macId),
    ], eagerError: true);


    await taskProvider.fetchTasksForEmployee(employeeId);

    return provider.employee != null;
  }

  Future<void> _saveLocalEmployeeData() async {
    final employee =
        Provider.of<EmployeeAttendanceProvider>(context, listen: false)
            .employee!;
    await LocalData.saveLocalData<String>(
        "faceAttendanceEmployeeId", employeeId);
    await LocalData.saveLocalData<String>(
        "faceAttendanceEmployeeDeviceId", macId);







    LocalData.faceAttendanceEmployeeId =
        await LocalData.getLocalData("faceAttendanceEmployeeId");
    LocalData.faceAttendanceEmployeeDeviceId =
        await LocalData.getLocalData("faceAttendanceEmployeeDeviceId");

    FaceLocalData.employeeRemember = true;
    FaceLocalData.employeeId = employee.employeeId;
    FaceLocalData.employeeName = employee.name!.split("<").first;
    FaceLocalData.employeeMacId = employee.macAddress!;
    FaceLocalData.employeeDepartment = employee.department!;
    FaceLocalData.employeeEmail = LocalData.userEmail;
    await FaceLocalData.saveEmployeeData();
    await faceDatabaseHelper().ensureMacIdInitialized(FaceLocalData.employeeMacId);
    await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.employeeMacId);
  }

  void _navigateToEmployeePage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => EmployeeNavigationPage()),
    );
  }

  void _showDeviceNotFoundMessage() {
    DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)?.yourDeviceNotFound}...");
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller.dispose();
    loading = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size to make the scanner responsive

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${AppLocalizations.of(context)?.scan}',
          style:
              TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 30.h),
              Container(
                width: double.infinity,
                alignment:
                    Alignment.center, // Center content inside the full width
                child: Text(
                  '${AppLocalizations.of(context)?.scanQrCodeForOperateAttMachine}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.sp),
                ),
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculate the maximum square size that fits in the available space
                        final double maxSize =
                            constraints.maxWidth < constraints.maxHeight * 0.8
                                ? constraints.maxWidth
                                : constraints.maxHeight * 0.8;

                        return loading
                            ? CircularProgressIndicator()
                            : SizedBox(
                                width: maxSize,
                                height: maxSize,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Scanner view
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: MobileScanner(
                                        controller: controller,
                                        onDetect: (capture) async {
                                          final List<Barcode> barcodes =
                                              capture.barcodes;
                                          if (barcodes.isNotEmpty) {
                                            // Handle scan result
                                            print(
                                                'fullcode:${barcodes.last.rawValue}');
                                             String code =
                                                barcodes.first.rawValue ?? '';
                                            debugPrint('Barcode found! $code');
                                            code = await unshiftLetters(code);
                                            setState(() {
                                              deviceSerialNo = code;
                                            });
                                            String tsoTime = code.split("time-").last;
                                            print('iso time : $tsoTime');
                                            DateTime? createdTime ;
                                            bool expire = true;
                                            try {
                                              createdTime = DateTime.parse(tsoTime);
                                              DateTime now  = DateTime.now();
                                              if(now.difference(createdTime)>Duration(days: 1))
                                                {
                                                  DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.qrExpired}",duration: 1);
                                                  return;
                                                }
                                              else
                                                {
                                                  expire = false;
                                                }
                                            } catch (e) {
                                              print("Qr Time parse problems");
                                              DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.qrExpired}",duration: 1);
                                              return;
                                            }

                                            if (code.contains("macId") &&
                                                code.contains('employeeId')&&!expire) {
                                              // print("SendToServer SuccessFull");
                                              await sendRequestToServer(code);
                                            }
                                          }
                                        },
                                      ),
                                    ),

                                    // Scanner overlay
                                    CustomPaint(
                                      size: Size(maxSize * 0.9, maxSize * 0.9),
                                      painter: ScannerOverlayPainter(
                                        cornerColor: Colors.green,
                                        strokeWidth: 2.5,
                                      ),
                                    ),

                                    // Animated scanning line
                                    AnimatedBuilder(
                                      animation: _animation,
                                      builder: (context, child) {
                                        return Positioned(
                                          // Use animation value to move the line up and down within the scan area
                                          top: maxSize / 2 +
                                              (_animation.value * maxSize / 3),
                                          left: maxSize * 0.05,
                                          right: maxSize * 0.05,
                                          child: Container(
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.blue.shade400
                                                      .withOpacity(0.5),
                                                  blurRadius: 8,
                                                  spreadRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                      },
                    ),
                  ),
                ),
              ),

              // Gallery picker button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: InkWell(
                  onTap: pickImageFromGallery,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: DColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(32.r),
                      border: Border.all(
                        color: Colors
                            .transparent, // or set to DColors.primary for border
                        width: 0, // or > 0 if you want visible border
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library, color: DColors.fBlack),
                        SizedBox(width: 8.w),
                        Text(
                          '${AppLocalizations.of(context)?.pickQrFromGallery}',
                          style: TextStyle(
                            color: DColors.fBlack,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30.h),

              // if (deviceSerialNo!.isNotEmpty)
              //   Container(
              //     margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              //     padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              //     width: double.infinity,
              //     decoration: BoxDecoration(
              //       color: DColors.primary.withOpacity(0.1),
              //       borderRadius: BorderRadius.circular(8.r),
              //     ),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       crossAxisAlignment: CrossAxisAlignment.center,
              //       children: [
              //         SvgPicture.asset(
              //           DIcons.qrCode,
              //           height: 20.sp,
              //           color: DColors.primary,
              //         ),
              //         SizedBox(width: 12.w),
              //         Expanded(
              //           child: Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 'Qr Data',
              //                 style: TextStyle(
              //                   color: DColors.primary,
              //                   fontSize: 12.sp,
              //                   fontWeight: FontWeight.w600,
              //                 ),
              //               ),
              //               Text(
              //                 deviceSerialNo ?? '',
              //                 style: TextStyle(
              //                   color: DColors.primary,
              //                   fontWeight: FontWeight.w400,
              //                   fontSize: 10.sp,
              //                 ),
              //                 maxLines: 3,
              //                 textAlign: TextAlign.start,
              //                 overflow: TextOverflow.ellipsis,
              //                 softWrap: true,
              //               ),
              //             ],
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
            ],
          ),
        ),
      ),
    );
  }
}
