import 'dart:io';
import 'package:com.grozziie.printer/attendance_machine/add_time_card.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../default/app_bar.dart';
import '../database/attendance_db.dart';
import '../my_attendance.dart';
import 'manual_scan.dart';

int flag = 1;
String greetingAgain = '';

class CapturedImageView extends StatefulWidget {
  final List<Uint8List> imageBytes;
  final int empID;
  final String date;

  const CapturedImageView({
    required this.imageBytes,
    required this.empID,
    required this.date,
    super.key,
  });

  @override
  State<CapturedImageView> createState() => _CapturedImageViewState();
}

class _CapturedImageViewState extends State<CapturedImageView> {
  static const platformAndroid =
      MethodChannel('com.github.Arifuljava:GrozziieBlutoothSDk:v1.0.1');
  static const platformIos =
      MethodChannel('com.fluttertonative/navigateToCameraSDK');

  String greeting = '';
  List<Uint8List> bitmaps = [];
  double totalWeek = 1;
  String payPeriod = 'monthly';
  final DatabaseHelper databaseHelper = DatabaseHelper();
  List<Uint8List>? bitmapImage;
  bool isLoading = false;

  @override
  void initState() {
    call();
    super.initState();
  }

  Future<void> call() async {
    try {
      isLoading = true;
      setState(() {});

      await _loadEmployeeData();

      // Call the scanTextResult with the bitmaps list
      await scanTextResult(widget.imageBytes);

      isLoading = false;
      setState(() {});
    } catch (e) {
      isLoading = false;
      setState(() {});
    }
  }

  Future<void> _loadEmployeeData() async {
    try {
      Map<String, dynamic>? employeeData =
          await databaseHelper.getEmployeeById(widget.empID);

      if (employeeData != null) {
        totalWeek = double.parse((employeeData['hourlyRate'] == '' ||
                employeeData['hourlyRate'] == null)
            ? '1.0'
            : employeeData['hourlyRate']);

        payPeriod = employeeData['payPeriod'] ?? '';
      }
    } catch (e) {
      print('Error loading employee data: $e');
    }
  }

  Future<void> scanTextResult(List<Uint8List> images) async {
    try {
      List<String> timeList =
          await databaseHelper.getParamsForId0(widget.empID);

      // Fill trailing '00:00' values based on the last valid time
      int lastValidIndex = timeList.lastIndexWhere((t) => t != '00:00');

      if (lastValidIndex != -1 && lastValidIndex < timeList.length - 1) {
        DateTime baseTime = DateFormat.Hm().parse(timeList[lastValidIndex]);
        for (int i = lastValidIndex + 1; i < timeList.length; i++) {
          baseTime = baseTime.add(const Duration(hours: 2));
          timeList[i] = DateFormat.Hm().format(baseTime);
        }
      }

      var platform = Platform.isAndroid ? platformAndroid : platformIos;

      final response =
          await platform.invokeMethod('attendencemachineAndroidSDK', {
        'images': images,
        'timeList': timeList,
      });

      if (response is List<dynamic>) {
        setState(() {
          greeting = response.join(', ');
        });
        greetingAgain += greeting;
        if (greeting.isEmpty) {
          setState(() {
            greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;
          });
        }
      } else {
        setState(() {
          greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;
        });
      }
    } on PlatformException catch (e) {
      setState(() {
        greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;
      });
      print('Failed to invoke method: ${e.message}');
    } catch (e) {
      setState(() {
        greeting = AppLocalizations.of(context)!.pleaseTakeImageAgain;
      });
      print('Error in scanTextResult: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AddTimeCard(),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar:
            DAppBar.appBar(context, AppLocalizations.of(context)!.captureImage),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: widget.imageBytes.map((image) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0), // Space between images
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      8.0), // Rounded corners for the images
                                  child: Image.memory(
                                    image,
                                    height: 400.h,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    ((payPeriod == 'monthly' ||
                                payPeriod == 'null' ||
                                payPeriod == 'hourly' ||
                                payPeriod == 'semiMonthly') ||
                            (totalWeek < 3 || flag == 2))
                        ? ElevatedButton(
                            onPressed: () {
                              // Navigator.pushNamed(context, '/myAttendance',
                              //     arguments: {'data': greetingAgain, 'empID': widget.empID, 'month': widget.date});
                              // greetingAgain = '';
                              flag = 1;

                              Navigator.of(context).pop();

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MyAttendance(
                                    imageBytes: bitmaps,
                                    empID: widget.empID,
                                    month: widget.date,
                                  ),
                                ),
                              );
                            },
                            child: Text(AppLocalizations.of(context)!.next))
                        : ElevatedButton(
                            onPressed: () {
                              flag = 2;
                              Navigator.of(context).pop();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CameraPage(
                                    empID: widget.empID,
                                    date: widget.date,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                                AppLocalizations.of(context)!.scanSecondCard)),
                    // Padding(
                    //   padding: const EdgeInsets.all(8.0),
                    //   child: Text(greeting),
                    // ),
                    // ElevatedButton(
                    //   onPressed: () async {
                    //     try {
                    //       final result = await ImageGallerySaver.saveImage(widget.imageBytes[0]);
                    //       if (result != null) {
                    //         Toaster.success(AppLocalizations.of(context)!.successfully);
                    //       } else {
                    //         Toaster.success(AppLocalizations.of(context)!.failedToPick);
                    //       }
                    //     } catch (e) {
                    //       Toaster.success(AppLocalizations.of(context)!.failedToPick);
                    //     }
                    //   },
                    //   child: Text(AppLocalizations.of(context)!.saveToGallery),
                    // ),
                  ],
                ),
              ),
      ),
    );
  }
}
