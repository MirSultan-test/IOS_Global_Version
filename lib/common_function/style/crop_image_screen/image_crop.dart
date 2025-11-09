import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import '../../../data_layer/local/model/crop_model/crop_model.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';



Future<CropModel?> openCropScreen({required BuildContext context, Uint8List? imageBytes, String? filePath}) async {
  Uint8List? imageData;

  if (imageBytes != null) {
    imageData = imageBytes;
  } else if (filePath != null) {
    File file = File(filePath);
    if (await file.exists()) {
      imageData = await file.readAsBytes();
    } else {
      debugPrint("File does not exist.");
      return null;
    }
  } else {
    debugPrint("No image source provided.");
    return null;
  }

  final croppedResult = await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => ImageCropScreen(imageBytes: imageData!)),
  );

  if (croppedResult != null) {
    return CropModel(
      image: croppedResult["image"],
      x: croppedResult["x"],
      y: croppedResult["y"],
      width: croppedResult["width"],
      height: croppedResult["height"],
    );
  }
  return null;
}

class ImageCropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  const ImageCropScreen({super.key, required this.imageBytes});

  @override
  _ImageCropScreenState createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  final cropController = CropController();
  Map<String, dynamic>? cropInfo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DColors.primary,
      appBar: AppBar(
        backgroundColor: DColors.primary,
        title: Center(
          child: Text(AppLocalizations.of(context)!.cropImage,
              style: Theme.of(context).textTheme.titleSmall!.apply(color: DColors.white)),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context, null),
          icon: Icon(
            Icons.close,
            color: DColors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => cropController.crop(),
            icon: Icon(
              Icons.done,
              color: DColors.white,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingMd),
        child: Crop(
          image: widget.imageBytes,
          controller: cropController,
          initialRectBuilder: InitialRectBuilder.withBuilder((viewportRect, imageRect) {
            //return
            //   Rect.fromLTRB(
            //   viewportRect.left + 50,
            //   viewportRect.top + 52,
            //   viewportRect.right - 50,
            //   viewportRect.bottom - 52,
            // );
            return imageRect;
          }),
          onCropped: (croppedData) {
            if (croppedData is CropSuccess) {
              final croppedImage = croppedData.croppedImage;
              if (cropInfo != null) {
                cropInfo!["image"] = croppedImage;
                Navigator.pop(context, cropInfo);
              }
            } else if (croppedData is CropFailure) {
              debugPrint("Crop failed: ${croppedData.cause}");
            }
          },
          progressIndicator: CircularProgressIndicator(color: Colors.white),
          onMoved: (viewportRect, imageRect) {
            cropInfo = {
              "x": imageRect.left,
              "y": imageRect.top,
              "width": imageRect.width,
              "height": imageRect.height,
            };
          },
        ),
      ),
    );
  }
}
