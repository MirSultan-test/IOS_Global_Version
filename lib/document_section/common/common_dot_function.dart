import 'dart:async';
import 'dart:isolate';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../../../utility/app_style.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../default/toaster.dart';
import '../../utility/payment/payment_service.dart';

class SelectedPaperHeight<T> extends StatelessWidget {
  const SelectedPaperHeight({
    super.key,
    required this.context,
    required this.provider,
    required this.showPickerDialog,
    required this.selectedPaperHeight,
  });

  final BuildContext context;
  final T provider;
  final Function(BuildContext) showPickerDialog;
  final String selectedPaperHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showPickerDialog(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image(
                width: 24.w,
                height: 24.h,
                image: const AssetImage('assets/icons/pdf_f/paper_size.png'),
              ),
              SizedBox(width: 10.w),
              Text(
                AppLocalizations.of(context)!.selectedPaper,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: TextStyle(fontSize: 15.sp),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                selectedPaperHeight,
                style: const TextStyle(color: Colors.black54),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.black54,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

int getConnectionTypeInteger(ConnectionType type) {
  switch (type) {
    case ConnectionType.bluetooth:
      return 0;
    case ConnectionType.wifi:
      return 1;
    default:
      return 0;
  }
}

enum ConnectionType { wifi, bluetooth }

/// #---------------------------- Process image Section using Isolated ----------------------------------------#

// Resize Image
Future<Uint8List?> processResizeImage({required Uint8List pdfPage, required int width, required int height}) async {
  final receivePort = ReceivePort();

  final isolate = await Isolate.spawn(resizeImageInIsolate, {
    'imageData': pdfPage,
    'width': width,
    'height': height,
    'sendPort': receivePort.sendPort,
  });

  // Return a resized image once received
  return await receivePort.firstWhere((resizedImageBytes) {
    receivePort.close();
    isolate.kill(priority: Isolate.immediate);
    return resizedImageBytes != null;
  }) as Uint8List?;
}

void resizeImageInIsolate(Map<String, dynamic> data) {
  final rawBytes = data['imageData'] as Uint8List;
  final width = data['width'] as int;
  final height = data['height'] as int;
  final sendPort = data['sendPort'] as SendPort;

  try {
    // Convert the raw bytes back to an Image object
    img.Image? originalImage = img.decodeImage(rawBytes);

    if (originalImage == null) {
      throw Exception("Failed to decode image");
    }

    // Resize the image to the new dimensions
    img.Image resizedImage = img.copyResize(
      originalImage,
      width: width,
      height: height,
    );

    // Convert the resized image back to Uint8List
    Uint8List resizedImageBytes = Uint8List.fromList(img.encodePng(resizedImage));

    // Send the resized image back to the main thread
    sendPort.send(resizedImageBytes);
  } catch (e) {
    debugPrint("Error resizing image: $e");
    sendPort.send(null);
  }
}

// Rotated image process isolated
Future<Uint8List?> processRotateImage(
    {required Uint8List imgBytes, required int degrees, required int width, required int height}) async {
  // process rotated image according to position
  Uint8List? rotatedImageBytes = await rotatedImageInIsolate(
    imgBytes: imgBytes,
    degrees: degrees,
  );

  // Resize the rotated image
  Uint8List? resizedPage = await processResizeImage(
    pdfPage: rotatedImageBytes!,
    width: width,
    height: height,
  );

  return resizedPage;
}

Future<Uint8List?> rotatedImageInIsolate({required Uint8List imgBytes, required int degrees}) async {
  final receivePort = ReceivePort();

  // Spawn the isolate to handle rotating and encoding
  await Isolate.spawn(rotateImageInIsolate, {
    'imageData': imgBytes,
    'degrees': degrees,
    'sendPort': receivePort.sendPort,
  });

  // Wait for the processed image to be returned from the isolate
  return await receivePort.firstWhere((rotatedImageBytes) {
    receivePort.close();
    return rotatedImageBytes != null;
  }) as Uint8List?;
}

void rotateImageInIsolate(Map<String, dynamic> data) {
  final rawBytes = data['imageData'] as Uint8List;
  final degrees = data['degrees'] as int;
  final sendPort = data['sendPort'] as SendPort;

  try {
    img.Image? originalImage = img.decodeImage(rawBytes);

    if (originalImage == null) {
      throw Exception("Failed to decode image");
    }

    // Rotate the image based on the degrees
    img.Image rotatedImage;
    switch (degrees) {
      case 90:
        rotatedImage = img.copyRotate(
          originalImage,
          angle: 90,
        );
        break;
      case 180:
        rotatedImage = img.copyRotate(originalImage, angle: 180);
        break;
      case 270:
        rotatedImage = img.copyRotate(originalImage, angle: 270);
        break;
      default:
        rotatedImage = originalImage;
    }

    // Encode the rotated image back to Uint8List
    Uint8List rotatedImageBytes = Uint8List.fromList(img.encodePng(rotatedImage));

    // Send the processed image back to the main thread
    sendPort.send(rotatedImageBytes);
  } catch (e) {
    debugPrint("Error in decode, rotate, and encode isolate: $e");
    sendPort.send(null);
  }
}

// Auto image Crop
Future<Uint8List?> autoImageCrop({
  required Uint8List pdfPage,
  required int x,
  required int y,
  required int width,
  required int height,
}) async {
  final receivePort = ReceivePort();

  final isolate = await Isolate.spawn(autoImageCropInIsolate, {
    'imageData': pdfPage,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'sendPort': receivePort.sendPort,
  });

  // Return a resized image once received
  return await receivePort.firstWhere((resizedImageBytes) {
    receivePort.close();
    isolate.kill(priority: Isolate.immediate);
    return resizedImageBytes != null;
  }) as Uint8List?;
}

void autoImageCropInIsolate(Map<String, dynamic> data) {
  final rawBytes = data['imageData'] as Uint8List;
  final x = data['x'] as int;
  final y = data['y'] as int;
  final width = data['width'] as int;
  final height = data['height'] as int;
  final sendPort = data['sendPort'] as SendPort;

  try {
    // Convert the raw bytes back to an Image object
    img.Image? originalImage = img.decodeImage(rawBytes);

    if (originalImage == null) throw Exception("Failed to decode image");

    // Resize the image to the new dimensions
    img.Image resizedImage = img.copyCrop(
      originalImage,
      x: x,
      y: y,
      width: width,
      height: height,
    );

    // Convert the resized image back to Uint8List
    Uint8List resizedImageBytes = Uint8List.fromList(img.encodePng(resizedImage));

    // Send the resized image back to the main thread
    sendPort.send(resizedImageBytes);
  } catch (e) {
    debugPrint("Error resizing image: $e");
    sendPort.send(null);
  }
}

/// Manual Crop Ui
double? globalCropX;
double? globalCropY;
double? globalCropWidth;
double? globalCropHeight;

Future<Map<String, double>?> showManualCropUI({required BuildContext context, required Uint8List imageBytes}) async {
  Completer<Map<String, double>?> completer = Completer();
  Map<String, double>? cropRect;
  final cropController = CropController();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Center(child: Text("Crop Your pdf Image")),
        content: Container(
          width: 300.w,
          height: 300.w,
          padding: const EdgeInsets.all(0),
          child: Crop(
            controller: cropController,
            image: imageBytes,
            progressIndicator: const CircularProgressIndicator(),
            onCropped: (CropResult result) {
              if (result is CropSuccess) {
                completer.complete(cropRect);
              } else if (result is CropFailure) {
                if (result.stackTrace != null) {
                  if (kDebugMode) {
                    print(result.stackTrace);
                  }
                }
                completer.complete(null);
              }
            },
            onMoved: (viewportRect, imageRect) {
              cropRect = {
                "x": imageRect.left,
                "y": imageRect.top,
                "width": imageRect.width,
                "height": imageRect.height,
              };
            },
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actionsPadding: const EdgeInsets.only(bottom: 30),
        actions: [
          ReusableButton(
            width: 90.w,
            text: AppLocalizations.of(context)!.cancel,
            onPressed: () {
              completer.complete(null);
              Navigator.of(context).pop();
            },
          ),
          ReusableButton(
            width: 80.w,
            text: AppLocalizations.of(context)!.oK,
            onPressed: () {
              cropController.crop();
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
  return completer.future;
}

Future<void> paymentCropSection({required BuildContext context, required String userEmail, required VoidCallback setAllPageCrop}) async {

  final result = await PaymentService.instance.fetchPdfAmount(endPoint: 'cropPayment/1');
  if (result['allowMarkPdf'] == 1){
    bool isValid = await PaymentService.instance.isPaymentValid(endPoint: "/cropPaymentInfo/", userEmail: userEmail);
    if (isValid) {
      setAllPageCrop();
    } else {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        Toaster.error('please connect the internet');
      } else {
        if(!context.mounted) return;
        await PaymentService.instance.showPaymentDialog(context: context, pdfAmount: result['pdfAmount']!, userEmail: userEmail);
      }
    }
  } else{
    setAllPageCrop();
  }


}