import 'dart:io';
import 'dart:convert';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../common_function/style/button/cancel_button.dart';
import '../../../data_layer/server/repository/payment/payment_service.dart';
import '../../../route/route_name.dart';
import 'package:path/path.dart' as api;
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/env.dart';
import '../../../utility/local_storage/local_data.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/internet_manager/network_manager.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import '../../../data_layer/server/repository/updated_app_version/userbase_send_data.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart';

import '../../face_attendance_features/database/facedatabasehelper.dart';
import '../../face_attendance_features/localData/face_localdata.dart';
import '../../face_attendance_features/models/attendance_entry.dart';
import '../../face_attendance_features/models/attendance_model.dart';
import '../../face_attendance_features/models/employee.dart';
import '../../face_attendance_features/models/paymentModel.dart';
import '../../face_attendance_features/models/rules.dart';
import '../../face_attendance_features/views/admin_features/employee_details_features/pricing_plans_screen.dart';
import '../../face_attendance_features/views/admin_features/employee_details_features/salaryCalculation_page.dart';

class BaseProvider extends ChangeNotifier {
  bool _isCancelled = false;

  Future<void> selectMultipleDocument(BuildContext context, String printerType) async {
    final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'pdfPayment/1');

    if (result['allowMarkPdf'] == 1) {
      bool isValid =
      await PaymentService.instance.isPaymentValid(endPoint: "/paymentInfo/", userEmail: LocalData.userEmail);
      if (isValid) {
        if (!context.mounted) return;
        Navigator.pop(context);
        await pickFile(context, true, printerType);
      } else {
        final isConnected = await InternetManager.instance.isConnected();
        if (!isConnected) {
          if (!context.mounted) return;
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
          notifyListeners();
          return;
        }

        if (!context.mounted) return;
        await PaymentService.instance
            .showPaymentDialog(context: context, pdfAmount: result['pdfAmount']!, userEmail: LocalData.userEmail);
      }
    } else {
      if (!context.mounted) return;
      await pickFile(context, true, printerType);
      notifyListeners();
    }
  }

  Future<void> selectSalaryCalculation(BuildContext context, EmployeeProvider empProvider,
      {required DateTime dTime,
        required List<AttendanceModel> filteredListAll,
        required List<AttendanceModel> filteredList,
        required Employee employee,
        required DateTime selectedMonth,
        required DateTime fromDate,
        required DateTime toDate}) async {
    // final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'salaryCalculation/1');
    bool result =
    await PaymentService.instance.checkPaymentOnOrOff(endPoint: 'attendance/Payment/check/checkAllowMark');
    print('baseProvider:here:1');
    String emailToUse =
    LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
        ? LocalData.alternateEmail
        : LocalData.userEmail;

    if (result) {
      print('here:1');
      // Navigator.pop(context);
      print('dTime: $dTime');
      bool isValid = false;
      // await PaymentService.instance.isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: LocalData.userEmail);
      isValid = dTime.isAfter(DateTime.now()) || dTime.isAtSameMomentAs(DateTime.now());
      if (!isValid) isValid = await firstCheckLocal();
      if (!isValid) {
        isValid = await PaymentService.instance
            .isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: emailToUse);
      }
      if (isValid) {
        print('here:1:if');

        if (!context.mounted) return;

        Navigator.pop(context);
        FaceLocalData.setSalaryPaymentWarningShowTrue();
        await saveLocallyAndMovetoCaculateScreen(context, empProvider,
            filteredList: filteredList,
            filteredListAll: filteredListAll,
            employee: employee,
            selectedMonth: selectedMonth,
            fromDate: fromDate,
            toDate: toDate);
      } else {
        print('here:1:else');

        final isConnected = await InternetManager.instance.isConnected();
        if (!isConnected) {
          if (!context.mounted) return;
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noInternet);
          notifyListeners();
          return;
        }
        List<PaymentModel> planMapInfo =
        await PaymentService.instance.getPlanInfoIfInternetThenServerIfNotThenLocalAll();
        // List<Map<String,dynamic>> planMap = [
        //   {"plan":"Monthly","price":10},{"plan":"3 Months","price":30},{"plan":"6 Months","price":60},{"plan":"12 Months","price":100}, {"plan":"2 Years","price":150},];
        if (!context.mounted) return;
        Navigator.pop(context);
        // await PaymentService.instance
        //     .showPaymentDialogForSalaryCalculation(context: context, userEmail: LocalData.userEmail,planMap: planMapInfo);
        if (!context.mounted) {
          return;
        }
        bool? paidAlready;
        // if (ModalRoute.of(context)?.isCurrent != null && ModalRoute.of(context)?.isCurrent == false) {
        //   return;
        // }
        await Navigator.push(
            context, MaterialPageRoute(builder: (context) => PricingPlansScreen(options: planMapInfo)));

        paidAlready = await PaymentService.instance
            .isPaymentValidForSalaryCalculation(endPoint: "attendance/paymentInfo/", userEmail: emailToUse);

        if (paidAlready == null || !paidAlready) {
          print('not paid');
        } else {
          await saveLocallyAndMovetoCaculateScreen(context, empProvider,
              filteredList: filteredList,
              filteredListAll: filteredListAll,
              employee: employee,
              selectedMonth: selectedMonth,
              fromDate: fromDate,
              toDate: toDate);
        }
      }
    } else {
      print('baseProvider:here:1:else');

      if (!context.mounted) return;
      Navigator.pop(context);
      await saveLocallyAndMovetoCaculateScreen(context, empProvider,
          filteredList: filteredList,
          filteredListAll: filteredListAll,
          employee: employee,
          selectedMonth: selectedMonth,
          fromDate: fromDate,
          toDate: toDate);
      notifyListeners();
    }
  }

  Future<void> pickFile(BuildContext context, bool allowMultiple, String selectPrinterType) async {
    try {
      int fileIndex = 1;
      List<String> imagePaths = [];
      List<String> pdfPaths = [];
      List<String> allowedExtensions = ['pdf', 'xlsx', 'xls', 'docx', 'png', 'jpg', 'jpeg'];

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );

      if (result != null) {
        imagePaths.clear();
        pdfPaths.clear();

        for (var file in result.files) {
          String? filePath = file.path;
          if (filePath == null) continue;

          // convert temporary file to google drive
          if (filePath.startsWith("content://")) {
            File tempFile = await saveFileToLocal(context, filePath);
            debugPrint("tempFile: $tempFile");
            filePath = tempFile.path;
          }

          String extension = filePath.split('.').last.toLowerCase();

          if (['doc', 'docx', 'xlsx', 'xls'].contains(extension)) {
            try {
              if (!context.mounted) return;
              String convertedPdfPath = await convertDocxToPdf(context, filePath, fileIndex);
              pdfPaths.add(convertedPdfPath);
              fileIndex++;
            } catch (e) {
              debugPrint('Failed to convert $filePath to PDF: $e');
            }
          } else if (['png', 'jpg', 'jpeg'].contains(extension)) {
            imagePaths.add(filePath);
          } else if (extension == 'pdf') {
            pdfPaths.add(filePath);
          }
        }

        // Navigate to appropriate screen
        if (selectPrinterType == 'THERMAL') {
          if (imagePaths.isNotEmpty) {
            if (!context.mounted) return;
            Navigator.pushNamed(context, RouteNames.thermalImageScreen, arguments: imagePaths);
          } else if (pdfPaths.isNotEmpty) {
            if (!context.mounted) return;
            Navigator.pushNamed(context, RouteNames.thermalDocumentScreen, arguments: pdfPaths);
          } else {
            debugPrint('No valid files selected.');
          }
        } else if (selectPrinterType == 'DOT') {
          if (imagePaths.isNotEmpty) {
            if (!context.mounted) return;
            Navigator.pushNamed(context, RouteNames.dotImageScreen, arguments: imagePaths);
          } else if (pdfPaths.isNotEmpty) {
            if (!context.mounted) return;
            Navigator.pushNamed(context, RouteNames.dotDocumentScreen, arguments: pdfPaths);
          } else {
            debugPrint('No valid files selected.');
          }
        }
      } else {
        debugPrint('User canceled the file selection.');
      }
    } catch (e) {
      debugPrint('Error occurred while picking the files: $e');
    }
  }

// Function to Save Google Drive Files Locally
  Future<File> saveFileToLocal(BuildContext context, String fileUri) async {
    try {
      final File file = File('${(await getTemporaryDirectory()).path}/${basename(fileUri)}');
      final ByteData byteData = await rootBundle.load(fileUri);
      final buffer = byteData.buffer;
      await file.writeAsBytes(buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
      return file;
    } catch (e) {
      debugPrint('Error saving file from Google Drive: $e');
      throw Exception('Failed to save file');
    }
  }

  Future<String> convertDocxToPdf(BuildContext context, String docxFilePath, int fileIndex) async {
    BuildContext? dialogContext;
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dContext) {
          dialogContext = dContext;
          return Dialog(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: DSizes.spaceBtwItems),
                  Text(AppLocalizations.of(context)!.converting),
                  SizedBox(height: DSizes.spaceBtwItems),
                  Flexible(
                    child: CancelButton(
                      height: DSizes.buttonHeight,
                      onPressed: () {
                        _isCancelled = true;
                        Navigator.of(dContext).pop();
                      },
                    ),
                  )
                ],
              ),
            ),
          );
        },
      );

      if (_isCancelled) throw Exception("Operation cancelled by user");

      var uri = Uri.parse(Env.pdfConvertBaseUrl);
      var request = http.MultipartRequest('POST', uri);

      File file = File(docxFilePath);
      request.files.add(
        http.MultipartFile(
          'file',
          file.readAsBytes().asStream(),
          file.lengthSync(),
          filename: api.basename(file.path),
        ),
      );

      var response = await request.send();

      if (_isCancelled) throw Exception("Operation cancelled by user");
      if (response.statusCode == 200) {
        debugPrint("Uploaded successfully");
        final responseBody = await response.stream.transform(utf8.decoder).join();
        Map<String, dynamic> result = jsonDecode(responseBody);

        if (result.containsKey('link: ') && result['link: '] != null) {
          String fileUrl = result['link: '];

          Dio dio = Dio();
          var dir = await getApplicationDocumentsDirectory();

          // Create a unique file name using the fileIndex
          String localPath = "${dir.path}/convertedFile_$fileIndex.pdf";

          await dio.download(fileUrl, localPath, onReceiveProgress: (rec, total) {
            debugPrint("Rec: $rec , Total: $total");
          });

          await dio.download(fileUrl, localPath, onReceiveProgress: (rec, total) {
            if (_isCancelled) {
              dio.close(force: true);
            }
          });

          if (_isCancelled) {
            File(localPath).delete();
            throw Exception("Operation cancelled by user");
          }

          return localPath;
        } else {
          throw Exception("The link key does not exist or is null");
        }
      } else {
        DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleaseTryAgain);
        throw Exception("Upload failed - Server error");
      }
    } catch (e) {
      DSnackBar.informationSnackBar(title: AppLocalizations.of(context)!.pleaseTryAgain);
      debugPrint('Error occurred while converting DOCX to PDF: $e');
      rethrow;
    } finally {
      if (dialogContext!.mounted) Navigator.of(dialogContext!).pop();
    }
  }

  Future<void> saveLocallyAndMovetoCaculateScreen(BuildContext context, EmployeeProvider employeeProvider,
      {required List<AttendanceModel> filteredListAll,
        required List<AttendanceModel> filteredList,
        required Employee employee,
        required DateTime selectedMonth,
        required DateTime fromDate,
        required DateTime toDate}) async {
    // DSnackBar.informationSnackBar(title: 'Working On that..');
    // return;
    List<AttendanceEntry> savedData = await SaveLocally(employeeProvider,
        filteredListAll: filteredListAll,
        filteredList: filteredList,
        employee: employee,
        selectedMonth: selectedMonth,
        fromDate: fromDate,
        toDate: toDate);
    // print('savedData : $savedData');

    if (savedData == null || savedData.isEmpty) {
      DSnackBar.informationSnackBar(title: "Fill all shift time");
      return;
    }
    NavigateToCaculateScreen(context, savedData,
        employee: employee, selectedMonth: selectedMonth, fromDate: fromDate, toDate: toDate);
  }

  Future<List<AttendanceEntry>> SaveLocally(EmployeeProvider employeeProvider,
      {required List<AttendanceModel> filteredListAll,
        required List<AttendanceModel> filteredList,
        required Employee employee,
        required DateTime selectedMonth,
        required DateTime fromDate,
        required DateTime toDate}) async {
    final faceDatabaseHelper databaseHelper = faceDatabaseHelper();
    final List<AttendanceEntry> attendanceEntries = [];
    List<Map<String, dynamic>> oneEmployeeData =
    await databaseHelper.getAllSpecialForEmployee(employee.employeeId, macId: FaceLocalData.adminMacId);

    DateTime start = fromDate ?? DateTime.now();
    DateTime end = toDate ?? DateTime.now();
    for (DateTime date = start; !date.isAfter(end); date = date.add(Duration(days: 1))) {
      bool haveThisDate = filteredList.map((at) => at.date).contains(date);
      List<String> punchesAsStrings = [];
      List<String> previousPunchesAsStrings = [];
      Map<String, dynamic>? rule0Map =
      await databaseHelper.getRuleDetail(int.parse(employee.employeeId), 0, macId: FaceLocalData.adminMacId);
      rule0Map ??= await databaseHelper.getRuleDetail(999, 0, macId: FaceLocalData.adminMacId);
      RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
      if (haveThisDate) {
        AttendanceModel attendanceModel = filteredList.firstWhere((at) => at.date == date);
        AttendanceModel? previousAttendanceModel = filteredListAll.firstWhereOrNull(
              (at) => at.date == date.subtract(Duration(days: 1)),
        );

        punchesAsStrings =
        attendanceModel.checkIn != null ? List<String>.from(jsonDecode(attendanceModel.checkIn!)) : [];
        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];

        //   print('map: $rule0Map');

        AttendanceEntry? attendanceEntry = await convertPunchesWithStrictRules(
            punchesAsStrings, previousPunchesAsStrings, rulesModel, attendanceModel.date, oneEmployeeData);
        if (attendanceEntry == null) {
          return [];
        }
        attendanceEntries.add(attendanceEntry);
      } else {
        AttendanceModel? previousAttendanceModel = filteredListAll.firstWhereOrNull(
              (at) => at.date == date.subtract(Duration(days: 1)),
        );

        previousPunchesAsStrings = previousAttendanceModel != null && previousAttendanceModel.checkIn != null
            ? List<String>.from(jsonDecode(previousAttendanceModel.checkIn!))
            : [];
        AttendanceEntry? attendanceEntry = await convertPunchesWithStrictRules(
            punchesAsStrings, previousPunchesAsStrings, rulesModel, date, oneEmployeeData);
        if (attendanceEntry == null) {
          return [];
        }
        attendanceEntries.add(attendanceEntry);
      }
    }

    databaseHelper.insertOrUpdateAttendanceEntries(attendanceEntries, macId: FaceLocalData.adminMacId);

    return attendanceEntries;
  }

  void NavigateToCaculateScreen(BuildContext context, List<AttendanceEntry> allEntries,
      {required Employee employee,
        required DateTime selectedMonth,
        required DateTime fromDate,
        required DateTime toDate}) {
    // print('garbage:');
    // allEntries.map((e) => e.toMap()).forEach(print);

    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => salaryCalculationPage(
              employee: employee,
              currentMonth: selectedMonth,
              fromDate: fromDate,
              toDate: toDate,
              list: allEntries,
            )));
  }

  Future<AttendanceEntry?> convertPunchesWithStrictRules(
      List<String> punchesAsStrings,
      List<String> previousDayPunchesAsStrings,
      RulesModel rulesModel,
      DateTime date,
      List<Map<String, dynamic>> oneEmployeeData) async {
    String? _selectedType;
    // debugRule(rulesModel);

    // print('date: $date and punches : $punches');
    List<String> normalAllRules = [];

    if (rulesModel.param3 == 'normal') {
      _selectedType = rulesModel.param3;
      print('now1 : $_selectedType');
      List<dynamic> workingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
      List<dynamic> overtimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

      for (var now in workingDecoded) {
        normalAllRules.add(now['start']);
        normalAllRules.add(now['end']);
      }

      for (var now in overtimeDecoded) {
        normalAllRules.add(now['start']);
        normalAllRules.add(now['end']);
      }

      // print('now5 : $_selectedType');
    } else if (rulesModel.param3 == 'special') {
      _selectedType = rulesModel.param3;
      bool found = false;
      for (Map<String, dynamic> now in oneEmployeeData) {
        // print('date: $date');
        // print('now : $now');
        // print('now[date] : ${now[date]}');
        if (now['date'] == date.toIso8601String().split('T').first) {
          found = true;
          List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
          List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');

          for (var now in workingDecoded) {
            normalAllRules.add(now['start']);
            normalAllRules.add(now['end']);
          }

          for (var now in overtimeDecoded) {
            normalAllRules.add(now['start']);
            normalAllRules.add(now['end']);
          }

          break;
        }
      }

      if (!found) {
        Map<String, dynamic>? rule0Map =
        await faceDatabaseHelper().getRuleDetail(999, 0, macId: FaceLocalData.adminMacId);
        RulesModel rulesModel = RulesModel.fromMap(rule0Map!);
        List<dynamic> tempWorkingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
        List<dynamic> tempOvertimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');

        for (var now in tempWorkingDecoded) {
          normalAllRules.add(now['start']);
          normalAllRules.add(now['end']);
        }

        for (var now in tempOvertimeDecoded) {
          normalAllRules.add(now['start']);
          normalAllRules.add(now['end']);
        }
      }
    } else {
      normalAllRules.add(rulesModel.param1 ?? "00:00");
      normalAllRules.add(rulesModel.param2 ?? "00:00");
      normalAllRules.add(rulesModel.param3 ?? "00:00");
      normalAllRules.add(rulesModel.param4 ?? "00:00");
      normalAllRules.add(rulesModel.param5 ?? "00:00");
      normalAllRules.add(rulesModel.param6 ?? "00:00");
    }
    // print("normal all rules :${normalAllRules}");

    List<String> takenPunches = [];

    // print('Rules Times :$normalAllRules');
    // print('previous day punches : $previousDayPunchesAsStrings');
    // print('today punches : $punchesAsStrings');
    if (normalAllRules.isEmpty) {
      return null;
    }
    if (normalAllRules.isNotEmpty && checkAllZeroZero(normalAllRules)) {
      return null;
    }
    String? lastNonZeroTime = await pickLastNonZeroTime(normalAllRules);

    if (lastNonZeroTime!=null&&isTimeGreater(normalAllRules[0], lastNonZeroTime)) {
      // Define Target Time and Window (shared for both removal and prepending)
      final targetTime = parseTime(normalAllRules[0]);
      final oneHourBefore = targetTime.subtract(const Duration(hours: 1));
      final oneHourAfter = targetTime.add(const Duration(hours: 1));

      String? closestPunchToRemove;
      Duration smallestDifferenceToRemove = const Duration(days: 365);

      for (final punchTimeStr in punchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);

        final isWithinWindow =
            (currentPunchTime.isAfter(oneHourBefore) || currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
                (currentPunchTime.isBefore(oneHourAfter) || currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();

          if (difference < smallestDifferenceToRemove) {
            smallestDifferenceToRemove = difference;
            closestPunchToRemove = punchTimeStr;
          }
        }
      }

      if (closestPunchToRemove != null) {
        print('closest Punch Remove : $closestPunchToRemove');
        punchesAsStrings.remove(closestPunchToRemove);
      }
      // print('today punches : after : $punchesAsStrings');

      String? closestPreviousPunch;
      Duration smallestDifference = const Duration(days: 365);

      for (final punchTimeStr in previousDayPunchesAsStrings) {
        final currentPunchTime = parseTime(punchTimeStr);

        // Check if the punch falls WITHIN or EXACTLY ON the 1-hour window boundary
        final isWithinWindow =
            (currentPunchTime.isAfter(oneHourBefore) || currentPunchTime.isAtSameMomentAs(oneHourBefore)) &&
                (currentPunchTime.isBefore(oneHourAfter) || currentPunchTime.isAtSameMomentAs(oneHourAfter));

        if (isWithinWindow) {
          final difference = (targetTime.difference(currentPunchTime)).abs();

          // Check if this punch is closer than the previously found closest one
          if (difference < smallestDifference) {
            smallestDifference = difference;
            closestPreviousPunch = punchTimeStr;
          }
        }
      }

      // Prepend the Found Punch
      if (closestPreviousPunch != null&&punchesAsStrings.isNotEmpty) {
        punchesAsStrings.insert(0, closestPreviousPunch);
        // print('closest previous punch : $closestPreviousPunch');
      }
      // else
      //   {
      //     punchesAsStrings.insert(0, '00:00');
      //   }
    }

    List<String> punches = List.from(punchesAsStrings);
    punches.sort();

    for (int i = 0; i < normalAllRules.length; i++) {
      String previousTime = normalAllRules[(i - 1 + normalAllRules.length) % normalAllRules.length];
      String currentTime = normalAllRules[i];
      String nextTime = normalAllRules[(i + 1) % normalAllRules.length];

      String leftSideBorder = findMiddleTime(previousTime, currentTime);
      String rightSideBorder = findMiddleTime(currentTime, nextTime);

      bool matchone = false;
      for (int i = 0; i < punches.length; i++) {
        bool yesIn = inclusiveInorNot(leftSideBorder, rightSideBorder, punches[i]);
        if (yesIn) {
          matchone = true;
          takenPunches.add(punches[i]);
          punches.removeAt(i);
          break;
        }
      }
      if (!matchone) {
        for (int i = punches.length - 1; i >= 0; i--) {
          bool yesIn = inclusiveInorNot(previousTime, currentTime, punches[i]);
          if (yesIn) {
            matchone = true;
            takenPunches.add(punches[i]);
            punches.removeAt(i);
            break;
          }
        }
      }
      if (!matchone) {
        takenPunches.add('00:00');
      }
    }
    // print('takenPunches:$takenPunches');

    return AttendanceEntry(
      empId: rulesModel.empId!,
      in1: jsonEncode(takenPunches),
      out1: "${takenPunches.length > 0 ? takenPunches.length : null}",
      in2: "",
      out2: "",
      in3: "",
      out3: "",
      date: date.toIso8601String(),
    );
  }

  String? pickLastNonZeroTime(List<String> times) {
    // Iterate from last to first
    for (int i = times.length - 1; i >= 0; i--) {
      final time = times[i];

      // Validate HH:MM format
      if (time.length == 5 && time[2] == ':') {
        if (time != "00:00") {
          return time; // first non-zero from bottom
        }
      }
    }

    return null; // no non-zero time found
  }


  DateTime parseTime(String timeString) {
    // Use a fixed date (like Jan 1, 2000) for all time comparisons
    const fixedYear = 2000;
    const fixedMonth = 1;
    const fixedDay = 1;

    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Creates a DateTime object based only on the time components
    return DateTime(fixedYear, fixedMonth, fixedDay, hour, minute);
  }

  bool isTimeGreater(String time1, String time2) {
    // Parse hours and minutes
    final parts1 = time1.split(':').map(int.parse).toList();
    final parts2 = time2.split(':').map(int.parse).toList();

    final totalMinutes1 = parts1[0] * 60 + parts1[1];
    final totalMinutes2 = parts2[0] * 60 + parts2[1];

    return totalMinutes1 > totalMinutes2;
  }

  // Future<AttendanceEntry> convertPunchesWithStrictRules(List<String> punchesAsStrings, RulesModel rulesModel,
  //     DateTime date, List<Map<String, dynamic>> oneEmployeeData) async {
  //   String? _selectedType;
  //   List<String> punches = List.from(punchesAsStrings);
  //   punches.sort();
  //   // print('date: $date and punches : $punches');
  //   List<String> normalAllRules = [];
  //
  //   if (rulesModel.param3 == 'normal') {
  //     _selectedType = rulesModel.param3;
  //     print('now1 : $_selectedType');
  //     List<dynamic> workingDecoded = jsonDecode(rulesModel.param1 ?? '[]');
  //     List<dynamic> overtimeDecoded = jsonDecode(rulesModel.param2 ?? '[]');
  //
  //     for (var now in workingDecoded) {
  //       normalAllRules.add(now['start']);
  //       normalAllRules.add(now['end']);
  //     }
  //
  //     for (var now in overtimeDecoded) {
  //       normalAllRules.add(now['start']);
  //       normalAllRules.add(now['end']);
  //     }
  //
  //     print('now5 : $_selectedType');
  //   } else if (rulesModel.param3 == 'special') {
  //     _selectedType = rulesModel.param3;
  //     bool found = false;
  //     for (Map<String, dynamic> now in oneEmployeeData) {
  //       if (now[date] == date.toIso8601String().split('T').first) {
  //         found = true;
  //         List<dynamic> workingDecoded = jsonDecode(now['param1'] ?? '[]');
  //         List<dynamic> overtimeDecoded = jsonDecode(now['param2'] ?? '[]');
  //
  //         for (var now in workingDecoded) {
  //           normalAllRules.add(now['start']);
  //           normalAllRules.add(now['end']);
  //         }
  //
  //         for (var now in overtimeDecoded) {
  //           normalAllRules.add(now['start']);
  //           normalAllRules.add(now['end']);
  //         }
  //
  //         break;
  //       }
  //     }
  //     if (!found) {
  //       DSnackBar.informationSnackBar(title: 'Please Select all dates Time');
  //     }
  //   } else {
  //     normalAllRules.add(rulesModel.param1 ?? "00:00");
  //     normalAllRules.add(rulesModel.param2 ?? "00:00");
  //     normalAllRules.add(rulesModel.param3 ?? "00:00");
  //     normalAllRules.add(rulesModel.param4 ?? "00:00");
  //     normalAllRules.add(rulesModel.param5 ?? "00:00");
  //     normalAllRules.add(rulesModel.param6 ?? "00:00");
  //   }
  //   // print("normal all rules :${normalAllRules}");
  //
  //   List<String> takenPunches = [];
  //   for (int i = 0; i < normalAllRules.length; i++) {
  //     String previousTime = normalAllRules[(i - 1 + normalAllRules.length) % normalAllRules.length];
  //     String currentTime = normalAllRules[i];
  //     String nextTime = normalAllRules[(i + 1) % normalAllRules.length];
  //
  //     String leftSideBorder = findMiddleTime(previousTime, currentTime);
  //     String rightSideBorder = findMiddleTime(currentTime, nextTime);
  //
  //     bool matchone = false;
  //     for (int i = 0; i < punches.length; i++) {
  //       bool yesIn = inclusiveInorNot(leftSideBorder, rightSideBorder, punches[i]);
  //       if (yesIn) {
  //         matchone = true;
  //         takenPunches.add(punches[i]);
  //         punches.removeAt(i);
  //         break;
  //       }
  //     }
  //     if (!matchone) {
  //       for (int i = punches.length - 1; i >= 0; i--) {
  //         bool yesIn = inclusiveInorNot(previousTime, currentTime, punches[i]);
  //         if (yesIn) {
  //           matchone = true;
  //           takenPunches.add(punches[i]);
  //           punches.removeAt(i);
  //           break;
  //         }
  //       }
  //     }
  //     if(!matchone)
  //     {
  //       takenPunches.add('00:00');
  //     }
  //   }
  //   // print('takenPunches:$takenPunches');
  //
  //   return AttendanceEntry(
  //     empId: rulesModel.empId!,
  //     in1: jsonEncode(takenPunches),
  //     out1: "${takenPunches.length>0?takenPunches.length:null}",
  //     in2: "",
  //     out2: "",
  //     in3: "",
  //     out3: "",
  //     date: date.toIso8601String(),
  //   );
  // }

  String findMiddleTime(String startTime, String endTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1)); // Adjust for the next day
    }

    int differenceInMinutes = end.difference(start).inMinutes;

    if (differenceInMinutes < 0) {
      throw ArgumentError("End time cannot be before start time.");
    }

    DateTime middleTime = start.add(Duration(minutes: differenceInMinutes ~/ 2));
    return timeFormat.format(middleTime);
  }

  bool inclusiveInorNot(String startTime, String endTime, String punchTime) {
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime start = timeFormat.parse(startTime);
    DateTime end = timeFormat.parse(endTime);
    DateTime punch = timeFormat.parse(punchTime);

    if (end.isBefore(start)) {
      end = end.add(Duration(days: 1));
      if (punch.isBefore(start)) {
        punch = punch.add(Duration(days: 1));
      }
    }

    return (punch.isAfter(start) || punch.isAtSameMomentAs(start)) &&
        (punch.isBefore(end) || punch.isAtSameMomentAs(end));
  }

  bool checkAllZeroZero(List<String> normalAllRules) {
    for (var element in normalAllRules) {
      if (element != '00:00') {
        return false;
      }
    }
    return true;
  }

  Future<bool> firstCheckLocal() async {
    if (FaceLocalData.expireTime == null) {
      print('expireTime : firstCheckLocal');
      return false;
    } else {
      DateTime? ex = DateTime.tryParse(FaceLocalData.expireTime ?? "");
      if (ex == null) {
        print('parse null : firstCheckLocal');

        return false;
      } else {
        if (ex.isBefore(DateTime.now())) {
          print('expire time : firstCheckLocal');

          return false;
        }
      }
    }
    print('have time : firstCheckLocal');

    return true;
  }
// Future<List<Map<String,dynamic>>> getPlanInfoIfInternetThenServerIfNotThenLocal({required String userEmail}) async{
//     List<Map<String,dynamic>> now = [];
//
//
//
//     return now;
// }
}
