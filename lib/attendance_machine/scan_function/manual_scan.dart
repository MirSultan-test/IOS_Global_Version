import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:com.grozziie.printer/attendance_machine/scan_function/result.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image/image.dart' as img;
import '../../common_function/style/crop_image_screen/image_crop.dart';
import '../../utility/app_style.dart';
import '../../utility/constants/colors.dart';
import '../database/attendance_db.dart';
import '../my_attendance.dart';

class CameraPage extends StatefulWidget {
  final int empID;
  final String date;

  const CameraPage({Key? key, required this.empID, required this.date}) : super(key: key);

  @override
  CameraPageState createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  bool isLoading = false;
  CameraController? _controller;
  bool _isCameraInitialized = false;
  late List<CameraDescription> _cameras;

  List<Uint8List> capturedImages = [];
  List<Uint8List> capturedImages2 = [];
  final DatabaseHelper databaseHelper = DatabaseHelper();

  double totalWeek = 1;
  String payPeriod = 'monthly';
  int resize = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _loadEmployeeData();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      _controller = CameraController(
        _cameras.first,
        ResolutionPreset.max,
      );
      await _controller?.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadEmployeeData() async {
    try {
      Map<String, dynamic>? employeeData = await databaseHelper.getEmployeeById(widget.empID);
      if (employeeData != null) {
        totalWeek = double.tryParse(employeeData['hourlyRate'] ?? '1.0') ?? 1.0;
        payPeriod = employeeData['payPeriod'] ?? '';
      }
    } catch (e) {
      print('Error loading employee data: $e');
    }
  }

  Future<Uint8List?> _capturePhoto() async {
    if (_controller!.value.isTakingPicture) return null;
    try {
      await _controller?.setFlashMode(FlashMode.off);
      XFile file = await _controller!.takePicture();
      return await file.readAsBytes();
    } on CameraException catch (e) {
      print('Error taking picture: $e');
      return null;
    }
  }

  Future<void> _onTakePhotoPressed() async {
    final xFile = await _capturePhoto();
    if (xFile != null) {
      //await _navigateToCropper(xFile);

     final cropModel = await openCropScreen(context: context, imageBytes: xFile);

      if (cropModel != null) {
        final croppedImageBytes = cropModel.image;
        _resizeImage(croppedImageBytes);
        capturedImages.add(croppedImageBytes);
        _checkIfResizedComplete();
      }
    }
  }

  Future<void> _navigateToCropper(Uint8List capturedImageBytes) async {
    // final croppedFile = await ImageCropper().cropImage(
    //   sourcePath: await _saveCapturedImage(capturedImageBytes),
    //   uiSettings: [
    //     AndroidUiSettings(
    //       toolbarTitle: AppLocalizations.of(context)!.cropper,
    //       toolbarColor: DColors.primary,
    //       toolbarWidgetColor: DColors.primary,
    //
    //       statusBarColor: DColors.primary,
    //       activeControlsWidgetColor:DColors.primary ,
    //       backgroundColor: DColors.primary,
    //       initAspectRatio: CropAspectRatioPreset.original,
    //       lockAspectRatio: false,
    //       aspectRatioPresets: [
    //         CropAspectRatioPreset.original,
    //         CropAspectRatioPreset.square,
    //         CropAspectRatioPreset.ratio4x3,
    //       ],
    //     ),
    //     IOSUiSettings(
    //       title: AppLocalizations.of(context)!.cropper,
    //       aspectRatioPresets: [
    //         CropAspectRatioPreset.original,
    //         CropAspectRatioPreset.square,
    //         CropAspectRatioPreset.ratio4x3,
    //       ],
    //     ),
    //   ],
    // );

    // if (croppedFile != null) {
    //   final croppedImageBytes = await croppedFile.readAsBytes();
    //   _resizeImage(croppedImageBytes);
    //   capturedImages.add(croppedImageBytes);
    //   _checkIfResizedComplete();
    // }
  }

  Future<String> _saveCapturedImage(Uint8List capturedImageBytes) async {
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/captured_image.png').create();
    await file.writeAsBytes(capturedImageBytes);
    return file.path;
  }

  Future<void> _checkIfResizedComplete() async {
    if (capturedImages.length >= LocalData.scanTime) {
      setState(() {
        isLoading = true;
      });

      while (resize < LocalData.scanTime) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      setState(() {
        isLoading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => payPeriod == 'weekly' && totalWeek > 2
              ? CapturedImageView(imageBytes: capturedImages2, empID: widget.empID, date: widget.date)
              : MyAttendance(imageBytes: capturedImages2, empID: widget.empID, month: widget.date),
        ),
      );
    }
  }

  void _resizeImage(Uint8List croppedImageBytes) async {
    final decodedImage = await decodeImageFromList(croppedImageBytes);
    final width = decodedImage.width;
    final height = decodedImage.height;

    final receivePort = ReceivePort();
    final isolate = await Isolate.spawn(_resizeImageInIsolate, {
      'imageData': croppedImageBytes,
      'width': width,
      'height': height,
      'sendPort': receivePort.sendPort,
    });

    receivePort.listen((resizedImageBytes) {
      if (resizedImageBytes != null) {
        capturedImages2.add(resizedImageBytes);
        resize++;
      }
      receivePort.close();
      isolate.kill(priority: Isolate.immediate);
    });
  }

  static void _resizeImageInIsolate(Map<String, dynamic> data) {
    final rawBytes = data['imageData'] as Uint8List;
    final width = data['width'] as int;
    final height = data['height'] as int;
    final sendPort = data['sendPort'] as SendPort;

    try {
      img.Image? originalImage = img.decodeImage(rawBytes);
      if (originalImage == null) throw Exception("Failed to decode image");

      double imageRatio = height / width;
      double calculatedHeight = 2160 * imageRatio;

      img.Image resizedImage = img.copyResize(
        originalImage,
        width: 2160,
        height: calculatedHeight.toInt(),
      );

      Uint8List resizedImageBytes = Uint8List.fromList(img.encodePng(resizedImage));
      sendPort.send(resizedImageBytes);
    } catch (e) {
      print("Error resizing image: $e");
      sendPort.send(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.captureImage),
        backgroundColor: primaryBlue,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_isCameraInitialized && _controller != null && _controller!.value.isInitialized) {
      return Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.captureImage),
        backgroundColor: primaryBlue,
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: primaryBlue, width: 60.w),
                ),
                child: Container(
                  color: primaryBlue,
                  child: Column(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.pleaseKeepYourCardOnCenter,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      CameraPreview(_controller!),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: InkWell(
                  onTap: _onTakePhotoPressed,
                  child: Image(
                    width: 60.h,
                    height: 60.h,
                    image: const AssetImage('assets/icons/camera_color.png'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return const Center(child: CircularProgressIndicator());
    }
  }
}