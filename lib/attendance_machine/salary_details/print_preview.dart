import 'dart:core';
import 'dart:ui';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image/image.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../database/attendance_db.dart';
import '../utils/blu_constant.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dotted_line.dart';
import 'package:excel/excel.dart';
import 'dart:io';

class PrintPreview extends StatefulWidget {
  final List<int> selectedEmployeeIds;

  const PrintPreview({super.key, required this.selectedEmployeeIds});

  @override
  State<PrintPreview> createState() => _PrintPreviewState();
}

class _PrintPreviewState extends State<PrintPreview> {
  GlobalKey globalKey = GlobalKey();
  List<Map<String, dynamic>> employeeDataList = [];
  List<dynamic> widgetContainers = [];
  int mtu = 500;
  bool isPrinting = false;

  Uint8List? bitmapData;

  img.Image? image2;

  img.Image? image3;

  img.Image? image4;

  @override
  void initState() {
    super.initState();
    _initializeData();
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

  Future<void> _initializeData() async {
    try {
      // Set MTU for Bluetooth
      BluetoothConstants.connectedDevice?.requestMtu(mtu);
      await _loadDynamicHeadersAndData();
      setState(() {});
    } catch (e) {
      debugPrint("Initialization error: $e");
    }
  }

  Future<void> _loadDynamicHeadersAndData() async {
    try {
      final DatabaseHelper databaseHelper = DatabaseHelper();
      final int containerId = await _getContainerId();

      // Retrieve headers (widgetContainers)
      final headers = await databaseHelper.getOptionsById(containerId);
      widgetContainers = headers.map((header) => header['option_name'] ?? '').toList(); // Store only option_name

      // Map id_name to id_index
      final Map<String, int> idNames = await databaseHelper.getIdNames();

      // Retrieve employee data
      for (int empId in widget.selectedEmployeeIds) {
        final employeeDetails = await databaseHelper.getEmployeeById(empId);
        if (employeeDetails != null) {
          final payDetails = await databaseHelper.getPayDetailsByEmpId(empId);
          final valueTableData = await databaseHelper.getValueTableByEmpId(empId, containerId);

          // Combine all data
          final combinedData = {...employeeDetails};
          if (payDetails.isNotEmpty) combinedData.addAll(payDetails.first);
          for (var entry in valueTableData) {
            final label =
                idNames.entries.firstWhere((e) => e.value == entry['id_index'], orElse: () => const MapEntry('', -1)).key;
            if (label.isNotEmpty) combinedData[label] = entry['value'] ?? '';
          }
          employeeDataList.add(combinedData);
        }
      }
    } catch (e) {
      debugPrint("Error retrieving data: $e");
    }
  }

  Future<int> _getContainerId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getInt('selectedContainerId');
    if (savedId == null) throw Exception("Container ID not found.");
    return savedId;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.printPreview),
          body: Padding(
            padding: REdgeInsets.all(16.0),
            child: Column(
              children: [
                RepaintBoundary(
                  key: globalKey,
                  child: Column(
                    children: employeeDataList.isNotEmpty
                        ? employeeDataList.map((data) => _buildHorizontalTable(data)).toList()
                        : [Text(AppLocalizations.of(context)!.noDataAvailable)],
                  ),
                ),
                const Spacer(),
                employeeDataList.isNotEmpty ? _buildActionButtons() : Container(),
              ],
            ),
          ),
        ),
        if (isPrinting)
          Center(
            child: CircularProgressIndicator(color: Theme.of(context).primaryColor),
          ),
      ],
    );
  }

  Widget _buildHorizontalTable(Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Table(
          border: LocalData.printBorder
              ? DashedTableBorder(
                  top: BorderSide(color: Colors.black, width: 2.w),
                  left: BorderSide(color: Colors.black, width: 2.w),
                  right: BorderSide(color: Colors.black, width: 2.w),
                  bottom: BorderSide(color: Colors.black, width: 2.w),
                  horizontalInside: BorderSide(color: Colors.black, width: 2.w),
                  verticalInside: BorderSide(color: Colors.black, width: 2.w),
                  dashWidth: 10.w,
                  dashSpace: 10.w,
                )
              : null,
          columnWidths: {
            0: FlexColumnWidth(3.w),
            1: FlexColumnWidth(3.w),
          },
          children: widgetContainers.map((header) {
            return TableRow(
              children: [
                _tableCell(_translateOption(header, context), isBold: true),
                _tableCell(data[header]?.toString() ?? AppLocalizations.of(context)!.nA),
              ],
            );
          }).toList(),
        ),
        _tableCell(AppLocalizations.of(context)!.signature, isBold: true),
      ],
    );
  }

  Widget _tableCell(String text, {bool isBold = false}) {
    // Separate camelCase words and capitalize the first letter of each word
    String formattedText = text
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (Match match) => '${match.group(1)} ${match.group(2)}',
        )
        .split(' ') // Split words into a list
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' '); // Join words back into a single string

    return Padding(
      padding: REdgeInsets.all(8.0),
      child: Transform.scale(
        scaleY: 1, // Scale the text height (zoom vertically)
        child: Text(
          formattedText, // Use the formatted text
          style: TextStyle(
            fontSize: 12.sp,
            letterSpacing: 1.5,
            fontWeight: isBold ? FontWeight.w500 : FontWeight.normal,
          ),
          textAlign: TextAlign.start,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              _exportToExcel();
            },
            icon: Icon(Icons.file_download),
            label: Text(AppLocalizations.of(context)!.exportToExcel),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              _startPrint();
            },
            child: Text(AppLocalizations.of(context)!.print),
          ),
        ),
      ],
    );
  }

  Future<void> _startPrint() async {
    try {
      setState(() {
        isPrinting = true;
      });

      await _generateBitmap();
      if (bitmapData != null && BluetoothConstants.characteristicForWrite != null) {
        await printImage(bitmapData!, BluetoothConstants.characteristicForWrite!);
      }

      setState(() {
        isPrinting = false;
      });
    } catch (e) {
      isPrinting = false;
    }
  }

  Future<void> _generateBitmap() async {
    final renderObject = globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (renderObject != null) {
      final image = await renderObject.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData != null) {
        setState(() {
          bitmapData = byteData.buffer.asUint8List();
        });
      }
    }
  }

  Future<void> printImage(List<int> getBytes, BluetoothCharacteristic targetCharacteristicWrite) async {
    await sendCharacterData([0x1B, 0x0A, 0x01, 0x06, 0x53, 0x06, 0x01, 0x01], targetCharacteristicWrite);

    await Future.delayed(Duration(seconds: 2));

    final resizedImageZ = await img.decodeImage(Uint8List.fromList(getBytes));
    int SetWidthZ = 640;
    int SetHeightZ = (resizedImageZ!.height / resizedImageZ.width * SetWidthZ).toInt();

    final resizedImageW = await img.copyResize(resizedImageZ, width: SetWidthZ, height: SetHeightZ);

    final finalImageimage = await img.Image(width: resizedImageW.width + 80, height: resizedImageW.height + 20);
    img.fill(finalImageimage, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(finalImageimage, resizedImageW, dstX: 40, dstY: 0);

    int SetWidth = 720;
    int SetHeight = (finalImageimage.height / finalImageimage.width * SetWidth).toInt();
    img.Image image = await resizeAndPadImage(finalImageimage, SetWidth, SetHeight);

    image4 = image;

    setState(() {});

    int OddEven = 0;

    for (int y = 0; y < image.height; y++) {
      List<int> byteArray = [];
      int totalDataPoints = image.width.toInt();

      int highByte = (totalDataPoints >> 8) & 0xFF;
      int lowByte = totalDataPoints & 0xFF;
      byteArray.add(0x1b);
      byteArray.add(0x4a);
      if (OddEven == 0) {
        byteArray.add(0x10);
      } else {
        byteArray.add(0x02);
      }
      byteArray.add(0x1b);
      byteArray.add(0x2a);
      byteArray.add(0x01);
      byteArray.add(lowByte);
      byteArray.add(highByte);
      OddEven = OddEven + 1;
      int time_strat = 0;
      for (int x = 0; x < image.width; x++) {
        int byteValue = 0;
        int bitIndex = 0;
        for (int h = y; h < y + 16 && h < image.height; h++) {
          final pixel = image.getPixel(x, h);
          final r = pixel.getChannel(Channel.red);
          final g = pixel.getChannel(Channel.green);
          final b = pixel.getChannel(Channel.blue);
          final brightness = (r + g + b) ~/ 3;

          if (brightness < 128) {
            byteValue |= (1 << (7 - bitIndex));
            image.setPixel(x, h, img.ColorRgb8(0, 0, 0));
          } else {
            image.setPixel(x, h, img.ColorRgb8(255, 255, 255));
          }

          bitIndex++;

          if (bitIndex == 8) {
            byteArray.add(byteValue);
            byteValue = 0;
            bitIndex = 0;
          }
          h = h + 1;
        }
      }
      byteArray.add(0x0d);
      final int chunkSize = mtu - 3;
      int offset = 0;

      while (offset < byteArray.length) {
        int end = (offset + chunkSize < byteArray.length) ? offset + chunkSize : byteArray.length;

        List<int> chunk = byteArray.sublist(offset, end);

        bool isSent = false;
        while (!isSent) {
          try {
            await sendCharacterData(chunk, targetCharacteristicWrite);
            await Future.delayed(Duration(milliseconds: 20));

            offset += chunkSize;
            isSent = true;
          } catch (e) {
            time_strat++;
            await Future.delayed(Duration(milliseconds: 1000)); // 等待后重试
            if (time_strat > 20) {
              break;
            }
          }
        }
      }
      await Future.delayed(Duration(milliseconds: 20));

      if (OddEven == 2) {
        y = y + 14;
        OddEven = 0;
      }
    }

    await sendCharacterData([0x1B, 0x0A, 0x01, 0x06, 0x53, 0x00, 0x00, 0x00], targetCharacteristicWrite);
  }

  Future<img.Image> resizeAndPadImage(img.Image image, int SetWidth, int SetHeight) async {
    final resizedImageX = await img.copyResize(image, width: SetWidth, height: SetHeight);

    image2 = resizedImageX;
    int newWidth = resizedImageX.width;

    int newHeight = resizedImageX.height;
    int paddedWidth = (newWidth + 7) ~/ 8 * 8;
    int paddedHeight = (newHeight + 15) ~/ 16 * 16;

    if (paddedWidth == newWidth && paddedHeight == newHeight) {
      return resizedImageX;
    }

    final paddedImage = await img.Image(width: paddedWidth, height: paddedHeight);
    img.fill(paddedImage, color: img.ColorRgb8(255, 255, 255)); // 设置为白色
    img.compositeImage(paddedImage, resizedImageX, dstX: 0, dstY: 0);

    return paddedImage;
  }

  Future<void> sendCharacterData(List<int> data, BluetoothCharacteristic targetCharacteristicWrite) async {
    await targetCharacteristicWrite.write(data, withoutResponse: false, allowLongWrite: true, timeout: 2000);
  }

  Future<ui.Image?> convertWidgetToImage() async {
    try {
      RenderRepaintBoundary boundary = globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      return image;
    } catch (e) {
      debugPrint('Error capturing container convert to bitmap: $e');
      return null;
    }
  }

  Future<Uint8List?> convertImageToData(ui.Image image) async {
    try {
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error converting image to data: $e');
      return null;
    }
  }

  Future<void> printContent() async {
    final image = await convertWidgetToImage();
    if (image != null) {
      final imageData = await convertImageToData(image);
      if (imageData != null) {
        bitmapData = imageData;
      }
    }
  }

  void _exportToExcel() async {
    try {
      var excel = Excel.createExcel();
      var sheet = excel[AppLocalizations.of(context)!.employee];

      List<String> headers = widgetContainers.map((header) => _translateOption(header.toString(), context)).toList();
      sheet.appendRow(headers);

      for (var data in employeeDataList) {
        List<String> row =
            widgetContainers.map((header) => data[header]?.toString() ?? AppLocalizations.of(context)!.nA).toList();
        sheet.appendRow(row);
      }

      if (await Permission.storage.request().isGranted) {
        //Directory? downloadsDir = Directory('/storage/emulated/0/Download');
        // Generate dynamic file name
        // String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        // String outputPath =
        //     '${downloadsDir.path}/employee_data_${timestamp}.xlsx';

        // Save to app document directory
        final downloadsDir = await getApplicationDocumentsDirectory();
        String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        String outputPath = '${downloadsDir.path}/employee_data_${timestamp}.xlsx';

        File file = File(outputPath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(excel.encode()!);

        // Share file (opens share sheet on iOS/Android)
        await Share.shareXFiles(
          [XFile(file.path)],
          text: AppLocalizations.of(context)!.downloadSuccessful,
        );

        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.downloadSuccessful);
      } else {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.permissionDenied);
      }
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
    }
  }
}
