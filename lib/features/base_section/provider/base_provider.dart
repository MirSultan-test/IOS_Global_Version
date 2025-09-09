import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common_function/style/button/cancel_button.dart';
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
import '../../../data_layer/server/repository/payment/payment_service.dart';
import '../../../data_layer/server/repository/updated_app_version/userbase_send_data.dart';

class BaseProvider extends ChangeNotifier {
  bool _isCancelled = false;
  final userBaseSendData = UserBaseSendData();

  Future<void> selectMultipleDocument(BuildContext context, String printerType) async {
    final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'pdfPayment/1');

    if (result['allowMarkPdf'] == 1) {
      bool isValid = await PaymentService.instance.isPaymentValid(endPoint: "/paymentInfo/", userEmail: LocalData.userEmail);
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
}
