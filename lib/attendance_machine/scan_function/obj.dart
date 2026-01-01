import 'dart:io';
import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:com.grozziie.printer/attendance_machine/scan_function/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import '../../common_function/style/crop_image_screen/image_crop.dart';
import '../../utility/constants/colors.dart';
import 'detector_view.dart';
import 'object_detector_painter.dart';
import 'utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ObjectDetectorView extends StatefulWidget {
  final int empID;
  final String date;

  const ObjectDetectorView({super.key, required this.empID, required this.date});

  @override
  State<ObjectDetectorView> createState() => _ObjectDetectorViewState();
}

class _ObjectDetectorViewState extends State<ObjectDetectorView> {
  ObjectDetector? _objectDetector;
  DetectionMode _mode = DetectionMode.stream;
  bool _canProcess = false;
  bool _isBusy = false;
  CustomPaint? _customPaint;
  String? _text;
  var _cameraLensDirection = CameraLensDirection.back;
  Uint8List? _capturedImageBytes;
  DateTime? _holdStartTime;
  final GlobalKey _paintKey = GlobalKey();

  @override
  void dispose() {
    _canProcess = false;
    _objectDetector?.close();
    //_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RepaintBoundary(
        key: _paintKey,
        child: DetectorView(
          title: 'Object Detector',
          customPaint: _customPaint,
          text: _text,
          onImage: _processImage,
          initialCameraLensDirection: _cameraLensDirection,
          onCameraLensDirectionChanged: (value) => _cameraLensDirection = value,
          onCameraFeedReady: _initializeDetector,
          initialDetectionMode: DetectorViewMode.values[_mode.index],
          onDetectorViewModeChanged: _onScreenModeChanged,
          empID: widget.empID,
          date: widget.date,
        ),
      ),
    );
  }

  void _onScreenModeChanged(DetectorViewMode mode) {
    setState(() {
      _mode = mode == DetectorViewMode.gallery ? DetectionMode.single : DetectionMode.stream;
    });
    _initializeDetector();
  }

  void _initializeDetector() async {
    if (_objectDetector != null) {
      await _objectDetector!.close();
    }

    final modelPath = await getAssetPath('assets/ml/final.tflite');
    final options = LocalObjectDetectorOptions(
      mode: _mode,
      modelPath: modelPath,
      classifyObjects: true,
      multipleObjects: false,
    );

    setState(() {
      _objectDetector = ObjectDetector(options: options);
      _canProcess = true;
    });
  }

  Future<void> _processImage(InputImage inputImage) async {
    if (!_canProcess || _isBusy || _objectDetector == null) return;

    _isBusy = true;
    setState(() {
      _text = '';
    });

    try {
      final objects = await _objectDetector!.processImage(inputImage);

      final highConfidenceObjects = objects.where((object) {
        final label = object.labels.first;
        return label.confidence >= 0.9 && label.text != '1 Other';
      }).toList();

      if (highConfidenceObjects.isNotEmpty) {
        final painter = ObjectDetectorPainter(
          highConfidenceObjects,
          inputImage.metadata!.size,
          inputImage.metadata!.rotation,
          _cameraLensDirection,
        );
        _customPaint = CustomPaint(painter: painter);

        if (_mode == DetectionMode.stream && _capturedImageBytes == null) {
          final paintedObject = highConfidenceObjects.single;
          if (paintedObject.boundingBox.height > 600 && paintedObject.boundingBox.width > 290) {
            if (paintedObject.boundingBox.height / paintedObject.boundingBox.width > 1.95 &&
                paintedObject.boundingBox.height / paintedObject.boundingBox.width < 2.25) {
              Future.delayed(const Duration(milliseconds: 1000));
              if (paintedObject.boundingBox.height > 600 && paintedObject.boundingBox.width > 290) {
                if (paintedObject.boundingBox.height / paintedObject.boundingBox.width > 1.95 &&
                    paintedObject.boundingBox.height / paintedObject.boundingBox.width < 2.25) {
                  _holdStartTime ??= DateTime.now();

                  if (DateTime.now().difference(_holdStartTime!) >= const Duration(milliseconds: 500)) {
                    await _captureAndNavigate(paintedObject, inputImage);
                  }
                }
              }
            }
          }
        } else {
          print('Failed to extract painted area.');
        }
      } else {
        _customPaint = null;
      }

      _text = 'Objects found: ${highConfidenceObjects.length}\n\n${highConfidenceObjects.map((object) {
        return 'Object: trackingId: ${object.trackingId} - ${object.labels.map((e) => e.text).join(', ')}';
      }).join('\n\n')}';
    } catch (e) {
      print('Error processing image: $e');
    } finally {
      _isBusy = false;
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _captureAndNavigate(DetectedObject paintedObject, InputImage inputImage) async {
    Uint8List? capturedImageBytes = await _captureImage(paintedObject, inputImage);

    if (capturedImageBytes != null) {
      _holdStartTime = null;

      if (mounted) {
        //await _navigateToCropper(capturedImageBytes);

        final cropModel = await openCropScreen(context: context, imageBytes: capturedImageBytes);

        if (cropModel != null) {
          final croppedImageBytes = cropModel.image;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CapturedImageView(
                imageBytes: [croppedImageBytes],
                empID: widget.empID,
                date: widget.date,
              ),
            ),
          );
        }
      }
    } else {
      print('Failed to capture image.');
    }
  }

  Future<void> _navigateToCropper(Uint8List capturedImageBytes) async {
    if (mounted) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: await _saveCapturedImage(capturedImageBytes),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: AppLocalizations.of(context)!.cropper,
            toolbarColor: DColors.primary,
            toolbarWidgetColor: DColors.primary,

            statusBarColor: DColors.primary,
            activeControlsWidgetColor:DColors.primary ,
            backgroundColor: DColors.primary,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
            ],
          ),
          IOSUiSettings(
            title: AppLocalizations.of(context)!.cropper,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
            ],
          ),
        ],
      );

      if (croppedFile != null) {
        final croppedImageBytes = await croppedFile.readAsBytes();

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CapturedImageView(
              imageBytes: [croppedImageBytes],
              empID: widget.empID,
              date: widget.date,
            ),
          ),
        );
      }
    }
  }

  Future<String> _saveCapturedImage(Uint8List capturedImageBytes) async {
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/captured_image.png').create();
    await file.writeAsBytes(capturedImageBytes);
    return file.path;
  }

  Future<Uint8List?> _captureImage(DetectedObject paintedObject, InputImage inputImage) async {
    try {
      final img.Image capturedImage = img.Image(
        width: inputImage.metadata!.size.width.toInt(),
        height: inputImage.metadata!.size.height.toInt(),
      );

      final bytes = inputImage.bytes!;
      final int height = inputImage.metadata!.size.height.toInt();
      final int width = inputImage.metadata!.size.width.toInt();

      int minR = 255, minG = 255, minB = 255;
      int maxR = 0, maxG = 0, maxB = 0;

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final int yIndex = y * width + x;
          final int uvIndex = height * width + (y >> 1) * width + (x & ~1);

          final int yVal = bytes[yIndex] & 0xff;
          final int uVal = bytes[uvIndex + 1] & 0xff;
          final int vVal = bytes[uvIndex] & 0xff;

          final int r = (yVal + 1.370705 * (vVal - 128)).round().clamp(0, 255);
          final int g = (yVal - 0.337633 * (uVal - 128) - 0.698001 * (vVal - 128)).round().clamp(0, 255);
          final int b = (yVal + 1.732446 * (uVal - 128)).round().clamp(0, 255);

          minR = r < minR ? r : minR;
          minG = g < minG ? g : minG;
          minB = b < minB ? b : minB;

          maxR = r > maxR ? r : maxR;
          maxG = g > maxG ? g : maxG;
          maxB = b > maxB ? b : maxB;

          capturedImage.setPixelRgba(x, y, r, g, b, 255);
        }
      }

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final img.Pixel pixel = capturedImage.getPixel(x, y);
          final num r = pixel.r;
          final num g = pixel.g;
          final num b = pixel.b;

          final num newR = ((r - minR) * 255 / (maxR - minR)).clamp(0, 255);
          final num newG = ((g - minG) * 255 / (maxG - minG)).clamp(0, 255);
          final num newB = ((b - minB) * 255 / (maxB - minB)).clamp(0, 255);

          capturedImage.setPixelRgba(x, y, newR.toInt(), newG.toInt(), newB.toInt(), 255);
        }
      }

      img.Image rotatedImage;
      switch (inputImage.metadata!.rotation) {
        case InputImageRotation.rotation90deg:
          rotatedImage = img.copyRotate(capturedImage, angle: 90);
          break;
        case InputImageRotation.rotation180deg:
          rotatedImage = img.copyRotate(capturedImage, angle: 180);
          break;
        case InputImageRotation.rotation270deg:
          rotatedImage = img.copyRotate(capturedImage, angle: 270);
          break;
        case InputImageRotation.rotation0deg:
        default:
          rotatedImage = capturedImage;
          break;
      }

      final Rect boundingBox = paintedObject.boundingBox;
      final int left = boundingBox.left.toInt();
      final int top = boundingBox.top.toInt();
      final int boxWidth = boundingBox.width.toInt();
      final int boxHeight = boundingBox.height.toInt();

      if (boxWidth > 0 && boxHeight > 0) {
        final img.Image croppedImage = img.copyCrop(rotatedImage, x: left, y: top, width: boxWidth, height: boxHeight);
        final bitmap = Uint8List.fromList(img.encodePng(croppedImage));
        final ui.Image image = await decodeImageFromList(bitmap);

        double imageRatio = image.height / image.width;
        double calculatedHeight = 2160 * imageRatio;
        final reSizeBitmap = resizeImage(bitmap, 2160, calculatedHeight.toInt());
        return reSizeBitmap;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Uint8List resizeImage(Uint8List imageData, int width, int height) {
    img.Image? originalImage = img.decodeImage(imageData);
    img.Image resizedImage = img.copyResize(originalImage!, width: width, height: height);
    return Uint8List.fromList(img.encodePng(resizedImage));
  }
}